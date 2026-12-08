foreach ($a in 'gp','gc','gps') {
  if (Test-Path "alias:$a") { Remove-Item "Alias:$a" -Force -ErrorAction SilentlyContinue }
}

# MARK: git
function gb { git branch @args }
function gc { git switch @args }
function gp { git pull @args }
function gcp { git cherry-pick @args }
function gf { git fetch @args }
function gpnv { git push --no-verify @args }
function gpom { git pull origin main }
function gps {
  param([string]$Branch = (git branch --show-current))
  git push --set-upstream origin $Branch
}
function gpsnv {
  param([string]$Branch = (git branch --show-current))
  git push --no-verify --set-upstream origin $Branch
}

# MARK: nav
function g { Set-Location "$env:USERPROFILE\Developer" }
function d { Set-Location "$env:USERPROFILE\Developer\wuguishifu\universe" }
function ls { Get-ChildItem -Name @args }
function la { Get-ChildItem @args }

# MARK: tooling
function vim { & "$env:USERPROFILE\AppData\Local\Programs\Vim\vim.exe" @args }
function nx { pnpm nx @args }

# MARK: env
$env:NX_TUI = "false"

# MARK: common
function se { pnpm nx setup environment }
