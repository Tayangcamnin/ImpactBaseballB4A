B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=12.8
@EndOfDesignText@
Sub Class_Globals
	Private Root As B4XView 'ignore
	Private xui As XUI 'ignore
	Private PairingStartTestButton As Button 'ignore
	Private MenuHelper As PageMenuHelper
	Private MENU_VIEW_APP_CALIBRATION As String = "View Calibration Map"
	Private MENU_READ_DEVICE_CALIBRATION As String = "Read Device Calibration"
	Private MENU_READ_DEVICE_TOP_AND_BOT_CALIBRATION As String = "Read Top And Bottom Dev Calib"
	Private MENU_CLEAR_DEVICE_All_CALIBRATION As String = "Clear All Device Calibration"
	Private MENU_CLEAR_DEVICE_1_CALIBRATION As String = "Clear Device 1 Calibration"
	Private MENU_CLEAR_DEVICE_2_CALIBRATION As String = "Clear Device 2 Calibration"
	Private MENU_APPLY_APP_CALIBRATION As String = "Apply Calibration Map"
	Private MENU_READ_DEVICE_FLAGS As String = "Read Device Flag Values"
	Private MENU_READ_DEVICE_UPLOAD_MODE As String = "Read Device Upload Mode"
	Private MENU_ENABLE_STREAMS As String = "Enable Streams"
	Private MENU_DISABLE_STREAMS As String = "Disable Streams"
	Private MENU_ENABLE_RAW_STREAMS As String = "Enable Raw Streams"
	Private MENU_DISABLE_RAW_STREAMS As String = "Disable Raw Streams"

	
	Private PairingLayoutMainPanel As Panel 'ignore
	Private PairingPagePersistentInstructionsLabel As Label 'ignore
	Private PairingInstructionsLabel As Label 'ignore
	Private PairingDeviceCustomListView As CustomListView 'ignore
	
	Private CheckDevicesTimer As Timer
	
	' The number of times we should auto retry if we get a disconnet
	' while connecting but before connected.
	Private AutoRetryCount As Int = 0
	Private Const NUM_AUTO_RETRIES As Int = 9
	
	Private PairingPageStatusLabel As Label
	Private PairingPageStatusEditText As EditText 'ignore
	
	' The states we are in during pairing.  The typical sequence is
	' Scanning for dev1 -> Showing devices for dev 1 -> Connecting dev 1 -> Connected dev 1 -> 
	' scanning for dev 2 -> showing devices for dev 2 -> connecting to dev 2 -> connected to dev 2
	Private PAIR_STATE_NONE As Int = 0
	Private PAIR_STATE_SCANNING_DEV_1 As Int = 1
	Private PAIR_STATE_SCANNING_DEV_2 As Int = 2
	Private PAIR_STATE_CONNECTING_DEV_1 As Int = 3
	Private PAIR_STATE_CONNECTING_DEV_2 As Int = 4
	Private PAIR_STATE_CONNECTED_DEV_1 As Int = 5
	Private PAIR_STATE_CONNECTED_DEV_2 As Int = 6
	Private PAIR_STATE_SHOWING_DEVICES_1 As Int = 7
	Private PAIR_STATE_SHOWING_DEVICES_2 As Int = 8
	
	Private CurPairState As Int = PAIR_STATE_NONE
	Private Const PAIR_STATE_NAME_ARR() As String = Array As String("None","Scanning for devices", "Scanning for devices", _
	    "Connecting to first Core device", "Connecting to second Core device", "Connected to first Core device", "Connected to second Core device", _
		"Showing Cores for 1st pairing", "Showing Cores for 2nd pairing")
	Private Const PAIR_STATE_INSTRUCTIONS_ARR() As String = Array As String( _
	    "Wait while scanning for Core devices", _
		"Wait while scanning for 1st Core device.", _
		"Wait while scanning for 2nd Core device.", _
		"Wait while connecting to your 1st Core device.", _
		"Wait while connecting to your 2nd Core device.", _
		"Successfully paired with 1 of 2 Cores." & CRLF & "Select 2nd Core when visible.", _
		"Successfully paired with 2 of 2 Cores." & CRLF & "Ready to Start Device Test.", _
		"Select 1st Core device for pairing", _
		"Select 2nd Core device for pairing" _
		)

	' number of ticks that have gone by with an empty device list
	Private NoDeviceCount As Int 
	Dim Const MAX_TICKS_WITH_NO_DEVICES As Int = 5	'Max number of ticks with no devices found before we go back to beginning
	
	' DateTime ticks, not timer ticks.  this is how long to continue retrying when no devices found to pair with
	Dim Const MAX_SEARCH_SECS As Long = 34
	Dim Const MAX_SEARCH_TICKS As Long = MAX_SEARCH_SECS * DateTime.TicksPerSecond
	
	' The time in DateTime ticks when the device list list was first found to be empty
	' if its 0 then there was never a time when no devices were found.
	Dim TicksAtFirstTry As Long = 0

	' These are IDs that are used during the pairing process which 
	' need to have the real values for different times than the DevXDisplayId
	Dim Dev1Id As String = ""
	Dim Dev2Id As String = ""


	' Info about core device 1.
	' Will be empty strings until recieve data from device
	Private Dev1HwVer As String = ""
	Private Dev1FwVer As String = ""
	Private Dev1BtVer As String = ""
	Private Dev1BatLevel As String = ""
	Private Dev1IsIn As String = ""
	Private Dev1Reported As Boolean = False 'Set to true after we've logged the above data so only log it once
	Private Dev1DisplayId As String = "" ' The device Id that is connecting or connected for dev1


	' Info about core device 1.
	' Will be empty strings until recieve data from device
	Private Dev2HwVer As String = ""
	Private Dev2FwVer As String = ""
	Private Dev2BtVer As String = ""
	Private Dev2BatLevel As String = ""
	Private Dev2IsIn As String = ""
	Private Dev2Reported As Boolean = False  'Set to true after we've logged the above data so only log it once
	Private Dev2DisplayId As String = "" ' The device Id that is connecting or connected for dev2

	' Any FW version other than this will generate a warning
	Private Const EXPECTED_FW_VER As String = "1.48"
	
	' Text to display in device list before device ID to refer to a core device
	Private Const CORE_DISPLAY_NAME As String = "Core Device"

	' Bitmaps for the core device in three states idle, connecting and connected.
	Private CoreImageIdle As Bitmap
	Private CoreImageConnecting As Bitmap
	Private CoreImageConnected As Bitmap


	Private Dev1B4XImageView As B4XImageView 'ignore
	Private Dev2B4XImageView As B4XImageView 'ignore
	
	Private Dev1StatusEditText As EditText 'ignore
	Private Dev2StatusEditText As EditText 'ignore
	
	Private Dev1DisconnectLabel As Label 'ignore
	Private Dev2DisconnectLabel As Label 'ignore
	Private Dev1BatLevelB4XImageView As B4XImageView 'ignore
	Private Dev2BatLevelB4XImageView As B4XImageView 'ignore
	
	' This is the app sensor calibration map as defined in CalibrationHelper.
	' keys are MuscleNameId strings and values are CalibSensorData in CI_CoreInterface
	' This app is populated and applied to sensors when devices are connected if 
	' the app settings indicate that they should be applied.  Also the calibration 
	' data may be adjusted by the AppVars.SettingsGetCalibMinMultiplier and 
	' AppVars.SettingsGetCalibMinMultiplier values prior to being applied
	Private AppSensorCalibMap As Map 
End Sub

'You can add more parameters here.
Public Sub Initialize As Object
	Return Me
End Sub

