# Start backend services in separate PowerShell windows (development convenience)
# Usage: run this from `c:\dev\final\endGame\final_verson\backend_new` as Administrator or a normal user.
# Note: Ensure each service has its virtualenv created and dependencies installed.

# Helper: choose shell (prefer pwsh if available) – compatible with Windows PowerShell 5.1
if (Get-Command pwsh -ErrorAction SilentlyContinue) {
	$preferredShell = 'pwsh'
} else {
	$preferredShell = 'powershell.exe'
}

# Sideview (assumes venv at ./sideview/venv)
if (Test-Path .\sideview) {
	Start-Process -FilePath $preferredShell -ArgumentList "-NoExit", "-Command cd '$(Resolve-Path .\sideview)'; if (Test-Path .\venv\Scripts\Activate.ps1) { .\venv\Scripts\Activate.ps1 }; python main.py"
}

# Sarvam AI (assumes venv at ./sarvam-ai/venv OR system Python with deps installed)
Start-Process -FilePath $preferredShell -ArgumentList "-NoExit", "-Command cd '$(Resolve-Path .\sarvam-ai)'; if (Test-Path .\venv\Scripts\Activate.ps1) { .\venv\Scripts\Activate.ps1 }; python main.py"

# (Optional) Add other services similarly

# This script auto-selects pwsh if available, else uses powershell.exe.
