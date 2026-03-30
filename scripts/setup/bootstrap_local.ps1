# Local setup (no Docker)

Set-Location "$PSScriptRoot/../../backend"

if (-not (Test-Path '.venv')) {
  python -m venv .venv
}

. .\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
pip install -e .

Write-Host "Local backend environment ready."
Write-Host "Run API with: ../scripts/dev/run_api.ps1"
