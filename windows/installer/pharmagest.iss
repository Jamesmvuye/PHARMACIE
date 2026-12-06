; Installateur Windows de PharmaGest (Inno Setup 6 : https://jrsoftware.org/isinfo.php).
; Généré par tool\construire.ps1 après « flutter build windows --release » :
;   ISCC.exe /DVersion=1.0.0 windows\installer\pharmagest.iss
; Résultat : build\installateur\PharmaGest-Installation-<version>.exe
;
; Installation par utilisateur (pas de droits administrateur nécessaires,
; utile sur les PC partagés). Les DONNÉES (base pharmagest.sqlite dans
; Documents) ne sont jamais supprimées à la désinstallation.

#ifndef Version
  #define Version "1.0.0"
#endif

[Setup]
AppId={{6F1B7C2E-4D7A-4A51-9E0B-3C5D8A2F7B10}
AppName=PharmaGest
AppVersion={#Version}
AppPublisher=PharmaGest
DefaultDirName={autopf}\PharmaGest
DefaultGroupName=PharmaGest
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
OutputDir=..\..\build\installateur
OutputBaseFilename=PharmaGest-Installation-{#Version}
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
UninstallDisplayIcon={app}\pharmagest.exe
SetupIconFile=..\runner\resources\app_icon.ico

[Languages]
Name: "fr"; MessagesFile: "compiler:Languages\French.isl"

[Tasks]
Name: "bureau"; Description: "Créer un raccourci sur le bureau"; GroupDescription: "Raccourcis :"

[Files]
; Tout le dossier produit par flutter build windows (exe, DLL, data\).
Source: "..\..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\PharmaGest"; Filename: "{app}\pharmagest.exe"
Name: "{autodesktop}\PharmaGest"; Filename: "{app}\pharmagest.exe"; Tasks: bureau

[Run]
Filename: "{app}\pharmagest.exe"; Description: "Lancer PharmaGest"; Flags: nowait postinstall skipifsilent
