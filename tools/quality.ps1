$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $PSScriptRoot

Write-Host '== Godot =='
& (Join-Path $PSScriptRoot 'verify.ps1')
if ($LASTEXITCODE -ne 0) {
    throw "A verificação Godot falhou com código $LASTEXITCODE."
}

Write-Host '== Rede entre processos =='
& (Join-Path $PSScriptRoot 'test-network.ps1')
if ($LASTEXITCODE -ne 0) {
    throw "O teste de rede falhou com código $LASTEXITCODE."
}

Write-Host '== Python =='
$python = Get-Command python -ErrorAction SilentlyContinue
if ($null -eq $python -or $python.Source -like '*\WindowsApps\python.exe') {
    $localPythonRoot = Join-Path $env:LOCALAPPDATA 'Programs\Python'
    $pythonExecutable = Get-ChildItem -LiteralPath $localPythonRoot -Filter 'python.exe' -File -Recurse -ErrorAction SilentlyContinue |
        Sort-Object FullName -Descending |
        Select-Object -First 1
    if ($null -eq $pythonExecutable) {
        throw 'Python não está instalado. Instale Python 3.11+ para executar as ferramentas de dados.'
    }
    $pythonPath = $pythonExecutable.FullName
} else {
    $pythonPath = $python.Source
}

$previousPythonPath = $env:PYTHONPATH
try {
    $env:PYTHONPATH = Join-Path $projectRoot 'tools\python'
    & $pythonPath -m unittest discover -s (Join-Path $projectRoot 'tests\python') -v
    if ($LASTEXITCODE -ne 0) {
        throw "A suíte Python falhou com código $LASTEXITCODE."
    }
    & $pythonPath -m aurora_tools validate-data --root $projectRoot
    if ($LASTEXITCODE -ne 0) {
        throw "A validação de dados falhou com código $LASTEXITCODE."
    }
    & $pythonPath -m aurora_tools validate-sprites --root $projectRoot
    if ($LASTEXITCODE -ne 0) {
        throw "A validação de sprites falhou com código $LASTEXITCODE."
    }
} finally {
    $env:PYTHONPATH = $previousPythonPath
}

Write-Host 'Todas as verificações disponíveis passaram.'

