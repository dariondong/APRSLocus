#define MyAppName "APRSLocus"
#ifndef MyAppVersion
#define MyAppVersion "1.4.5"
#endif
#define MyAppPublisher "APRSLocus"
#define MyAppExeName "aprslocus.exe"
#define MyAppAssocName MyAppName + " 文件"
#define MyAppAssocExt ".aprs"
#define MyAppAssocKey StringChange(MyAppAssocName, " ", "") + MyAppAssocExt

[Setup]
AppId={{7E5D4A3C-1B2F-4C9E-A6D0-9B8C7E6F5A4B}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppVerName={#MyAppName} {#MyAppVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={autopf}\{#MyAppName}
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
UninstallDisplayIcon={app}\{#MyAppExeName}
OutputDir=output
#ifndef MyOutBase
#define MyOutBase "APRSLocus_Setup_" + MyAppVersion
#endif
OutputBaseFilename={#MyOutBase}
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
ArchitecturesInstallIn64BitMode=x64compatible
ArchitecturesAllowed=x64compatible
SetupLogging=yes

[Languages]
Name: "chinesesimplified"; MessagesFile: "ChineseSimplified.isl"
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
Source: "build\windows\x64\runner\Release\aprslocus.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "build\windows\x64\runner\Release\flutter_windows.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "build\windows\x64\runner\Release\aprslocus_audio.dll"; DestDir: "{app}"; Flags: ignoreversion
; 插件的原生 DLL 一律按通配符收：Flutter 的插件 DLL 都叫 *_plugin.dll。
; 逐个列名字漏一个，装好的程序就缺插件——轻则该功能没反应（托盘那次就是这样），
; 重则启动器直接报找不到 DLL。
Source: "build\windows\x64\runner\Release\*_plugin.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "build\windows\x64\runner\Release\data\*"; DestDir: "{app}\data"; Flags: ignoreversion recursesubdirs createallsubdirs
; hamlib 的 rigctld 与它要的 DLL（电台控制用）：由 CI 从 Hamlib 官方 w64 包
; 取来放在 Release/hamlib 下。应用按「exe 旁边的 hamlib\rigctld.exe」找它，
; 所以这一条的目标目录必须是 {app}\hamlib。
Source: "build\windows\x64\runner\Release\hamlib\*"; DestDir: "{app}\hamlib"; Flags: ignoreversion skipifsourcedoesntexist recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Registry]
Root: HKA; Subkey: "Software\Classes\{#MyAppAssocExt}\OpenWithProgids"; ValueType: string; ValueName: "{#MyAppAssocKey}"; ValueData: ""; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\{#MyAppAssocKey}\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\{#MyAppExeName},0"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\{#MyAppAssocKey}\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#MyAppExeName}"" ""%1"""; Flags: uninsdeletekey

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchProgram,{#StringChange(MyAppName, '&', '&&')}}"; Flags: nowait postinstall skipifsilent