'This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	'load the layout to Root
	Root.LoadLayout(PageConsts.PAIRING_LAYOUT_NAME)
	
	' Set the page background color
	Root.Color = AppConsts.DEFAULT_PAGE_BG_RGB
	B4XPages.SetTitle(Me, PageConsts.PAIRING_PAGE_TITLE)
	
	' initialize it just in case it gets used before its supposed to
	' but it should always be set before used.
	AppSensorCalibMap.Initialize
	
	PairingLayoutMainPanel.Width = 100%x
	PairingLayoutMainPanel.Height = 100%y
	
	Dim ListWidth As Int = PairingLayoutMainPanel.Width * 0.75
	
	UiHelper.LimitAllChildViewWidths(PairingLayoutMainPanel, PairingLayoutMainPanel.Width - (AppConsts.DEFAULT_CONTROL_SPACING*2))
	UiHelper.HorizCenterAndSetWidthInParent(PairingInstructionsLabel, -1)
	UiHelper.HorizCenterAndSetWidthInParent(PairingPagePersistentInstructionsLabel, -1)
	UiHelper.HorizCenterAndSetWidthInParent(PairingDeviceCustomListView.AsView, ListWidth)
	UiHelper.HorizCenterAndSetWidthInParent(PairingPageStatusLabel, ListWidth)
	UiHelper.HorizCenterAndSetWidthInParent(PairingPageStatusEditText, ListWidth)
	UiHelper.HorizCenterInParent(PairingStartTestButton)
	
	PairingPageStatusLabel.Top = PairingDeviceCustomListView.AsView.Height + _
	                             PairingDeviceCustomListView.AsView.Top + _
								 AppConsts.DEFAULT_CONTROL_SPACING
	PairingPageStatusEditText.Top = PairingPageStatusLabel.Height + _
	                             PairingPageStatusLabel.Top
								 
	PairingStartTestButton.Top = PairingLayoutMainPanel.Height - _
	                             PairingStartTestButton.Height - AppConsts.DEFAULT_CONTROL_SPACING

	Dim MaxStatusEditHeight As Int = PairingStartTestButton.Top - (PairingPageStatusLabel.Top + PairingPageStatusLabel.Height) - AppConsts.DEFAULT_CONTROL_SPACING
	PairingPageStatusEditText.Height = Min(MaxStatusEditHeight, PairingPageStatusEditText.Height)
		
	' Setup the start test buttons
	StartTestButtonEnable(False)
	PairingStartTestButton.Height = AppConsts.DEFAULT_BUTTON_HEIGHT
	
	MenuHelper.Initialize(Me)
'	Dim MENU_PAIRING_PAGE_ARR() As String = Array As String(MenuHelper.MENU_BAR_HOME, MENU_VIEW_APP_CALIBRATION, MENU_APPLY_APP_CALIBRATION, _
'															MENU_READ_DEVICE_CALIBRATION, MENU_CLEAR_DEVICE_All_CALIBRATION, _
'															MENU_READ_DEVICE_FLAGS, MENU_READ_DEVICE_UPLOAD_MODE, MenuHelper.MENU_ABOUT)
	MenuHelper.SetItems(MenuHelper.MENU_HOME_AND_ABOUT_ARR)
	
	PairingPageStatusEditText.Color = Colors.White
	CheckDevicesTimer.Initialize("CheckDevicesTimer", 1000)
	
	' Load bitmaps for the core device images.  Assume dev1 and dev2 imageviews are the same size
	CoreImageIdle = xui.LoadBitmapResize(File.DirAssets, AppConsts.ASSESTS_DEV_CORE_IMG_IDLE_FILENAME, Dev1B4XImageView.mBase.Width, Dev1B4XImageView.mBase.Height, True)
	CoreImageConnecting = xui.LoadBitmapResize(File.DirAssets, AppConsts.ASSESTS_DEV_CORE_IMG_CONNECTING_FILENAME, Dev1B4XImageView.mBase.Width, Dev1B4XImageView.mBase.Height, True)
	CoreImageConnected = xui.LoadBitmapResize(File.DirAssets, AppConsts.ASSESTS_DEV_CORE_IMG_CONNECTED_FILENAME, Dev1B4XImageView.mBase.Width, Dev1B4XImageView.mBase.Height, True)
	
	
	'Dev1B4XImageView.Load(File.DirAssets, AppConsts.ASSESTS_DEV_CORE_IMG_FILENAME)
	Dev1B4XImageView.mBase.Left = 20dip * AppVars.GetWidthFactorPages
	Dev2B4XImageView.mBase.Left = PairingLayoutMainPanel.Width - Dev2B4XImageView.mBase.Width - Dev1B4XImageView.mBase.Left
	Dev1B4XImageView.Bitmap = CoreImageIdle 'xui.LoadBitmapResize(File.DirAssets, AppConsts.ASSESTS_DEV_CORE_IMG_IDLE_FILENAME, Dev1B4XImageView.mBase.Width, Dev1B4XImageView.mBase.Height, True)
	Dev2B4XImageView.Bitmap = CoreImageIdle 'xui.LoadBitmapResize(File.DirAssets, AppConsts.ASSESTS_DEV_CORE_IMG_IDLE_FILENAME, Dev2B4XImageView.mBase.Width, Dev2B4XImageView.mBase.Height, True)
	
	Dev1BatLevelB4XImageView.mBase.Width = Dev1B4XImageView.mBase.Width * 0.10
	Dev1BatLevelB4XImageView.mBase.Height = Dev1BatLevelB4XImageView.mBase.Width * 2
	Dev1BatLevelB4XImageView.mBase.Left = Dev1B4XImageView.mBase.Left + Dev1B4XImageView.mBase.Width - Dev1BatLevelB4XImageView.mBase.Width
	Dev1BatLevelB4XImageView.mBase.Visible = False

	Dev2BatLevelB4XImageView.mBase.Width = Dev2B4XImageView.mBase.Width * 0.10
	Dev2BatLevelB4XImageView.mBase.Height = Dev2BatLevelB4XImageView.mBase.Width * 2
	Dev2BatLevelB4XImageView.mBase.Left = Dev2B4XImageView.mBase.Left + Dev2B4XImageView.mBase.Width - Dev2BatLevelB4XImageView.mBase.Width
	Dev2BatLevelB4XImageView.mBase.Visible = False

	
	Dev1StatusEditText.Left = Dev1B4XImageView.mBase.Left + Dev1B4XImageView.mBase.Width + 2dip
	Dev1StatusEditText.Width = Min((PairingLayoutMainPanel.Width/2) - Dev1StatusEditText.Left, Dev1StatusEditText.Width)
	
	Dev2StatusEditText.Left = Dev2B4XImageView.mBase.Left - Dev2StatusEditText.Width - 2dip
	If (Dev2StatusEditText.Left < (PairingLayoutMainPanel.Width/2)) Then
		Dev2StatusEditText.Left = PairingLayoutMainPanel.Width/2
		Dev2StatusEditText.Width = Dev1StatusEditText.Width
	End If
	
	Dim Stat1Draw As ColorDrawable
	Stat1Draw.Initialize2(Colors.Transparent, 0, 0, Colors.Black)
	Dev1StatusEditText.Background = Stat1Draw

	Dim Stat2Draw As ColorDrawable
	Stat2Draw.Initialize2(Colors.Transparent, 0, 0, Colors.Black)
	Dev2StatusEditText.Background = Stat2Draw

	Dev1DisconnectLabelEnable(False)
	Dev1DisconnectLabel.Left = Dev1B4XImageView.mBase.Left

	Dev2DisconnectLabelEnable(False)
	Dev2DisconnectLabel.Left = Dev2B4XImageView.mBase.Left

End Sub

' Move to the scanning for dev1 devices state
Private Sub StartStateScanDev1
	UpdateStatus(PAIR_STATE_SCANNING_DEV_1)
	StartTestButtonEnable(False)
	If (Not(CI_CoreInterface.IsDev1Connected)) Then
		Dev1Clear
		CI_CoreInterface.devPair1
	Else 
		' already connected to dev 1 change status
		UpdateStatus(PAIR_STATE_CONNECTED_DEV_1)
		Dev1B4XImageView.Bitmap = CoreImageConnected
		StartStateScanDev2
	End If
End Sub


' Move to the scanning for devices for dev 2 state
Private Sub StartStateScanDev2
	UpdateStatus(PAIR_STATE_SCANNING_DEV_2)
	StartTestButtonEnable(False)
	If (Not(CI_CoreInterface.IsDev2Connected)) Then
		Dev2Clear
		CI_CoreInterface.devPair2
	Else
		StartStateConnectedDev2(Null)		
	End If
