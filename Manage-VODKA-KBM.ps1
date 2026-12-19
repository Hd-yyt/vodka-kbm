[CmdletBinding()]
param(
    [ValidateSet('Status', 'Install', 'Calibrate', 'Restore')]
    [string]$Action = 'Status',
    [string]$LauncherDirectory = (Get-Location).Path,
    [double]$MouseDpi,
    [double]$CentimetersPerTurn
)

$ErrorActionPreference = 'Stop'
$launcher = (Resolve-Path -LiteralPath $LauncherDirectory).Path
$config = Get-Content -LiteralPath (Join-Path $launcher 'launcher-config.json') -Raw | ConvertFrom-Json
$runner = (Resolve-Path -LiteralPath $config.paths.larpExe).Path
$bindings = (Resolve-Path -LiteralPath $config.paths.bindings).Path
$mods = Join-Path (Split-Path -Parent $runner) 'mods'
$dll = Join-Path $mods 'VODKA-KBM.dll'
$ini = Join-Path $mods 'VODKA-KBM.ini'
$manifest = Join-Path $mods 'VODKA-KBM.install.json'
$packageDll = Join-Path $PSScriptRoot 'VODKA-KBM.dll'
$utf8 = [Text.UTF8Encoding]::new($false, $true)

function Find-Binding([string]$Text, [string[]]$Names) {
    $namesPattern = ($Names | ForEach-Object { [regex]::Escape($_) }) -join '|'
    $pattern = "(?im)^([ \t]*(?:$namesPattern)[ \t]*=[ \t]*)([^;#\r\n]*?)([ \t]*(?:[;#][^\r\n]*)?)(?=\r?$)"
    $matches = [regex]::Matches($Text, $pattern)
    if ($matches.Count -gt 1) { throw "Duplicate binding: $($Names[0])" }
    if ($matches.Count -eq 1) { return $matches[0] }
}

function Write-Atomic([string]$Path, [byte[]]$Bytes) {
    $temporary = Join-Path (Split-Path -Parent $Path) ('.vodka-kbm-' + [guid]::NewGuid().ToString('N'))
    try {
        [IO.File]::WriteAllBytes($temporary, $Bytes)
        if ([IO.File]::Exists($Path)) {
            [IO.File]::Replace($temporary, $Path, [NullString]::Value)
        }
        else { [IO.File]::Move($temporary, $Path) }
    } finally {
        if ([IO.File]::Exists($temporary)) { [IO.File]::Delete($temporary) }
    }
}

$state = if (Test-Path -LiteralPath $manifest) { Get-Content -Raw -LiteralPath $manifest | ConvertFrom-Json }
$originalBytes = [IO.File]::ReadAllBytes($bindings)
$original = $utf8.GetString($originalBytes)
$newline = if ($original.Contains("`r`n")) { "`r`n" } else { "`n" }
$updated = $original

if ($Action -eq 'Status') {
    [pscustomobject]@{
        Runner = $runner
        Bindings = $bindings
        ModInstalled = Test-Path -LiteralPath $dll -PathType Leaf
        ImeOption = if (Test-Path -LiteralPath $ini) { (Select-String -LiteralPath $ini -Pattern '^\s*DisableIme\s*=').Line }
        AimSensitivity = (Find-Binding $original @('AimSensitivity', 'MouseSensitivity')).Groups[2].Value
        Prompts = (Find-Binding $original @('Prompts')).Groups[2].Value
        OriginalBindingsBackup = if ($state) { $state.Backup }
    }
    return
}

if (Get-Process -Name ([IO.Path]::GetFileNameWithoutExtension($runner)), vodka-launcher -ErrorAction SilentlyContinue) {
    throw 'Close VODKA and its launcher before changing the keyboard profile.'
}

