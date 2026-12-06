# Construit les fichiers à distribuer :
#   - Android : build\app\outputs\flutter-apk\app-<abi>-release.apk
#   - Windows : build\installateur\PharmaGest-Installation-<version>.exe
#
# Usage (PowerShell, depuis le dossier du projet) :
#   .\tool\construire.ps1                 # Android + Windows
#   .\tool\construire.ps1 -Cible apk
#   .\tool\construire.ps1 -Cible windows
#
# Configuration : config\production.json (copier config\production.exemple.json).
# Il ne contient que des valeurs PUBLIQUES (URL Supabase, clé « publishable »,
# clé publique des licences). La clé service_role et la clé privée des
# licences ne doivent JAMAIS y figurer.
#
# Prérequis :
#   - Android : Android SDK (platform-tools, build-tools, platforms) et
#     licences acceptées par vous-même : flutter doctor --android-licenses
#   - Windows : Visual Studio 2022, charge « Développement Desktop en C++ »
#     (MSVC, CMake, SDK Windows 10/11) ; Inno Setup 6 pour l'installateur.

param(
    [ValidateSet('tout', 'apk', 'windows')]
    [string]$Cible = 'tout'
)

$ErrorActionPreference = 'Stop'
Set-Location (Split-Path $PSScriptRoot -Parent)

$config = 'config\production.json'
$defines = @()
if (Test-Path $config) {
    $defines = @("--dart-define-from-file=$config")
} else {
    Write-Warning "$config absent : version SANS serveur (sauvegarde en ligne et activation de licence indisponibles)."
}

$version = ((Select-String -Path pubspec.yaml -Pattern '^version:\s*([0-9.]+)').Matches[0].Groups[1].Value)
Write-Host "PharmaGest $version" -ForegroundColor Cyan

flutter pub get
if ($LASTEXITCODE -ne 0) { throw 'flutter pub get a échoué' }

if ($Cible -in 'tout', 'apk') {
    Write-Host "`n== APK Android ==" -ForegroundColor Cyan
    if (-not (Test-Path 'android\key.properties')) {
        Write-Warning 'android\key.properties absent : APK signé avec la clé de DÉBOGAGE (test uniquement).'
    }
    # Un APK par processeur : 2 à 3 fois plus léger à télécharger et installer.
    flutter build apk --release --split-per-abi @defines
    if ($LASTEXITCODE -ne 0) { throw 'flutter build apk a échoué' }
    Get-ChildItem build\app\outputs\flutter-apk\*-release.apk |
        ForEach-Object { '{0}  ({1:N1} Mo)' -f $_.FullName, ($_.Length / 1MB) }
}

if ($Cible -in 'tout', 'windows') {
    Write-Host "`n== Windows ==" -ForegroundColor Cyan
    flutter build windows --release @defines
    if ($LASTEXITCODE -ne 0) { throw 'flutter build windows a échoué' }

    $iscc = @(
        "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe",
        "$env:ProgramFiles\Inno Setup 6\ISCC.exe",
        "$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe"
    ) | Where-Object { Test-Path $_ } | Select-Object -First 1
    if (-not $iscc) {
        Write-Warning 'Inno Setup 6 introuvable : seul le dossier build\windows\x64\runner\Release est prêt (à zipper).'
    } else {
        & $iscc "/DVersion=$version" windows\installer\pharmagest.iss
        if ($LASTEXITCODE -ne 0) { throw 'Inno Setup a échoué' }
        Get-ChildItem build\installateur\*.exe | ForEach-Object { $_.FullName }
    }
}