End Sub


' Move to the connected to dev1 state.
' ServiceList should be the list received in Manager1_Connected if called from
'   that subroutine.  If called anywhere else because we are already connected and 
'   just advancing the state then Null can be passed.
Private Sub StartStateConnectedDev1(ServicesList As List)
	UpdateStatus(PAIR_STATE_CONNECTED_DEV_1)
	Dev1B4XImageView.Bitmap = CoreImageConnected
	Dev1DisconnectLabelEnable(True)
    If ((Not(ServicesList == Null)) And (ServicesList.IsInitialized)) Then
		CI_CoreInterface.Manager1_Connected(ServicesList, Me)
		CI_CoreInterface.CalibReadDeviceFlag(1, AppConsts.CALIB_DEV_FLAG_MAJOR_VER_SLOT)
		CI_CoreInterface.CalibReadDeviceFlag(1, AppConsts.CALIB_DEV_FLAG_MINOR_VER_SLOT)
	End If
	
End Sub


' Called from CI_CoreInterface when calibration data is set or read
Public Sub CI_CalibDataReceived(FullCalibData As CalibSensorFullData)	
	Dim MinStr As String = " Min: " & NumberFormat(FullCalibData.MinVal, 1, 2)
	Dim MaxStr As String = " Max: " & NumberFormat(FullCalibData.MaxVal, 1, 2)
	AddToStatusContent("Dev: " & FullCalibData.DevNum & " Sensor: " & FullCalibData.CalibSensorId & MinStr & MaxStr)
End Sub

' Called from CI_CoreInterface when query for device data upload mode
' is done via CI_CoreInterface.ReadUploadDataMode subroutine
Public Sub CI_UploadModeReceived(DevNum As Int, UploadMode As Int)
	Dim StatStr As String = "Device " & DevNum & " upload mode is "
	If (UploadMode == CI_CoreInterface.DEVICE_UPLOAD_MODE_NORMALIZED) Then
		StatStr = StatStr & "Normalized"
		
	Else If (UploadMode == CI_CoreInterface.DEVICE_UPLOAD_MODE_RAW) Then
		StatStr = StatStr & "Raw"
		
	Else If (UploadMode == CI_CoreInterface.DEVICE_UPLOAD_MODE_NONE) Then
		StatStr = StatStr & "None"

	Else
		StatStr = StatStr & UploadMode
		LogBlePairError("PairingPage - CI_UploadModeReceived - Unexpected upload Mode Received: " & UploadMode)
	End If
	AddToStatusContent(StatStr)
End Sub

' Called from CI_CoreInterface when the flag value for a device is read.
Public Sub CI_CalibFlagValueReceived(Data As CalibFlagData)
	Dim SlotStr As String 
	If (Data.SlotNum == AppConsts.CALIB_DEV_FLAG_MAJOR_VER_SLOT) Then
		SlotStr = "Major Ver: " & Data.FlagVal
	Else if (Data.SlotNum == AppConsts.CALIB_DEV_FLAG_MINOR_VER_SLOT) Then
		SlotStr = "Minor Ver: " & Data.FlagVal
	Else 
		SlotStr = "Slot: " & Data.SlotNum & "Val: " & Data.FlagVal
	End If
	AddToStatusContent("Last Calib Dev: " & Data.DevNum & " by " & SlotStr)
End Sub

' Move to the connected to dev2 state.
' ServiceList should be the list received in Manager2_Connected if called from
'   that subroutine.  If called anywhere else because we are already connected and 
'   just advancing the state then Null can be passed.
Private Sub StartStateConnectedDev2(ServicesList As List)
	UpdateStatus(PAIR_STATE_CONNECTED_DEV_2)
	Dev2B4XImageView.Bitmap = CoreImageConnected
	Dev2DisconnectLabelEnable(True)
	If ((Not(ServicesList == Null)) And (ServicesList.IsInitialized)) Then
		CI_CoreInterface.Manager2_Connected(ServicesList, Me)
		CI_CoreInterface.CalibReadDeviceFlag(2, AppConsts.CALIB_DEV_FLAG_MAJOR_VER_SLOT)
		CI_CoreInterface.CalibReadDeviceFlag(2, AppConsts.CALIB_DEV_FLAG_MINOR_VER_SLOT)
	End If
	If (Not(CI_CoreInterface.IsDev1Connected)) Then
		StartStateScanDev1
	Else
		StartTestButtonEnable(True)
	End If
	
End Sub


' Call to move to the connecting to dev1 state.  
' DevId is the device Id for the device that was clicked on in the list
Private Sub StartStateConnectingDev1(DevId As String)
	UpdateStatus(PAIR_STATE_CONNECTING_DEV_1)
	PairingDeviceCustomListView.Clear
	ImpLog.LogInfo("Pairing Page connecting device 1 to ID: " & DevId)
	Dev1B4XImageView.Bitmap = CoreImageConnecting
	CI_CoreInterface.ConnectToFoundDevice(DevId)
	Dev1Id = DevId
	Dev1DisplayId = DevId

End Sub

' Call to move to the connecting to dev2 state.  
' DevId is the device Id for the device that was clicked on in the list
Private Sub StartStateConnectingDev2(DevId As String)
	UpdateStatus(PAIR_STATE_CONNECTING_DEV_2)
	PairingDeviceCustomListView.Clear
	ImpLog.LogInfo("Pairing Page connecting device 2 to ID: " & DevId)
	Dev2B4XImageView.Bitmap = CoreImageConnecting
	CI_CoreInterface.ConnectToFoundDevice(DevId)
	Dev2Id = DevId
	Dev2DisplayId = DevId
End Sub


' Call to move to the showing devices for dev 1 state
Private Sub StartStateShowingDevices1
	UpdateStatus(PAIR_STATE_SHOWING_DEVICES_1)
End Sub

' Call to move to the showing devices for dev 2 state
Private Sub StartStateShowingDevices2
	UpdateStatus(PAIR_STATE_SHOWING_DEVICES_2)
End Sub


' Update the pairing status to a new pair state.
' this subroutine blindly changes ui to match the state passed
' and update the CurPairState
' NewPairState is the new state that we are moving to.
Private Sub UpdateStatus(NewPairState As Int)
	CurPairState = NewPairState
	AddToStatusContent(PAIR_STATE_NAME_ARR(CurPairState))
	PairingPageStatusLabel.Text = PAIR_STATE_NAME_ARR(CurPairState)
	PairingInstructionsLabel.Text = PAIR_STATE_INSTRUCTIONS_ARR(CurPairState)

End Sub


' Adds text to the bottom of the status edit text and scrolls to make that text visible
' assuming the edittext itself is visible
Private Sub AddToStatusContent(TextToAdd As String)
	PairingPageStatusEditText.Text = PairingPageStatusEditText.Text & _
	                                 CRLF & TextToAdd
	PairingPageStatusEditText.SetSelection(PairingPageStatusEditText.Text.Length, 0)
End Sub

' Add some text to the dev1 status edit text.  This is done blindly 
' whatever text is passed is just added
Private Sub AddToDev1Status(TextToAdd As String)
	Dev1StatusEditText.Text = Dev1StatusEditText.Text & _
                              CRLF & TextToAdd
	Dev1StatusEditText.SetSelection(Dev1StatusEditText.Text.Length, 0)
End Sub

' Add some text to the dev2 status edit text.  This is done blindly 
' whatever text is passed is just added
Private Sub AddToDev2Status(TextToAdd As String)
	Dev2StatusEditText.Text = Dev2StatusEditText.Text & _
                              CRLF & TextToAdd
	Dev2StatusEditText.SetSelection(Dev2StatusEditText.Text.Length, 0)
End Sub


