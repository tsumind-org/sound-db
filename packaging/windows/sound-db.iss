; Bộ cài Windows theo người dùng của Sound dB (INSTALL_LOCATIONS.md mục 1-3; APP_INTEGRITY.md 2.7).
; Chương trình: %LOCALAPPDATA%\Programs\TsuMIND\SoundDb. Dữ liệu người dùng ở %APPDATA%\TsuMIND\Sound dB do chính app tạo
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
AppName=Sound dB
AppVersion={#AppVersion}
AppPublisher=TsuMIND
AppPublisherURL=https://sound.tsumind.com
PrivilegesRequired=lowest
DefaultDirName={userpf}\TsuMIND\SoundDb
DefaultGroupName=TsuMIND
DisableProgramGroupPage=yes
DisableReadyPage=yes
; Bỏ màn chọn thư mục: bản cài lại giữ thư mục cũ, muốn đổi chỗ thì chạy bộ cài kèm /DIR="..." (PACKAGING.md mục 3.3).
DisableDirPage=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir={#OutDir}
OutputBaseFilename=sound-db_{#AppVersion}_windows-x64-setup
; Không nén solid: làm tăng báo nhầm của phần mềm diệt virus.
Compression=lzma2/max
SolidCompression=no
WizardStyle=modern
; Ảnh sinh từ logo bởi apps/web/scripts/brand-assets.mjs (khối "installer" của brand.json), nhiều cỡ cho màn HiDPI.
SetupIconFile=..\..\assets\brand\app\app.ico
WizardImageFile=..\..\assets\brand\app\wizard-large-164x314.bmp,..\..\assets\brand\app\wizard-large-202x386.bmp,..\..\assets\brand\app\wizard-large-269x515.bmp,..\..\assets\brand\app\wizard-large-336x643.bmp,..\..\assets\brand\app\wizard-large-430x824.bmp
WizardSmallImageFile=..\..\assets\brand\app\wizard-small-58x58.bmp,..\..\assets\brand\app\wizard-small-77x77.bmp,..\..\assets\brand\app\wizard-small-97x97.bmp,..\..\assets\brand\app\wizard-small-124x124.bmp
UninstallDisplayName=Sound dB
UninstallDisplayIcon={app}\sound_db.exe
CloseApplications=yes
RestartApplications=no

[Languages]
Name: "vietnamese"; MessagesFile: "Vietnamese.isl"

[Messages]
WizardSelectTasks=Cài Sound dB lên máy này
SelectTasksDesc=Cài cho riêng bạn, không cần quyền quản trị
SelectTasksLabel2=Chọn lối tắt nếu cần, rồi bấm "Cài đặt".

[Tasks]
; Không chọn sẵn: bản cập nhật im lặng không tự thêm biểu tượng cho người đang dùng.
Name: "desktopicon"; Description: "Tạo lối tắt ngoài màn hình nền"; Flags: unchecked

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: recursesubdirs ignoreversion createallsubdirs

; Tên cũ "Sound Db" chỉ khác hoa/thường: ghi đè lối tắt sẽ giữ cách viết cũ, nên xoá trước khi tạo lại.
[InstallDelete]
Type: files; Name: "{autoprograms}\TsuMIND\Sound Db.lnk"

[Icons]
Name: "{autoprograms}\TsuMIND\Sound dB"; Filename: "{app}\sound_db.exe"
Name: "{autodesktop}\Sound dB"; Filename: "{app}\sound_db.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\sound_db.exe"; Description: "Mở Sound dB"; Flags: nowait postinstall skipifsilent

[Code]
// Đã tắt màn xác nhận thì Inno vẫn ghi "Tiếp theo" trên màn cuối trước khi cài: đổi thành "Cài đặt" cho đúng việc nút làm.
procedure CurPageChanged(CurPageID: Integer);
begin
  if CurPageID = wpSelectTasks then
    WizardForm.NextButton.Caption := SetupMessage(msgButtonInstall);
end;
