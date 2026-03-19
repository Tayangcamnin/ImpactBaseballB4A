# Impact Baseball B4A
Repository for the B4A implementation of the Impact Baseball app.  This is intended to be used as the Early Adopter version of Impact Baseball.

## B4X / B4A
B4A (BASIC for Android) is the android target for the B4X project (See http://www.b4x.com).  B4A includes an IDE in which to write basic code and design associated user interfaces.  It also includes facilities to debug on android emulators as well as real android hardware.

## Software Development Tools Used
For this project the following dependencies were used.  Future version of these software packages will likely work but actual versions used provided.
- B4A from: https://www.b4x.com/b4a.html
  - (Using version 13.10 64 bit edition)
  - B4A installation instructions will have you get download and install:
    - JDK from oracle.com or from OpenJDK
      - (Using OpenJDK 19.0.2) 
    - Android SDK Commandline tools
      - Get the commandline tools linked to from the b4x site install instructions
        (Using https://dl.google.com/android/repository/commandlinetools-win-9123335_latest.zip)
    - Android Required resources from B4A
      - Get the required resources linked to from the b4x site install instructions
        (Using https://www.b4x.com/android/files/resources_7_24.zip)
- 7zip from https://www.7-zip.org/
  - (Using version 21.07 for x64)
 

Emulators (optional)
- BlueStacks App Player from: https://www.bluestacks.com/download.html
  - (Using version  5.21.215.1042 P64)

- LD Player from: [http://de.ldplayer.net](https://de.ldplayer.net/)
  - (Using version 9.0.71)

## Software Development Tool Setup and First Run
Follow these instructions to setup a build environment using an emulator or a physical android device.
1. Download and Install 7 Zip (7z.exe) to your development machine.
2. Make sure the directory where 7z.exe is installed to your drive is in your PATH environment variable
3. Install B4A via the instructions here: https://www.b4x.com/b4a.html including JDK and other required software
4. Clone this repository to your local machine with the git clone command
5. In Windows Explorer navigate to ImpactBaseball\B4A in the cloned repository and double click on ImpactBaseball.b4a to open the project
6. In B4A select from the B4A menu Tools->Configure Paths
7. In Configure Paths window set java.exe path, for me it was C:\Program Files\Java\jdk-1.8\bin\javac.exe
8. In Configure Paths window set the Android.jar path, for me it was: C:\android\platforms\android-33\android.jar
9. Copy the individual files from each of the following subdirectories in the repo to an empty directory like C:\Android\b4a_additional_libs
  - **Archiver** (https://www.b4x.com/android/forum/threads/lib-archiver.21688/)
  - **BCTextEngine** (https://www.b4x.com/android/forum/threads/b4x-bctextengine-bbcodeview-text-engine-bbcode-parser-rich-text-view.106207/#content)
  - **BCToast** (https://www.b4x.com/android/forum/threads/b4x-bctoast-cross-platform-custom-toast-message.111046/#content)
  - **BouncyCastle** (https://www.b4x.com/android/forum/threads/share-encrypted-data-with-b4a.35482/#content)
                 ( https://www.bouncycastle.org/)
  - **Dialogs4.01** (https://www.b4x.com/android/forum/threads/dialogs-library.6776/)
  - **ExoPlayer3** (not ExoPlayer2) (https://www.b4x.com/android/forum/threads/exoplayer-media3-video-player.158204/)
  - **ImpKeyLib** (https://github.com/Core-Impact-Software/ImpactKeyGen)
  - **Clipboard** (https://www.b4x.com/android/forum/threads/clipboard-library.7382/)
  - **xChart** (https://www.b4x.com/android/forum/threads/b4x-xui-xchart-class-and-b4xlib.91830/)
  - **ASSegmentedTab** (https://www.b4x.com/android/forum/threads/b4x-as-segmentedtab-custom-tab-width.157090/)
9. In Configure Paths window set the Additional Library path to point to the target directory from previous step (C:\Android\b4a_additional_libs in the example)
10. Save the paths set in above steps and close the Configure Paths window.
11. In B4A select the Project->Choose Icon from the IDE menu and select the file ImpactBaseball\B4A\CoreImpactLogo.png file.
12. In B4A make sure the following libraries are selected (checked) in the Libraries Manager Tab
  - AppCompat
  - Archiver
  - B4XCollections
  - B4XPages
  - BCTextEngine
  - BCToast
  - BLE2
  - ByteConverter
  - Camera2
  - Clipboard
  - Core
  - Dialogs
  - Encryption
  - ExoPlayer
  - ImpKeyLib
  - MediaChooser
  - Phone
  - RandomAccessFile
  - Reflection
  - RuntimePermissions
  - StringUtils
  - TabStripViewPage
  - XUI
  - XUI Views
  - xCharts
  - ASSegmentedTab
11. Setup one of BlueStacks App Player, LD App Player, B4A AVD Manager, Phsyical Android Device)
  - **For BlueStacks App Player Emulator**
    - Download and Install BlueStacks Android Emulator from https://www.bluestacks.com/download.html
    - Start the emulator from windows start menu or otherwise.
    - In the emulator click the Gear icon along the right hand side of the emulator window to open the settings screen
    - In the settings screen in the emulator click on Advanced for the Advanced settings
    - In the Advanced Settings click the toggle to enable Android Debug Bridge (ADB) and take note of the IP address and port number shown ![adb_ip](https://github.com/user-attachments/assets/f2d6c3bc-b84c-40be-91fa-945d9c25c4e7)

    - On Development machine open a command shell window in administrator mode
    - In the command shell change directory to the platform-tools directory that you previously unzipped. For me it was here: C:\android\platform-tools>
    - In the command shell connect adb to the emulator with the adb command `adb connect 127.0.0.1:5555`  If the IP address/Port number shown in the emulator was different, then use what was shown.
    - Back in the B4A IDE click the connect button in the Logs window.  (If you don't see the Logs window then open it from the Windows->Logs menu item.)
      
  - **LD Player Emulator**
    - Download and install LD Player Android Emulator from: [http://de.ldplayer.net](https://de.ldplayer.net/)
    - Start the emulator from windows start menu or otherwise.
    - Open Settings screen by clicking the Gear(right side of UI).
    - Click the "Other Settings" tab.
    - Select English from the Language dropdown and click the Save Settings button.
    - Restart the emulator if needed to see the English UI.
    - Click Gear->Other Settings again.
    - Click radio button to Enable Root Permissions.
    - Select Open Remote Connection from the ADB debugging drop down.
    - Click Save Settings button and restart the emulator.
    - From Administrator Command shell run in the platform-tools directory that was unzipped earlier run `adb devices` you should see **emulator-5554** as a device
    - In the B4A IDE click the Connect button in the Logs window.  You should see "Logger connected to emulator-5554"
	
  - **B4A AVD (Android Virtual Device) Manager**
	- In the B4A IDE, go to Tools->SDK Manager.
	- To the right of the top text bar, click the file icon to browse files.
	- Go to the file directory where you installed the Android SDK Commandline tools, and find sdkmanager.bat. Default location should be: commandlinetools\cmdline-tools\bin\sdkmanager.bat
	- You should see a bunch of System Images in a list down below in the SDK Manager now. Make sure all of the items are selected and click on Install Selected.
	- Now go back to the IDE, and go to Tools->Run AVD Manager.
	- On the top, you can now create a New AVD by selecting the screen size you want to test, and your preferred platform (You may have to wait a bit/refresh to see the platform).
	- Now, you can launch that AVD or any previously created ones in the Installed AVDs section by selecting "Start" on them.
      
  - **Physical Android Device**
    - Install the B4A Bridge app from the Google Play store on the device.
    - Run the B4A Bridge app on the device
    - In B4A Bridge app make sure enable FTP service is checked
    - In B4A Bridge app click the start button
    - Make note of the device IP address shown in the app
    - in B4A IDE menu select Tools->B4A Bridge->Connect->New IP  Enter the device's IP address noted above.
        
Now you should be ready to build and run the application in the emulator or the physical device by selecting Project->Compile and Run from the menu in the B4A IDE.  The app should build and automatically get installed in the emulator or device and then automatically run in the emulator or device

## Running the App in BlueStack Emulator After First Setup
After closing down the B4A IDE and the Emulator, to run the app in future session follow these steps:
- Open the project by navigating to ImpactBaseballB4A\B4A in the cloned repository and double click on ImpactBaseball.b4a file.
- Start BlueStacks App Player android emulator from the windows menu.
- From Administrator Command shell run `adb connect 127.0.0.1:5555` (use appropriate IP addr and port nubmer)
- In the B4A IDE click the Connect button in the Logger Window

At this point you should be able to compile and run as many times as needed until disconnected from the emulator.  Do this via: 
- In B4A select Project->Compile and Run from the menu.  It should install and run on emulator.

## Building a Release
The following steps should be taken to build the app for a release.
- In the B4A IDE menu select Project->Choose Icon and select the file ImpactBaseballB4A/B4A/CoreImpactLogo.png
- In the B4A IDE edit the AppConsts.bas file and modify the following consts to match the type of build you are creating:
  - APP_MAJOR_VERSION_NUM
  - APP_MINOR_VERSION_NUM
  - APP_PATCH_VERSION_NUM
  - APP_BUILD_TYPE
  - APP_BUILD_NUMBER (increment this to be unique for the release)
- In the B4A IDE edit the Starter.bas file and modify the following items in Service_Create subroutine
  - ImpLog.SetLogLevel(ImpLog.LOG_LEVEL_ERROR) should be uncommented
  - Other ImpLog.SetLogLevel calls should be deleted or commented out
- In B4A, make sure the following attributes are set in the Project Attributes region of the ImpactBaseball.B4A project file (The Main tab in the IDE):
  -	#ApplicationLabel: This can be any string to show up with the icon in the OS, probably shoule be: Impact Baseball
  -	#VersionCode: This as a positive integer that is used in the app store, new releases to store should increment this. For EA builds using: 1
  -	#VersionName: This can be any text to display for version in OS app settings.  For EA using: 1.0.0 EA
- In the B4A IDE make sure the build type is set to Release and NOT set to Debug
- The built app will be here: ImpactBaseballB4A\B4A\Objects\ImpactBaseball.apk

## Turning on Developer Options on a Physical Android Device
If running on a physical device without the B4A Bridge app you will need to turn on developer options by following these steps
- Open Settings
- Tap About phone or About device
- Tap Software information
- Tap Build number seven times
- Tap Settings -> Developer options
- Make sure the following settings are toggled on
  - Developer Options
  - USB Debugging  


## Developer Mode in the App
The app has a developer mode that is accessible by opening the about page via the menu and then clicking on the version at the bottom of the page 5 times.  After That is done a toast message will appeart telling the user they have turned developer mode on.  Once developer mode is on, a ... menu will appear on the title bar of the about page.  That menu will contain developer options such as save, restore, or clear the database or portions of the database.

## Further Documentation
See [the doc directory](doc/README.md) For futher documentatation