if ($Action -eq 'Restore') {
    if (!$state -or $state.Bindings -ne $bindings) { throw 'No tracked installation for the active bindings.' }
    if ((Test-Path -LiteralPath $dll) -and (Get-FileHash -LiteralPath $dll).Hash -ne $state.DllHash) {
        throw 'The DLL has changed. Inspect it before restoring.'
    }
    foreach ($change in $state.Changes) {
        $found = Find-Binding $updated @($change.Names)
        if (!$found -or $found.Groups[2].Value -ne $change.Installed) { continue }
        if ($null -eq $change.Original) {
            $length = $found.Length
            if ($updated.Substring($found.Index + $length).StartsWith($newline)) { $length += $newline.Length }
            $updated = $updated.Remove($found.Index, $length)
        } else {
            $value = $found.Groups[2]
            $updated = $updated.Remove($value.Index, $value.Length).Insert($value.Index, $change.Original)
        }
    }
    if (Test-Path -LiteralPath $dll) {
        Rename-Item -LiteralPath $dll -NewName ('VODKA-KBM-' + (Get-Date -Format 'yyyyMMdd-HHmmss-fff') + '.dll.disabled')
    }
    try {
        if ($updated -cne $original) { Write-Atomic $bindings ($utf8.GetBytes($updated)) }
    } catch {
        throw 'The DLL has been disabled. The original bindings backup is available for recovery.'
    }
    Rename-Item -LiteralPath $manifest -NewName ('VODKA-KBM-install-' + (Get-Date -Format 'yyyyMMdd-HHmmss-fff') + '.json.bak')
    Write-Output 'VODKA-KBM disabled. Bindings later edited by the player were kept.'
    return
}

if ($config.launch.disableNativeMods -eq $true) { throw 'Native mods are disabled in this VODKA profile.' }
if ($config.paths.modsDir) {
    $otherDll = Join-Path $config.paths.modsDir 'VODKA-KBM.dll'
    if ((Test-Path -LiteralPath $otherDll) -and ([IO.Path]::GetFullPath($otherDll) -ne [IO.Path]::GetFullPath($dll))) {
        throw 'Another VODKA-KBM.dll is present in the extra mods directory.'
    }
}

$changes = [Collections.Generic.List[object]]::new()
if ($Action -eq 'Install') {
    if ($state -and (Test-Path -LiteralPath $dll) -and $state.Bindings -eq $bindings -and
        (Get-FileHash -LiteralPath $dll).Hash -eq $state.DllHash) {
        Write-Output 'VODKA-KBM is already installed. Use Status or Calibrate.'
        return
    }
    if ($state -or (Test-Path -LiteralPath $dll) -or (Test-Path -LiteralPath (Join-Path $mods 'GameIme.dll'))) {
        throw 'An existing input plugin or installation record needs to be inspected.'
    }
    $defaults = @(
        @{ Names = @('NativeAim', 'native_aim'); Installed = '1' },
        @{ Names = @('MenuMouse', 'menu_mouse'); Installed = '1' },
        @{ Names = @('AutoPadLayout', 'auto_pad_layout'); Installed = '1' },
        @{ Names = @('Horn', 'VehicleHorn', 'vehicle_horn'); Installed = 'N' },
        @{ Names = @('AircraftPitchForward'); Installed = 'Shift' },
        @{ Names = @('AircraftPitchBack'); Installed = 'Ctrl' },
        @{ Names = @('AircraftGear', 'aircraft_gear', 'LandingGear'); Installed = 'G' }
    )
    foreach ($entry in $defaults) {
        if (!(Find-Binding $original $entry.Names)) {
            $changes.Add([pscustomobject]@{ Names = $entry.Names; Original = $null; Installed = $entry.Installed })
        }
    }
    $prompt = Find-Binding $original @('Prompts')
    if (!$prompt -or $prompt.Groups[2].Value -eq 'auto') {
        $changes.Add([pscustomobject]@{
            Names = @('Prompts'); Original = if ($prompt) { $prompt.Groups[2].Value }; Installed = 'keys'
        })
    }
} else {
    if (!$state -or $state.Bindings -ne $bindings -or !(Test-Path -LiteralPath $dll)) {
        throw 'Install VODKA-KBM for the active bindings before calibrating.'
    }
    if ($MouseDpi -le 0 -or $CentimetersPerTurn -le 0) { throw 'Supply MouseDpi and CentimetersPerTurn.' }
    $angle = 2 * [math]::PI * 2.54 / ($MouseDpi * $CentimetersPerTurn)
    if ([double]::IsNaN($angle) -or $angle -lt 0.00005 -or $angle -gt 0.05) {
        throw 'The requested sensitivity is outside the VODKA range 0.00005–0.05.'
    }
    $names = @('AimSensitivity', 'MouseSensitivity')
    $previous = Find-Binding $original $names
    $value = $angle.ToString('0.00000000', [Globalization.CultureInfo]::InvariantCulture)
    $changes.Add([pscustomobject]@{ Names = $names; Original = if ($previous) { $previous.Groups[2].Value }; Installed = $value })
}

