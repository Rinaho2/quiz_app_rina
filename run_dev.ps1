# run_dev.ps1 - sets up a venv, installs requirements, runs migrations and starts Django dev server
# Usage: PowerShell:  powershell -ExecutionPolicy Bypass -File .\run_dev.ps1

$ErrorActionPreference = 'Stop'

$ProjectRoot = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Definition) "onlinequiz"
Set-Location $ProjectRoot

Write-Host "Project root: $ProjectRoot"

$VenvPath = Join-Path $ProjectRoot ".venv"
$PythonExe = Join-Path $VenvPath "Scripts\python.exe"
$ActivateScript = Join-Path $VenvPath "Scripts\Activate.ps1"

if (-Not (Test-Path $VenvPath)) {
    Write-Host "Creating virtual environment..."
    python -m venv $VenvPath
} else {
    Write-Host "Virtual environment already exists at $VenvPath"
}

if (-Not (Test-Path $ActivateScript)) {
    Write-Host "WARNING: Activate script not found at $ActivateScript. Ensure the venv was created successfully."
} else {
    Write-Host "Activating virtual environment..."
    # Activate in this session
    . $ActivateScript
}

# Ensure pip is up-to-date
Write-Host "Upgrading pip..."
& $PythonExe -m pip install --upgrade pip

# Install requirements if file exists
$ReqFile = Join-Path $ProjectRoot "../requirements.txt"
if (Test-Path $ReqFile) {
    Write-Host "Installing requirements from requirements.txt..."
    & $PythonExe -m pip install -r $ReqFile
} else {
    Write-Host "requirements.txt not found; installing Django as a fallback."
    & $PythonExe -m pip install django
}

# Apply migrations
Write-Host "Applying migrations..."
Set-Location $ProjectRoot
& $PythonExe manage.py migrate

Write-Host "You can create a superuser with: $PythonExe manage.py createsuperuser"

# Start the development server in a new background process (detached)
Write-Host "Starting Django development server on http://127.0.0.1:8000/ (background)..."
Set-Location $ProjectRoot
Start-Process -FilePath $PythonExe -ArgumentList "manage.py runserver" -WorkingDirectory $ProjectRoot

Write-Host "Run script finished. If the server didn't start, check the output above for errors."