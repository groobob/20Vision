#define AppVersion "1.1"

[Setup]
AppId=20Vision
AppName=20Vision
AppVersion={#AppVersion}
VersionInfoVersion={#AppVersion}
AppPublisher=groobob
DefaultDirName={autopf}\20Vision
DefaultGroupName=20Vision
PrivilegesRequired=lowest
OutputBaseFilename=20Vision-v{#AppVersion}-setup-win-x64
OutputDir=installer
Compression=lzma
SolidCompression=yes
WizardStyle=modern
DisableWelcomePage=no
DisableDirPage=no
DisableProgramGroupPage=no
SetupIconFile=Assets\20vision.ico
ArchitecturesInstallIn64BitMode=x64compatible
ArchitecturesAllowed=x64compatible

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; GroupDescription: "Additional tasks:"
Name: "startmenuicon"; Description: "Create a Start Menu shortcut"; GroupDescription: "Additional tasks:"
Name: "startup"; Description: "Run 20Vision on Windows startup"; GroupDescription: "Additional tasks:"

[Files]
Source: "bin\Release\net10.0\publish\win-x64\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\20Vision"; Filename: "{app}\20Vision.exe"; Tasks: startmenuicon
Name: "{autodesktop}\20Vision"; Filename: "{app}\20Vision.exe"; Tasks: desktopicon; Check: not WizardSilent

[Registry]
Root: HKCU; Subkey: "SOFTWARE\Microsoft\Windows\CurrentVersion\Run"; ValueType: string; ValueName: "20Vision"; ValueData: """{app}\20Vision.exe"""; Flags: uninsdeletevalue; Tasks: startup; Check: not WizardSilent

[Run]
Filename: "{app}\20Vision.exe"; Description: "Launch 20Vision"; Flags: nowait postinstall skipifsilent

[UninstallDelete]
Type: filesandordirs; Name: "{app}"

[Code]
// Removes an old all-users (admin) install of 20Vision, e.g. from the 1.0 installer.
function RemoveOldInstall(RootKey: Integer): Boolean;
var
  UninstallStr: String;
  ResultCode: Integer;
begin
  Result := True;
  if RegQueryStringValue(RootKey,
       'Software\Microsoft\Windows\CurrentVersion\Uninstall\20Vision_is1',
       'UninstallString', UninstallStr)
     and FileExists(RemoveQuotes(UninstallStr)) then
  begin
    if MsgBox('An older version of 20Vision is installed for all users and must be removed first. Remove it now?',
              mbConfirmation, MB_YESNO) = IDYES then
      ShellExec('runas', RemoveQuotes(UninstallStr), '/SILENT', '', SW_SHOW,
                ewWaitUntilTerminated, ResultCode)
    else
      Result := False; // user declined: cancel setup
  end;
end;

function InitializeSetup(): Boolean;
begin
  Result := RemoveOldInstall(HKLM32) and RemoveOldInstall(HKLM64);
end;