foreach ($change in $changes) {
    $found = Find-Binding $updated @($change.Names)
    if ($found) {
        $value = $found.Groups[2]
        $updated = $updated.Remove($value.Index, $value.Length).Insert($value.Index, $change.Installed)
    } else {
        if (!$updated.EndsWith($newline)) { $updated += $newline }
        $updated += "$($change.Names[0]) = $($change.Installed)$newline"
    }
    if ((Find-Binding $updated @($change.Names)).Groups[2].Value -ne $change.Installed) {
        throw "Could not verify binding $($change.Names[0])"
    }
}

$record = $state
$created = [Collections.Generic.List[string]]::new()
$written = $false
try {
    if ($Action -eq 'Install') {
        $backup = Join-Path $PSScriptRoot ('bindings-before-' + (Get-Date -Format 'yyyyMMdd-HHmmss-fff') + '.ini')
        [IO.File]::WriteAllBytes($backup, $originalBytes)
        New-Item -Path $mods -ItemType Directory -Force | Out-Null
        if (!(Test-Path -LiteralPath $ini)) {
            [IO.File]::Copy((Join-Path $PSScriptRoot 'VODKA-KBM.ini'), $ini, $false)
            $created.Add($ini)
        }
        $record = [pscustomobject]@{ Bindings = $bindings; Backup = $backup; DllHash = (Get-FileHash -LiteralPath $packageDll).Hash; Changes = @($changes.ToArray()) }
    } else {
        $previousRecord = @($state.Changes | Where-Object { $_.Names[0] -eq 'AimSensitivity' })
        if ($previousRecord.Count -eq 1 -and $changes[0].Original -eq $previousRecord[0].Installed) {
            $changes[0].Original = $previousRecord[0].Original
        }
        $record.Changes = @($state.Changes | Where-Object { $_.Names[0] -ne 'AimSensitivity' }) + $changes.ToArray()
    }
    if ($utf8.GetString([IO.File]::ReadAllBytes($bindings)) -cne $original) { throw 'Bindings changed during preparation.' }
    if ($updated -cne $original) {
        Write-Atomic $bindings ($utf8.GetBytes($updated))
        $written = $true
    }
    if ($Action -eq 'Install') {
        [IO.File]::Copy($packageDll, $dll, $false)
        $created.Add($dll)
        if ((Get-FileHash -LiteralPath $dll).Hash -ne $record.DllHash) { throw 'Installed DLL verification failed.' }
    }
    Write-Atomic $manifest ($utf8.GetBytes(($record | ConvertTo-Json -Depth 5)))
} catch {
    foreach ($path in $created) { [IO.File]::Delete($path) }
    if ($written) { Write-Atomic $bindings $originalBytes }
    throw
}

foreach ($change in $changes) { Write-Output "$($change.Names[0]) = $($change.Installed)" }
Write-Output "Bindings backup: $($record.Backup)"
Write-Output "Native plugin: $dll"
