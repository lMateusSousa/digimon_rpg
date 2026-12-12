$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $PSScriptRoot
$godot = Get-Command godot -ErrorAction SilentlyContinue

if ($null -eq $godot) {
    $wingetRoot = Join-Path $env:LOCALAPPDATA 'Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe'
    $candidate = Get-ChildItem -LiteralPath $wingetRoot -Filter 'Godot*_console.exe' -File -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($null -eq $candidate) {
        throw 'Godot não encontrado no PATH nem na instalação conhecida do WinGet.'
    }
    $godotPath = $candidate.FullName
} else {
    $godotPath = $godot.Source
}

Write-Host "Godot: $godotPath"

function Invoke-GodotChecked {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Step,

        [Parameter(Mandatory = $true)]
        [string[]]$Arguments
    )

    Write-Host $Step
    $capturedOutput = @(& $godotPath @Arguments 2>&1)
    $exitCode = $LASTEXITCODE
    $capturedOutput | ForEach-Object { Write-Host $_ }
    $outputText = $capturedOutput | Out-String

    if ($exitCode -ne 0) {
        throw "$Step falhou com código $exitCode."
    }

    if ($outputText -match '(?im)^SCRIPT ERROR:|Parse Error:|Failed to load script') {
        throw "$Step encontrou erro de compilação no Godot."
    }
}

Write-Host 'Importando e validando o projeto...'
Invoke-GodotChecked -Step 'Importação e validação do projeto' -Arguments @(
    '--headless', '--path', $projectRoot, '--editor', '--quit'
)

Invoke-GodotChecked -Step 'Smoke test' -Arguments @(
    '--headless', '--path', $projectRoot, '--script', 'res://tests/smoke_test.gd'
)

Write-Host 'Verificação concluída com sucesso.'