' Set the device1 status edit text box to reflect the current status of dev1
' The edit box will be cleared and then all current info for dev1 will be added
Private Sub UpdateDev1Status
	Dev1StatusEditText.Text = ""
	AddToDev1Status("Device 1")
	If(Dev1DisplayId.Length > 0) Then AddToDev1Status("ID: " & Dev1DisplayId)
	If(Dev1IsIn.Length > 0) Then AddToDev1Status("In: " & Dev1IsIn)
	If(Dev1FwVer.Length > 0) Then AddToDev1Status("FW: " & Dev1FwVer)
	If(Dev1HwVer.Length > 0) Then AddToDev1Status("HW: " & Dev1HwVer)
	If(Dev1BtVer.Length > 0) Then AddToDev1Status("BT: " & Dev1BtVer)
	If(Dev1BatLevel.Length > 0) Then AddToDev1Status("Bat: " & Dev1BatLevel)
	
End Sub

' Set the device1 status edit text box to reflect the current status of dev2
' The edit box will be cleared and then all current info for dev1 will be added
Private Sub UpdateDev2Status
	Dev2StatusEditText.Text = ""
	AddToDev2Status("Device 2")
	If(Dev2DisplayId.Length > 0) Then AddToDev2Status("ID: " & Dev2DisplayId)
	If(Dev2IsIn.Length > 0) Then AddToDev2Status("In " & Dev2IsIn)
	If(Dev2FwVer.Length > 0) Then AddToDev2Status("FW: " & Dev2FwVer)
	If(Dev2HwVer.Length > 0) Then AddToDev2Status("HW: " & Dev2HwVer)
	If(Dev2BtVer.Length > 0) Then AddToDev2Status("BT: " & Dev2BtVer)
	If(Dev2BatLevel.Length > 0) Then AddToDev2Status("Bat: " & Dev2BatLevel)
	
End Sub


' Call to enable or disable the disconnect label for device 1 
' EnableVal is the Enabled value for the label specifies if enabling(true) or disabling (False)
Private Sub Dev1DisconnectLabelEnable(EnableVal As Boolean)
	If (EnableVal) Then
		' Setting to Enabled
		Dim Dev1DisconnectLabelDraw As ColorDrawable
		Dev1DisconnectLabelDraw.Initialize2(AppConsts.DEFAULT_BUTTON_BG_ARGB, AppConsts.DEFAULT_BUTTON_RADIUS, 0, AppConsts.DEFAULT_BUTTON_BG_ARGB)
		Dev1DisconnectLabel.Background = Dev1DisconnectLabelDraw
		Dev1DisconnectLabel.TextColor = AppConsts.DEFAULT_BUTTON_TEXT_ARGB
	Else
		' Setting to disabled
		Dim Dev1DisconnectLabelDraw As ColorDrawable
		Dev1DisconnectLabelDraw.Initialize2(Colors.Transparent, AppConsts.DEFAULT_BUTTON_RADIUS, 2, AppConsts.DEFAULT_BUTTON_BG_ARGB)
		Dev1DisconnectLabel.Background = Dev1DisconnectLabelDraw
		Dev1DisconnectLabel.TextColor = AppConsts.DEFAULT_BUTTON_DISABLED_TEXT_ARGB
	End If
	Dev1DisconnectLabel.Enabled = EnableVal
End Sub

' Call to enable or disable the disconnect label for device 2 
' EnableVal is the Enabled value for the label specifies if enabling(true) or disabling (False)
Private Sub Dev2DisconnectLabelEnable(EnableVal As Boolean)
	If (EnableVal) Then
		' Setting to Enabled
		Dim Dev2DisconnectLabelDraw As ColorDrawable
		Dev2DisconnectLabelDraw.Initialize2(AppConsts.DEFAULT_BUTTON_BG_ARGB, AppConsts.DEFAULT_BUTTON_RADIUS, 0, AppConsts.DEFAULT_BUTTON_BG_ARGB)
		Dev2DisconnectLabel.Background = Dev2DisconnectLabelDraw
		Dev2DisconnectLabel.TextColor = AppConsts.DEFAULT_BUTTON_TEXT_ARGB
	Else
		' Setting to disabled
		Dim Dev2DisconnectLabelDraw As ColorDrawable
		Dev2DisconnectLabelDraw.Initialize2(Colors.Transparent, AppConsts.DEFAULT_BUTTON_RADIUS, 2, AppConsts.DEFAULT_BUTTON_BG_ARGB)
		Dev2DisconnectLabel.Background = Dev2DisconnectLabelDraw
		Dev2DisconnectLabel.TextColor = AppConsts.DEFAULT_BUTTON_DISABLED_TEXT_ARGB
	End If
	Dev2DisconnectLabel.Enabled = EnableVal
End Sub


' Sets the enabled state of the start test button to value passed.
' EnableVal: pass true to enable the button or false to disable it.
'            Note that if developer mode is on then its always enabled
'            And EnableVal will be ignored
Private Sub StartTestButtonEnable(EnableVal As Boolean)
	Dim EnabledValToSet As Boolean = (EnableVal Or AppVars.SettingsGetDevMode Or AppVars.SettingsGetAllowSkipPairing)
	
	PairingStartTestButton.Enabled = EnabledValToSet
	
	If (EnabledValToSet) Then
		' Setting to Enabled
		Dim ButDraw As ColorDrawable
		ButDraw.Initialize(AppConsts.DEFAULT_BUTTON_BG_ARGB, AppConsts.DEFAULT_BUTTON_RADIUS)
		PairingStartTestButton.Background = ButDraw
		PairingStartTestButton.TextColor = AppConsts.DEFAULT_BUTTON_TEXT_ARGB
	Else
		' Setting to Disabled
		Dim ButDraw As ColorDrawable
		ButDraw.Initialize2(Colors.Transparent, AppConsts.DEFAULT_BUTTON_RADIUS, 2, AppConsts.DEFAULT_BUTTON_BG_ARGB)
		PairingStartTestButton.Background = ButDraw
		PairingStartTestButton.TextColor = AppConsts.DEFAULT_BUTTON_DISABLED_TEXT_ARGB
	End If
End Sub


' Clears device 1 variables to relect and idle status, not connected
' Also updates the status edit text to make sure the new values are reflected in the ui
Private Sub Dev1Clear
	AutoRetryCount = 0
	Dev1B4XImageView.Bitmap = CoreImageIdle
	Dev1DisconnectLabelEnable(False)
	Dev1HwVer = ""
	Dev1FwVer = ""
	Dev1BtVer = ""
	Dev1BatLevel = ""
	Dev1IsIn = ""
	Dev1DisplayId = ""
	Dev1Reported = False
	PairingDeviceCustomListView.Clear
	Dev1BatLevelB4XImageView.mBase.Visible = False
	UpdateDev1Status
End Sub


' Clears device 2 variables to relect and idle status, not connected
' Also updates the status edit text to make sure the new values are reflected in the ui
Private Sub Dev2Clear
	AutoRetryCount = 0 'reset retries for device 2

	Dev2B4XImageView.Bitmap = CoreImageIdle
	Dev2DisconnectLabelEnable(False)
	Dev2HwVer = ""
	Dev2FwVer = ""
	Dev2BtVer = ""
	Dev2BatLevel = ""
	Dev2IsIn = ""
	Dev2DisplayId = ""
	Dev2Reported = False
	Dev2BatLevelB4XImageView.mBase.Visible = False
	UpdateDev2Status
End Sub


' Displays a message asking user if they want too give up on searching for devices 
' because none have been fround for some time.
' Call like this: 
'    Wait For (CheckGiveUpMessage) Complete (Result As Boolean)
' If Result is True then user wants to keep trying
' If Result is False then user wants to cancle and go back to the dashboard
Private Sub CheckGiveUpMessage As ResumableSub
	Dim csb As CSBuilder
	csb.Initialize
	csb.Color(Colors.Black).Bold.RelativeSize(1.1).Append("Cancel").Pop.Pop
	csb.Append(" to stop pairing, or ")
	csb.Bold.RelativeSize(1.1).Append("Keep Trying").Pop.Pop
	csb.Append(" to continue searching." & CRLF & CRLF & _
			   "Check the following:" & CRLF & _ 
               "- Both devices have been firmly inserted into athlete's garment." & CRLF & _
			   "- Core devices are charged." & CRLF & _
			   "- Athlete wearing garment is within 20 feet of this app.")
	csb.PopAll
	Dim ConfirmMsgBox As Object = xui.Msgbox2Async(csb, "No Core Devices Found", "Keep Trying", "Cancel", "", Null)

	Wait For (ConfirmMsgBox) Msgbox_Result(Result As Int)
	If (Not(Result == xui.DialogResponse_POSITIVE)) Then
		Return False
	End If
	Return True
