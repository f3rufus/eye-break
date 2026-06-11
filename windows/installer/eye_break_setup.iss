; Inno Setup script для Eye Break
; Совместим с Inno Setup 6.x

#define MyAppName "Eye Break"
#define MyAppVersion "1.1.0"
#define MyAppPublisher "f3rufus"
#define MyAppExeName "eye_break.exe"
#define MyAppId "{{A1B2C3D4-E5F6-7890-ABCD-EF1234567890}"

[Setup]
AppId={#MyAppId}
AppName={#MyAppName}
AppVerName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL=https://github.com/f3rufus/eye-break
AppSupportURL=https://github.com/f3rufus/eye-break/issues
DefaultDirName={localappdata}\Programs\{#MyAppName}
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
OutputDir=installer_output
OutputBaseFilename=eye_break_setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
MinVersion=10.0.17763
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
UninstallDisplayIcon={app}\{#MyAppExeName}

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "russian"; MessagesFile: "compiler:Languages\Russian.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"
Name: "startupicon"; Description: "Start Eye Break automatically when Windows starts"; GroupDescription: "Startup:"; Flags: unchecked

[Files]
Source: "..\..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Registry]
; Регистрация как источник Toast-уведомлений — путь к exe берётся динамически
Root: HKCU; Subkey: "SOFTWARE\Classes\AppUserModelId\com.example.EyeBreak"; Flags: uninsdeletekey
Root: HKCU; Subkey: "SOFTWARE\Classes\AppUserModelId\com.example.EyeBreak"; ValueType: string; ValueName: "DisplayName"; ValueData: "Eye Break"
Root: HKCU; Subkey: "SOFTWARE\Classes\AppUserModelId\com.example.EyeBreak"; ValueType: string; ValueName: "IconUri"; ValueData: "{app}\{#MyAppExeName}"

; Автозагрузка — только если пользователь выбрал
Root: HKCU; Subkey: "SOFTWARE\Microsoft\Windows\CurrentVersion\Run"; ValueType: string; ValueName: "{#MyAppName}"; ValueData: """{app}\{#MyAppExeName}"""; Tasks: startupicon
Root: HKCU; Subkey: "SOFTWARE\Microsoft\Windows\CurrentVersion\Run"; ValueName: "{#MyAppName}"; Flags: uninsdeletevalue deletevalue; Tasks: not startupicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchProgram,{#MyAppName}}"; Flags: nowait postinstall skipifsilent

[UninstallRun]
Filename: "taskkill.exe"; Parameters: "/F /IM {#MyAppExeName}"; Flags: runhidden; RunOnceId: "KillEyeBreak"

[UninstallDelete]
Type: filesandordirs; Name: "{userappdata}\eye_break"
