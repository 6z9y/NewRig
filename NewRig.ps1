# NewRig - Windows app installer and tweak tool
# Run:    irm https://newrig.dev/win | iex
# Source: https://github.com/6z9y/NewRig

# ===================== SETTINGS =====================
# Address this script is downloaded from
$ScriptUrl = 'https://newrig.dev/win'
$Version = '1.1.0'
# ===================================================

# Relaunch as administrator if needed. PowerShell 7 lacks some commands NewRig uses, so switch to Windows PowerShell.
$identity = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if ($PSVersionTable.PSEdition -eq 'Core' -or -not $identity.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    if ($PSCommandPath) {
        $arg = '-NoProfile -ExecutionPolicy Bypass -File "{0}"' -f $PSCommandPath
    } elseif ($ScriptUrl) {
        $arg = '-NoProfile -ExecutionPolicy Bypass -Command "irm ''{0}'' | iex"' -f $ScriptUrl
    } else {
        Write-Host 'Open PowerShell as administrator and try again.' -ForegroundColor Yellow
        return
    }
    Write-Host 'NewRig needs administrator rights. Asking Windows to open it again...' -ForegroundColor Yellow
    try { Start-Process powershell.exe -Verb RunAs -ArgumentList $arg -ErrorAction Stop }
    catch { Write-Host 'Administrator permission was denied, NewRig did not start.' -ForegroundColor Yellow }
    return
}

# Console banner and log
function Write-Console($message, $color = 'Gray') {
    Write-Host ('[{0:HH:mm:ss}] ' -f (Get-Date)) -ForegroundColor DarkGray -NoNewline
    Write-Host $message -ForegroundColor $color
}
try { $Host.UI.RawUI.WindowTitle = 'NewRig' } catch { }
Clear-Host
Write-Host @'

888b    888  8888888888  888       888  8888888b.   8888888   .d8888b.
8888b   888  888         888   o   888  888   Y88b    888    d88P  Y88b
88888b  888  888         888  d8b  888  888    888    888    888    888
888Y88b 888  8888888     888 d888b 888  888   d88P    888    888
888 Y88b888  888         888d88888b888  8888888P"     888    888  88888
888  Y88888  888         88888P Y88888  888 T88b      888    888    888
888   Y8888  888         8888P   Y8888  888  T88b     888    Y88b  d88P
888    Y888  8888888888  888P     Y888  888   T88b  8888888   "Y8888P88

'@ -ForegroundColor Cyan
Write-Host "  Fresh Windows, one command." -ForegroundColor White
Write-Host "  https://newrig.dev`n" -ForegroundColor DarkGray
Write-Console "NewRig $Version on PowerShell $($PSVersionTable.PSVersion), Windows $([Environment]::OSVersion.Version)"
Write-Console 'Starting the window. Keep this console open while you use NewRig.'

Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

# ==================== APPS ====================
# To add an app: run "winget search name" and put its Id here.
# Microsoft Store apps need 'msstore' as the source.
# Exe:       a portable app without a shortcut. NewRig adds one to the Start menu.
# RunSetup:  winget only copies this installer, so NewRig downloads it with winget and runs it.
function App($Category, $Name, $Id, $Source = 'winget', $Exe = '', [switch]$RunSetup) {
    [pscustomobject]@{ Category = $Category; Name = $Name; Id = $Id; Source = $Source; Exe = $Exe; RunSetup = [bool]$RunSetup }
}
$Apps = @(
    App 'Browsers' 'Google Chrome' 'Google.Chrome'
    App 'Browsers' 'Brave' 'Brave.Brave'
    App 'Browsers' 'Mozilla Firefox' 'Mozilla.Firefox'
    App 'Browsers' 'Opera GX' 'Opera.OperaGX'
    App 'Browsers' 'Opera' 'Opera.Opera'
    App 'Browsers' 'Zen Browser' 'Zen-Team.Zen-Browser'
    App 'Browsers' 'Vivaldi' 'Vivaldi.Vivaldi'
    App 'Browsers' 'Tor Browser' 'TorProject.TorBrowser'

    App 'Chat' 'Discord' 'Discord.Discord'
    App 'Chat' 'WhatsApp' '9NKSQGP7F2NH' 'msstore'
    App 'Chat' 'Telegram' 'Telegram.TelegramDesktop'
    App 'Chat' 'TeamSpeak' 'TeamSpeakSystems.TeamSpeakClient'
    App 'Chat' 'Zoom' 'Zoom.Zoom'
    App 'Chat' 'Slack' 'SlackTechnologies.Slack'
    App 'Chat' 'Microsoft Teams' 'Microsoft.Teams'
    App 'Chat' 'Signal' 'OpenWhisperSystems.Signal'

    App 'Game launchers' 'Steam' 'Valve.Steam'
    App 'Game launchers' 'Epic Games' 'EpicGames.EpicGamesLauncher'
    App 'Game launchers' 'Valorant (EU)' 'RiotGames.Valorant.EU'
    App 'Game launchers' 'League of Legends (EUW)' 'RiotGames.LeagueOfLegends.EUW'
    App 'Game launchers' 'Rockstar Games' 'RockstarGames.Launcher'
    App 'Game launchers' 'Minecraft Launcher' 'Mojang.MinecraftLauncher'
    App 'Game launchers' 'Roblox' 'Roblox.Roblox' -RunSetup
    App 'Game launchers' 'EA App' 'ElectronicArts.EADesktop'
    App 'Game launchers' 'Ubisoft Connect' 'Ubisoft.Connect'
    App 'Game launchers' 'Battle.net' 'Blizzard.BattleNet'
    App 'Game launchers' 'GOG Galaxy' 'GOG.Galaxy'
    App 'Game launchers' 'GeForce NOW' 'Nvidia.GeForceNow'
    App 'Game launchers' 'osu!' 'ppy.osu'
    App 'Game launchers' 'CurseForge' 'Overwolf.CurseForge'
    App 'Game launchers' 'Modrinth' 'Modrinth.ModrinthApp'
    App 'Game launchers' 'Prism Launcher' 'PrismLauncher.PrismLauncher'
    App 'Game launchers' 'Playnite' 'Playnite.Playnite'

    App 'Gaming gear' 'MSI Afterburner' 'Guru3D.Afterburner'
    App 'Gaming gear' 'Logitech G HUB' 'Logitech.GHUB'
    App 'Gaming gear' 'SteelSeries GG' 'SteelSeries.GG'
    App 'Gaming gear' 'Razer Synapse' 'RazerInc.RazerInstaller.Synapse4'
    App 'Gaming gear' 'Corsair iCUE' 'Corsair.iCUE.5'
    App 'Gaming gear' 'SignalRGB' 'WhirlwindFX.SignalRgb'
    App 'Gaming gear' 'OpenRGB' 'OpenRGB.OpenRGB'
    App 'Gaming gear' 'Fan Control' 'Rem0o.FanControl'
    App 'Gaming gear' 'Parsec' 'Parsec.Parsec'

    App 'Media' 'Spotify' '9NCBCSZSJRSB' 'msstore'
    App 'Media' 'VLC' 'VideoLAN.VLC'
    App 'Media' 'OBS Studio' 'OBSProject.OBSStudio'
    App 'Media' 'Streamlabs' 'Streamlabs.Streamlabs'
    App 'Media' 'K-Lite Codec Pack' 'CodecGuide.K-LiteCodecPack.Standard'
    App 'Media' 'HandBrake' 'HandBrake.HandBrake'
    App 'Media' 'iTunes' 'Apple.iTunes'
    App 'Media' 'EarTrumpet' 'File-New-Project.EarTrumpet'
    App 'Media' 'Stremio' 'Stremio.Stremio'

    App 'Create' 'CapCut' 'ByteDance.CapCut'
    App 'Create' 'Audacity' 'Audacity.Audacity'
    App 'Create' 'GIMP' 'GIMP.GIMP.3'
    App 'Create' 'Paint.NET' 'dotPDN.PaintDotNet'
    App 'Create' 'Krita' 'KDE.Krita'
    App 'Create' 'Blender' 'BlenderFoundation.Blender'
    App 'Create' 'Figma' 'Figma.Figma'
    App 'Create' 'Canva' 'Canva.Canva'
    App 'Create' 'Inkscape' 'Inkscape.Inkscape'
    App 'Create' 'REAPER' 'Cockos.REAPER'

    App 'Work and school' 'LibreOffice' 'TheDocumentFoundation.LibreOffice'
    App 'Work and school' 'ONLYOFFICE' 'ONLYOFFICE.DesktopEditors'
    App 'Work and school' 'Adobe Reader' 'Adobe.Acrobat.Reader.64-bit'
    App 'Work and school' 'PDFgear' 'PDFgear.PDFgear'
    App 'Work and school' 'Notion' 'Notion.Notion'
    App 'Work and school' 'Obsidian' 'Obsidian.Obsidian'
    App 'Work and school' 'ChatGPT' '9NT1R1C2HH7J' 'msstore'
    App 'Work and school' 'Claude' 'Anthropic.Claude'

    App 'Files and cloud' '7-Zip' '7zip.7zip'
    App 'Files and cloud' 'WinRAR' 'RARLab.WinRAR'
    App 'Files and cloud' 'qBittorrent' 'qBittorrent.qBittorrent'
    App 'Files and cloud' 'Google Drive' 'Google.GoogleDrive'
    App 'Files and cloud' 'Dropbox' 'Dropbox.Dropbox'
    App 'Files and cloud' 'LocalSend' 'LocalSend.LocalSend'
    App 'Files and cloud' 'WizTree' 'AntibodySoftware.WizTree'
    App 'Files and cloud' 'Internet Download Manager' 'Tonec.InternetDownloadManager'
    App 'Files and cloud' 'Rufus' 'Rufus.Rufus' -Exe 'rufus'
    App 'Files and cloud' 'Ventoy' 'Ventoy.Ventoy' -Exe 'Ventoy2Disk'

    App 'Handy tools' 'ShareX' 'ShareX.ShareX'
    App 'Handy tools' 'Everything' 'voidtools.Everything'
    App 'Handy tools' 'PowerToys' 'Microsoft.PowerToys'
    App 'Handy tools' 'Lively Wallpaper' 'rocksdanister.LivelyWallpaper'
    App 'Handy tools' 'Rainmeter' 'Rainmeter.Rainmeter'
    App 'Handy tools' 'TranslucentTB' 'CharlesMilette.TranslucentTB'
    App 'Handy tools' 'f.lux' 'flux.flux'
    App 'Handy tools' 'AutoHotkey' 'AutoHotkey.AutoHotkey'
    App 'Handy tools' 'AnyDesk' 'AnyDesk.AnyDesk'
    App 'Handy tools' 'TeamViewer' 'TeamViewer.TeamViewer'

    App 'Security' 'Malwarebytes' 'Malwarebytes.Malwarebytes'
    App 'Security' 'Bitwarden' 'Bitwarden.Bitwarden'
    App 'Security' '1Password' 'AgileBits.1Password'
    App 'Security' 'Proton VPN' 'Proton.ProtonVPN'
    App 'Security' 'Cloudflare WARP' 'Cloudflare.Warp'

    App 'PC health' 'HWiNFO' 'REALiX.HWiNFO'
    App 'PC health' 'CPU-Z' 'CPUID.CPU-Z'
    App 'PC health' 'GPU-Z' 'TechPowerUp.GPU-Z'
    App 'PC health' 'HWMonitor' 'CPUID.HWMonitor'
    App 'PC health' 'CrystalDiskInfo' 'CrystalDewWorld.CrystalDiskInfo'
    App 'PC health' 'CrystalDiskMark' 'CrystalDewWorld.CrystalDiskMark'
    App 'PC health' 'Cinebench R23' 'Maxon.CinebenchR23' -Exe 'Cinebench'
    App 'PC health' 'Display Driver Uninstaller' 'Wagnardsoft.DisplayDriverUninstaller'
    App 'PC health' 'Revo Uninstaller' 'RevoUninstaller.RevoUninstaller'
    App 'PC health' 'OCCT' 'OCBase.OCCT.Personal' -Exe 'OCCT'

    App 'Runtimes' 'Visual C++ 2015+ (64-bit)' 'Microsoft.VCRedist.2015+.x64'
    App 'Runtimes' 'Visual C++ 2015+ (32-bit)' 'Microsoft.VCRedist.2015+.x86'
    App 'Runtimes' '.NET Desktop 10' 'Microsoft.DotNet.DesktopRuntime.10'
    App 'Runtimes' '.NET Desktop 8' 'Microsoft.DotNet.DesktopRuntime.8'
    App 'Runtimes' 'DirectX Runtime' 'Microsoft.DirectX'
    App 'Runtimes' 'Java 21' 'EclipseAdoptium.Temurin.21.JRE'

    App 'Development' 'VS Code' 'Microsoft.VisualStudioCode'
    App 'Development' 'Cursor' 'Anysphere.Cursor'
    App 'Development' 'Git' 'Git.Git'
    App 'Development' 'GitHub Desktop' 'GitHub.GitHubDesktop'
    App 'Development' 'Python 3.13' 'Python.Python.3.13'
    App 'Development' 'Node.js LTS' 'OpenJS.NodeJS.LTS'
    App 'Development' 'Windows Terminal' 'Microsoft.WindowsTerminal'
    App 'Development' 'PowerShell 7' 'Microsoft.PowerShell'
    App 'Development' 'Docker Desktop' 'Docker.DockerDesktop'
    App 'Development' 'Visual Studio Community' 'Microsoft.VisualStudio.Community'
    App 'Development' 'JetBrains Toolbox' 'JetBrains.Toolbox'
    App 'Development' 'Android Studio' 'Google.AndroidStudio'
    App 'Development' 'Unity Hub' 'Unity.UnityHub'
    App 'Development' 'Postman' 'Postman.Postman'
    App 'Development' 'Notepad++' 'Notepad++.Notepad++'
    App 'Development' 'VirtualBox' 'Oracle.VirtualBox'
)

# Marked with a green dot: the source code is public
$OpenSource = 'Brave', 'Mozilla Firefox', 'Zen Browser', 'Tor Browser', 'Telegram', 'Signal', 'osu!', 'Modrinth',
    'Prism Launcher', 'Playnite', 'OpenRGB', 'VLC', 'OBS Studio', 'HandBrake', 'EarTrumpet',
    'Audacity', 'GIMP', 'Krita', 'Blender', 'Inkscape', 'LibreOffice', 'ONLYOFFICE', '7-Zip',
    'qBittorrent', 'LocalSend', 'Rufus', 'Ventoy', 'ShareX', 'PowerToys', 'Lively Wallpaper',
    'Rainmeter', 'TranslucentTB', 'AutoHotkey', 'Bitwarden', 'Proton VPN', 'CrystalDiskInfo',
    'CrystalDiskMark', 'Java 21', 'Git', 'GitHub Desktop', 'Python 3.13', 'Node.js LTS',
    'Windows Terminal', 'PowerShell 7', 'Notepad++', '.NET Desktop 10', '.NET Desktop 8'