End Sub


' Adds a new line to the device list if there is not already a line in the list for
' the device Id passed.  
' Returns true if the line was added
' Returns False if it was not added.
Private Sub AddToUniqueDeviceToList(ItemText As String, DevId As String) As Boolean
	Dim Index As Int
	For Index = 0 To PairingDeviceCustomListView.Size - 1
		If (DevId == PairingDeviceCustomListView.GetRawListItem(Index).Value) Then
			Return False
		End If
	Next
	PairingDeviceCustomListView.AddTextItem(ItemText, DevId)
	Return True
End Sub


Private Sub LogBlePairInfo(Msg As String)
	ImpLog.LogCatInfo(Msg, ImpLog.LOG_CAT_BLE_PAIRING)
End Sub

Private Sub LogBlePairWarn(Msg As String)
	ImpLog.LogCatWarn(Msg, ImpLog.LOG_CAT_BLE_PAIRING)
End Sub


Private Sub LogBlePairVerbose(Msg As String)
	ImpLog.LogCatVerbose(Msg, ImpLog.LOG_CAT_BLE_PAIRING)
End Sub

Private Sub LogBlePairError(Msg As String) 'ignore
	ImpLog.LogCatError(Msg, ImpLog.LOG_CAT_BLE_PAIRING)
End Sub


'''''''''''''''''' B4A events start here

' Called whenever the page appears
Private Sub B4XPage_Appear
	ImpLog.LogPageAppear(B4XPages.GetPageId(Me))

	Dim IsHitting As Boolean = Utilities.AthleteCurrentIsHitting

	If (IsHitting) Then
		SessionHelper.SetDefaultMapsToHitting
	Else
		' must be pitching session
		SessionHelper.SetDefaultMapsToPitching
	End If

	Dim MenuItemList As List
	MenuItemList.Initialize
	MenuItemList.Add(MenuHelper.MENU_BAR_HOME)
	If (AppVars.SettingsGetDevMode) Then
		MenuItemList.Add(MENU_VIEW_APP_CALIBRATION)
		MenuItemList.Add(MENU_APPLY_APP_CALIBRATION)
		MenuItemList.Add(MENU_READ_DEVICE_CALIBRATION)
		MenuItemList.Add(MENU_READ_DEVICE_TOP_AND_BOT_CALIBRATION)
		MenuItemList.Add(MENU_CLEAR_DEVICE_All_CALIBRATION)
		MenuItemList.Add(MENU_ENABLE_STREAMS)
		MenuItemList.Add(MENU_DISABLE_STREAMS)
		MenuItemList.Add(MENU_ENABLE_RAW_STREAMS)
		MenuItemList.Add(MENU_DISABLE_RAW_STREAMS)
		MenuItemList.Add(MENU_READ_DEVICE_FLAGS)
		MenuItemList.Add(MENU_READ_DEVICE_UPLOAD_MODE)
	End If
	MenuItemList.Add(MenuHelper.MENU_ABOUT)
	MenuHelper.ChangeItemsFromList(Root, MenuItemList)

	NoDeviceCount = 0
	TicksAtFirstTry = 0
	CheckDevicesTimer.Enabled = True
	
	
	CalibrationHelper.SetupAppCalibMap(AppSensorCalibMap)
	
	If (CI_CoreInterface.IsDev1Connected) Then
		Dev1DisconnectLabelEnable(True)
		UpdateDev1UiInfo
	End If
	If (CI_CoreInterface.IsDev2Connected) Then
		Dev2DisconnectLabelEnable(True)
		UpdateDev2UiInfo
	End If

	If (Not(CI_CoreInterface.IsDev1Connected)) Or (Not(CI_CoreInterface.IsDev2Connected)) Then
		AddToStatusContent("One or more devices not yet connected")
		StartStateScanDev1
		StartTestButtonEnable(False)
	Else
		' both devices connected
		StartStateScanDev1
		'StartTestButtonEnable(True)
	End If
	UpdateDev1Status
	UpdateDev2Status
End Sub


' Call like this: 
'    Wait For (ShowCurrentCalibMessage) Complete (Result As Boolean)
' If Result is Always True there is nothing to cancel
Private Sub ShowCurrentCalibMessage As ResumableSub
	Dim MsgStr As String = CalibrationHelper.CreateCalibDisplayMessage(AppSensorCalibMap, False, True)
	Dim CalibMsgBox As Object = xui.Msgbox2Async(MsgStr, "Calibration Values", "OK", "", "", Null)
	Wait For (CalibMsgBox) Msgbox_Result(Result As Int)
	Return True
End Sub



' Called whenever the page disappears
Private Sub B4XPage_Disappear
	ImpLog.LogPageDisappear(B4XPages.GetPageId(Me))
	CheckDevicesTimer.Enabled = False
End Sub


' Is called when the StartTest button is clicked to go to the device test page
Private Sub PairingStartTestButton_Click
	B4XPages.ShowPage(PageConsts.DEVICE_TEST_PAGE_ID)
End Sub


' handles the menu clicks
Sub b4xpage_MenuClick(Tag As String)
	If (Not(MenuHelper.HandleClick(Tag))) Then
		If (Tag == MENU_VIEW_APP_CALIBRATION) Then
			Wait For (ShowCurrentCalibMessage) Complete (Result As Boolean)
		Else If (Tag == MENU_READ_DEVICE_CALIBRATION) Then
			If ((Not(CI_CoreInterface.IsDev1Connected)) And (Not(CI_CoreInterface.IsDev2Connected))) Then
				' neither device is connected, alert the user.
				ImpToast.ShowWarning(Root, "No devices connected.")
			Else
				' at least one device connected, show the status box in case its hidden and 
				' then query each device. The callback function CI_CalibDataReceived get the calibration
				' data and display in the status box.
				PairingPageStatusEditText.Visible = True
				CI_CoreInterface.CalibReadAllSensorDataDev1Async
				CI_CoreInterface.CalibReadAllSensorDataDev2Async
			End If

		Else If (Tag == MENU_READ_DEVICE_TOP_AND_BOT_CALIBRATION) Then
			If ((Not(CI_CoreInterface.IsDev1Connected)) And (Not(CI_CoreInterface.IsDev2Connected))) Then
				' neither device is connected, alert the user.
				ImpToast.ShowWarning(Root, "No devices connected.")
			Else
				' at least one device connected, show the status box in case its hidden and
				' then query each device. The callback function CI_CalibDataReceived get the calibration
				' data and display in the status box.
				PairingPageStatusEditText.Visible = True
				CI_CoreInterface.CalibReadTopAndBotSensorDataDev1Async
				CI_CoreInterface.CalibReadTopAndBotSensorDataDev2Async
			End If
			

		Else If (Tag == MENU_CLEAR_DEVICE_All_CALIBRATION) Then
			PairingPageStatusEditText.Visible = True
			CI_CoreInterface.CalibClearAllSensorDataAsync(1, True)
			CI_CoreInterface.CalibClearAllSensorDataAsync(2, True)

		Else If (Tag == MENU_CLEAR_DEVICE_1_CALIBRATION) Then
			PairingPageStatusEditText.Visible = True
			CI_CoreInterface.CalibClearAllSensorDataAsync(1, True)

		Else If (Tag == MENU_CLEAR_DEVICE_2_CALIBRATION) Then
			PairingPageStatusEditText.Visible = True
			CI_CoreInterface.CalibClearAllSensorDataAsync(2, True)

		Else If (Tag == MENU_APPLY_APP_CALIBRATION) Then
			CalibrationHelper.SetupAppCalibMap(AppSensorCalibMap)
			If (Not(CalibrationHelper.AthleteCurrentCalib)) Then
				ImpToast.ShowError(Root, "Could not update core devices.")
			End If

		Else If (Tag == MENU_READ_DEVICE_FLAGS) Then
			PairingPageStatusEditText.Visible = True
			CI_CoreInterface.CalibReadDeviceFlag(1, AppConsts.CALIB_DEV_FLAG_MAJOR_VER_SLOT)
			CI_CoreInterface.CalibReadDeviceFlag(1, AppConsts.CALIB_DEV_FLAG_MINOR_VER_SLOT)

			CI_CoreInterface.CalibReadDeviceFlag(2, AppConsts.CALIB_DEV_FLAG_MAJOR_VER_SLOT)
			CI_CoreInterface.CalibReadDeviceFlag(2, AppConsts.CALIB_DEV_FLAG_MINOR_VER_SLOT)
			
		Else If (Tag == MENU_READ_DEVICE_UPLOAD_MODE) Then
			PairingPageStatusEditText.Visible = True
			CI_CoreInterface.ReadUploadDataMode(1)
			CI_CoreInterface.ReadUploadDataMode(2)
		
		Else If (Tag == MENU_ENABLE_STREAMS) Then 
			CI_CoreInterface.EnableDataStreams(1)
			CI_CoreInterface.EnableDataStreams(2)
			
		Else If (Tag == MENU_DISABLE_STREAMS) Then
			CI_CoreInterface.DisableDataStreams(1)
			CI_CoreInterface.DisableDataStreams(2)

		Else If (Tag == MENU_ENABLE_RAW_STREAMS) Then
			CI_CoreInterface.CalibRawTrackingEnableDataStreams(1)
			CI_CoreInterface.CalibRawTrackingEnableDataStreams(2)

		Else If (Tag == MENU_DISABLE_RAW_STREAMS) Then
			CI_CoreInterface.CalibRawTrackingDisableDataStreams(1)
			CI_CoreInterface.CalibRawTrackingDisableDataStreams(2)

		Else
			ImpLog.LogError("PairingPage - Unexpected menu item: " & Tag)
		End If
	End If
