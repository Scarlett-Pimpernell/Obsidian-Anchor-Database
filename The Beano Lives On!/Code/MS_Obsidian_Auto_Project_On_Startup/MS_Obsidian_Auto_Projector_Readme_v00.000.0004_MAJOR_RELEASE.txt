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
5. The first time you manually attempt to project to the device from the intended projecting computer, you will have to click a popup setting to share mouse and keyboard, from the projecting side, while logged in as a user... This will then remember the connection, and add the projection pair to the Wireless Display computer (projection receiver) allowed connections list, for automatic connection in the future...
6. Done!

…

Nota Benes 0001: You will need to set up your intended projector computer to automatically connect to your wireless network when it switches on... You can do this on the login screen... Also, please remember that the Wireless Display computer that you intend to display content on, must I think also at some point be connected to the same Wireless network, before launching await from the projection settings window in Windows 11...

Nota Bene 0002: You may need to unrestrict script execution on your particular intended projector computer.

Nota Bene 0003: You also may need to unblock both of the PowerShell scripts once deployed to your location of choice... Do this via right click --> properties.

Nota Bene 0004: Finally, you need to give log on as batch job rights to the user which you set up the scheduled task to run on, on the intended projector computer... This final setting is only available on I believe Windows Pro and Server families... Not Home edition, which is what most people are on... Shame... You could upgrade though, if you need the functionality... I suppose you could try auto login settings if there are any, and then just change the scheduled task to run directly after login instead... Be my guest... Give it a try... I've lost my stamina here for this one for now I'm afraid!!!

…

And one more thing... If currently being projected to, as the Wireless Display computer... you can interrupt and close a projection, by using the (Windows Key + P), pressed together at the same time (Windows key first I think, followed closely by P, while still holding down the windows key).

…

As for the the Windows Home restriction,  fear not, you can still manually project if you want to.... Just a bit clunky, compared to auto project on power on... ALSO, while I'm still typing in this document, I highly recommend that you use a good chat engine to guide you through the process... Just copy and paste in the readme, and upload the two PowerShell scripts... Ask it to guide you through the process... Should do the trick!