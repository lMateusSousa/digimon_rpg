$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $PSScriptRoot
$godot = Get-Command godot -ErrorAction SilentlyContinue
if ($null -eq $godot) {
    $wingetRoot = Join-Path $env:LOCALAPPDATA 'Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe'
    $candidate = Get-ChildItem -LiteralPath $wingetRoot -Filter 'Godot*_console.exe' -File -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($null -eq $candidate) {
        throw 'Godot não encontrado para o teste de rede.'
    }
    $godotPath = $candidate.FullName
} else {
    $godotPath = $godot.Source
}

$port = Get-Random -Minimum 30000 -Maximum 45000
$hostOutput = New-TemporaryFile
$hostError = New-TemporaryFile
$clientOutput = New-TemporaryFile
$clientError = New-TemporaryFile
$hostProcess = $null
$clientProcess = $null

try {
    $commonArguments = @('--headless', '--path', $projectRoot, '--script', 'res://tests/network/enet_process_test.gd', '--')
    $hostProcess = Start-Process -FilePath $godotPath -ArgumentList ($commonArguments + @("--role=host", "--port=$port")) -RedirectStandardOutput $hostOutput.FullName -RedirectStandardError $hostError.FullName -PassThru -WindowStyle Hidden
    Start-Sleep -Milliseconds 700
    $clientProcess = Start-Process -FilePath $godotPath -ArgumentList ($commonArguments + @("--role=client", "--port=$port")) -RedirectStandardOutput $clientOutput.FullName -RedirectStandardError $clientError.FullName -PassThru -WindowStyle Hidden
    if (-not $clientProcess.WaitForExit(15000)) {
        throw 'Cliente excedeu o tempo limite do teste ENet.'
    }
    if (-not $hostProcess.WaitForExit(15000)) {
        throw 'Anfitrião excedeu o tempo limite do teste ENet.'
    }
    $hostText = Get-Content -LiteralPath $hostOutput.FullName -Raw
    $clientText = Get-Content -LiteralPath $clientOutput.FullName -Raw
    $hostErrors = Get-Content -LiteralPath $hostError.FullName -Raw
    $clientErrors = Get-Content -LiteralPath $clientError.FullName -Raw
    Write-Host $hostText
    Write-Host $clientText
    if ($hostErrors) { Write-Host $hostErrors }
    if ($clientErrors) { Write-Host $clientErrors }
    if ($hostProcess.ExitCode -ne 0 -or $clientProcess.ExitCode -ne 0) {
        throw "Teste ENet falhou. Host=$($hostProcess.ExitCode), Client=$($clientProcess.ExitCode)."
    }
    if ($hostText -notmatch 'ENET PROCESS TEST HOST: OK' -or $clientText -notmatch 'ENET PROCESS TEST CLIENT: OK') {
        throw 'Teste ENet não produziu os marcadores de sucesso esperados.'
    }
    Write-Host 'Teste ENet entre processos: OK'
} finally {
    if ($null -ne $clientProcess -and -not $clientProcess.HasExited) { Stop-Process -Id $clientProcess.Id }
    if ($null -ne $hostProcess -and -not $hostProcess.HasExited) { Stop-Process -Id $hostProcess.Id }
    Remove-Item -LiteralPath $hostOutput.FullName, $hostError.FullName, $clientOutput.FullName, $clientError.FullName -Force -ErrorAction SilentlyContinue
}