End Sub


' Timer tick subroutine that periodically checks for devices found by CI_CoreInterface that can be displayed
Sub CheckDevicesTimer_Tick
    If (CI_CoreInterface.bleScanList.Size <= 0) Then
		NoDeviceCount = NoDeviceCount + 1
		If (TicksAtFirstTry == 0) Then
			ImpLog.LogWarn("bleScanList is empty. Setting TicksAtFirstTry")
			TicksAtFirstTry = DateTime.Now
		End If
		If (NoDeviceCount == MAX_TICKS_WITH_NO_DEVICES) Then
			ImpLog.LogWarn("Pairing Page, CheckDevicesTimer_Tick: No devices in list, restarting scan from beginning")
			StartStateScanDev1
		Else If (NoDeviceCount == (MAX_TICKS_WITH_NO_DEVICES * 3)) Then 
			ImpLog.LogWarn("Pairing Page, CheckDevicesTimer_Tick: Still no devices in list, restarting scan from beginning again")
			StartStateScanDev1
			NoDeviceCount = 0
		End If
		
		If ((DateTime.Now - TicksAtFirstTry) > MAX_SEARCH_TICKS) Then
			CheckDevicesTimer.Enabled = False
			Wait For (CheckGiveUpMessage) Complete (Result As Boolean)
			If (Not(Result)) Then
				' back to dashboard
				B4XPages.ShowPageAndRemovePreviousPages(PageConsts.DASHBOARD_PAGE_ID)
			Else
				CheckDevicesTimer.Enabled = True
				TicksAtFirstTry = 0
				NoDeviceCount = 0
			End If
		End If
		
		Return
	End If
	
	TicksAtFirstTry = 0
	NoDeviceCount = 0
	
	If (CurPairState == PAIR_STATE_SCANNING_DEV_1) Then
		StartStateShowingDevices1
	Else if (CurPairState == PAIR_STATE_SCANNING_DEV_2) Then
		StartStateShowingDevices2
	End If
	
	PairingDeviceCustomListView.Clear

	If ((Not(CurPairState == PAIR_STATE_SHOWING_DEVICES_1)) And (Not(CurPairState == PAIR_STATE_SHOWING_DEVICES_2))) Then
		Return
	End If	

	Dim Index As Int
	For Index = 0 To CI_CoreInterface.bleScanList.Size -1
		Dim Id As String
		'Dim Name As String 
		Dim Arr() As String = CI_CoreInterface.bleScanList.Get(Index)
		'Name = Arr(0)
		Id = Arr(1)
		If (CurPairState == PAIR_STATE_SHOWING_DEVICES_2) Then
			If (ImpStr.StrNullOrEmpty(Dev1Id) Or (Not(Dev1Id == Id))) Then
				AddToUniqueDeviceToList(CORE_DISPLAY_NAME & ":  " & Id, Id)
			End If
		Else
			AddToUniqueDeviceToList(CORE_DISPLAY_NAME & ": " & Id, Id)
		End If
	Next
End Sub


Private Sub PairingDeviceCustomListView_ItemClick (Index As Int, Value As Object)
	If (CurPairState == PAIR_STATE_SHOWING_DEVICES_1) Then
		StartStateConnectingDev1(Value)
	Else If (CurPairState == PAIR_STATE_SHOWING_DEVICES_2) Then
		StartStateConnectingDev2(Value)
	Else
		LogBlePairWarn("Device click while not showing devices")
		Return
	End If
		
End Sub

Private Sub PairingPageStatusLabel_Click
	PairingPageStatusEditText.Visible = Not(PairingPageStatusEditText.Visible)
End Sub


Private Sub Dev1DisconnectLabel_Click
	ImpLog.LogInfo("PairingPage, Dev1Disconnect Clicked")
	Dev1Clear
	CI_CoreInterface.Disconnect1
End Sub

Private Sub Dev2DisconnectLabel_Click
	ImpLog.LogInfo("PairingPage, Dev2Disconnect Clicked")
	Dev2Clear
	CI_CoreInterface.Disconnect2
End Sub



'''''''''' Subroutines called from CI_CoreInterface or the BLE subsystem start here ''''''''''''''''
Sub Manager1_DeviceFound (Name As String, Id As String, AdvertisingData As Map, RSSI As Double)
	LogBlePairVerbose("Manager 1 Device Found")
	CI_CoreInterface.Manager1_DeviceFound(Name, Id, AdvertisingData, RSSI)
End Sub


Sub Manager2_DeviceFound (Name As String, Id As String, AdvertisingData As Map, RSSI As Double)
	LogBlePairVerbose("Manager 2 Device Found")
	CI_CoreInterface.Manager2_DeviceFound(Name, Id, AdvertisingData, RSSI)
End Sub


Sub Manager1_Connected (services As List)
	LogBlePairInfo("Device 1 connected, ID is: " & CI_CoreInterface.GetMacAddr1)
	StartStateConnectedDev1(services)
	StartStateScanDev2
End Sub


Sub Manager2_Connected (services As List)
	LogBlePairInfo("Device 2 connected, ID is: " & CI_CoreInterface.GetMacAddr2)
	StartStateConnectedDev2(services)
End Sub


