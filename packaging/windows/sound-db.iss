; Bộ cài Windows theo người dùng của Sound Db (INSTALL_LOCATIONS.md mục 1-3; APP_INTEGRITY.md 2.7).
; Chương trình: %LOCALAPPDATA%\Programs\TsuMIND\SoundDb. Dữ liệu người dùng ở %APPDATA%\TsuMIND\Sound Db do chính app tạo
; (CompanyName/ProductName trong Runner.rc) - bộ cài và bộ gỡ KHÔNG đụng tới dữ liệu.
; Dựng: ISCC /DAppVersion=26.12.0101 /DSourceDir=<thư mục Release> /DOutDir=<thư mục ra> packaging\windows\sound-db.iss
#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif
#ifndef SourceDir
  #define SourceDir "..\..\apps\app\build\windows\x64\runner\Release"
#endif
#ifndef OutDir
  #define OutDir "..\..\out"
#endif

[Setup]
AppId={{0B5E6D0A-6C0B-4E2D-9C61-5B7A3E9F2D14}
AppName=Sound Db
AppVersion={#AppVersion}
AppPublisher=TsuMIND
AppPublisherURL=https://sound.tsumind.com
PrivilegesRequired=lowest
DefaultDirName={userpf}\TsuMIND\SoundDb
DefaultGroupName=TsuMIND
DisableProgramGroupPage=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir={#OutDir}
OutputBaseFilename=sound-db_{#AppVersion}_windows-x64-setup
Compression=lzma2
SolidCompression=yes
UninstallDisplayIcon={app}\sound_db.exe
CloseApplications=yes
RestartApplications=no

[Languages]
Name: "vietnamese"; MessagesFile: "compiler:Languages\Vietnamese.isl"

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: recursesubdirs ignoreversion createallsubdirs

[Icons]
Name: "{autoprograms}\TsuMIND\Sound Db"; Filename: "{app}\sound_db.exe"

[Run]
Filename: "{app}\sound_db.exe"; Description: "Mở Sound Db"; Flags: nowait postinstall skipifsilent
