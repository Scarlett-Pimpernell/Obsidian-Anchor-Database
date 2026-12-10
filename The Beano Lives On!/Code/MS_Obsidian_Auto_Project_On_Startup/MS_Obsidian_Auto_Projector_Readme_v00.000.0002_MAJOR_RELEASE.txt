Install Protocol Collateral - On the intended projecting computer (The one which will be sharing its video output and other resources with your Wireless Display computer)
1. Put the two files in the same folder location, on the local hard drive of the computer that you want to project from, ultimately to a wireless display (another computer within stable wireless connection distance).
2. Open up the file MS_Obsidian_Windows_Wireless_Display_Auto_Projection_v00.000.0004_MAJOR_RELEASE.ps1 that you have deployed, and amend the $TargetDevices parameter members appropriately to meet your needs... To find a Wireless Display's device name, use Windows Search with the prompt: About your PC … The Device Name should be displayed somewhere in that window, once you click on it... Just copy and past in, encapsulated with double quotes, while separating multiple device names with comma delimiters and new lines, all properly indented, as the example device names demonstrate.

Configure Task Scheduler - On the intended projecting computer (The one which will be sharing its video output and other resources with your Wireless Display computer)
1. Open Task Scheduler (Win + R → taskschd.msc).
2. Select Create Task.
3. Under the General tab:
   - Give the task a name.
   - Select Run whether user is logged on or not.
   - Optionally select Run with highest privileges.
   - Select the Windows user account under which the script should execute.
4. Under Triggers:
   - Select New.
   - Choose At startup if you want it to execute when Windows boots, regardless of whether anyone logs in.
   - Alternatively, choose At log on if you want it triggered by a login event, but executed in the background.
5. Under Actions:
   - Program/script:
     C:\Full_File_Path(whatever_it_is_in_your_case)\MS_Obsidian_Windows_Wireless_Display_Auto_Projection_v00.000.0004_MAJOR_RELEASE.ps1
   - Arguments:
     Are already in the files (and so no need to add them here separately...)
6. Click OK.
7. Windows will ask for the account password so it can store credentials for background execution.

Use Built In Windows 11 Home Wireless Display Functionality To Accept A Projection
1. Power down the intended projecting computer.
2. Install the necessary Wireless Display windows capability (I had to use the following PowerShell command, followed by a restart of my computer, in order to push through the Windows Update install: DISM /Online /Add-Capability /CapabilityName:App.WirelessDisplay.Connect~~~~0.0.1.0 {This should be done on the computer whose display you wish to accept a projection into, from the other powered down machine which will be projecting}).
3. Use Windows Search to find the Projection Settings window... Here, if it is installed properly, you will see setting like: 1. Launch the Wireless Display app to project to this PC; and 2. Ask to project to this PC; etc_... You want to click the first option (Launch...)… 
4. Now that you Wireless Display computer is actively listening for projection attempts, power on your intended projecting computer... It should automatically attempt to project to your Wireless Display.
5. The first time you attempt to project to the device from the intended projecting computer, you will have to click a popup setting to share mouse and keyboard, from the projecting side, while logged in as a user.
6. Done!