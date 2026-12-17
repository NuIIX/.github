<#
.SYNOPSIS
    Creates and bootstraps a new GitHub repository from a NuIIX stack template.

.DESCRIPTION
    1. Generates a repository from one of the 4 NuIIX template repositories.
    2. Configures linear history (squash-only merge), branch auto-deletion, and disables Wiki.
    3. Syncs canonical labels from .github/labels.yml and removes default GitHub starter labels.
    4. Creates starter milestones (v0.1.0, v0.2.0, v1.0.0), staging/production environments, and autolink references.
    5. Optionally clones locally, substitutes <PROJECT_NAME>/<PACKAGE_NAME> placeholders, and pushes.
    6. Applies main branch Ruleset (prevent force-push and branch deletion).

.EXAMPLE
    $env:GH_TOKEN = "ghp_..."
    .\new-repo.ps1 -Name "my-service" -Template "template-python-ml" -Visibility "private"
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidatePattern('^[A-Za-z0-9._-]+$')]
    [string]$Name,

    [ValidateSet("template-python-ml", "template-flutter-app", "template-cpp-systems", "template-base-research", "template-rust-flutter")]
    [string]$Template = "template-base-research",

    [ValidateSet("private", "public")]
    [string]$Visibility = "private",

    [string]$Owner = "NuIIX-org",

    [string]$TemplateOwner = "NuIIX-org",

    [string]$Description = "",

    [string]$Token = "",

    [string]$WorkspaceDir = (Get-Location).Path,

    [switch]$SkipClone,

    [switch]$RequirePullRequest
)

$ErrorActionPreference = "Stop"

function Resolve-GitHubToken {
    param([string]$ExplicitToken)
    if ($ExplicitToken) { return $ExplicitToken }
    if ($env:GH_TOKEN) { return $env:GH_TOKEN }
    if ($env:GITHUB_TOKEN) { return $env:GITHUB_TOKEN }
    $gh = Get-Command gh -ErrorAction SilentlyContinue
    if ($gh) {
        $tok = (& gh auth token 2>$null)
        if ($LASTEXITCODE -eq 0 -and $tok) { return $tok.Trim() }
    }
    throw "GitHub token not found. Pass -Token or set `$env:GH_TOKEN."
}

function Invoke-GitHubApi {
    param(
        [string]$Method,
        [string]$Path,
        [hashtable]$Headers,
        [object]$Body = $null
    )
    $uri = if ($Path.StartsWith("http")) { $Path } else { "https://api.github.com$Path" }
    if ($null -ne $Body) {
        $json = $Body | ConvertTo-Json -Depth 10 -Compress
        return Invoke-RestMethod -Uri $uri -Method $Method -Headers $Headers -Body ([System.Text.Encoding]::UTF8.GetBytes($json)) -ContentType "application/json; charset=utf-8"
    }
    return Invoke-RestMethod -Uri $uri -Method $Method -Headers $Headers
}

$resolvedToken = Resolve-GitHubToken -ExplicitToken $Token
$headers = @{
    "Authorization"        = "Bearer $resolvedToken"
    "Accept"               = "application/vnd.github+json"
    "User-Agent"           = "NuIIX-NewRepo"
    "X-GitHub-Api-Version" = "2022-11-28"
}

Write-Host "[1/6] Generating $Owner/$Name from $TemplateOwner/$Template ($Visibility)..."
$genBody = @{
    owner                = $Owner
    name                 = $Name
    private              = ($Visibility -eq "private")
    include_all_branches = $false
}
if ($Description) { $genBody["description"] = $Description }

$repo = Invoke-GitHubApi -Method "POST" -Path "/repos/$TemplateOwner/$Template/generate" -Headers $headers -Body $genBody
Write-Host "Created: $($repo.html_url)"

Write-Host "[2/6] Waiting for template initial commit on main..."
$ready = $false
for ($i = 0; $i -lt 15; $i++) {
    try {
        $null = Invoke-GitHubApi -Method "GET" -Path "/repos/$Owner/$Name/branches/main" -Headers $headers
        $ready = $true
        break
    } catch {
        Start-Sleep -Seconds 1
    }
}
if (-not $ready) { throw "Timed out waiting for branch 'main' on $Owner/$Name." }