# Picked by the "Select recommended" button
$RecommendedTweaks = 'Show file extensions',
    'Turn off advertising ID',
    'Turn off suggestions and auto-installed apps',
    'Minimize diagnostic data',
    'Turn off activity history',
    'No web results in Start search',
    'Add "End task" to the taskbar menu',
    'Do not share updates with other PCs'

# Apps that come with Windows. Removed for the current user only.
function BuiltIn($Name, $Package) { [pscustomobject]@{ Name = $Name; Package = $Package; Id = $Package } }
$BuiltIns = @(
    BuiltIn 'Copilot' 'Microsoft.Copilot'
    BuiltIn 'Bing Search' 'Microsoft.BingSearch'
    BuiltIn 'News' 'Microsoft.BingNews'
    BuiltIn 'Weather' 'Microsoft.BingWeather'
    BuiltIn 'Clipchamp' 'Clipchamp.Clipchamp'
    BuiltIn 'Solitaire' 'Microsoft.MicrosoftSolitaireCollection'
    BuiltIn 'Feedback Hub' 'Microsoft.WindowsFeedbackHub'
    BuiltIn 'Get Help' 'Microsoft.GetHelp'
    BuiltIn 'Dev Home' 'Microsoft.Windows.DevHome'
    BuiltIn 'Power Automate' 'Microsoft.PowerAutomateDesktop'
    BuiltIn 'Quick Assist' 'MicrosoftCorporationII.QuickAssist'
    BuiltIn 'Microsoft 365' 'Microsoft.MicrosoftOfficeHub'
    BuiltIn 'Outlook' 'Microsoft.OutlookForWindows'
    BuiltIn 'Teams' 'MSTeams'
    BuiltIn 'To Do' 'Microsoft.Todos'
    BuiltIn 'Phone Link' 'Microsoft.YourPhone'
    BuiltIn 'Xbox' 'Microsoft.GamingApp'
)