' Updates the UI info to reflect the current status of device 1
Private Sub UpdateDev1UiInfo
	Dev1HwVer = CI_CoreInterface.GetHwVerDev1
	Dev1FwVer = CI_CoreInterface.GetFwVerDev1
	Dev1BtVer = CI_CoreInterface.GetBtVerDev1
	Dim Dev1BatteryPercent As Int = CI_CoreInterface.GetBatLevelPercentDev1
	If ((Dev1BatteryPercent < 0) Or (Dev1BatteryPercent > 100)) Then
		Dev1BatLevel = "?? " & "%"
	Else
		Dev1BatLevel = Dev1BatteryPercent & "%"
	End If
	If (CI_CoreInterface.IsDev1Pants) Then
		Dev1IsIn = "Pants"
	Else If (CI_CoreInterface.IsDev1Shirt) Then
		Dev1IsIn = "Shirt"
	Else If (CI_CoreInterface.IsDev1Charging) Then
		Dev1IsIn = "Charger"
	End If

	If ( (Not(Dev1Reported)) And _
		(Dev1HwVer.Length > 0 And Dev1FwVer.Length>0 And Dev1BtVer.Length>0 And Dev1IsIn.Length>0 And Dev1BatLevel.Length>0) ) Then
		AddToStatusContent("Core 1 is in " & Dev1IsIn)
		AddToStatusContent("Core 1 HW Ver: " & Dev1HwVer)
		AddToStatusContent("Core 1 FW Ver: " & Dev1FwVer)
		AddToStatusContent("Core 1 BT Ver: " & Dev1BtVer)
		AddToStatusContent("Core 1 Battery: " & Dev1BatLevel)
		Dev1Reported = True
		ImpLog.LogInfo("PairingPage, *Core 1* info: " & Dev1IsIn & ", HW Ver: " & Dev1HwVer & ", FW Ver: " & Dev1FwVer & ", BT Ver: " & Dev1BtVer & ", Bat Level: " & Dev1BatLevel)

		If (Not(Dev1FwVer == EXPECTED_FW_VER)) Then
			ImpLog.LogWarn("PairingPage, Core 1 has unexpected FW ver: " & Dev1FwVer & " was expecting FW ver: " & EXPECTED_FW_VER)
			ImpToast.ShowWarning(Root, "Core 1 may need FW upgrade.")
		End If
		Dim BatteryPercentWarnLevel As Int = AppVars.SettingsGetBatteryLevelWarn
		If (Dev1BatteryPercent < BatteryPercentWarnLevel) Then
			ImpToast.ShowWarning(Root, "Core 1 battery is low (" & Dev1BatLevel & "), charge soon.")
		End If
		
		Dim FileName As String = GetBatLevelImageFileName(Dev1BatteryPercent)
		If (FileName.Length > 0) Then
			Dim LevelBitmap As Bitmap = xui.LoadBitmapResize(File.DirAssets, FileName, Dev1BatLevelB4XImageView.mBase.Width, Dev1BatLevelB4XImageView.mBase.Height, True)
			Dev1BatLevelB4XImageView.Bitmap = LevelBitmap
			Dev1BatLevelB4XImageView.mBase.Visible = True
		Else
			Dev1BatLevelB4XImageView.mBase.Visible = False
		End If
	End If

	UpdateDev1Status
End Sub

Public Sub Manager1_DataAvailable (ServiceId As String, Characteristics As Map)
	CI_CoreInterface.Manager1_DataAvailable(ServiceId, Characteristics)
	Dev1HwVer = CI_CoreInterface.GetHwVerDev1
	Dev1FwVer = CI_CoreInterface.GetFwVerDev1
	Dev1BtVer = CI_CoreInterface.GetBtVerDev1
	Dim Dev1BatteryPercent As Int = CI_CoreInterface.GetBatLevelPercentDev1
	If ((Dev1BatteryPercent < 0) Or (Dev1BatteryPercent > 100)) Then
		Dev1BatLevel = "?? " & "%"
	Else
		Dev1BatLevel = Dev1BatteryPercent & "%"
	End If
	
	If (CI_CoreInterface.IsDev1Pants) Then
		Dev1IsIn = "Pants"
	Else If (CI_CoreInterface.IsDev1Shirt) Then
		Dev1IsIn = "Shirt"
	Else If (CI_CoreInterface.IsDev1Charging) Then
		Dev1IsIn = "Charger"
	End If

	If ( (Not(Dev1Reported)) And _
		(Dev1HwVer.Length > 0 And Dev1FwVer.Length>0 And Dev1BtVer.Length>0 And Dev1IsIn.Length>0 And Dev1BatLevel.Length>0) ) Then
		AddToStatusContent("Core 1 is in " & Dev1IsIn)
		AddToStatusContent("Core 1 HW Ver: " & Dev1HwVer)
		AddToStatusContent("Core 1 FW Ver: " & Dev1FwVer)
		AddToStatusContent("Core 1 BT Ver: " & Dev1BtVer)
		AddToStatusContent("Core 1 Battery: " & Dev1BatLevel)
		Dev1Reported = True
		ImpLog.LogInfo("PairingPage, *Core 1* info: " & Dev1IsIn & ", HW Ver: " & Dev1HwVer & ", FW Ver: " & Dev1FwVer & ", BT Ver: " & Dev1BtVer & ", Bat Level: " & Dev1BatLevel)
		If (Not(Dev1FwVer == EXPECTED_FW_VER)) Then
			ImpLog.LogWarn("PairingPage, Core 1 has unexpected FW ver: " & Dev1FwVer & " was expecting FW ver: " & EXPECTED_FW_VER)
			ImpToast.ShowWarning(Root, "Core 1 may need FW upgrade.")
		End If
		Dim BatteryPercentWarnLevel As Int = AppVars.SettingsGetBatteryLevelWarn
		If (Dev1BatteryPercent < BatteryPercentWarnLevel) Then
			ImpToast.ShowWarning(Root, "Core 1 battery is low (" & Dev1BatLevel & "), charge soon.")
		End If
		
		Dim FileName As String = GetBatLevelImageFileName(Dev1BatteryPercent)
		If (FileName.Length > 0) Then
			Dim LevelBitmap As Bitmap = xui.LoadBitmapResize(File.DirAssets, FileName, Dev1BatLevelB4XImageView.mBase.Width, Dev1BatLevelB4XImageView.mBase.Height, True)
			Dev1BatLevelB4XImageView.Bitmap = LevelBitmap
			Dev1BatLevelB4XImageView.mBase.Visible = True
		Else
			Dev1BatLevelB4XImageView.mBase.Visible = False
		End If

		If (AppVars.SettingsGetCalibrateAfterPair) Then
			AddToStatusContent("Writing calibration device 1")
			Dim RetValDev1 As Boolean = CalibrationHelper.SetCalibrationDev1(AppSensorCalibMap, False, True)
			If (Not(RetValDev1)) Then
				ImpToast.ShowWarning(Root, "Device 1 not calibrated. Verify it's in garment")
			End If
		Else
			ImpToast.ShowWarning(Root, "Not sending calibration data to device 1")
		End If
		
	End If

'	Dim CalibSensorMap As Map = CI_CoreInterface.CalibGetAllSensorDataDev1.As(Map)
'	If (CalibSensorMap <> Null) Then
'		If (CalibSensorMap.IsInitialized) Then
'			AddToStatusContent("Sensor Calibration Map: ")
'			For Each OneKey As Int In CalibSensorMap.Keys
'				Dim OneCalibData As CalibSensorData = CalibSensorMap.Get(OneKey)
'				Dim MinStr As String = " Min: " & NumberFormat(OneCalibData.MinVal, 1, 2)
'				Dim MaxStr As String = " Max: " & NumberFormat(OneCalibData.MaxVal, 1, 2)
'				AddToStatusContent("SensorID: " & OneKey & MinStr & MaxStr)
'			Next
'		End If
'	End If

	UpdateDev1Status
End Sub


' Get the image file name for the battery percentage full
' return empty string if can't get a file name for the passed
'        percentage.
Private Sub GetBatLevelImageFileName(BatteryPercent As Int) As String
	If ((BatteryPercent >= 0) And (BatteryPercent <= 100)) Then
		Dim LevelSelect As Int = BatteryPercent / 25
		If (LevelSelect == 4) Then 
			' if right at 100 percent then just use the most full level
			LevelSelect = 3
		End If
		Dim FileName As String = "bat_level_" & LevelSelect & ".png"
		Return FileName
	Else
		Return ""
	End If
End Sub

