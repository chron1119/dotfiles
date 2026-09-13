$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$PythonScript = Join-Path $ScriptDir "setup-agent-skills.py"

if (Get-Command py -ErrorAction SilentlyContinue) {
    & py -3 $PythonScript @args
    exit $LASTEXITCODE
}

if (Get-Command python -ErrorAction SilentlyContinue) {
    & python $PythonScript @args
    exit $LASTEXITCODE
}

if (Get-Command python3 -ErrorAction SilentlyContinue) {
    & python3 $PythonScript @args
    exit $LASTEXITCODE
}

Write-Error "Python 3 was not found."
exit 127