# ==================== TWEAKS ====================
# Reg: hive (HKCU/HKLM/HKU), path, value name, type (DWord/String/Binary), new value.
# The type 'Setting' changes one Name=1 pair inside a longer text value and keeps the rest.
# Default: what Windows uses without the tweak. Left out means the value does not exist.
# 'Keep' means: never turn it back on for the user, because that can cause trouble on some PCs.
function Reg($Hive, $Path, $Name, $Type, $Value, $Default = $null) {
    [pscustomobject]@{ Hive = $Hive; Path = $Path; Name = $Name; Type = $Type; Value = $Value; Default = $Default }
}
# Power: settings that need powercfg instead of the registry
function Power($Name) {
    [pscustomobject]@{ Hive = 'Power'; Path = 'powercfg'; Name = $Name; Type = 'Command'; Value = $null }
}
# Risk: 1 = safe, 2 = has a side effect people do not expect, 3 = can cost you something.
# Only levels 2 and 3 need a note. Do not explain what the name already says.
function Tweak($Category, $Name, $Description, $Entries, $Risk = 1, $Note = '') {
    [pscustomobject]@{ Category = $Category; Name = $Name; Description = $Description; Entries = @($Entries); Risk = $Risk; Note = $Note }
}
$Advanced = 'Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'
$Theme     = 'Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'
$Suggestions    = 'Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'
$Tweaks = @(
    Tweak 'Appearance' 'Show file extensions' 'See .exe, .txt and so on. Makes fake files easier to spot.' @(
        Reg 'HKCU' $Advanced 'HideFileExt' 'DWord' 0 1)
    Tweak 'Appearance' 'Show hidden files' 'Hidden files and folders appear in File Explorer.' @(
        Reg 'HKCU' $Advanced 'Hidden' 'DWord' 1 2)
    Tweak 'Appearance' 'Open File Explorer to This PC' 'Shows your drives instead of the Home page.' @(
        Reg 'HKCU' $Advanced 'LaunchTo' 'DWord' 1)
    Tweak 'Appearance' 'Dark theme' 'Switches Windows and apps to dark mode.' @(
        Reg 'HKCU' $Theme 'AppsUseLightTheme' 'DWord' 0 1
        Reg 'HKCU' $Theme 'SystemUsesLightTheme' 'DWord' 0 1)
    Tweak 'Appearance' 'Classic right-click menu (Windows 11)' 'Skips the "Show more options" step.' @(
        Reg 'HKCU' 'Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32' '' 'String' '')
    Tweak 'Appearance' 'Left-aligned taskbar (Windows 11)' 'Moves the Start button and icons to the left.' @(
        Reg 'HKCU' $Advanced 'TaskbarAl' 'DWord' 0 1)
    Tweak 'Appearance' 'Turn off widgets (Windows 11)' 'Removes the news and weather panel from the taskbar.' @(
        Reg 'HKLM' 'SOFTWARE\Policies\Microsoft\Dsh' 'AllowNewsAndInterests' 'DWord' 0)
    Tweak 'Appearance' 'Add "End task" to the taskbar menu' 'Right-click a frozen app on the taskbar to close it (Windows 11).' @(
        Reg 'HKCU' 'Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\TaskbarDeveloperSettings' 'TaskbarEndTask' 'DWord' 1)
    Tweak 'Appearance' 'Hide Home and Gallery in File Explorer' 'Removes both from the left pane (Windows 11).' @(
        Reg 'HKCU' 'Software\Classes\CLSID\{f874310e-b6b7-47dc-bc84-b9e6b38f5903}' 'System.IsPinnedToNameSpaceTree' 'DWord' 0
        Reg 'HKCU' 'Software\Classes\CLSID\{e88865ea-0e1c-4e20-9aa6-edcd0212c87c}' 'System.IsPinnedToNameSpaceTree' 'DWord' 0)
    Tweak 'Appearance' 'Hide search on the taskbar' 'You can still search by opening Start and typing.' @(
        Reg 'HKCU' 'Software\Microsoft\Windows\CurrentVersion\Search' 'SearchboxTaskbarMode' 'DWord' 0)
    Tweak 'Appearance' 'Hide the Task View button' 'Win + Tab still works.' @(
        Reg 'HKCU' 'Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'ShowTaskViewButton' 'DWord' 0 1)
    Tweak 'Appearance' 'Show battery percentage' 'Adds the number next to the battery icon (Windows 11 laptops).' @(
        Reg 'HKCU' 'Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'IsBatteryPercentageEnabled' 'DWord' 1)
    Tweak 'Appearance' 'Skip the lock screen' 'Goes straight to the password or PIN screen.' @(
        Reg 'HKLM' 'SOFTWARE\Policies\Microsoft\Windows\Personalization' 'NoLockScreen' 'DWord' 1)

    Tweak 'Privacy' 'No web results in Start search' 'Search only shows what is on your PC.' @(
        Reg 'HKCU' 'Software\Policies\Microsoft\Windows\Explorer' 'DisableSearchBoxSuggestions' 'DWord' 1)
    Tweak 'Privacy' 'Turn off advertising ID' 'Apps cannot use your personal ad ID.' @(
        Reg 'HKCU' 'Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo' 'Enabled' 'DWord' 0 1)
    Tweak 'Privacy' 'Turn off suggestions and auto-installed apps' 'Stops Windows from installing suggested apps on its own.' @(
        Reg 'HKCU' $Suggestions 'SilentInstalledAppsEnabled' 'DWord' 0 1
        Reg 'HKCU' $Suggestions 'SystemPaneSuggestionsEnabled' 'DWord' 0 1
        Reg 'HKCU' $Suggestions 'SoftLandingEnabled' 'DWord' 0 1
        Reg 'HKCU' $Suggestions 'SubscribedContent-338388Enabled' 'DWord' 0 1)
    Tweak 'Privacy' 'Minimize diagnostic data' 'Only required diagnostic data goes to Microsoft.' @(
        Reg 'HKLM' 'SOFTWARE\Policies\Microsoft\Windows\DataCollection' 'AllowTelemetry' 'DWord' 1)
    Tweak 'Privacy' 'Turn off activity history' 'Windows stops keeping a history of apps and files you open.' @(
        Reg 'HKLM' 'SOFTWARE\Policies\Microsoft\Windows\System' 'PublishUserActivities' 'DWord' 0
        Reg 'HKLM' 'SOFTWARE\Policies\Microsoft\Windows\System' 'UploadUserActivities' 'DWord' 0)
    Tweak 'Privacy' 'Do not share updates with other PCs' 'Stops Windows from using your upload bandwidth to send updates to others.' @(
        Reg 'HKLM' 'SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization' 'DODownloadMode' 'DWord' 0)
    Tweak 'Privacy' 'Turn off location' 'Apps cannot see where you are.' @(
        Reg 'HKLM' 'SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\location' 'Value' 'String' 'Deny' 'Allow') 2 'Find my device stops working. Think twice on a laptop.'
    Tweak 'Privacy' 'Stop sending typing and speech data' 'Also turns off tips based on your diagnostic data.' @(
        Reg 'HKCU' 'Software\Microsoft\Windows\CurrentVersion\Privacy' 'TailoredExperiencesWithDiagnosticDataEnabled' 'DWord' 0 1
        Reg 'HKCU' 'Software\Microsoft\Speech_OneCore\Settings\OnlineSpeechPrivacy' 'HasAccepted' 'DWord' 0
        Reg 'HKCU' 'Software\Microsoft\Input\TIPC' 'Enabled' 'DWord' 0)
    Tweak 'Privacy' 'No auto-installed device apps' 'Plugging in a device no longer installs its companion app.' @(
        Reg 'HKLM' 'SOFTWARE\Policies\Microsoft\Windows\Device Metadata' 'PreventDeviceMetadataFromNetwork' 'DWord' 1)
    Tweak 'Privacy' 'Turn off AI in Notepad' 'Removes the AI features from Notepad.' @(
        Reg 'HKLM' 'SOFTWARE\Policies\WindowsNotepad' 'DisableAIFeatures' 'DWord' 1)
    Tweak 'Privacy' 'Clean up Microsoft Edge' 'Turns off shopping, rewards, promotions and extra data collection. Edge will say it is managed.' @(
        Reg 'HKLM' 'SOFTWARE\Policies\Microsoft\Edge' 'PersonalizationReportingEnabled' 'DWord' 0
        Reg 'HKLM' 'SOFTWARE\Policies\Microsoft\Edge' 'ShowRecommendationsEnabled' 'DWord' 0
        Reg 'HKLM' 'SOFTWARE\Policies\Microsoft\Edge' 'HideFirstRunExperience' 'DWord' 1
        Reg 'HKLM' 'SOFTWARE\Policies\Microsoft\Edge' 'EdgeShoppingAssistantEnabled' 'DWord' 0
        Reg 'HKLM' 'SOFTWARE\Policies\Microsoft\Edge' 'ShowMicrosoftRewards' 'DWord' 0
        Reg 'HKLM' 'SOFTWARE\Policies\Microsoft\Edge' 'WebWidgetAllowed' 'DWord' 0
        Reg 'HKLM' 'SOFTWARE\Policies\Microsoft\Edge' 'DiagnosticData' 'DWord' 0
        Reg 'HKLM' 'SOFTWARE\Policies\Microsoft\Edge' 'DefaultBrowserSettingsCampaignEnabled' 'DWord' 0)
    Tweak 'Privacy' 'Clean up Brave' 'Turns off Rewards, Wallet, VPN, Leo, News and Talk. Brave will say it is managed.' @(
        Reg 'HKLM' 'SOFTWARE\Policies\BraveSoftware\Brave' 'BraveRewardsDisabled' 'DWord' 1
        Reg 'HKLM' 'SOFTWARE\Policies\BraveSoftware\Brave' 'BraveWalletDisabled' 'DWord' 1
        Reg 'HKLM' 'SOFTWARE\Policies\BraveSoftware\Brave' 'BraveVPNDisabled' 'DWord' 1
        Reg 'HKLM' 'SOFTWARE\Policies\BraveSoftware\Brave' 'BraveAIChatEnabled' 'DWord' 0
        Reg 'HKLM' 'SOFTWARE\Policies\BraveSoftware\Brave' 'BraveNewsDisabled' 'DWord' 1
        Reg 'HKLM' 'SOFTWARE\Policies\BraveSoftware\Brave' 'BraveTalkDisabled' 'DWord' 1
        Reg 'HKLM' 'SOFTWARE\Policies\BraveSoftware\Brave' 'BraveP3AEnabled' 'DWord' 0
        Reg 'HKLM' 'SOFTWARE\Policies\BraveSoftware\Brave' 'BraveStatsPingEnabled' 'DWord' 0) 3 'Hides Brave Wallet and Rewards. Do not use it if you keep crypto there.'

    Tweak 'Gaming and speed' 'Turn off mouse acceleration' 'The cursor follows your hand 1:1.' @(
        Reg 'HKCU' 'Control Panel\Mouse' 'MouseSpeed' 'String' '0' '1'
        Reg 'HKCU' 'Control Panel\Mouse' 'MouseThreshold1' 'String' '0' '6'
        Reg 'HKCU' 'Control Panel\Mouse' 'MouseThreshold2' 'String' '0' '10')
    Tweak 'Gaming and speed' 'Turn off background game recording' 'Disables Xbox Game Bar capture.' @(
        Reg 'HKCU' 'System\GameConfigStore' 'GameDVR_Enabled' 'DWord' 0 1
        Reg 'HKCU' 'Software\Microsoft\Windows\CurrentVersion\GameDVR' 'AppCaptureEnabled' 'DWord' 0 1)
    Tweak 'Gaming and speed' 'Faster menus' 'Sets the menu delay to 100 ms.' @(
        Reg 'HKCU' 'Control Panel\Desktop' 'MenuShowDelay' 'String' '100' '400')
    Tweak 'Gaming and speed' 'Turn off transparency' 'Lightens the interface a little on weak graphics cards.' @(
        Reg 'HKCU' $Theme 'EnableTransparency' 'DWord' 0 1)
    Tweak 'Gaming and speed' 'Turn off the 5x Shift popup' 'Sticky Keys stops interrupting your game.' @(
        Reg 'HKCU' 'Control Panel\Accessibility\StickyKeys' 'Flags' 'String' '506' '510')
    Tweak 'Gaming and speed' 'Turn on Game Mode' 'Windows gives your game priority.' @(
        Reg 'HKCU' 'Software\Microsoft\GameBar' 'AllowAutoGameMode' 'DWord' 1
        Reg 'HKCU' 'Software\Microsoft\GameBar' 'AutoGameModeEnabled' 'DWord' 1)
    Tweak 'Gaming and speed' 'Stop Store apps in the background' 'Saves a little memory and battery.' @(
        Reg 'HKCU' 'Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications' 'GlobalUserDisabled' 'DWord' 1) 2 'WhatsApp and other Store apps may stop notifying you.'
    Tweak 'Gaming and speed' 'Turn off window animations' 'Windows open and close instantly. Sign out and back in to apply.' @(
        Reg 'HKCU' 'Control Panel\Desktop\WindowMetrics' 'MinAnimate' 'String' '0' '1'
        Reg 'HKCU' 'Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'TaskbarAnimations' 'DWord' 0 1)
    Tweak 'Gaming and speed' 'Ultimate Performance power plan' 'Keeps the CPU at full speed. Undo brings your old plan back.' @(
        Power 'UltimatePlan') 2 'Drains a laptop battery and runs hotter.'
    Tweak 'Gaming and speed' 'Hardware-accelerated GPU scheduling' 'Can lower latency. Needed for DLSS Frame Generation. Restart to apply.' @(
        Reg 'HKLM' 'SYSTEM\CurrentControlSet\Control\GraphicsDrivers' 'HwSchMode' 'DWord' 2 1)
    Tweak 'Gaming and speed' 'Optimize windowed games (Windows 11)' 'Lower latency in windowed and borderless games.' @(
        Reg 'HKCU' 'Software\Microsoft\DirectX\UserGpuPreferences' 'DirectXUserGlobalSettings' 'Setting' 'SwapEffectUpgradeEnable=1' 'SwapEffectUpgradeEnable=0')
    Tweak 'Gaming and speed' 'Turn off Memory Integrity' 'Can raise FPS. Restart to apply.' @(
        Reg 'HKLM' 'SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity' 'Enabled' 'DWord' 0 'Keep') 3 'Weakens protection against malicious drivers. Some anti-cheats want it on.'
    Tweak 'Gaming and speed' 'Turn off power throttling' 'Windows stops slowing down background apps. Restart to apply.' @(
        Reg 'HKLM' 'SYSTEM\CurrentControlSet\Control\Power\PowerThrottling' 'PowerThrottlingOff' 'DWord' 1) 2 'Uses more battery on a laptop.'
    Tweak 'Gaming and speed' 'No delay for startup apps' 'Discord, Steam and others open sooner after sign-in.' @(
        Reg 'HKCU' 'Software\Microsoft\Windows\CurrentVersion\Explorer\Serialize' 'StartupDelayInMSec' 'DWord' 0
        Reg 'HKCU' 'Software\Microsoft\Windows\CurrentVersion\Explorer\Serialize' 'WaitForIdleState' 'DWord' 0)
    Tweak 'Gaming and speed' 'Turn off hibernation' 'Frees a few GB on your drive. Does not change FPS.' @(
        Power 'Hibernation') 2 'Also turns off Fast Startup, so booting may take longer.'
    Tweak 'Gaming and speed' 'Minimal visual effects' 'For older PCs. Sign out and back in to apply.' @(
        Reg 'HKCU' 'Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects' 'VisualFXSetting' 'DWord' 3 0
        Reg 'HKCU' 'Control Panel\Desktop' 'UserPreferencesMask' 'Binary' ([byte[]](144, 18, 3, 128, 16, 0, 0, 0)) ([byte[]](158, 30, 7, 128, 18, 0, 0, 0))
        Reg 'HKCU' $Advanced 'ListviewAlphaSelect' 'DWord' 0 1
        Reg 'HKCU' $Advanced 'ListviewShadow' 'DWord' 0 1
        Reg 'HKCU' 'Software\Microsoft\Windows\DWM' 'EnableAeroPeek' 'DWord' 0 1)

    Tweak 'System' 'Num Lock on at startup' 'Turns it on for the sign-in screen and your account.' @(
        Reg 'HKU' '.DEFAULT\Control Panel\Keyboard' 'InitialKeyboardIndicators' 'String' '2' '2147483648'
        Reg 'HKCU' 'Control Panel\Keyboard' 'InitialKeyboardIndicators' 'String' '2' '0') 2 'On laptops without a number pad, your password may come out wrong at sign-in.'
    Tweak 'System' 'Detailed blue screen' 'Shows technical details instead of the sad face. Restart to apply.' @(
        Reg 'HKLM' 'SYSTEM\CurrentControlSet\Control\CrashControl' 'DisplayParameters' 'DWord' 1
        Reg 'HKLM' 'SYSTEM\CurrentControlSet\Control\CrashControl' 'DisableEmoticon' 'DWord' 1)
)

# Tweaks that need Windows 11 are not shown on Windows 10
if ([Environment]::OSVersion.Version.Build -lt 22000) { $Tweaks = @($Tweaks | Where-Object { "$($_.Name) $($_.Description)" -notmatch 'Windows 11' }) }

# ==================== BACKGROUND WORKER ====================
# Jobs run in a separate runspace so the window stays responsive.
$Worker = {
    param($Sync, $Job)
    $ErrorActionPreference = 'Stop'
    function L($m) { if ($Sync.Language -ne 'en' -and $Sync.Strings.ContainsKey($m)) { $Sync.Strings[$m] } else { $m } }
    function Log($m) { $Sync.Queue.Enqueue([string]$m) }
    function Get-Hive($k) {
        switch ($k) {
            'HKLM' { [Microsoft.Win32.Registry]::LocalMachine }
            'HKU' { [Microsoft.Win32.Registry]::Users }
            default { [Microsoft.Win32.Registry]::CurrentUser }
        }
    }
    function Read-Backup {
        $h = @{}
        if (Test-Path $Sync.BackupFile) {
            $j = Get-Content $Sync.BackupFile -Raw -Encoding UTF8 | ConvertFrom-Json
            foreach ($p in $j.PSObject.Properties) { $h[$p.Name] = $p.Value }
        }
        $h
    }
    function Save-Backup($h) {
        $folder = Split-Path $Sync.BackupFile
        if (-not (Test-Path $folder)) { New-Item $folder -ItemType Directory -Force | Out-Null }
        # Write a second file first, so a crash cannot leave half a backup
        $temporary = $Sync.BackupFile + '.new'
        $h | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $temporary -Encoding UTF8
        Move-Item -LiteralPath $temporary -Destination $Sync.BackupFile -Force
    }
    function Get-EntryId($r) { '{0}|{1}|{2}' -f $r.Hive, $r.Path, $r.Name }

    # Changes one "Name=1" pair inside text such as "VRROptimizeEnable=0;SwapEffectUpgradeEnable=0;"
    function Merge-Setting($text, $setting) {
        $name = $setting.Split('=')[0]
        $parts = @("$text".Split(';') | Where-Object { $_ -and $_.Split('=')[0] -ne $name })
        (($parts + $setting) -join ';') + ';'
    }
    $planId = '6e657772-6967-4000-8000-756c74696d61'
    function Get-ActivePlan {
        if ((& powercfg.exe /getactivescheme | Out-String) -match '[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}') { $Matches[0] }
    }
    function Set-PowerEntry($r, $backup) {
        $id = Get-EntryId $r
        $isNew = -not $backup.ContainsKey($id)
        if ($r.Name -eq 'UltimatePlan') {
            $old = Get-ActivePlan
            if ($old -eq $planId) { return }
            if (-not $old) { throw 'Could not read the current power plan, so nothing was changed.' }
            if ($isNew) { $backup[$id] = [pscustomobject]@{ Value = $old }; Save-Backup $backup }
            # e9a42b02... is the hidden Ultimate Performance template that ships with Windows
            & powercfg.exe /duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61 $planId | Out-Null
            & powercfg.exe /changename $planId 'NewRig Ultimate Performance' | Out-Null
            & powercfg.exe /setactive $planId | Out-Null
            if ((Get-ActivePlan) -ne $planId) {
                if ($isNew) { $backup.Remove($id); Save-Backup $backup }
                throw (L 'This PC does not support the Ultimate Performance plan.')
            }
        } else {
            $k = (Get-Hive 'HKLM').OpenSubKey('SYSTEM\CurrentControlSet\Control\Power')
            try { $old = $k.GetValue('HibernateEnabled', $k.GetValue('HibernateEnabledDefault', 1)) } finally { $k.Close() }
            if ($isNew) { $backup[$id] = [pscustomobject]@{ Value = [int]$old }; Save-Backup $backup }
            & powercfg.exe /hibernate off | Out-Null
            if ($LASTEXITCODE) { throw "powercfg $LASTEXITCODE" }
        }
    }
    function Restore-PowerEntry($r, $old) {
        if ($r.Name -eq 'UltimatePlan') {
            # Leave it alone if you picked another plan in the meantime
            if ((Get-ActivePlan) -eq $planId) {
                & powercfg.exe /setactive $old | Out-Null
                # The old plan may be gone: fall back to Balanced
                if ((Get-ActivePlan) -eq $planId) { & powercfg.exe /setactive 381b4222-f694-41f0-9685-ff5bb260df2e | Out-Null }
            }
            & powercfg.exe /delete $planId | Out-Null
        } elseif ($old -eq 1) {
            & powercfg.exe /hibernate on | Out-Null
            if ($LASTEXITCODE) { throw "powercfg $LASTEXITCODE" }
        }
    }

    function Save-State($r, $backup) {
        $id = Get-EntryId $r
        if (-not $backup.ContainsKey($id)) {
            # Keep the state from before the first change
            $b = @{ KeyExisted = $false; ValueExisted = $false; Type = $null; Value = $null }
            $k = (Get-Hive $r.Hive).OpenSubKey($r.Path)
            if ($k) {
                $b.KeyExisted = $true
                if ($k.GetValueNames() -contains $r.Name) {
                    $b.ValueExisted = $true
                    $b.Type = [string]$k.GetValueKind($r.Name)
                    $b.Value = $k.GetValue($r.Name, $null, 'DoNotExpandEnvironmentNames')
                }
                $k.Close()
            }
            $backup[$id] = [pscustomobject]$b
            Save-Backup $backup
        }
    }
    function Set-Entry($r, $backup) {
        if ($r.Hive -eq 'Power') { Set-PowerEntry $r $backup; return }
        Save-State $r $backup
        $k = (Get-Hive $r.Hive).CreateSubKey($r.Path)
        try {
            if ($r.Type -eq 'Setting') { $k.SetValue($r.Name, (Merge-Setting $k.GetValue($r.Name, '') $r.Value), [Microsoft.Win32.RegistryValueKind]::String) }
            else { $k.SetValue($r.Name, $r.Value, [Microsoft.Win32.RegistryValueKind]$r.Type) }
        } finally { $k.Close() }
    }
    function Test-Entry($r) {
        if ($r.Hive -eq 'Power') {
            if ($r.Name -eq 'UltimatePlan') { return (Get-ActivePlan) -eq $planId }
            $k = (Get-Hive 'HKLM').OpenSubKey('SYSTEM\CurrentControlSet\Control\Power')
            try { return $k.GetValue('HibernateEnabled', 1) -eq 0 } finally { $k.Close() }
        }
        $k = (Get-Hive $r.Hive).OpenSubKey($r.Path)
        if (-not $k) { return $false }
        $v = $k.GetValue($r.Name, $null); $k.Close()
        if ($r.Type -eq 'Setting') { return "$v".Split(';') -contains $r.Value }
        ($null -ne $v) -and ([string]$v -eq [string]$r.Value)
    }
    # For tweaks that were already on before NewRig: gives the entry the normal Windows value
    function Reset-Entry($r, $backup) {
        if ($r.Hive -eq 'Power') {
            if ($r.Name -eq 'UltimatePlan') { Restore-PowerEntry $r '381b4222-f694-41f0-9685-ff5bb260df2e' } else { Restore-PowerEntry $r 1 }
            return
        }
        if ($null -ne $r.Default) {
            Set-Entry ([pscustomobject]@{ Hive = $r.Hive; Path = $r.Path; Name = $r.Name; Type = $r.Type; Value = $r.Default }) $backup
            # You turned it off yourself, so "Undo all" must not turn it back on
            $backup.Remove((Get-EntryId $r)); Save-Backup $backup
            return
        }
        $root = Get-Hive $r.Hive
        $k = $root.OpenSubKey($r.Path, $true)
        if (-not $k) { return }
        $k.DeleteValue($r.Name, $false)
        $empty = ($k.ValueCount -eq 0 -and $k.SubKeyCount -eq 0)
        $k.Close()
        if ($empty) { $root.DeleteSubKey($r.Path, $false) }
    }
    function Restore-Entry($r, $backup) {
        $id = Get-EntryId $r
        if (-not $backup.ContainsKey($id)) { return $false }
        $b = $backup[$id]
        if ($r.Hive -eq 'Power') {
            Restore-PowerEntry $r $b.Value
            $backup.Remove($id); Save-Backup $backup
            return $true
        }
        $root = Get-Hive $r.Hive
        if ($b.ValueExisted) {
            $value = $b.Value
            # JSON turns every number and list into a generic type: restore the original one
            switch ($b.Type) {
                'DWord' { $value = [int]$value }
                'QWord' { $value = [long]$value }
                'Binary' { $value = [byte[]]@($value) }
                'MultiString' { $value = [string[]]@($value) }
            }
            $k = $root.CreateSubKey($r.Path)
            try { $k.SetValue($r.Name, $value, [Microsoft.Win32.RegistryValueKind]$b.Type) } finally { $k.Close() }
        } else {
            $k = $root.OpenSubKey($r.Path, $true)
            if ($k) {
                $k.DeleteValue($r.Name, $false)
                $empty = ($k.ValueCount -eq 0 -and $k.SubKeyCount -eq 0)
                $k.Close()
                # Remove the key if we created it and it is now empty
                if (-not $b.KeyExisted -and $empty) { $root.DeleteSubKey($r.Path, $false) }
            }
        }
        $backup.Remove($id)
        Save-Backup $backup
        $true
    }
    # The taskbar and folder windows read these values only when File Explorer starts
    $explorerValues = 'HideFileExt', 'Hidden', 'AppsUseLightTheme', 'SystemUsesLightTheme', 'EnableTransparency', 'TaskbarAl',
        'AllowNewsAndInterests', 'TaskbarEndTask', 'SearchboxTaskbarMode', 'ShowTaskViewButton', 'IsBatteryPercentageEnabled', 'DisableSearchBoxSuggestions'
    function Get-ExplorerHint($entries) {
        if (-not @($entries | Where-Object { $_.Name -in $explorerValues -or $_.Path -like 'Software\Classes\CLSID\*' }).Count) { return '' }
        $Sync.Explorer = $true
        ' ' + (L 'Restart File Explorer to see the changes.')
    }
    # Windows only reads these values at sign-in, so hand them to the running session too
    function Sync-Session($entries) {
        $paths = @($entries | ForEach-Object { $_.Path })
        $sticky = $paths -contains 'Control Panel\Accessibility\StickyKeys'
        $mouse = $paths -contains 'Control Panel\Mouse'
        $menu = @($entries | Where-Object { $_.Name -eq 'MenuShowDelay' }).Count -gt 0
        if (-not ($sticky -or $mouse -or $menu)) { return }
        try {
            if (-not ('NewRig.Session' -as [type])) {
                Add-Type -Namespace NewRig -Name Session -MemberDefinition @"
[StructLayout(LayoutKind.Sequential)]
public struct StickyKeys { public uint Size; public uint Flags; }
[DllImport("user32.dll", EntryPoint = "SystemParametersInfoW", SetLastError = true)]
public static extern bool Sticky(uint action, uint param, ref StickyKeys value, uint flags);
[DllImport("user32.dll", EntryPoint = "SystemParametersInfoW", SetLastError = true)]
public static extern bool Mouse(uint action, uint param, [In, Out] int[] value, uint flags);
[DllImport("user32.dll", EntryPoint = "SystemParametersInfoW", SetLastError = true)]
public static extern bool SetNumber(uint action, uint param, IntPtr value, uint flags);
[DllImport("user32.dll", EntryPoint = "SystemParametersInfoW", SetLastError = true)]
public static extern bool GetNumber(uint action, uint param, ref uint value, uint flags);
"@
            }
            function Read-Number($path, $name, $default) {
                $k = (Get-Hive 'HKCU').OpenSubKey($path)
                if (-not $k) { return $default }
                try { [int]$k.GetValue($name, $default) } finally { $k.Close() }
            }
            # Sets a value, then asks Windows what is really in use. Three tries.
            function Confirm-Setting($set, $get, $wanted) {
                foreach ($try in 1..3) {
                    & $set
                    if ("$(& $get)" -eq "$wanted") { return $true }
                    Start-Sleep -Milliseconds 300
                }
                $false
            }
            # Flag 3 = save and tell open programs, 2 = only tell them
            $ok = $true
            if ($sticky) {
                $flags = Read-Number 'Control Panel\Accessibility\StickyKeys' 'Flags' 510
                $ok = (Confirm-Setting {
                    $value = New-Object NewRig.Session+StickyKeys
                    $value.Size = 8; $value.Flags = $flags
                    [void][NewRig.Session]::Sticky(0x3B, 8, [ref]$value, 2)
                } {
                    $value = New-Object NewRig.Session+StickyKeys
                    $value.Size = 8
                    [void][NewRig.Session]::Sticky(0x3A, 8, [ref]$value, 0)
                    $value.Flags -band 4   # 4 = the 5x Shift shortcut
                } ($flags -band 4)) -and $ok
            }
            if ($mouse) {
                $path = 'Control Panel\Mouse'
                $speed = [int[]]@((Read-Number $path 'MouseThreshold1' 6), (Read-Number $path 'MouseThreshold2' 10), (Read-Number $path 'MouseSpeed' 1))
                $ok = (Confirm-Setting { [void][NewRig.Session]::Mouse(0x04, 0, $speed, 3) } {
                    $now = New-Object 'int[]' 3
                    [void][NewRig.Session]::Mouse(0x03, 0, $now, 0)
                    "$now"
                } "$speed") -and $ok
            }
            if ($menu) {
                $delay = Read-Number 'Control Panel\Desktop' 'MenuShowDelay' 400
                $ok = (Confirm-Setting { [void][NewRig.Session]::SetNumber(0x6B, $delay, [IntPtr]::Zero, 2) } {
                    $now = [uint32]0
                    [void][NewRig.Session]::GetNumber(0x6A, 0, [ref]$now, 0)
                    $now
                } $delay) -and $ok
            }
            if (-not $ok) { throw 'SystemParametersInfo failed' }
        } catch { Log (L 'Saved, but Windows needs you to sign out and back in to finish.') }
    }
    # Some apps are installed for one user only, and winget refuses to touch those as administrator.
    # A one-time scheduled task runs the given script with normal rights and returns its $code.
    function Invoke-AsUser($script) {
        $id = 'NewRig-' + [Guid]::NewGuid()
        $file = Join-Path $env:TEMP "$id.txt"
        $command = "`$code = 1; try { $script } finally { Set-Content -LiteralPath '$($file.Replace("'", "''"))' -Value `$code }"
        $encoded = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($command))
        try {
            $action = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument "-NoProfile -WindowStyle Hidden -EncodedCommand $encoded"
            $principal = New-ScheduledTaskPrincipal -UserId ([Security.Principal.WindowsIdentity]::GetCurrent().Name) -LogonType Interactive -RunLevel Limited
            $settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Hours 1)
            [void](Register-ScheduledTask -TaskName $id -Action $action -Principal $principal -Settings $settings)
            Start-ScheduledTask -TaskName $id
            $idle = 0
            # Ten idle seconds without a result means the task could not run
            while (-not (Test-Path -LiteralPath $file) -and $idle -lt 20) {
                Start-Sleep -Milliseconds 500
                if ((Get-ScheduledTask -TaskName $id).State -eq 'Running') { $idle = 0 } else { $idle++ }
            }
            Start-Sleep -Milliseconds 200
            if (Test-Path -LiteralPath $file) { [int](Get-Content -LiteralPath $file -TotalCount 1) }
        } finally {
            Unregister-ScheduledTask -TaskName $id -Confirm:$false -ErrorAction SilentlyContinue
            Remove-Item -LiteralPath $file -Force -ErrorAction SilentlyContinue
        }
    }
    function Join-Arguments($arguments) { @($arguments | ForEach-Object { "'" + $_.Replace("'", "''") + "'" }) -join ' ' }
    function Invoke-WingetAsUser($arguments) { Invoke-AsUser "& winget $(Join-Arguments $arguments) | Out-Null; `$code = `$LASTEXITCODE" }
    # winget checks the file hash, then the official installer runs with normal rights
    function Install-Downloaded($app) {
        $a = Join-Arguments 'download', '--id', $app.Id, '--exact', '--source', 'winget', '--accept-package-agreements', '--accept-source-agreements', '--disable-interactivity'
        Invoke-AsUser @"
`$folder = Join-Path `$env:TEMP ('NewRig-' + [Guid]::NewGuid())
& winget $a --download-directory `$folder | Out-Null
`$code = `$LASTEXITCODE
if (`$code -eq 0) {
    `$setup = Get-ChildItem -LiteralPath `$folder -Filter *.exe | Select-Object -First 1
    `$process = Start-Process -FilePath `$setup.FullName -PassThru
    # Without this line Windows PowerShell can lose the exit code
    `$null = `$process.Handle
    `$process.WaitForExit()
    `$code = `$process.ExitCode
}
Remove-Item -LiteralPath `$folder -Recurse -Force -ErrorAction SilentlyContinue
"@
    }
    # These apps are not known to winget afterwards, so use the uninstaller they registered
    function Uninstall-Downloaded($app) {
        $entry = Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*' -ErrorAction SilentlyContinue |
            Where-Object { ($_.DisplayName -eq $app.Name -or $_.DisplayName -like "$($app.Name) Player*") -and $_.UninstallString } | Select-Object -First 1
        if (-not $entry) { return -1978335212 }
        $line = Join-Arguments (, $entry.UninstallString)
        Invoke-AsUser "`$process = Start-Process cmd.exe -ArgumentList ('/c `"' + $line + '`"') -WindowStyle Hidden -PassThru; `$null = `$process.Handle; `$process.WaitForExit(); `$code = `$process.ExitCode"
    }
    # True for codes that mean the connection failed, for example a timeout, a reset or a server error
    function Test-NetworkError($code) { ('{0:X8}' -f [int]$code) -match '^(80072[EF]|801901F|8A150008)' }
    function Update-Shortcut($app, $remove) {
        $link = Join-Path ([Environment]::GetFolderPath('Programs')) "$($app.Name).lnk"
        if ($remove) { Remove-Item -LiteralPath $link -Force -ErrorAction SilentlyContinue; return }
        $target = Get-ChildItem (Join-Path $env:LOCALAPPDATA "Microsoft\WinGet\Packages\$($app.Id)_*") -Recurse -Filter "$($app.Exe).exe" -ErrorAction SilentlyContinue | Select-Object -First 1
        if (-not $target) { return }
        $shortcut = (New-Object -ComObject WScript.Shell).CreateShortcut($link)
        $shortcut.TargetPath = $target.FullName; $shortcut.WorkingDirectory = $target.DirectoryName
        $shortcut.Save()
    }
    # 0x8A15007D and 0x8A150056: not allowed as administrator
    $needsUser = -1978335107, -1978335146
    # Known winget codes in plain words
    $reasons = @{
        -1978334975 = 'The app is running. Close it and try again.'
        -1978334973 = 'The app is running. Close it and try again.'
        -1978334974 = 'Another installation is in progress. Try again when it is done.'
        -1978334971 = 'Not enough free disk space.'
        -1978334969 = 'No internet connection.'
        -1978334966 = 'Restart your PC and try again.'
        -1978334964 = 'The installation was cancelled.'
        -1978335107 = 'This app only works without administrator rights. Install or remove it from its own site or Windows Settings.'
        -1978335146 = 'This app only works without administrator rights. Install or remove it from its own site or Windows Settings.'
        -1978335215 = 'The download is newer than the winget list, so winget blocked it. Get it from the official site or try again in a few days.'
    }
    function Test-Winget {
        if (Get-Command winget -ErrorAction SilentlyContinue) { return $true }
        Log (L 'ERROR: winget not found. Install "App Installer" from the Microsoft Store and try again.')
        $false
    }

    try {
        $succeeded = 0; $failed = 0; $i = 0; $changed = @(); $failedBefore = 0
        $Sync.Completed = New-Object Collections.ArrayList
        $list = @($Job.Items)
        switch ($Job.Type) {
            { $_ -in 'Install', 'Uninstall' } {
                if (-not (Test-Winget)) { break }
                foreach ($p in $list) {
                    $Sync.Item = $p.Name
                    if ($Job.Type -eq 'Install') {
                        $Sync.Status = (L 'Installing {0}') -f $p.Name
                        Log ((L 'Installing: {0}') -f $p.Name)
                        $a = @('install', '--id', $p.Id, '--exact', '--source', $p.Source, '--silent',
                               '--accept-package-agreements', '--accept-source-agreements', '--disable-interactivity')
                    } else {
                        $Sync.Status = (L 'Uninstalling {0}') -f $p.Name
                        Log ((L 'Uninstalling: {0}') -f $p.Name)
                        $a = @('uninstall', '--id', $p.Id, '--exact', '--silent',
                               '--accept-source-agreements', '--disable-interactivity')
                    }
                    foreach ($try in 1..3) {
                        if ($try -gt 1) { Log ((L '  Connection problem. Trying again ({0} / 3)...') -f $try); Start-Sleep -Seconds 3 }
                        if ($p.RunSetup) {
                            $code = if ($Job.Type -eq 'Install') { Install-Downloaded $p } else { Uninstall-Downloaded $p }
                            if ($null -eq $code) { $code = -1978335107 }
                        } else {
                            & winget @a | Out-Null
                            $code = $LASTEXITCODE
                            if ($code -in $needsUser) {
                                Log (L '  Trying again without administrator rights...')
                                try {
                                    $second = Invoke-WingetAsUser $a
                                    if ($null -ne $second) { $code = $second }
                                } catch { Log "  $($_.Exception.Message)" }
                            }
                        }
                        if (-not (Test-NetworkError $code)) { break }
                    }
                    if ($p.Exe -and $code -in 0, -1978335189, -1978335135) {
                        try { Update-Shortcut $p ($Job.Type -eq 'Uninstall') } catch { }
                    }
                    if ($code -eq 0) { $succeeded++; Log (L '  Done.') }
                    elseif ($Job.Type -eq 'Install' -and $code -in -1978335189, -1978335135, -1978334963, -1978334962) { $succeeded++; Log (L '  Already installed and up to date.') }
                    elseif ($Job.Type -eq 'Uninstall' -and $code -eq -1978335212) { Log (L '  This app is not installed.') }
                    elseif ($code -in 3010, -1978334967) { $succeeded++; Log (L '  Done. Restart your PC to finish.') }
                    elseif ($reasons.ContainsKey($code)) { $failed++; Log ((L '  FAILED. {0}') -f (L $reasons[$code])) }
                    elseif (Test-NetworkError $code) { $failed++; Log ((L '  FAILED. {0}') -f (L 'The download did not get through. The site may be down or blocked on your network.')) }
                    else { $failed++; Log ((L '  FAILED. winget code: 0x{0:X8}') -f $code) }
                    if ($failed -eq $failedBefore) { [void]$Sync.Completed.Add($list[$i].Name) }; $failedBefore = $failed
                    $i++; $Sync.Progress = 100 * $i / $list.Count
                }
                Log ((L 'Finished: {0} succeeded, {1} failed.') -f $succeeded, $failed)
            }
            'Apply' {
                if ($Job.RestorePoint) {
                    $Sync.Status = L 'Creating restore point'
                    Log (L 'Creating restore point...')
                    try {
                        Checkpoint-Computer -Description 'NewRig' -RestorePointType MODIFY_SETTINGS -WarningVariable warning -WarningAction SilentlyContinue
                        if ($warning) { Log (L '  No new point created: Windows already made one in the last 24 hours.') }
                        else { Log (L '  Done.') }
                    } catch { Log (L '  Could not create one (System Protection may be off). Your old settings are still backed up separately.') }
                }
                $backup = Read-Backup
                foreach ($t in $list) {
                    $Sync.Status = L $t.Name
                    try { foreach ($r in $t.Entries) { Set-Entry $r $backup }; $succeeded++; $changed += $t.Entries; Log ((L 'Applied: {0}') -f (L $t.Name)) }
                    catch { $failed++; Log ((L 'FAILED: {0} - {1}') -f (L $t.Name), $_.Exception.Message) }
                    if ($failed -eq $failedBefore) { [void]$Sync.Completed.Add($list[$i].Name) }; $failedBefore = $failed
                    $i++; $Sync.Progress = 100 * $i / $list.Count
                }
                Sync-Session @($list | ForEach-Object { $_.Entries })
                Log (((L 'Finished: {0} applied, {1} failed.') -f $succeeded, $failed) + (Get-ExplorerHint $changed))
            }
            'Undo' {
                $backup = Read-Backup
                foreach ($t in $list) {
                    $Sync.Status = L $t.Name
                    try {
                        $n = 0
                        # Reverse order, so a key we created empties last and gets removed
                        for ($j = @($t.Entries).Count - 1; $j -ge 0; $j--) { if (Restore-Entry @($t.Entries)[$j] $backup) { $n++ } }
                        if (-not @($t.Entries | Where-Object { -not (Test-Entry $_) }).Count) {
                            # Still on, so it was on before NewRig. Undo should turn it off anyway.
                            if (@($t.Entries | Where-Object { $_.Default -eq 'Keep' }).Count) {
                                Log ((L 'Skipped: {0} (it was already like this before NewRig, change it in Windows Settings)') -f (L $t.Name))
                            } else {
                                foreach ($r in $t.Entries) { Reset-Entry $r $backup }
                                $succeeded++; $changed += $t.Entries
                                Log ((L 'Back to the Windows default: {0} (it was already on before NewRig)') -f (L $t.Name))
                            }
                        }
                        elseif ($n) { $succeeded++; $changed += $t.Entries; Log ((L 'Undone: {0}') -f (L $t.Name)) }
                        else { Log ((L 'Skipped: {0} (it is not on)') -f (L $t.Name)) }
                    } catch { $failed++; Log ((L 'FAILED: {0} - {1}') -f (L $t.Name), $_.Exception.Message) }
                    if ($failed -eq $failedBefore) { [void]$Sync.Completed.Add($list[$i].Name) }; $failedBefore = $failed
                    $i++; $Sync.Progress = 100 * $i / $list.Count
                }
                Sync-Session @($list | ForEach-Object { $_.Entries })
                Log (((L 'Finished: {0} undone, {1} failed.') -f $succeeded, $failed) + (Get-ExplorerHint $changed))
            }
            'Update' {
                if (-not (Test-Winget)) { break }
                $Sync.Status = L 'Updating apps'
                Log (L 'Updating installed apps. This can take a while...')
                $a = 'upgrade', '--all', '--silent', '--accept-package-agreements', '--accept-source-agreements', '--disable-interactivity'
                & winget @a | Out-Null
                $code = $LASTEXITCODE
                if ($code -notin 0, -1978335189) {
                    # Apps installed for one user only can be left over: give them a turn too
                    try { $second = Invoke-WingetAsUser $a; if ($null -ne $second) { $code = $second } } catch { }
                }
                if ($code -in 0, -1978335189) { Log (L 'Update finished.') }
                else { Log ((L 'Update finished, but some apps could not be updated. winget code: 0x{0:X8}') -f $code) }
            }
            'Clean' {
                $Sync.Status = L 'Cleaning temporary files'
                $cutoff = (Get-Date).AddDays(-1); $bytes = 0; $count = 0
                $folders = New-Object 'Collections.Generic.Queue[string]'
                foreach ($d in $env:TEMP, (Join-Path $env:WINDIR 'Temp')) { $folders.Enqueue($d) }
                while ($folders.Count) {
                    foreach ($f in @(Get-ChildItem -LiteralPath $folders.Dequeue() -Force -ErrorAction SilentlyContinue)) {
                        # Never follow links: they can lead to files outside the temporary folders
                        if ($f.Attributes -band [IO.FileAttributes]::ReparsePoint) { continue }
                        if ($f.PSIsContainer) { $folders.Enqueue($f.FullName); continue }
                        if ($f.LastWriteTime -ge $cutoff) { continue }
                        $size = $f.Length
                        try { Remove-Item -LiteralPath $f.FullName -Force; $bytes += $size; $count++ } catch { }
                    }
                }
                Log ((L '{0} files deleted, {1:N1} MB freed. Files in use were skipped.') -f $count, ($bytes / 1MB))
            }
            'UndoAll' {
                $backup = Read-Backup
                $entries = @(foreach ($id in @($backup.Keys)) {
                    $part = $id -split '\|', 3
                    [pscustomobject]@{ Hive = $part[0]; Path = $part[1]; Name = $part[2] }
                })
                if (-not $entries.Count) { Log (L 'Nothing to undo. NewRig has not changed any settings.'); break }
                foreach ($r in $entries) {
                    try { [void](Restore-Entry $r $backup); $succeeded++; $changed += $r }
                    catch { $failed++; Log ((L 'FAILED: {0} - {1}') -f $r.Name, $_.Exception.Message) }
                    $i++; $Sync.Progress = 100 * $i / $entries.Count
                }
                Sync-Session $entries
                Log (((L 'All settings restored: {0} values, {1} failed.') -f $succeeded, $failed) + (Get-ExplorerHint $changed))
            }
            'Remove' {
                foreach ($p in $list) {
                    $Sync.Item = $p.Name; $Sync.Status = (L 'Removing {0}') -f $p.Name
                    try {
                        $found = @(Get-AppxPackage -Name $p.Package)
                        if ($found.Count) { $found | Remove-AppxPackage; $succeeded++; Log ((L 'Removed: {0}') -f $p.Name) }
                        else { Log ((L 'Not installed: {0}') -f $p.Name) }
                    } catch { $failed++; Log ((L 'FAILED: {0} - {1}') -f $p.Name, $_.Exception.Message) }
                    if ($failed -eq $failedBefore) { [void]$Sync.Completed.Add($list[$i].Name) }; $failedBefore = $failed
                    $i++; $Sync.Progress = 100 * $i / $list.Count
                }
                Log ((L 'Finished: {0} removed, {1} failed.') -f $succeeded, $failed)
            }
            'SetDns' {
                $cards = @(Get-NetAdapter -Physical | Where-Object { $_.Status -eq 'Up' })
                if (-not $cards.Count) { Log (L 'No active network connection found.'); break }
                foreach ($c in $cards) {
                    if ($list[0].Servers) { Set-DnsClientServerAddress -InterfaceIndex $c.ifIndex -ServerAddresses $list[0].Servers }
                    else { Set-DnsClientServerAddress -InterfaceIndex $c.ifIndex -ResetServerAddresses }
                }
                Clear-DnsClientCache
                Log ((L 'DNS set to: {0}') -f (L $list[0].Name))
            }
            'RestorePoint' {
                $Sync.Status = L 'Creating restore point'
                Checkpoint-Computer -Description 'NewRig' -RestorePointType MODIFY_SETTINGS -WarningVariable warning -WarningAction SilentlyContinue
                if ($warning) { Log (L '  No new point created: Windows already made one in the last 24 hours.') } else { Log (L 'Restore point created.') }
            }
            'Dns' { Clear-DnsClientCache; Log (L 'DNS cache cleared.') }
            'Sfc' {
                $Sync.Status = L 'Scanning system files'
                Log (L 'Scanning system files. This can take 10-20 minutes...')
                & sfc.exe /scannow | Out-Null
                Log ((L 'Scan finished (exit code {0}). Details: C:\Windows\Logs\CBS\CBS.log') -f $LASTEXITCODE)
            }
            'Explorer' {
                Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
                Start-Sleep -Seconds 2
                if (-not (Get-Process explorer -ErrorAction SilentlyContinue)) { Start-Process explorer.exe }
                Log (L 'File Explorer restarted.')
            }
        }
    } catch { Log ((L 'ERROR: {0}') -f $_.Exception.Message) }
    finally { $Sync.Done = $true }
}

# ==================== INTERFACE ====================
[xml]$Xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="NewRig" Width="1190" Height="780" MinWidth="900" MinHeight="560"
        WindowStartupLocation="CenterScreen" Background="#101214" Foreground="#F2F3F5"
        FontFamily="Segoe UI" FontSize="14">
  <Window.Resources>
    <Style TargetType="Button">
      <Setter Property="Foreground" Value="#F2F3F5"/>
      <Setter Property="Background" Value="#24282E"/>
      <Setter Property="Padding" Value="16,8"/>
      <Setter Property="Margin" Value="0,0,8,0"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="b" Background="{TemplateBinding Background}" CornerRadius="5" Padding="{TemplateBinding Padding}" BorderThickness="1" BorderBrush="Transparent">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="Opacity" Value="0.85"/></Trigger>
              <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="b" Property="BorderBrush" Value="#F2F3F5"/></Trigger>
              <Trigger Property="IsEnabled" Value="False"><Setter TargetName="b" Property="Opacity" Value="0.4"/></Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style x:Key="Primary" TargetType="Button" BasedOn="{StaticResource {x:Type Button}}">
      <Setter Property="Background" Value="#8EC7F2"/>
      <Setter Property="Foreground" Value="#101214"/>
      <Setter Property="FontWeight" Value="SemiBold"/>
    </Style>
    <Style TargetType="CheckBox">
      <Setter Property="Foreground" Value="#F2F3F5"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="CheckBox">
            <DockPanel Background="Transparent">
              <Border x:Name="box" DockPanel.Dock="Left" Width="18" Height="18" Margin="0,1,8,0" VerticalAlignment="Top" CornerRadius="4" BorderThickness="1" BorderBrush="#5A616C" Background="#181B1F">
                <Path x:Name="tick" Data="M 3.5,8 L 7,11.5 L 12.5,4.5" Stroke="#101214" StrokeThickness="2" Visibility="Collapsed"/>
              </Border>
              <ContentPresenter VerticalAlignment="Top"/>
            </DockPanel>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="box" Property="BorderBrush" Value="#8EC7F2"/></Trigger>
              <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="box" Property="BorderBrush" Value="#F2F3F5"/></Trigger>
              <Trigger Property="IsChecked" Value="True">
                <Setter TargetName="box" Property="Background" Value="#8EC7F2"/>
                <Setter TargetName="box" Property="BorderBrush" Value="#8EC7F2"/>
                <Setter TargetName="tick" Property="Visibility" Value="Visible"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style TargetType="TabItem">
      <Setter Property="Foreground" Value="#A3A9B3"/>
      <Setter Property="FontSize" Value="15"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="TabItem">
            <Border x:Name="b" Background="Transparent" Padding="4,8" Margin="0,0,24,0" BorderThickness="0,0,0,2" BorderBrush="Transparent" Cursor="Hand">
              <ContentPresenter ContentSource="Header"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsSelected" Value="True">
                <Setter TargetName="b" Property="BorderBrush" Value="#8EC7F2"/>
                <Setter Property="Foreground" Value="#FFFFFF"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style x:Key="Card" TargetType="CheckBox">
      <Setter Property="Foreground" Value="#F2F3F5"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Width" Value="214"/>
      <Setter Property="Margin" Value="0,0,8,8"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="CheckBox">
            <Border x:Name="card" Background="#181B1F" BorderBrush="#2B2F35" BorderThickness="1" CornerRadius="8" Padding="12,11">
              <ContentPresenter VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="card" Property="BorderBrush" Value="#5A616C"/></Trigger>
              <Trigger Property="IsChecked" Value="True">
                <Setter TargetName="card" Property="BorderBrush" Value="#8EC7F2"/>
                <Setter TargetName="card" Property="Background" Value="#1B2A37"/>
              </Trigger>
              <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="card" Property="BorderBrush" Value="#F2F3F5"/></Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style TargetType="ScrollBar">
      <Setter Property="Width" Value="10"/>
      <Setter Property="MinWidth" Value="10"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="ScrollBar">
            <Track x:Name="PART_Track" IsDirectionReversed="True">
              <Track.Thumb>
                <Thumb>
                  <Thumb.Template>
                    <ControlTemplate TargetType="Thumb">
                      <Border Background="#3A4048" CornerRadius="3" Margin="2,0"/>
                    </ControlTemplate>
                  </Thumb.Template>
                </Thumb>
              </Track.Thumb>
            </Track>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
  </Window.Resources>
  <Grid Margin="20,12,20,16">
    <Grid.RowDefinitions>
      <RowDefinition Height="*"/>
      <RowDefinition Height="Auto"/>
      <RowDefinition Height="Auto"/>
    </Grid.RowDefinitions>
    <TabControl x:Name="Pages" Background="Transparent" BorderThickness="0" Padding="0">
      <TabItem x:Name="TabApps" Header="Apps">
        <DockPanel Margin="0,14,0,0">
          <Border DockPanel.Dock="Left" Width="210" Margin="0,0,16,0" Padding="14" CornerRadius="8" Background="#181B1F" BorderBrush="#2B2F35" BorderThickness="1">
            <ScrollViewer VerticalScrollBarVisibility="Auto">
              <StackPanel>
                <TextBlock x:Name="CountLabel" FontSize="15" FontWeight="SemiBold" Margin="0,0,0,10"/>
                <Button x:Name="BtnInstall" Style="{StaticResource Primary}" Content="Install selected" Margin="0,0,0,8"/>
                <Button x:Name="BtnUninstall" Content="Uninstall selected" Margin="0,0,0,8"/>
                <Button x:Name="BtnClear" Content="Clear selection" Margin="0,0,0,8"/>
                <Button x:Name="BtnUpdate" Content="Update installed apps" Padding="8,8" Margin="0,0,0,20"/>
                <DockPanel Margin="0,0,0,10">
                  <Path DockPanel.Dock="Left" Data="M 0,4 L 3.5,7.5 L 10,0" Stroke="#8EC7F2" StrokeThickness="2" Margin="0,5,7,0" VerticalAlignment="Top"/>
                  <CheckBox x:Name="ChkInstalled" DockPanel.Dock="Right" VerticalAlignment="Center" Margin="8,0,0,0"/>
                  <TextBlock x:Name="InstalledLabel" Text="Installed on this PC" Foreground="#A3A9B3" FontSize="12" TextWrapping="Wrap"/>
                </DockPanel>
                <DockPanel>
                  <Ellipse Width="8" Height="8" Fill="#6FC98F" DockPanel.Dock="Left" Margin="1,5,8,0" VerticalAlignment="Top"/>
                  <TextBlock x:Name="LegendLabel" Text="Open source: anyone can read the code" Foreground="#A3A9B3" FontSize="12" TextWrapping="Wrap"/>
                </DockPanel>
              </StackPanel>
            </ScrollViewer>
          </Border>
          <DockPanel DockPanel.Dock="Top" Margin="0,0,0,10">
            <TextBlock x:Name="SearchLabel" Text="Search:" VerticalAlignment="Center" Margin="0,0,8,0"/>
            <TextBox x:Name="SearchBox" Padding="8,7" Margin="0,0,8,0" Background="#181B1F" Foreground="#F2F3F5" CaretBrush="#F2F3F5" BorderBrush="#2B2F35"/>
          </DockPanel>
          <WrapPanel x:Name="CategoryPanel" DockPanel.Dock="Top" Margin="0,0,0,6"/>
          <ScrollViewer x:Name="AppScroll" VerticalScrollBarVisibility="Auto"><StackPanel x:Name="AppPanel"/></ScrollViewer>
        </DockPanel>
      </TabItem>
      <TabItem x:Name="TabTweaks" Header="Tweaks">
        <DockPanel Margin="0,12,0,0">
          <DockPanel DockPanel.Dock="Top" Margin="0,0,0,8">
            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal">
              <Button x:Name="BtnRecommended" Content="Select recommended"/>
              <Button x:Name="BtnClearTweaks" Content="Clear selection"/>
              <Button x:Name="BtnApply" Style="{StaticResource Primary}" Content="Apply selected"/>
              <Button x:Name="BtnUndo" Content="Undo selected" Margin="0"/>
            </StackPanel>
            <CheckBox x:Name="ChkRestore" VerticalAlignment="Center" IsChecked="True" Content="Create a restore point first"/>
          </DockPanel>
          <WrapPanel x:Name="RiskLegend" DockPanel.Dock="Top" Margin="0,6,0,2"/>
          <ScrollViewer VerticalScrollBarVisibility="Auto"><StackPanel x:Name="TweakPanel"/></ScrollViewer>
        </DockPanel>
      </TabItem>
      <TabItem x:Name="TabBuiltIn" Header="Windows apps">
        <DockPanel Margin="0,12,0,0">
          <DockPanel DockPanel.Dock="Top" Margin="0,0,0,8">
            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" VerticalAlignment="Center">
              <Button x:Name="BtnClearBuiltIn" Content="Clear selection"/>
              <Button x:Name="BtnRemove" Style="{StaticResource Primary}" Content="Remove selected" Margin="0"/>
            </StackPanel>
            <TextBlock x:Name="BuiltInNote" Text="Apps that come with Windows. A check mark means it is on this PC. You can get them back from the Microsoft Store." Foreground="#A3A9B3" VerticalAlignment="Center" TextWrapping="Wrap" Margin="0,0,16,0"/>
          </DockPanel>
          <ScrollViewer x:Name="BuiltInScroll" VerticalScrollBarVisibility="Auto"><WrapPanel x:Name="BuiltInPanel" Margin="0,8,0,0"/></ScrollViewer>
        </DockPanel>
      </TabItem>
      <TabItem x:Name="TabTools" Header="Tools">
        <ScrollViewer VerticalScrollBarVisibility="Auto"><StackPanel Margin="0,16,0,0" HorizontalAlignment="Left" Width="340">
          <Button x:Name="BtnClean" Content="Clean temporary files" Margin="0,0,0,8"/>
          <Button x:Name="BtnDns" Content="Clear DNS cache" Margin="0,0,0,8"/>
          <Button x:Name="BtnSfc" Content="Scan and repair system files" Margin="0,0,0,8"/>
          <Button x:Name="BtnExplorer" Content="Restart File Explorer" Margin="0,0,0,8"/>
          <Button x:Name="BtnUndoAll" Content="Undo all tweaks" Margin="0,0,0,8"/>
          <Button x:Name="BtnRestorePoint" Content="Create a restore point" Margin="0,0,0,8"/>
          <TextBlock x:Name="DnsLabel" Text="DNS server" FontWeight="SemiBold" Margin="0,12,0,8"/>
          <Button x:Name="BtnDnsCloudflare" Content="Cloudflare (1.1.1.1)" Margin="0,0,0,8"/>
          <Button x:Name="BtnDnsGoogle" Content="Google (8.8.8.8)" Margin="0,0,0,8"/>
          <Button x:Name="BtnDnsAuto" Content="Automatic (default)" Margin="0"/>
        </StackPanel></ScrollViewer>
      </TabItem>
    </TabControl>
    <Button x:Name="BtnLanguage" Content="TR" Padding="12,6" Margin="0" HorizontalAlignment="Right" VerticalAlignment="Top"/>
    <Border x:Name="ProgressCard" Grid.Row="1" Visibility="Collapsed" Margin="0,14,0,0" Padding="18,14" CornerRadius="8" Background="#181B1F" BorderBrush="#2B2F35" BorderThickness="1">
      <DockPanel>
        <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" VerticalAlignment="Center" Margin="20,0,0,0">
          <Button x:Name="ExplorerButton" Style="{StaticResource Primary}" Content="Restart File Explorer" Padding="14,7" Visibility="Collapsed"/>
          <Button x:Name="DetailsButton" Content="Details" Padding="14,7"/>
          <Button x:Name="CloseButton" Content="Close" Padding="14,7" Margin="0" Visibility="Collapsed"/>
        </StackPanel>
        <ContentControl x:Name="ProgressIcon" DockPanel.Dock="Left" VerticalAlignment="Center" Margin="0,0,16,0"/>
        <StackPanel VerticalAlignment="Center">
          <DockPanel Margin="0,0,0,8">
            <TextBlock x:Name="CountText" DockPanel.Dock="Right" FontSize="16" FontWeight="SemiBold" Foreground="#8EC7F2" Margin="16,0,0,0"/>
            <TextBlock x:Name="Status" FontSize="16" FontWeight="SemiBold" TextTrimming="CharacterEllipsis"/>
          </DockPanel>
          <ProgressBar x:Name="Bar" Height="8" Maximum="100" Background="#24282E" Foreground="#8EC7F2" BorderThickness="0"/>
        </StackPanel>
      </DockPanel>
    </Border>
    <TextBox x:Name="LogBox" Grid.Row="2" Visibility="Collapsed" Height="150" Margin="0,8,0,0" IsReadOnly="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto"
             Background="#0B0D0F" Foreground="#A3A9B3" BorderBrush="#24282E" FontFamily="Consolas" FontSize="12" Padding="8"/>
  </Grid>
</Window>
'@
$Window = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $Xaml))
$Window.Title = "NewRig $Version"
# Open large, but always inside the visible screen area
$screen = [Windows.SystemParameters]::WorkArea
$Window.Width = [Math]::Max($Window.MinWidth, [Math]::Min(1600, $screen.Width * 0.86))
$Window.Height = [Math]::Max($Window.MinHeight, [Math]::Min(1000, $screen.Height * 0.9))
$Window.TaskbarItemInfo = [Windows.Shell.TaskbarItemInfo]::new()
$ui = @{}
foreach ($n in $Xaml.SelectNodes('//*[@*[local-name()="Name"]]')) {
    $name = $n.GetAttribute('Name', 'http://schemas.microsoft.com/winfx/2006/xaml')
    if ($name) { $e = $Window.FindName($name); if ($e) { $ui[$name] = $e } }
}

$Sync = [hashtable]::Synchronized(@{
    Queue = New-Object 'System.Collections.Concurrent.ConcurrentQueue[string]'
    Progress = 0; Status = ''; Item = ''; Done = $true; Explorer = $false; Completed = @()
    BackupFile = Join-Path $env:LOCALAPPDATA 'NewRig\backup.json'
    Strings = @{}; Language = 'en'
})
$running = @{ PS = $null; Handle = $null; Type = ''; Total = 0; Item = ''; LastLine = ''; Since = $null }
$buttons = @($ui.Keys | Where-Object { $_ -like 'Btn*' } | ForEach-Object { $ui[$_] })
$brush = [Windows.Media.BrushConverter]::new()
$gray = $brush.ConvertFromString('#A3A9B3'); $green = $brush.ConvertFromString('#8EC7F2')

# Window icon, drawn here so the script needs no image file
try {
    $visual = [Windows.Media.DrawingVisual]::new()
    $canvas = $visual.RenderOpen()
    $canvas.DrawRoundedRectangle($brush.ConvertFromString('#181B1F'), $null, (New-Object Windows.Rect 0, 0, 64, 64), 14, 14)
    $canvas.DrawGeometry($brush.ConvertFromString('#F2F3F5'), $null, [Windows.Media.Geometry]::Parse('M 14,50 V 14 H 23.5 L 40.5,36.5 V 26.5 H 50 V 50 H 40.5 L 23.5,27.5 V 50 Z'))
    $canvas.DrawEllipse($brush.ConvertFromString('#8EC7F2'), $null, (New-Object Windows.Point 45.25, 17.5), 5, 5)
    $canvas.Close()
    $bitmap = New-Object Windows.Media.Imaging.RenderTargetBitmap 64, 64, 96, 96, ([Windows.Media.PixelFormats]::Pbgra32)
    $bitmap.Render($visual)
    $Window.Icon = $bitmap
} catch { }

# Language: English by default. Translations live in tr.json, loaded on first use.
function Read-DataFile($file) {
    $local = if ($PSScriptRoot) { Join-Path $PSScriptRoot $file }
    if ($local -and (Test-Path $local)) {
        $json = [IO.File]::ReadAllText($local, [Text.Encoding]::UTF8)
    } else {
        $client = New-Object Net.WebClient
        $client.Encoding = [Text.Encoding]::UTF8
        $json = $client.DownloadString(($ScriptUrl -replace '/win$', "/$file"))
    }
    ($json | ConvertFrom-Json).PSObject.Properties
}
function Import-Strings {
    if ($Sync.Strings.Count) { return $true }
    try {
        foreach ($p in Read-DataFile 'tr.json') { $Sync.Strings[$p.Name] = $p.Value }
        $true
    } catch { $false }
}
$languageFile = Join-Path $env:LOCALAPPDATA 'NewRig\lang.txt'
if ((Test-Path $languageFile) -and (Get-Content $languageFile -TotalCount 1) -eq 'tr' -and (Import-Strings)) { $Sync.Language = 'tr' }
function L($m) { if ($Sync.Language -ne 'en' -and $Sync.Strings.ContainsKey($m)) { $Sync.Strings[$m] } else { $m } }
$texts = [Collections.ArrayList]::new()
function Register-Text($element, $property) { [void]$texts.Add(@{ Element = $element; Property = $property; English = $element.$property }) }
foreach ($name in @($ui.Keys)) {
    if ($name -eq 'BtnLanguage') { continue }
    if ($name -like 'Btn*' -or $name -eq 'ChkRestore') { Register-Text $ui[$name] 'Content' }
    elseif ($name -like 'Tab*') { Register-Text $ui[$name] 'Header' }
}
Register-Text $ui.SearchLabel 'Text'
foreach ($name in 'DetailsButton', 'CloseButton', 'ExplorerButton') { Register-Text $ui[$name] 'Content' }
foreach ($name in 'LegendLabel', 'InstalledLabel', 'BuiltInNote', 'DnsLabel') { Register-Text $ui[$name] 'Text' }
function Update-Language {
    foreach ($m in $texts) { $m.Element.($m.Property) = L $m.English }
    $ui.BtnLanguage.Content = if ($Sync.Language -eq 'tr') { 'EN' } else { 'TR' }
    Update-Count
    Update-Tweaks
}

function New-Heading($text) {
    $t = [Windows.Controls.TextBlock]::new()
    $t.Text = $text; $t.FontWeight = 'SemiBold'; $t.FontSize = 16; $t.Margin = '0,12,0,6'
    Register-Text $t 'Text'
    $t
}
function Test-Tweak($t) {
    foreach ($r in $t.Entries) {
        if ($r.Hive -eq 'Power') {
            $path, $name, $value = if ($r.Name -eq 'UltimatePlan') { 'Power\User\PowerSchemes', 'ActivePowerScheme', '6e657772-6967-4000-8000-756c74696d61' }
            else { 'Power', 'HibernateEnabled', '0' }
            $k = [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey("SYSTEM\CurrentControlSet\Control\$path")
            if (-not $k) { return $false }
            $v = $k.GetValue($name, $null); $k.Close()
            if ($null -eq $v -or [string]$v -ne $value) { return $false }
            continue
        }
        $root = switch ($r.Hive) {
            'HKLM' { [Microsoft.Win32.Registry]::LocalMachine }
            'HKU' { [Microsoft.Win32.Registry]::Users }
            default { [Microsoft.Win32.Registry]::CurrentUser }
        }
        $k = $root.OpenSubKey($r.Path)
        if (-not $k) { return $false }
        $v = $k.GetValue($r.Name, $null); $k.Close()
        if ($r.Type -eq 'Setting') { if ("$v".Split(';') -notcontains $r.Value) { return $false } }
        elseif ($null -eq $v -or [string]$v -ne [string]$r.Value) { return $false }
    }
    $true
}

# App cards. Logos live in icons.json and load in the background, so the window opens sooner.
$icons = @{}
$iconSlots = [Collections.ArrayList]::new()
$iconLoad = @{ PS = $null; Handle = $null; Next = 0 }
$iconTimer = [Windows.Threading.DispatcherTimer]::new()
$iconTimer.Interval = [TimeSpan]::FromMilliseconds(15)
function New-IconSlot($name) {
    $slot = [Windows.Controls.ContentControl]::new()
    $slot.Width = 24; $slot.Height = 24; $slot.Tag = $name; $slot.Focusable = $false
    [void]$iconSlots.Add($slot)
    $slot
}
function Start-IconLoad {
    $iconLoad.PS = [PowerShell]::Create()
    [void]$iconLoad.PS.AddScript({
        param($path, $url)
        if ($path -and (Test-Path -LiteralPath $path)) { $json = [IO.File]::ReadAllText($path, [Text.Encoding]::UTF8) }
        else {
            $client = New-Object Net.WebClient
            $client.Encoding = [Text.Encoding]::UTF8
            $json = $client.DownloadString($url)
        }
        $found = @{}
        foreach ($p in ($json | ConvertFrom-Json).PSObject.Properties) { $found[$p.Name] = $p.Value }
        $found
    }.ToString()).AddArgument($(if ($PSScriptRoot) { Join-Path $PSScriptRoot 'icons.json' })).AddArgument(($ScriptUrl -replace '/win$', '/icons.json'))
    $iconLoad.Handle = $iconLoad.PS.BeginInvoke()
    $iconTimer.Start()
}
$iconTimer.Add_Tick({
    if ($iconLoad.PS) {
        if (-not $iconLoad.Handle.IsCompleted) { return }
        try {
            $found = @($iconLoad.PS.EndInvoke($iconLoad.Handle))[0]
            if (-not $found.Count) { throw 'empty' }
            foreach ($name in $found.Keys) { $icons[$name] = $found[$name] }
        } catch { Write-Console 'Could not load the logos. Showing letters instead.' 'Yellow' }
        $iconLoad.PS.Dispose(); $iconLoad.PS = $null
    }
    # A few at a time, so the window stays responsive
    foreach ($n in 1..12) {
        if ($iconLoad.Next -ge $iconSlots.Count) { $iconTimer.Stop(); return }
        $slot = $iconSlots[$iconLoad.Next]
        $slot.Content = New-Icon $slot.Tag
        $iconLoad.Next++
    }
})

function New-Icon($name) {
    if ($icons.ContainsKey($name)) {
        try {
            if ($icons[$name][0] -eq 'png') {
                $stream = [IO.MemoryStream]::new([Convert]::FromBase64String($icons[$name][1]))
                $picture = [Windows.Media.Imaging.BitmapImage]::new()
                $picture.BeginInit()
                $picture.CacheOption = 'OnLoad'
                $picture.StreamSource = $stream
                $picture.EndInit()
                $picture.Freeze()
                $image = [Windows.Controls.Image]::new()
                $image.Source = $picture; $image.Width = 24; $image.Height = 24
                [Windows.Media.RenderOptions]::SetBitmapScalingMode($image, 'HighQuality')
                return $image
            }
            $path = [Windows.Shapes.Path]::new()
            $path.Data = [Windows.Media.Geometry]::Parse($icons[$name][1])
            $path.Fill = $brush.ConvertFromString($icons[$name][0])
            $path.Width = 24; $path.Height = 24; $path.Stretch = 'Uniform'
            return $path
        } catch { }
    }
    $letter = [Windows.Controls.TextBlock]::new()
    $letter.Text = $name.Substring(0, 1).ToUpperInvariant()
    $letter.Width = 24; $letter.TextAlignment = 'Center'; $letter.FontWeight = 'Bold'; $letter.Foreground = $green
    $letter
}
$installed = @{}
$marks = @{}
function New-Card($app) {
    $row = [Windows.Controls.DockPanel]::new()
    $icon = New-IconSlot $app.Name
    $icon.Margin = '0,0,12,0'; $icon.VerticalAlignment = 'Center'
    [Windows.Controls.DockPanel]::SetDock($icon, 'Left')
    [void]$row.Children.Add($icon)
    if ($OpenSource -contains $app.Name) {
        $dot = [Windows.Shapes.Ellipse]::new()
        $dot.Width = 8; $dot.Height = 8; $dot.Fill = $brush.ConvertFromString('#6FC98F')
        $dot.Margin = '8,0,0,0'; $dot.VerticalAlignment = 'Center'
        [Windows.Controls.DockPanel]::SetDock($dot, 'Right')
        [void]$row.Children.Add($dot)
    }
    $mark = [Windows.Shapes.Path]::new()
    $mark.Data = [Windows.Media.Geometry]::Parse('M 0,4 L 3.5,7.5 L 10,0')
    $mark.Stroke = $brush.ConvertFromString('#8EC7F2'); $mark.StrokeThickness = 2
    $mark.Margin = '8,0,0,0'; $mark.VerticalAlignment = 'Center'; $mark.Visibility = 'Collapsed'
    [Windows.Controls.DockPanel]::SetDock($mark, 'Right')
    [void]$row.Children.Add($mark)
    $marks[$app.Id] = $mark
    $label = [Windows.Controls.TextBlock]::new()
    $label.Text = $app.Name; $label.FontWeight = 'SemiBold'; $label.TextTrimming = 'CharacterEllipsis'; $label.VerticalAlignment = 'Center'
    [void]$row.Children.Add($label)
    $card = [Windows.Controls.CheckBox]::new()
    $card.Style = $Window.FindResource('Card')
    $card.Content = $row; $card.Tag = $app; $card.ToolTip = "$($app.Name) ($($app.Id))"
    $card
}

$view = @{ Category = 'All'; Installed = $false }
$chips = [Collections.ArrayList]::new()
function Update-Filter {
    $q = $ui.SearchBox.Text.Trim()
    foreach ($group in $groups) {
        $n = 0
        $inCategory = $q -or $view.Category -eq 'All' -or $view.Category -eq $group.Tag
        foreach ($c in $group.Children[1].Children) {
            $hidden = $view.Installed -and -not $installed.ContainsKey($c.Tag.Id)
            $match = $inCategory -and (-not $hidden) -and ((-not $q) -or $c.Tag.Name.IndexOf($q, [StringComparison]::OrdinalIgnoreCase) -ge 0)
            $c.Visibility = if ($match) { $n++; 'Visible' } else { 'Collapsed' }
        }
        $group.Visibility = if ($n) { 'Visible' } else { 'Collapsed' }
    }
    # Programs outside our list, only while the "Installed" box is ticked
    $n = 0
    foreach ($c in $otherPanel.Children) {
        $match = (-not $q) -or $c.Tag.IndexOf($q, [StringComparison]::OrdinalIgnoreCase) -ge 0
        $c.Visibility = if ($match) { $n++; 'Visible' } else { 'Collapsed' }
    }
    $otherGroup.Visibility = if ($n -and $view.Installed -and ($q -or $view.Category -eq 'All')) { 'Visible' } else { 'Collapsed' }
    foreach ($chip in $chips) {
        $on = (-not $q) -and $chip.Tag -eq $view.Category
        $chip.Background = $brush.ConvertFromString($(if ($on) { '#8EC7F2' } else { '#24282E' }))
        $chip.Foreground = $brush.ConvertFromString($(if ($on) { '#101214' } else { '#F2F3F5' }))
    }
}
function Add-Chip($category) {
    $chip = [Windows.Controls.Button]::new()
    $chip.Content = $category; $chip.Tag = $category; $chip.Padding = '11,5'; $chip.Margin = '0,0,6,6'; $chip.FontSize = 13
    Register-Text $chip 'Content'
    $chip.Add_Click({
        $view.Category = $this.Tag
        $ui.SearchBox.Text = ''
        Update-Filter
        $ui.AppScroll.ScrollToTop()
    })
    [void]$ui.CategoryPanel.Children.Add($chip); [void]$chips.Add($chip)
}

$appBoxes = [Collections.ArrayList]::new()
$builtInBoxes = [Collections.ArrayList]::new()
$groups = [Collections.ArrayList]::new()
Add-Chip 'All'
foreach ($category in @($Apps | ForEach-Object { $_.Category } | Select-Object -Unique)) {
    $group = [Windows.Controls.StackPanel]::new()
    $group.Tag = $category
    $wrap = [Windows.Controls.WrapPanel]::new()
    [void]$group.Children.Add((New-Heading $category)); [void]$group.Children.Add($wrap)
    foreach ($app in @($Apps | Where-Object { $_.Category -eq $category })) {
        $card = New-Card $app
        [void]$wrap.Children.Add($card); [void]$appBoxes.Add($card)
    }
    [void]$ui.AppPanel.Children.Add($group); [void]$groups.Add($group)
    Add-Chip $category
}
$otherGroup = [Windows.Controls.StackPanel]::new()
$otherPanel = [Windows.Controls.WrapPanel]::new()
[void]$otherGroup.Children.Add((New-Heading 'Other programs on this PC')); [void]$otherGroup.Children.Add($otherPanel)
[void]$ui.AppPanel.Children.Add($otherGroup)
function New-OtherCard($name) {
    $row = [Windows.Controls.DockPanel]::new()
    $icon = New-Icon $name
    $icon.Margin = '0,0,12,0'; $icon.VerticalAlignment = 'Center'
    [Windows.Controls.DockPanel]::SetDock($icon, 'Left')
    [void]$row.Children.Add($icon)
    $label = [Windows.Controls.TextBlock]::new()
    $label.Text = $name; $label.TextTrimming = 'CharacterEllipsis'; $label.VerticalAlignment = 'Center'
    [void]$row.Children.Add($label)
    $border = [Windows.Controls.Border]::new()
    $border.Width = 214; $border.Margin = '0,0,8,8'; $border.Padding = '12,11'; $border.CornerRadius = 8; $border.BorderThickness = 1
    $border.Background = $brush.ConvertFromString('#14171A'); $border.BorderBrush = $brush.ConvertFromString('#2B2F35')
    $border.Child = $row; $border.Tag = $name; $border.ToolTip = $name
    $border
}
# Stretch the cards so every row fills the window
function Set-CardWidth($cards, $space) {
    if ($space -lt 230) { return }
    $width = [Math]::Floor($space / [Math]::Floor($space / 222)) - 8
    foreach ($c in $cards) { $c.Width = $width }
}
function Update-CardWidth {
    Set-CardWidth $appBoxes ($ui.AppScroll.ActualWidth - 14)
    Set-CardWidth $otherPanel.Children ($ui.AppScroll.ActualWidth - 14)
}
$ui.AppScroll.Add_SizeChanged({ Update-CardWidth })
$ui.BuiltInScroll.Add_SizeChanged({ Set-CardWidth $builtInBoxes ($ui.BuiltInScroll.ActualWidth - 14) })
$ui.ChkInstalled.Add_Click({
    $view.Installed = [bool]$ui.ChkInstalled.IsChecked
    Update-Filter
    $ui.AppScroll.ScrollToTop()
})
function Update-Count { $ui.CountLabel.Text = (L '{0} selected') -f @($appBoxes | Where-Object { $_.IsChecked }).Count }
foreach ($c in $appBoxes) { $c.Add_Checked({ Update-Count }); $c.Add_Unchecked({ Update-Count }) }
Update-Filter

# Installed apps: ask winget in the background and put a check mark on their cards
$scan = @{ PS = $null; Handle = $null; Again = $false }
$scanTimer = [Windows.Threading.DispatcherTimer]::new()
$scanTimer.Interval = [TimeSpan]::FromMilliseconds(300)
function Start-Scan {
    # Something changed while a check was running: check once more afterwards
    if ($scan.PS) { $scan.Again = $true; return }
    $scan.PS = [PowerShell]::Create()
    [void]$scan.PS.AddScript({
        $file = Join-Path $env:TEMP ('newrig-' + [Guid]::NewGuid() + '.json')
        $ids = @()
        try {
            & winget export --output $file --accept-source-agreements --disable-interactivity | Out-Null
            $json = [IO.File]::ReadAllText($file) | ConvertFrom-Json
            $ids = @(foreach ($source in $json.Sources) { foreach ($package in $source.Packages) { $package.PackageIdentifier } })
        } catch { } finally { Remove-Item -LiteralPath $file -Force -ErrorAction SilentlyContinue }
        # The same list that Windows shows under "Installed apps"
        $names = @(Get-ItemProperty -ErrorAction SilentlyContinue -Path @(
            'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'
            'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'
            'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*'
        ) | Where-Object { $_.DisplayName -and $_.SystemComponent -ne 1 -and -not $_.ParentKeyName } | ForEach-Object { ([string]$_.DisplayName).Trim() } | Sort-Object -Unique)
        $packages = @(try { Get-AppxPackage | ForEach-Object { $_.Name } } catch { })
        $user = try { (Get-CimInstance Win32_ComputerSystem -ErrorAction Stop).UserName } catch { }
        [pscustomobject]@{ Ids = $ids; Names = $names; Packages = $packages; User = $user }
    }.ToString())
    $scan.Handle = $scan.PS.BeginInvoke()
    Write-Console 'Checking which apps are installed...'
    $scanTimer.Start()
}
$scanTimer.Add_Tick({
    if (-not $scan.Handle.IsCompleted) { return }
    $scanTimer.Stop()
    try {
        $result = @($scan.PS.EndInvoke($scan.Handle))[0]
        $installed.Clear()
        if ($result.User -and $result.User -ne $identity.Identity.Name) {
            Write-Console "You are signed in as $($result.User), but NewRig runs as $($identity.Identity.Name). Personal tweaks will go to that account." 'Yellow'
        }
        foreach ($id in @($result.Ids) + @($result.Packages)) { if ($id) { $installed[[string]$id] = $true } }
        foreach ($app in @($Apps | Where-Object { $_.RunSetup })) {
            if (@($result.Names | Where-Object { $_ -like "$($app.Name) Player*" -or $_ -eq $app.Name }).Count) { $installed[$app.Id] = $true } else { $installed.Remove($app.Id) }
        }
        foreach ($id in $marks.Keys) { $marks[$id].Visibility = if ($installed.ContainsKey($id)) { 'Visible' } else { 'Collapsed' } }
        if (-not $result.Ids.Count) { Write-Console 'winget did not return a list, so check marks may be missing.' 'Yellow' }
        # Skip the ones that already have a card with a check mark
        $known = @($Apps | Where-Object { $installed.ContainsKey($_.Id) } | ForEach-Object { $_.Name -replace ' \(.*$', '' })
        $otherPanel.Children.Clear()
        foreach ($name in $result.Names) {
            if (@($known | Where-Object { $name -eq $_ -or $name.StartsWith("$_ ", [StringComparison]::OrdinalIgnoreCase) }).Count) { continue }
            [void]$otherPanel.Children.Add((New-OtherCard $name))
        }
        Update-CardWidth
        Update-Filter
        Write-Console "Installed: $(@($Apps | Where-Object { $installed.ContainsKey($_.Id) }).Count) from our list, $($otherPanel.Children.Count) others."
    } catch { Write-Console "Could not check installed apps: $($_.Exception.Message)" 'Yellow' }
    finally { $scan.PS.Dispose(); $scan.PS = $null }
    if ($scan.Again) { $scan.Again = $false; Start-Scan }
})

# Built-in app cards
foreach ($p in $BuiltIns) {
    $c = New-Card $p
    [void]$ui.BuiltInPanel.Children.Add($c); [void]$builtInBoxes.Add($c)
}

# Risk level as one to three bars
$riskColors = @{ 1 = '#6FC98F'; 2 = '#F0CF65'; 3 = '#F07A6A' }
$riskTexts = @{ 1 = 'Safe'; 2 = 'Has a side effect'; 3 = 'Can cost you something' }
function New-RiskBars($level) {
    $bars = [Windows.Controls.StackPanel]::new()
    $bars.Orientation = 'Horizontal'; $bars.VerticalAlignment = 'Top'; $bars.Margin = '0,3,12,0'
    foreach ($n in 1..3) {
        $bar = [Windows.Controls.Border]::new()
        $bar.Width = 4; $bar.Height = 4 + 4 * $n; $bar.CornerRadius = 1; $bar.Margin = '0,0,2,0'; $bar.VerticalAlignment = 'Bottom'
        $bar.Background = $brush.ConvertFromString($(if ($n -le $level) { $riskColors[$level] } else { '#363B43' }))
        [void]$bars.Children.Add($bar)
    }
    $bars
}
foreach ($level in 1..3) {
    [void]$ui.RiskLegend.Children.Add((New-RiskBars $level))
    $text = [Windows.Controls.TextBlock]::new()
    $text.Text = $riskTexts[$level]; $text.Foreground = $gray; $text.FontSize = 13; $text.Margin = '0,0,28,0'
    Register-Text $text 'Text'
    [void]$ui.RiskLegend.Children.Add($text)
}

# Tweak list
$tweakLabels = @{}
$tweakBoxes = [Collections.ArrayList]::new()
foreach ($g in ($Tweaks | Group-Object Category)) {
    [void]$ui.TweakPanel.Children.Add((New-Heading $g.Name))
    $wrap = [Windows.Controls.WrapPanel]::new()
    [void]$ui.TweakPanel.Children.Add($wrap)
    foreach ($t in $g.Group) {
        $c = [Windows.Controls.CheckBox]::new()
        $s = [Windows.Controls.StackPanel]::new()
        $a = [Windows.Controls.TextBlock]::new(); $a.Text = $t.Name
        $d = [Windows.Controls.TextBlock]::new(); $d.Text = $t.Description; $d.FontSize = 12; $d.Foreground = $gray; $d.TextWrapping = 'Wrap'
        Register-Text $d 'Text'
        [void]$s.Children.Add($a); [void]$s.Children.Add($d)
        if ($t.Note) {
            $n = [Windows.Controls.TextBlock]::new()
            $n.Text = $t.Note; $n.FontSize = 12; $n.TextWrapping = 'Wrap'
            $n.Foreground = $brush.ConvertFromString($(if ($t.Risk -eq 1) { '#A3A9B3' } else { $riskColors[$t.Risk] }))
            Register-Text $n 'Text'
            [void]$s.Children.Add($n)
        }
        $row = [Windows.Controls.DockPanel]::new()
        $bars = New-RiskBars $t.Risk
        [Windows.Controls.DockPanel]::SetDock($bars, 'Left')
        [void]$row.Children.Add($bars); [void]$row.Children.Add($s)
        $tweakLabels[$t.Name] = $a
        $c.Content = $row; $c.Tag = $t; $c.Width = 530; $c.Margin = '0,6,20,6'
        [void]$wrap.Children.Add($c); [void]$tweakBoxes.Add($c)
    }
}
function Update-Tweaks {
    foreach ($c in $tweakBoxes) {
        $a = $tweakLabels[$c.Tag.Name]
        if (Test-Tweak $c.Tag) { $a.Text = (L $c.Tag.Name) + (L '  (on)'); $a.Foreground = $green }
        else { $a.Text = L $c.Tag.Name; $a.ClearValue([Windows.Controls.TextBlock]::ForegroundProperty) }
    }
}
Update-Language
$ui.BtnLanguage.Add_Click({
    if ($Sync.Language -eq 'tr') { $Sync.Language = 'en' }
    elseif (Import-Strings) { $Sync.Language = 'tr' }
    else { Show-Info 'Could not download the translation. Check your connection and try again.'; return }
    Update-Language
    try {
        New-Item (Split-Path $languageFile) -ItemType Directory -Force | Out-Null
        Set-Content $languageFile $Sync.Language
    } catch { }
})

function Get-Selected($boxes) { @($boxes | Where-Object { $_.IsChecked } | ForEach-Object { $_.Tag }) }
function Confirm-Action($text) { [Windows.MessageBox]::Show($Window, $text, 'NewRig', 'YesNo', 'Question') -eq 'Yes' }
function Format-Names($items) {
    $names = @($items | ForEach-Object { $_.Name })
    if ($names.Count -gt 20) { ($names[0..19] -join "`n") + "`n+ " + ($names.Count - 20) } else { $names -join "`n" }
}
function Show-Info($text) { [void][Windows.MessageBox]::Show($Window, $text, 'NewRig', 'OK', 'Information') }

function Start-Work($type, $items = @()) {
    if (-not $Sync.Done) { return }
    $Sync.Done = $false; $Sync.Explorer = $false; $Sync.Completed = @(); $Sync.Progress = 0; $Sync.Item = ''; $Sync.Status = L 'Working'
    $running.Total = $items.Count; $running.Item = ''; $running.LastLine = ''; $running.Since = Get-Date
    foreach ($b in $buttons) { $b.IsEnabled = $false }
    $ui.ProgressIcon.Content = $null; $ui.CountText.Text = ''; $ui.Status.Text = $Sync.Status
    $ui.Bar.Value = 0; $ui.Bar.IsIndeterminate = ($items.Count -le 1)
    $ui.CloseButton.Visibility = 'Collapsed'; $ui.ExplorerButton.Visibility = 'Collapsed'; $ui.ProgressCard.Visibility = 'Visible'
    $Window.TaskbarItemInfo.ProgressValue = 0
    $Window.TaskbarItemInfo.ProgressState = if ($items.Count -le 1) { 'Indeterminate' } else { 'Normal' }
    $job = @{ Type = $type; Items = @($items); RestorePoint = [bool]$ui.ChkRestore.IsChecked }
    $ps = [PowerShell]::Create()
    [void]$ps.AddScript($Worker.ToString()).AddArgument($Sync).AddArgument($job)
    $running.PS = $ps
    $running.Type = $type
    $running.Handle = $ps.BeginInvoke()
    $timer.Start()
}

$timer = [Windows.Threading.DispatcherTimer]::new()
$timer.Interval = [TimeSpan]::FromMilliseconds(150)
$timer.Add_Tick({
    $done = $Sync.Done -or $running.Handle.IsCompleted
    $line = ''
    while ($Sync.Queue.TryDequeue([ref]$line)) {
        $ui.LogBox.AppendText($line + "`r`n"); $ui.LogBox.ScrollToEnd()
        Write-Console $line
        $running.LastLine = $line
    }
    $ui.Bar.Value = $Sync.Progress
    $Window.TaskbarItemInfo.ProgressValue = $Sync.Progress / 100
    if ($running.Total) {
        $finished = [Math]::Round($Sync.Progress * $running.Total / 100)
        $ui.CountText.Text = '{0} / {1}' -f [Math]::Min($finished + 1, $running.Total), $running.Total
    }
    if ($Sync.Item -and $Sync.Item -ne $running.Item) {
        $running.Item = $Sync.Item; $running.Since = Get-Date
        $icon = New-Icon $running.Item
        $icon.Width = 34; if ($icon -isnot [Windows.Controls.TextBlock]) { $icon.Height = 34 }
        $ui.ProgressIcon.Content = $icon
    }
    # The clock shows that a long download is still running
    $seconds = [int]((Get-Date) - $running.Since).TotalSeconds
    $ui.Status.Text = if ($seconds -ge 3) { '{0}   {1}:{2:00}' -f $Sync.Status, [Math]::Floor($seconds / 60), ($seconds % 60) } else { $Sync.Status }
    if ($done) {
        $timer.Stop()
        try { [void]$running.PS.EndInvoke($running.Handle) } catch { $ui.LogBox.AppendText("ERROR: $($_.Exception.Message)`r`n") }
        $running.PS.Dispose()
        $Sync.Done = $true
        # The last log line is the summary, for example "Finished: 20 succeeded, 1 failed."
        $ui.Bar.IsIndeterminate = $false; $ui.Bar.Value = 100
        $ui.Status.Text = $running.LastLine.Trim(); $ui.CountText.Text = ''; $ui.ProgressIcon.Content = $null
        $ui.CloseButton.Visibility = 'Visible'
        if ($Sync.Explorer) { $ui.ExplorerButton.Visibility = 'Visible' }
        $Window.TaskbarItemInfo.ProgressState = 'None'
        foreach ($b in $buttons) { $b.IsEnabled = $true }
        Update-Tweaks
        # Clear what worked. Failed ones stay selected, so you can try them again.
        $boxes = switch ($running.Type) {
            { $_ -in 'Install', 'Uninstall' } { $appBoxes }
            { $_ -in 'Apply', 'Undo' } { $tweakBoxes }
            'Remove' { $builtInBoxes }
        }
        foreach ($c in $boxes) { if ($c.IsChecked -and $Sync.Completed -contains $c.Tag.Name) { $c.IsChecked = $false } }
        if ($running.Type -in 'Install', 'Uninstall', 'Update', 'Remove') { Start-Scan }
    }
})

$ui.DetailsButton.Add_Click({
    $ui.LogBox.Visibility = if ($ui.LogBox.Visibility -eq 'Visible') { 'Collapsed' } else { 'Visible' }
    $ui.LogBox.ScrollToEnd()
})
$ui.ExplorerButton.Add_Click({ Start-Work 'Explorer' })
$ui.CloseButton.Add_Click({ $ui.ProgressCard.Visibility = 'Collapsed'; $ui.LogBox.Visibility = 'Collapsed' })
$ui.SearchBox.Add_TextChanged({ Update-Filter })
$ui.BtnClear.Add_Click({ foreach ($c in $appBoxes) { $c.IsChecked = $false } })
$ui.BtnClearTweaks.Add_Click({ foreach ($c in $tweakBoxes) { $c.IsChecked = $false } })
$ui.BtnClearBuiltIn.Add_Click({ foreach ($c in $builtInBoxes) { $c.IsChecked = $false } })
$ui.BtnInstall.Add_Click({
    $s = @(Get-Selected $appBoxes)
    if (-not $s.Count) { Show-Info (L 'Select at least one app first.'); return }
    if (Confirm-Action ((L 'These will be installed, and you accept their license terms:') + "`n`n" + (Format-Names $s) + "`n`n" + (L 'Continue?'))) { Start-Work 'Install' $s }
})
$ui.BtnUninstall.Add_Click({
    $s = @(Get-Selected $appBoxes)
    if (-not $s.Count) { Show-Info (L 'Select at least one app first.'); return }
    if (Confirm-Action ((L 'These will be removed from your PC:') + "`n`n" + (Format-Names $s) + "`n`n" + (L 'Are you sure?'))) { Start-Work 'Uninstall' $s }
})
$ui.BtnApply.Add_Click({
    $s = @(Get-Selected $tweakBoxes)
    if (-not $s.Count) { Show-Info (L 'Select at least one tweak first.'); return }
    $risky = @($s | Where-Object { $_.Risk -eq 3 })
    if ($risky.Count) {
        $lines = @($risky | ForEach-Object { (L $_.Name) + "`n" + (L $_.Note) }) -join "`n`n"
        if (-not (Confirm-Action ((L 'You picked risky tweaks:') + "`n`n" + $lines + "`n`n" + (L 'Apply them anyway?')))) { return }
    }
    Start-Work 'Apply' $s
})
$ui.BtnUndo.Add_Click({
    $s = @(Get-Selected $tweakBoxes)
    if (-not $s.Count) { Show-Info (L 'Select the tweaks you want to undo first.'); return }
    Start-Work 'Undo' $s
})
$ui.BtnRecommended.Add_Click({ foreach ($c in $tweakBoxes) { if ($RecommendedTweaks -contains $c.Tag.Name) { $c.IsChecked = $true } } })
$ui.BtnRemove.Add_Click({
    $s = @(Get-Selected $builtInBoxes)
    if (-not $s.Count) { Show-Info (L 'Select at least one app first.'); return }
    if (Confirm-Action ((L 'These will be removed from your PC:') + "`n`n" + (Format-Names $s) + "`n`n" + (L 'Are you sure?'))) { Start-Work 'Remove' $s }
})
$ui.BtnUndoAll.Add_Click({ if (Confirm-Action (L 'Every setting NewRig changed goes back to how it was. Continue?')) { Start-Work 'UndoAll' } })
$ui.BtnRestorePoint.Add_Click({ Start-Work 'RestorePoint' })
function Set-Dns($name, $servers) {
    if (Confirm-Action (L 'This replaces the DNS settings of your active connections. Continue?')) {
        Start-Work 'SetDns' @([pscustomobject]@{ Name = $name; Servers = $servers })
    }
}
$ui.BtnDnsCloudflare.Add_Click({ Set-Dns 'Cloudflare' @('1.1.1.1', '1.0.0.1', '2606:4700:4700::1111', '2606:4700:4700::1001') })
$ui.BtnDnsGoogle.Add_Click({ Set-Dns 'Google' @('8.8.8.8', '8.8.4.4', '2001:4860:4860::8888', '2001:4860:4860::8844') })
$ui.BtnDnsAuto.Add_Click({ Set-Dns 'Automatic' $null })
$ui.BtnUpdate.Add_Click({ if (Confirm-Action (L 'All installed apps that winget recognizes will be updated, and you accept their license terms. Continue?')) { Start-Work 'Update' } })
$ui.BtnClean.Add_Click({ if (Confirm-Action (L 'Temporary files older than 1 day will be permanently deleted. Continue?')) { Start-Work 'Clean' } })
$ui.BtnDns.Add_Click({ Start-Work 'Dns' })
$ui.BtnSfc.Add_Click({ Start-Work 'Sfc' })
$ui.BtnExplorer.Add_Click({ if (Confirm-Action (L 'Open folder windows will close. Continue?')) { Start-Work 'Explorer' } })
$Window.Add_Closing({
    if (-not $Sync.Done) { if (-not (Confirm-Action (L 'A job is still running. Close anyway?'))) { $_.Cancel = $true } }
})

Write-Console "Ready: $($Apps.Count) apps, $($Tweaks.Count) tweaks." 'Green'
# Title bar in the same color as the window. Colors are 0x00BBGGRR.
$Window.Add_SourceInitialized({
    try {
        Add-Type -Namespace NewRig -Name TitleBar -MemberDefinition @"
[DllImport("dwmapi.dll")]
public static extern int DwmSetWindowAttribute(IntPtr window, int attribute, ref int value, int size);
"@
        $handle = (New-Object Windows.Interop.WindowInteropHelper $Window).Handle
        $on = 1; $back = 0x141210; $text = 0xF5F3F2
        # 20 is dark mode, 19 is the same on older Windows 10. 35 and 36 only exist on Windows 11.
        if ([NewRig.TitleBar]::DwmSetWindowAttribute($handle, 20, [ref]$on, 4) -ne 0) {
            [void][NewRig.TitleBar]::DwmSetWindowAttribute($handle, 19, [ref]$on, 4)
        }
        [void][NewRig.TitleBar]::DwmSetWindowAttribute($handle, 35, [ref]$back, 4)
        [void][NewRig.TitleBar]::DwmSetWindowAttribute($handle, 36, [ref]$text, 4)
    } catch { }
})
$Window.Add_ContentRendered({ Start-IconLoad; Start-Scan })
[void]$Window.ShowDialog()
Write-Console 'NewRig closed.'
