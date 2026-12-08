$ErrorActionPreference = 'Stop'

$Start = '# MANAGED BY wuguishifu/dotfiles START'
$End = '# MANAGED BY wuguishifu/dotfiles END'

function Update-ManagedRegion {
  param([string]$Path, [string[]]$Content)

  $dir = Split-Path -Parent $Path
  if (-not (Test-Path -LiteralPath $dir)) {
    New-Item -ItemType Directory -Path $dir -Force | Out-Null
  }

  $lines = if (Test-Path -LiteralPath $Path) { @(Get-Content -LiteralPath $Path) } else { @() }
  $out = [System.Collections.Generic.List[string]]::new()
  $found = $false
  $skip = $false

  foreach ($line in $lines) {
    if ($line -eq $Start) {
      $out.Add($line)
      $out.AddRange($Content)
      $found = $true
      $skip = $true
      continue
    }
    if ($line -eq $End) {
      $skip = $false
      $out.Add($line)
      continue
    }
    if (-not $skip) { $out.Add($line) }
  }

  if (-not $found) {
    if ($out.Count -gt 0) { $out.Add('') }
    $out.Add($Start)
    $out.AddRange($Content)
    $out.Add($End)
  }

  Set-Content -LiteralPath $Path -Value $out -Encoding UTF8
}

# MARK: cmd autorun
$aliases = Join-Path $PSScriptRoot 'aliases.cmd'
$entry = "`"$aliases`""
$key = 'HKCU:\Software\Microsoft\Command Processor'

if (-not (Test-Path $key)) { New-Item -Path $key -Force | Out-Null }
$current = (Get-ItemProperty -Path $key -Name AutoRun -ErrorAction SilentlyContinue).AutoRun

if ([string]::IsNullOrWhiteSpace($current)) {
  Set-ItemProperty -Path $key -Name AutoRun -Value $entry
} elseif ($current.IndexOf($aliases, [StringComparison]::OrdinalIgnoreCase) -lt 0) {
  Set-ItemProperty -Path $key -Name AutoRun -Value "$current & $entry"
}

# MARK: powershell profile
$profileScript = Join-Path $PSScriptRoot 'Profile.ps1'
$source = ". '$($profileScript -replace "'", "''")'"
$docs = [Environment]::GetFolderPath('MyDocuments')

# Windows PowerShell 5.1 and PowerShell 7+ keep separate profiles
foreach ($shell in 'WindowsPowerShell', 'PowerShell') {
  Update-ManagedRegion -Path (Join-Path $docs "$shell\Microsoft.PowerShell_profile.ps1") -Content @($source)
}

Write-Host 'Run `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` in powershell once to enable aliases'
