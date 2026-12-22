# Перезапуск від імені адміністратора, якщо прав немає
$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()

if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Start-Process powershell.exe -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
    exit
}
# Скрипт
$apps = @(
    "Microsoft.WindowsFeedbackHub"       # Feedback Hub
    "Microsoft.BingSearch"               # Microsoft Bing
    "Microsoft.BingNews"                 # News
    "Microsoft.OutlookForWindows"        # Outlook (новий)
    "MicrosoftCorporationII.QuickAssist" # Quick Assist
    "Microsoft.GamingApp"                # Xbox
    "Microsoft.XboxGameOverlay"
    "Microsoft.XboxSpeechToTextOverlay"
    "Microsoft.Xbox.TCUI"                # Xbox Live
)

foreach ($app in $apps) {
    Write-Host "Видаляю $app"

    Get-AppxProvisionedPackage -Online |
        Where-Object DisplayName -eq $app |
        Remove-AppxProvisionedPackage -Online -AllUsers

    Get-AppxPackage -AllUsers -Name $app |
        Remove-AppxPackage -AllUsers
}

# Quick Assist у старіших збірках встановлений як компонент Windows
Get-WindowsCapability -Online -Name "App.Support.QuickAssist*" |
    Where-Object State -eq "Installed" |
    Remove-WindowsCapability -Online

# щоб новий Outlook не повернувся
Remove-Item "HKLM:\SOFTWARE\Microsoft\WindowsUpdate\Orchestrator\UScheduler_Oobe\OutlookUpdate" -Recurse -Force -ErrorAction SilentlyContinue

Read-Host "Готово. Натисніть Enter для виходу"