Write-Host "[3/6] Applying repository merge, auto-merge & security settings..."
$repoPatch = @{
    default_branch         = "main"
    allow_squash_merge     = $true
    allow_merge_commit     = $false
    allow_rebase_merge     = $false
    delete_branch_on_merge = $true
    allow_auto_merge       = $true
    allow_update_branch    = $true
    has_wiki               = $false
}
if ($Visibility -eq "public") {
    $repoPatch["homepage"] = "https://github.com/$Owner/$Name/tree/main/docs"
    $repoPatch["security_and_analysis"] = @{
        secret_scanning                 = @{ status = "enabled" }
        secret_scanning_push_protection = @{ status = "enabled" }
        dependabot_security_updates     = @{ status = "enabled" }
    }
}
Invoke-GitHubApi -Method "PATCH" -Path "/repos/$Owner/$Name" -Headers $headers -Body $repoPatch | Out-Null

try { Invoke-GitHubApi -Method "PUT" -Path "/repos/$Owner/$Name/vulnerability-alerts" -Headers $headers | Out-Null } catch { }
try { Invoke-GitHubApi -Method "PUT" -Path "/repos/$Owner/$Name/automated-security-fixes" -Headers $headers | Out-Null } catch { }
if ($Visibility -eq "public") {
    try { Invoke-GitHubApi -Method "PUT" -Path "/repos/$Owner/$Name/private-vulnerability-reporting" -Headers $headers | Out-Null } catch { }
}

try {
    Invoke-GitHubApi -Method "PUT" -Path "/repos/$Owner/$Name/actions/permissions/workflow" -Headers $headers -Body @{
        default_workflow_permissions     = "read"
        can_approve_pull_request_reviews = $true
    } | Out-Null
} catch {
    Write-Warning "Could not update Actions workflow PR permission: $($_.Exception.Message)"
}

Write-Host "[3b/6] Configuring GitHub Environments & Autolink references..."
try {
    Invoke-GitHubApi -Method "PUT" -Path "/repos/$Owner/$Name/environments/staging" -Headers $headers -Body @{} | Out-Null
    try {
        Invoke-GitHubApi -Method "PUT" -Path "/repos/$Owner/$Name/environments/production" -Headers $headers -Body @{
            wait_timer               = 5
            deployment_branch_policy = @{ protected_branches = $false; custom_branch_policies = $true }
        } | Out-Null
        foreach ($bp in @(@{ name = "main"; type = "branch" }, @{ name = "v*.*.*"; type = "tag" })) {
            try {
                Invoke-GitHubApi -Method "POST" -Path "/repos/$Owner/$Name/environments/production/deployment-branch-policies" -Headers $headers -Body $bp | Out-Null
            } catch { }
        }
    } catch {
        Invoke-GitHubApi -Method "PUT" -Path "/repos/$Owner/$Name/environments/production" -Headers $headers -Body @{} | Out-Null
    }
} catch {
    Write-Warning "Could not configure environments: $($_.Exception.Message)"
}

try {
    $existingLinks = @{}
    foreach ($al in (Invoke-GitHubApi -Method "GET" -Path "/repos/$Owner/$Name/autolinks" -Headers $headers)) {
        $existingLinks[$al.key_prefix] = $true
    }
    $desiredLinks = @(
        @{ key_prefix = "ADR-"; url_template = "https://github.com/$Owner/$Name/search?q=path%3Adocs%2Fadr+<num>&type=code"; is_alphanumeric = $false },
        @{ key_prefix = "CVE-"; url_template = "https://nvd.nist.gov/vuln/detail/CVE-<num>"; is_alphanumeric = $true },
        @{ key_prefix = "GHSA-"; url_template = "https://github.com/advisories/GHSA-<num>"; is_alphanumeric = $true },
        @{ key_prefix = "CWE-"; url_template = "https://cwe.mitre.org/data/definitions/<num>.html"; is_alphanumeric = $false }
    )
    foreach ($al in $desiredLinks) {
        if (-not $existingLinks.ContainsKey($al.key_prefix)) {
            Invoke-GitHubApi -Method "POST" -Path "/repos/$Owner/$Name/autolinks" -Headers $headers -Body $al | Out-Null
        }
    }
} catch {
    Write-Warning "Could not configure autolinks: $($_.Exception.Message)"
}

