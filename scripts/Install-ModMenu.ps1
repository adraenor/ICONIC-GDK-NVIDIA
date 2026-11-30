# Build modpapi's offline ScriptHook VI trainer for the Windows x64 host.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$GameDir,
    [string]$CMake = 'cmake',
    [switch]$UpdateTrainer
)
$ErrorActionPreference = 'Stop'
$game = (Get-Item -LiteralPath $GameDir).FullName
if (!(Test-Path -LiteralPath (Join-Path $game 'game_scarlett_master.exe') -PathType Leaf)) {
    throw 'Choose the folder containing game_scarlett_master.exe.'
}
$destination = Join-Path $game 'shvi'
if ($UpdateTrainer) {
    foreach ($part in @('plugins\trainer.asi', 'shvi_core.dll', 'natives\1794606036.json')) {
        if (!(Test-Path -LiteralPath (Join-Path $destination $part) -PathType Leaf)) {
            throw "Incomplete trainer installation. Missing $part in $destination."
        }
    }
} elseif (Test-Path -LiteralPath $destination) {
    throw "Existing package preserved. Use -UpdateTrainer to update its trainer: $destination"
}
$revision = '57b1946d1a72ef055766ac76f2145151ee53feb6'
$work = Join-Path (Split-Path -Parent $PSScriptRoot) "target\mod-menu\$revision"
$src = Join-Path $work 'source'
$build = Join-Path $work 'build'
function Run([string]$program, [string[]]$arguments) {
    & $program @arguments
    if ($LASTEXITCODE) { throw "$program failed ($LASTEXITCODE)." }
}
if (!(Test-Path -LiteralPath (Join-Path $src '.git'))) {
    Run git @('init', '--quiet', $src)
}
$head = & git -C $src rev-parse --verify --quiet HEAD
if ($LASTEXITCODE -or $head -ne $revision) {
    Run git @('-C', $src, 'fetch', '--depth=1', 'https://github.com/modpapi/scripthook-vi.git', $revision)
}
Run git @('-C', $src, 'checkout', '--detach', $revision)
$changes = & git -C $src status --porcelain
if ($LASTEXITCODE -or $changes) { throw "Unexpected changes in $src." }
$patch = Join-Path $PSScriptRoot 'trainer-vehicles.diff.txt'
Run git @('-C', $src, 'apply', '--ignore-space-change', $patch)
try {
    Run $CMake @('-S', $src, '-B', $build, '-G', 'Visual Studio 17 2022', '-A', 'x64', '-DFETCHCONTENT_UPDATES_DISCONNECTED=ON')
    Run $CMake @('--build', $build, '--config', 'Release', '--parallel', '6', '--target', 'shvi_core', 'trainer', 'shvi_trainer_tests')
    Run (Join-Path $build 'Release\shvi_trainer_tests.exe') @()
} finally {
    Run git @('-C', $src, 'apply', '--reverse', '--ignore-space-change', $patch)
}

$stage = Join-Path $game ('.shvi-install-' + [guid]::NewGuid())
try {
    [IO.Directory]::CreateDirectory((Join-Path $stage 'plugins')) | Out-Null
    [IO.File]::Copy((Join-Path $build 'Release\shvi_core.dll'), (Join-Path $stage 'shvi_core.dll'))
    [IO.File]::Copy((Join-Path $build 'shvi\plugins\trainer.asi'), (Join-Path $stage 'plugins\trainer.asi'))
    if ($UpdateTrainer) {
        $backup = Join-Path $destination ('backup-' + [guid]::NewGuid())
        [IO.Directory]::CreateDirectory($backup) | Out-Null
        $installedCore = Join-Path $destination 'shvi_core.dll'
        $previousCore = Join-Path $backup 'shvi_core.dll'
        [IO.File]::Replace((Join-Path $stage 'shvi_core.dll'), $installedCore, $previousCore)
        try {
            [IO.File]::Replace((Join-Path $stage 'plugins\trainer.asi'),
                (Join-Path $destination 'plugins\trainer.asi'), (Join-Path $backup 'trainer.asi'))
        } catch {
            [IO.File]::Replace($previousCore, $installedCore, [NullString]::Value)
            throw
        }
        Write-Host "Trainer updated. Previous core and plugin saved in $backup."
        return
    }
    [IO.Directory]::CreateDirectory((Join-Path $stage 'natives')) | Out-Null
    [IO.File]::Copy((Join-Path $src 'nativedb\db\1794606036\native_table_full.json'), (Join-Path $stage 'natives\1794606036.json'))
    [IO.Directory]::Move($stage, $destination)
} finally {
    if ([IO.Directory]::Exists($stage) -and [IO.Path]::GetDirectoryName([IO.Path]::GetFullPath($stage)) -eq $game) {
        [IO.Directory]::Delete($stage, $true)
    }
}
Write-Host "Trainer installed in $destination. Set ICONIC_MOD_MENU=1 and press F4 in story mode."
