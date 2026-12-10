param(
    [string[]]$TargetDevices = @(
        "COMPUTER-AAAAA888",
        "SECOND_COMPUTER_PLACEHOLDER",
        "THIRD_COMPUTER_PLACEHOLDER"
        # ...and so on with more device names...
    ),

    [string]$DisplayMode = "Duplicate",

    [int]$SearchTimeoutSeconds = 15,

    [int]$ConnectionTimeoutSeconds = 30,

    [int]$RetryDelaySeconds = 3
)

Set-ExecutionPolicy -Scope Process Bypass



# Get the name of the computer running this script
$CurrentComputer = $env:COMPUTERNAME

Write-Host "Current computer: $CurrentComputer"

# Exclude the current computer from the target device list
$FilteredTargetDevices = @(
    $TargetDevices | Where-Object {
        $_ -ne $CurrentComputer
    }
)

Write-Host "Target devices after excluding local computer:"

$FilteredTargetDevices | ForEach-Object {
    Write-Host " - $_"
}

# Invoke the wireless display script
& "$PSScriptRoot\MS_Obsidian_Wireless_Display_Auto_Connect_v00.000.0003_MAJOR_RELEASE.ps1" `
    -TargetDevices $FilteredTargetDevices `
    -DisplayMode $DisplayMode `
    -SearchTimeoutSeconds $SearchTimeoutSeconds `
    -ConnectionTimeoutSeconds $ConnectionTimeoutSeconds `
    -RetryDelaySeconds $RetryDelaySeconds