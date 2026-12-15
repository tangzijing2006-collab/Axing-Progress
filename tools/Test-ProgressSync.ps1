#requires -Version 7.0
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false
$fixture = Join-Path ([IO.Path]::GetTempPath()) ('Axing-Progress-Test-' + [guid]::NewGuid())
New-Item -ItemType Directory -Path $fixture | Out-Null
$remote = Join-Path $fixture 'remote.git'
$writer = Join-Path $fixture 'codex'
$other = Join-Path $fixture 'claude-fixture'
$syncScript = Join-Path $PSScriptRoot 'Sync-Progress.ps1'
$pwsh = Join-Path $PSHOME 'pwsh.exe'

function Invoke-TestGit {
    param([Parameter(ValueFromRemainingArguments)][string[]]$Arguments)
    & git @Arguments
    if ($LASTEXITCODE -ne 0) { throw "Fixture Git failed ($LASTEXITCODE)." }
}

function Invoke-SyncTest([bool]$ExpectSuccess) {
    & $pwsh -NoProfile -NonInteractive -File $syncScript -Agent codex -Repository $writer -LocalTestRemote $remote
    $success = $LASTEXITCODE -eq 0
    if ($success -ne $ExpectSuccess) { throw 'Unexpected sync exit status.' }
}

function Add-FixtureRecord([string]$Repo, [string]$Agent, [string]$Body) {
    $path = "agents/$Agent/fixture.md"
    New-Item -ItemType Directory -Path (Split-Path -Parent (Join-Path $Repo $path)) -Force | Out-Null
    [IO.File]::WriteAllText((Join-Path $Repo $path), $Body + "`n")
    Invoke-TestGit -C $Repo add -- $path
    Invoke-TestGit -C $Repo commit -m "$Agent fixture progress"
}

Write-Host "Fixture: $fixture"
Invoke-TestGit init -q --bare -b main $remote
Invoke-TestGit clone -q $remote $writer
Invoke-TestGit -C $writer config user.name 'Local Codex fixture'
Invoke-TestGit -C $writer config user.email 'codex-fixture@example.invalid'
Add-FixtureRecord $writer codex '状态：进行中'
Invoke-TestGit -C $writer push origin main
Invoke-TestGit clone -q $remote $other
Invoke-TestGit -C $other config user.name 'Local independent writer fixture'
Invoke-TestGit -C $other config user.email 'claude-fixture@example.invalid'

$observation = [DateTimeOffset]::Now.ToString('o')
Add-FixtureRecord $writer codex "状态：进行中，实际记录 $observation"
$before = Invoke-TestGit -C $writer rev-parse HEAD
$authorDate = Invoke-TestGit -C $writer log -1 --format=%aI
# Block Git's access to its local transport without changing the system network.
$objects = Join-Path $remote 'objects'
$unavailableObjects = Join-Path $remote 'objects-unavailable'
Move-Item -LiteralPath $objects -Destination $unavailableObjects
try {
    Invoke-SyncTest $false
    if ((Invoke-TestGit -C $writer rev-parse HEAD) -ne $before) { throw 'The failed sync lost the pending commit.' }
}
finally {
    Move-Item -LiteralPath $unavailableObjects -Destination $objects
}

Add-FixtureRecord $other claude '状态：阻塞'
Invoke-TestGit -C $other push origin main
Invoke-SyncTest $true
$after = Invoke-TestGit "--git-dir=$remote" rev-parse main
if ((Invoke-TestGit "--git-dir=$remote" show main:agents/codex/fixture.md) -ne "状态：进行中，实际记录 $observation" -or
    (Invoke-TestGit "--git-dir=$remote" log -1 --format=%aI) -ne $authorDate -or
    (Invoke-TestGit "--git-dir=$remote" show main:agents/claude/fixture.md) -ne '状态：阻塞') {
    throw 'Recovery failed to preserve the author, timestamp or independent record.'
}
Invoke-SyncTest $true
if ((Invoke-TestGit "--git-dir=$remote" rev-parse main) -ne $after) { throw 'Retry published a duplicate.' }

Add-FixtureRecord $writer claude '状态：已完成'
Invoke-SyncTest $false
if ((Invoke-TestGit "--git-dir=$remote" rev-parse main) -ne $after) { throw 'An out-of-scope commit reached the remote.' }

Write-Host 'PASS: offline failure, recovery, preserved observation and author dates, two concurrent unfinished lines, idempotent retry, out-of-scope refusal.'
