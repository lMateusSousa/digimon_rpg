$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $PSScriptRoot
$godotRoot = Join-Path $env:LOCALAPPDATA 'Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe'
$godot = Get-ChildItem -LiteralPath $godotRoot -Filter 'Godot*_console.exe' -File -ErrorAction Stop | Select-Object -First 1
$java = 'C:\Program Files\Android\Android Studio\jbr\bin\java.exe'
$androidSdk = Join-Path $env:LOCALAPPDATA 'Android\Sdk'
$buildTools = Join-Path $androidSdk 'build-tools\35.0.1'
$templates = Join-Path $env:APPDATA 'Godot\export_templates\4.7.2.stable\android_debug.apk'
$outputDirectory = Join-Path $projectRoot 'exports\android'
$outputApk = Join-Path $outputDirectory 'projeto-aurora-debug.apk'

foreach ($requiredPath in @($godot.FullName, $java, $buildTools, $templates)) {
    if (-not (Test-Path -LiteralPath $requiredPath)) {
        throw "Pré-requisito Android ausente: $requiredPath"
    }
}

New-Item -ItemType Directory -Path $outputDirectory -Force | Out-Null
$env:JAVA_HOME = Split-Path -Parent (Split-Path -Parent $java)
$env:ANDROID_HOME = $androidSdk
$env:ANDROID_SDK_ROOT = $androidSdk

& $godot.FullName --headless --path $projectRoot --export-debug 'Android Debug' $outputApk
if ($LASTEXITCODE -ne 0) {
    throw "Exportação Android falhou com código $LASTEXITCODE."
}
if (-not (Test-Path -LiteralPath $outputApk)) {
    throw 'Godot não produziu o APK esperado.'
}

$apksigner = Get-ChildItem -LiteralPath (Join-Path $androidSdk 'build-tools') -Recurse -Filter 'apksigner.bat' -File |
    Sort-Object FullName -Descending |
    Select-Object -First 1
if ($null -eq $apksigner) {
    throw 'apksigner não encontrado no Android SDK.'
}
& $apksigner.FullName verify --verbose $outputApk
if ($LASTEXITCODE -ne 0) {
    throw "Verificação da assinatura do APK falhou com código $LASTEXITCODE."
}

$apk = Get-Item -LiteralPath $outputApk
Write-Host "APK Android validado: $($apk.FullName) ($($apk.Length) bytes)"
