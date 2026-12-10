
#requires -Version 5.1

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string[]]$TargetDevices,
    [string]$DisplayMode,
    [int]$SearchTimeoutSeconds,
    [int]$ConnectionTimeoutSeconds,
    [int]$RetryDelaySeconds
)

$ErrorActionPreference = "Stop"

$LogFile = Join-Path $PSScriptRoot "Miracast-AutoConnect.log"

# --------------------------------------------------
# LOGGING
# --------------------------------------------------

function Write-Log {
    param(
        [string]$Message,
        [string]$Level = "INFO"
    )

    $line = "[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] [$Level] $Message"

    Write-Host $line
    Add-Content -Path $LogFile -Value $line
}

# --------------------------------------------------
# INITIALISE WINDOWS RUNTIME
# --------------------------------------------------

function Initialize-WinRT {

    Add-Type -AssemblyName System.Runtime.WindowsRuntime

    $null = [Windows.Devices.Enumeration.DeviceInformation,Windows.Devices.Enumeration,ContentType=WindowsRuntime]

    $null = [Windows.Devices.Enumeration.DeviceInformationCollection,Windows.Devices.Enumeration,ContentType=WindowsRuntime]

    $null = [Windows.UI.ViewManagement.ProjectionManager,Windows.UI.ViewManagement,ContentType=WindowsRuntime]

    $script:WinRT = [System.WindowsRuntimeSystemExtensions]

    $script:AsTaskGeneric = $script:WinRT.GetMethods() |
        Where-Object {
            $_.Name -eq "AsTask" -and
            $_.GetParameters().Count -eq 1 -and
            $_.GetParameters()[0].ParameterType.Name -eq "IAsyncOperation``1"
        } |
        Select-Object -First 1

    $script:AsTaskAction = $script:WinRT.GetMethods() |
        Where-Object {
            $_.Name -eq "AsTask" -and
            $_.GetParameters().Count -eq 1 -and
            $_.GetParameters()[0].ParameterType.Name -eq "IAsyncAction"
        } |
        Select-Object -First 1

    if (!$script:AsTaskGeneric -or !$script:AsTaskAction) {
        throw "Unable to initialise Windows Runtime asynchronous methods."
    }
}

# --------------------------------------------------
# ASYNC HELPERS
# --------------------------------------------------

function Wait-WinRTOperation {
    param($Operation, [Type]$ResultType)

    $task = $script:AsTaskGeneric.MakeGenericMethod(
        $ResultType
    ).Invoke($null, @($Operation))

    $task.GetAwaiter().GetResult()
}

function Wait-WinRTAction {
    param($Operation)

    $task = $script:AsTaskAction.Invoke(
        $null,
        @($Operation)
    )

    $task.GetAwaiter().GetResult()
}

# --------------------------------------------------
# DISCOVER MIRACAST RECEIVERS
# --------------------------------------------------

function Get-MiracastDevices {

    $selector = [Windows.UI.ViewManagement.ProjectionManager]::
        GetDeviceSelector()

    $operation = [Windows.Devices.Enumeration.DeviceInformation]::
        FindAllAsync($selector)

    Wait-WinRTOperation `
        $operation `
        ([Windows.Devices.Enumeration.DeviceInformationCollection])
}

# --------------------------------------------------
# CHECK MIRACAST SESSION
# --------------------------------------------------

function Test-MiracastSession {

    $session = Get-NetTCPConnection `
        -LocalPort 7236 `
        -State Established `
        -ErrorAction SilentlyContinue |
        Select-Object -First 1

    return ($null -ne $session)
}

# --------------------------------------------------
# DISCONNECT FAILED SESSION
# --------------------------------------------------

function Disconnect-Miracast {

    Write-Log "Cleaning up failed projection attempt."

    try {

        Start-Process `
            -FilePath "$env:WINDIR\System32\DisplaySwitch.exe" `
            -ArgumentList "/internal" `
            -Wait

        Start-Sleep -Seconds 3

        Write-Log "Projection cleanup requested."

    }
    catch {
        Write-Log "Cleanup error: $($_.Exception.Message)" "WARNING"
    }
}

# --------------------------------------------------
# DUPLICATE DISPLAY MODE
# --------------------------------------------------

function Set-DuplicateMode {

    Write-Log "Setting display mode to $DuplicateMode."

    Start-Process `
        -FilePath "$env:WINDIR\System32\DisplaySwitch.exe" `
        -ArgumentList "/$DuplicateMode" `
        -Wait

    Write-Log "Display mode request completed: $DuplicateMode."
}

# --------------------------------------------------
# CONNECT TO SPECIFIC RECEIVER
# --------------------------------------------------

function Connect-MiracastDevice {

    param(
        [string]$DeviceName
    )

    Write-Log "Searching for receiver: $DeviceName"

    $deadline = (Get-Date).AddSeconds($SearchTimeoutSeconds)

    $device = $null

    while ((Get-Date) -lt $deadline) {

        try {

            $devices = Get-MiracastDevices

            # Exact name match only
            $device = $devices |
                Where-Object {
                    $_.Name -eq $DeviceName
                } |
                Select-Object -First 1

            if ($device) {
                break
            }

        }
        catch {

            Write-Log "Discovery error: $($_.Exception.Message)" "WARNING"
        }

        Start-Sleep -Seconds 1
    }

    if (!$device) {

        Write-Log "Receiver not discovered: $DeviceName" "WARNING"

        return $false
    }

    Write-Log "Receiver discovered: $($device.Name)"

    # Request projection using Windows Runtime

    try {

        Write-Log "Requesting projection to $DeviceName"

        $operation = [Windows.UI.ViewManagement.ProjectionManager]::
            StartProjectingAsync(0, 0, $device)

        Wait-WinRTAction $operation

        Write-Log "Projection API request completed."

    }
    catch {

        Write-Log "Projection request returned: $($_.Exception.Message)" "WARNING"
    }

    # Wait for a Miracast session

    $deadline = (Get-Date).AddSeconds($ConnectionTimeoutSeconds)

    while ((Get-Date) -lt $deadline) {

        if (Test-MiracastSession) {

            Write-Log "Miracast session detected."

            Set-DuplicateMode

            return $true
        }

        Start-Sleep -Seconds 1
    }

    Write-Log "Connection not confirmed: $DeviceName" "WARNING"

    return $false
}

# --------------------------------------------------
# MAIN EXECUTION
# --------------------------------------------------

try {

    Write-Log "======================================"
    Write-Log "MIRACAST AUTO CONNECT STARTED"
    Write-Log "======================================"

    Initialize-WinRT

    # Clear an existing projection before starting
    if (Test-MiracastSession) {

        Write-Log "Existing Miracast session detected."

        Disconnect-Miracast
    }

    foreach ($target in $TargetDevices) {

        Write-Log "--------------------------------------"
        Write-Log "Attempting: $target"

        $connected = Connect-MiracastDevice `
            -DeviceName $target

        if ($connected) {

            Write-Log "SUCCESS: $target" "SUCCESS"

            Write-Log "Projection sequence completed."

            exit 0
        }

        Write-Log "FAILED: $target" "WARNING"

        Disconnect-Miracast

        Start-Sleep -Seconds $RetryDelaySeconds
    }

    Write-Log "All target devices exhausted." "ERROR"

    exit 1
}
catch {

    Write-Log "FATAL ERROR: $($_.Exception.Message)" "ERROR"

    exit 2
}