' Updates the UI info to reflect the current status of device 2
Private Sub UpdateDev2UiInfo
	Dev2HwVer = CI_CoreInterface.GetHwVerDev2
	Dev2FwVer = CI_CoreInterface.GetFwVerDev2
	Dev2BtVer = CI_CoreInterface.GetBtVerDev2
	
	Dim Dev2BatteryPercent As Int = CI_CoreInterface.GetBatLevelPercentDev2
	If ((Dev2BatteryPercent < 0) Or (Dev2BatteryPercent > 100)) Then
		Dev2BatLevel = "?? " & "%"
	Else
		Dev2BatLevel = Dev2BatteryPercent & "%"
	End If
	
	If (CI_CoreInterface.IsDev2Pants) Then
		Dev2IsIn = "Pants"
	Else If (CI_CoreInterface.IsDev2Shirt) Then
		Dev2IsIn = "Shirt"
	Else If (CI_CoreInterface.IsDev2Charging) Then
		Dev2IsIn = "Charger"
	End If
	
	If ( (Not(Dev2Reported)) And _
		(Dev2HwVer.Length > 0 And Dev2FwVer.Length>0 And Dev2BtVer.Length>0 And Dev2IsIn.Length>0 And Dev2BatLevel.Length>0) ) Then
		AddToStatusContent("Core 2 is in " & Dev2IsIn)
		AddToStatusContent("Core 2 HW Ver: " & Dev2HwVer)
		AddToStatusContent("Core 2 FW Ver: " & Dev2FwVer)
		AddToStatusContent("Core 2 BT Ver: " & Dev2BtVer)
		AddToStatusContent("Core 2 Battery: " & Dev2BatLevel)
		Dev2Reported = True
		ImpLog.LogInfo("PairingPage, *Core 2* info: " & Dev2IsIn & ", HW Ver: " & Dev2HwVer & ", FW Ver: " & Dev2FwVer & ", BT Ver: " & Dev2BtVer & ", Bat Level: " & Dev2BatLevel)
		If (Not(Dev2FwVer == EXPECTED_FW_VER)) Then
			ImpLog.LogWarn("PairingPage, Core 2 has unexpected FW ver: " & Dev2FwVer & " was expecting FW ver: " & EXPECTED_FW_VER)
			ImpToast.ShowWarning(Root, "Core 2 may need FW upgrade.")
		End If

		Dim BatteryPercentWarnLevel As Int = AppVars.SettingsGetBatteryLevelWarn
		If (Dev2BatteryPercent < BatteryPercentWarnLevel) Then
			ImpToast.ShowWarning(Root, "Core 2 battery is low (" & Dev2BatLevel & "), charge soon.")
		End If

		Dim FileName As String = GetBatLevelImageFileName(Dev2BatteryPercent)
		If (FileName.Length > 0) Then
			Dim LevelBitmap As Bitmap = xui.LoadBitmapResize(File.DirAssets, FileName, Dev2BatLevelB4XImageView.mBase.Width, Dev2BatLevelB4XImageView.mBase.Height, True)
			Dev2BatLevelB4XImageView.Bitmap = LevelBitmap
			Dev2BatLevelB4XImageView.mBase.Visible = True
		Else
			Dev2BatLevelB4XImageView.mBase.Visible = False
		End If
	End If

	UpdateDev2Status
End Sub

Public Sub Manager2_DataAvailable (ServiceId As String, Characteristics As Map)
	CI_CoreInterface.Manager2_DataAvailable(ServiceId, Characteristics)
	Dev2HwVer = CI_CoreInterface.GetHwVerDev2
	Dev2FwVer = CI_CoreInterface.GetFwVerDev2
	Dev2BtVer = CI_CoreInterface.GetBtVerDev2
	
	Dim Dev2BatteryPercent As Int = CI_CoreInterface.GetBatLevelPercentDev2
	If ((Dev2BatteryPercent < 0) Or (Dev2BatteryPercent > 100)) Then
		Dev2BatLevel = "?? " & "%"
	Else
		Dev2BatLevel = Dev2BatteryPercent & "%"
	End If
	
	If (CI_CoreInterface.IsDev2Pants) Then
		Dev2IsIn = "Pants"
	Else If (CI_CoreInterface.IsDev2Shirt) Then
		Dev2IsIn = "Shirt"
	Else If (CI_CoreInterface.IsDev2Charging) Then
		Dev2IsIn = "Charger"
	End If

	If ( (Not(Dev2Reported)) And _
		(Dev2HwVer.Length > 0 And Dev2FwVer.Length>0 And Dev2BtVer.Length>0 And Dev2IsIn.Length>0 And Dev2BatLevel.Length>0) ) Then
		AddToStatusContent("Core 2 is in " & Dev2IsIn)
		AddToStatusContent("Core 2 HW Ver: " & Dev2HwVer)
		AddToStatusContent("Core 2 FW Ver: " & Dev2FwVer)
		AddToStatusContent("Core 2 BT Ver: " & Dev2BtVer)
		AddToStatusContent("Core 2 Battery: " & Dev2BatLevel)
		Dev2Reported = True
		ImpLog.LogInfo("PairingPage, *Core 2* info: " & Dev2IsIn & ", HW Ver: " & Dev2HwVer & ", FW Ver: " & Dev2FwVer & ", BT Ver: " & Dev2BtVer & ", Bat Level: " & Dev2BatLevel)
		If (Not(Dev2FwVer == EXPECTED_FW_VER)) Then
			ImpLog.LogWarn("PairingPage, Core 2 has unexpected FW ver: " & Dev2FwVer & " was expecting FW ver: " & EXPECTED_FW_VER)
			ImpToast.ShowWarning(Root, "Core 2 may need FW upgrade.")
		End If

		Dim BatteryPercentWarnLevel As Int = AppVars.SettingsGetBatteryLevelWarn
		If (Dev2BatteryPercent < BatteryPercentWarnLevel) Then
			ImpToast.ShowWarning(Root, "Core 2 battery is low (" & Dev2BatLevel & "), charge soon.")
		End If

		Dim FileName As String = GetBatLevelImageFileName(Dev2BatteryPercent)
		If (FileName.Length > 0) Then
			Dim LevelBitmap As Bitmap = xui.LoadBitmapResize(File.DirAssets, FileName, Dev2BatLevelB4XImageView.mBase.Width, Dev2BatLevelB4XImageView.mBase.Height, True)
			Dev2BatLevelB4XImageView.Bitmap = LevelBitmap
			Dev2BatLevelB4XImageView.mBase.Visible = True
		Else
			Dev2BatLevelB4XImageView.mBase.Visible = False
		End If
				
		If (AppVars.SettingsGetCalibrateAfterPair) Then
			AddToStatusContent("Writing calibration device 2")
			Dim RetValDev2 As Boolean = CalibrationHelper.SetCalibrationDev2(AppSensorCalibMap, False, True)
			If (Not(RetValDev2)) Then
				ImpToast.ShowWarning(Root, "Device 2 not calibrated. Verify it's in garment")
			End If

		Else
			ImpToast.ShowWarning(Root, "Not sending calibration data to device 2")
		End If
		
		
	End If
	UpdateDev2Status
	
End Sub


Sub Manager1_Disconnected
	LogBlePairInfo("Pairing Page manager 1 disconnected")
	CI_CoreInterface.Manager1_Disconnected
	AddToStatusContent("Device 1 Disconnected")
	PairingDeviceCustomListView.Clear
	If ((CurPairState == PAIR_STATE_CONNECTING_DEV_1)  And (AutoRetryCount < NUM_AUTO_RETRIES)) Then
		' disconnected while we were connecting, try to auto reconnect to same device.
		AutoRetryCount = AutoRetryCount + 1
		'ImpLog.LogDebug("AutoRetrying for dev 1, AutoRetryCount is: " & AutoRetryCount)
		StartStateConnectingDev1(Dev1Id)
	Else
		' we weren't trying to connect so just start scanning again
		StartStateScanDev1
		Dev1Clear
	End If
End Sub


Sub Manager2_Disconnected
	LogBlePairInfo("Pairing Page manager 2 disconnected")
	CI_CoreInterface.Manager2_Disconnected
	AddToStatusContent("Device 2 Disconnected")

	PairingDeviceCustomListView.Clear
	
	If ((CurPairState == PAIR_STATE_CONNECTING_DEV_2) And (AutoRetryCount < NUM_AUTO_RETRIES)) Then
		' disconnected while we were connecting, try to auto reconnect to same device.
		AutoRetryCount = AutoRetryCount + 1
		'ImpLog.LogDebug("AutoRetrying for dev 2, AutoRetryCount is: " & AutoRetryCount)
		StartStateConnectingDev2(Dev2Id)
	Else
		' we weren't trying to connect so just start scanning again
		StartStateScanDev1
		Dev2Clear
	End If
	
End Sub