Write-Host "[4/6] Syncing canonical labels and pruning defaults..."
$defaultJunk = @("bug", "documentation", "duplicate", "enhancement", "good first issue", "help wanted", "invalid", "question", "wontfix")
$existingLabels = @{}
foreach ($l in (Invoke-GitHubApi -Method "GET" -Path "/repos/$Owner/$Name/labels?per_page=100" -Headers $headers)) {
    $existingLabels[$l.name] = $l
}
foreach ($junk in $defaultJunk) {
    if ($existingLabels.ContainsKey($junk)) {
        $enc = [System.Uri]::EscapeDataString($junk)
        Invoke-GitHubApi -Method "DELETE" -Path "/repos/$Owner/$Name/labels/$enc" -Headers $headers | Out-Null
    }
}

$canonicalLabels = @(
    @{ name = "type: feat"; color = "0E8A16"; description = "New feature or functional capability" },
    @{ name = "type: fix"; color = "D73A4A"; description = "Bug fix, defect, or regression" },
    @{ name = "type: refactor"; color = "6366F1"; description = "Code restructuring without external behavior change" },
    @{ name = "type: perf"; color = "F59E0B"; description = "Performance, latency, or memory optimization" },
    @{ name = "type: security"; color = "B60205"; description = "Security fix, secret hygiene, or access boundary" },
    @{ name = "type: docs"; color = "0284C7"; description = "Documentation, ADRs, or engineering guides" },
    @{ name = "type: test"; color = "14B8A6"; description = "Unit, integration, or regression test coverage" },
    @{ name = "type: chore"; color = "64748B"; description = "Maintenance, tooling, or dependency updates" },
    @{ name = "type: ci"; color = "475569"; description = "GitHub Actions workflows and CI/CD pipelines" },
    @{ name = "priority: critical"; color = "B91C1C"; description = "Critical blocker requiring immediate action" },
    @{ name = "priority: high"; color = "D93F0B"; description = "High priority for current milestone" },
    @{ name = "priority: medium"; color = "FBCA04"; description = "Standard planned priority" },
    @{ name = "priority: low"; color = "94A3B8"; description = "Low priority or backlog candidate" },
    @{ name = "status: triage"; color = "EDEDED"; description = "Needs initial triage and sizing" },
    @{ name = "status: ready"; color = "0E8A16"; description = "Triaged and ready for implementation" },
    @{ name = "status: in-progress"; color = "1D76DB"; description = "Actively being implemented" },
    @{ name = "status: in-review"; color = "5319E7"; description = "Under review in an open Pull Request" },
    @{ name = "status: blocked"; color = "DC2626"; description = "Blocked by dependency or architectural decision" },
    @{ name = "size: XS"; color = "C2E0C6"; description = "Trivial effort (1-2 hours)" },
    @{ name = "size: S"; color = "7AE582"; description = "Small effort (up to 0.5 day)" },
    @{ name = "size: M"; color = "FEF2C0"; description = "Medium effort (1-2 days)" },
    @{ name = "size: L"; color = "F9D0C4"; description = "Large effort (3-5 days)" },
    @{ name = "size: XL"; color = "E99695"; description = "Epic — must be decomposed into smaller issues" },
    @{ name = "scope: core"; color = "8B5CF6"; description = "Core domain logic and shared abstractions" },
    @{ name = "scope: data"; color = "3B82F6"; description = "Data pipelines, storage, schemas, and repositories" },
    @{ name = "scope: ui"; color = "06B6D4"; description = "Frontend, desktop, or mobile user interface" },
    @{ name = "scope: api"; color = "006B75"; description = "HTTP/REST/gRPC endpoints, auth, and contracts" },
    @{ name = "scope: ml"; color = "EC4899"; description = "Model training, inference, features, and evaluation" },
    @{ name = "scope: infra"; color = "334155"; description = "Docker, deployment, hooks, and developer tooling" }
)
foreach ($lbl in $canonicalLabels) {
    if ($existingLabels.ContainsKey($lbl.name)) {
        $enc = [System.Uri]::EscapeDataString($lbl.name)
        Invoke-GitHubApi -Method "PATCH" -Path "/repos/$Owner/$Name/labels/$enc" -Headers $headers -Body $lbl | Out-Null
    } else {
        Invoke-GitHubApi -Method "POST" -Path "/repos/$Owner/$Name/labels" -Headers $headers -Body $lbl | Out-Null
    }
}

