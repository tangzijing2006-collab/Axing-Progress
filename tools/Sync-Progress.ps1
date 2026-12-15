#requires -Version 7.0
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [ValidateSet('codex', 'claude', 'chatgpt-work')]
    [string]$Agent,
    [string]$Repository = (Split-Path -Parent $PSScriptRoot),
    [string]$LocalTestRemote
)

$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false
$env:GIT_TERMINAL_PROMPT = '0'
$env:GCM_INTERACTIVE = 'Never'

function Invoke-Git {
    param([Parameter(ValueFromRemainingArguments)][string[]]$Arguments)
    $output = & git -C $Repository -c credential.interactive=never @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "Git $($Arguments[0]) failed (exit $LASTEXITCODE)."
    }
    return $output
}

function Write-SyncLog([string]$Message) {
    $line = '{0} {1}' -f [DateTimeOffset]::UtcNow.ToOffset([TimeSpan]::FromHours(8)).ToString('o'), $Message
    Add-Content -LiteralPath (Join-Path $Repository 'sync.local.log') -Value $line -Encoding utf8
    Write-Host $line
}

$Repository = (Resolve-Path -LiteralPath $Repository).Path
if ((Invoke-Git rev-parse --is-inside-work-tree) -ne 'true' -or
    (Invoke-Git rev-parse --show-prefix) -or
    (Invoke-Git rev-parse --git-dir) -cne '.git') {
    throw 'Repository must be the root of a dedicated progress checkout.'
}

# Each invocation owns one checkout for the duration of Git operations.
$gitDir = Join-Path $Repository '.git'
$lock = [IO.File]::Open((Join-Path $gitDir 'axing-progress-sync.lock'), 'OpenOrCreate', 'ReadWrite', 'None')
try {
    $expected = 'https://github.com/tangzijing2006-collab/Axing-Progress.git'
    if ($LocalTestRemote) {
        $expected = (Resolve-Path -LiteralPath $LocalTestRemote).Path
        if ($expected -eq $Repository -or (Invoke-Git "--git-dir=$expected" rev-parse --is-bare-repository) -ne 'true') {
            throw 'The test destination must be a separate local bare Git repository.'
        }
    }
    $fetchUrls = @(Invoke-Git remote get-url --all origin)
    $pushUrls = @(Invoke-Git remote get-url --push --all origin)
    if ($fetchUrls.Count -ne 1 -or $pushUrls.Count -ne 1 -or $fetchUrls[0] -cne $expected -or $pushUrls[0] -cne $expected) {
        throw 'The effective origin fetch and push URLs must match the approved destination.'
    }
    if ((Invoke-Git symbolic-ref --short HEAD) -cne 'main' -or (Invoke-Git status --porcelain --untracked-files=no)) {
        throw 'A clean main branch is required. Commit the reviewed progress first.'
    }
    if (@('rebase-merge', 'rebase-apply', 'MERGE_HEAD') | Where-Object { Test-Path -LiteralPath (Join-Path $gitDir $_) }) {
        throw 'Finish or abort the existing Git operation before syncing.'
    }

    Invoke-Git fetch --no-tags origin refs/heads/main:refs/remotes/origin/main
    if (Invoke-Git rev-list --merges origin/main..HEAD) {
        throw 'Local progress commits must be linear.'
    }
    $allowed = '^:\d{6} 100644 [a-f0-9]+ [a-f0-9]+ [AM]\tagents/' +
        [regex]::Escape($Agent) + '/[a-z0-9][a-z0-9-]*\.md$'
    $pendingCommits = @(Invoke-Git rev-list origin/main..HEAD)
    foreach ($commit in $pendingCommits) {
        foreach ($change in (Invoke-Git diff-tree --root --no-commit-id --no-renames -r $commit)) {
            if ($change -cnotmatch $allowed) {
                throw 'A pending commit contains changes outside the allowed Markdown files.'
            }
        }
    }
    try {
        # Rebasing keeps the original author date and the timestamps inside each record.
        Invoke-Git rebase --no-autostash origin/main
    }
    catch {
        if (@('rebase-merge', 'rebase-apply') | Where-Object { Test-Path -LiteralPath (Join-Path $gitDir $_) }) {
            Invoke-Git rebase --abort
        }
        throw
    }
    $head = Invoke-Git rev-parse HEAD
    if ($head -eq (Invoke-Git rev-parse origin/main)) {
        Write-SyncLog "Current at $head"
        return
    }
    Invoke-Git push origin HEAD:refs/heads/main
    Write-SyncLog "Pushed $head"
}
catch {
    Write-SyncLog "Sync failed. $($_.Exception.Message)"
    throw
}
finally {
    $lock.Dispose()
}