Write-Host "[5/6] Creating starter milestones..."
$existingMilestones = @{}
foreach ($ms in (Invoke-GitHubApi -Method "GET" -Path "/repos/$Owner/$Name/milestones?state=all&per_page=100" -Headers $headers)) {
    $existingMilestones[$ms.title] = $ms
}
$starterMilestones = @(
    @{ title = "v0.1.0 — Foundation & Architecture"; description = "Repository bootstrap, domain contracts, ADRs, and CI baseline" },
    @{ title = "v0.2.0 — Core MVP"; description = "Primary feature implementation and integration tests" },
    @{ title = "v1.0.0 — Production Release"; description = "Hardening, documentation, benchmarks, and release tag" }
)
foreach ($ms in $starterMilestones) {
    if (-not $existingMilestones.ContainsKey($ms.title)) {
        Invoke-GitHubApi -Method "POST" -Path "/repos/$Owner/$Name/milestones" -Headers $headers -Body $ms | Out-Null
    }
}

if (-not $SkipClone) {
    $targetDir = Join-Path $WorkspaceDir $Name
    if (Test-Path $targetDir) {
        Write-Warning "Local directory $targetDir already exists; skipping clone."
    } else {
        Write-Host "[5b/6] Cloning and replacing template placeholders..."
        $cloneUrl = "https://x-access-token:$resolvedToken@github.com/$Owner/$Name.git"
        & git clone $cloneUrl $targetDir
        Push-Location $targetDir
        try {
            & git remote set-url origin "https://github.com/$Owner/$Name.git"
            $pkgSlug = ($Name.ToLower() -replace '[^a-z0-9]+', '_').Trim('_')
            if (-not $pkgSlug) { $pkgSlug = "app_pkg" }
            $files = Get-ChildItem -Recurse -File | Where-Object { $_.FullName -notmatch '\\\.git\\' -and $_.Extension -in @('.md','.toml','.yaml','.yml','.json','.txt','.dart','.py','.cpp','.hpp','.h','.rs','.cmake','.kts','.html','.js','.sh','.ps1','.podspec','') }
            foreach ($f in $files) {
                $raw = [System.IO.File]::ReadAllText($f.FullName)
                $updated = $raw.Replace("<PROJECT_NAME>", $Name).Replace("<PACKAGE_NAME>", $pkgSlug).Replace("project_pkg", $pkgSlug).Replace("project_app", $pkgSlug).Replace("project_core", $pkgSlug).Replace("$TemplateOwner/$Template", "$Owner/$Name")
                if ($updated -ne $raw) {
                    [System.IO.File]::WriteAllText($f.FullName, $updated, [System.Text.UTF8Encoding]::new($false))
                }
            }
            if (Test-Path "src/project_pkg") { Rename-Item "src/project_pkg" $pkgSlug }
            if (Test-Path "include/project_core") { Rename-Item "include/project_core" $pkgSlug }
            $status = & git status --porcelain
            if ($status) {
                & git add -A
                & git commit -m "chore(repo): initialize $Name from $Template"
                & git -c "http.extraheader=AUTHORIZATION: basic $([Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("x-access-token:$resolvedToken")))" push origin main
            }
        } finally {
            Pop-Location
        }
    }
}

Write-Host "[6/6] Configuring main branch ruleset..."
$rules = @(
    @{ type = "deletion" },
    @{ type = "non_fast_forward" },
    @{ type = "required_linear_history" },
    @{ type = "required_signatures" }
)
if ($RequirePullRequest) {
    $rules += @{
        type       = "pull_request"
        parameters = @{
            dismiss_stale_reviews_on_push     = $false
            require_code_owner_review         = $false
            require_last_push_approval        = $false
            required_approving_review_count   = 0
            required_review_thread_resolution = $false
        }
    }
}
$rulesetBody = @{
    name         = "Protect main"
    target       = "branch"
    enforcement  = "active"
    conditions   = @{ ref_name = @{ include = @("~DEFAULT_BRANCH"); exclude = @() } }
    rules        = $rules
}
try {
    Invoke-GitHubApi -Method "POST" -Path "/repos/$Owner/$Name/rulesets" -Headers $headers -Body $rulesetBody | Out-Null
    Write-Host "Ruleset 'Protect main' created."
} catch {
    Write-Warning "Could not create ruleset (private repo on Free plan may restrict rulesets): $($_.Exception.Message)"
}

Write-Host "Done! Repository ready at $($repo.html_url)"
