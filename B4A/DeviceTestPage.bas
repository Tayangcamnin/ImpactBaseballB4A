B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=12.8
@EndOfDesignText@
Sub Class_Globals
	Private Root As B4XView 'ignore
	Private xui As XUI 'ignore
	Private DevTestPageRecordButton As Button 'ignore
	Private MenuHelper As PageMenuHelper
	
	Private DevTestPageInstructionsLabel As Label 'ignore
	Private DevTestBackAvatarPanel As Panel 'ignore
	Private DevTestFrontAvatarPanel As Panel 'ignore
	
	Private SessFrontAvatar As FrontAvatar
	Private SessBackAvatar As BackAvatar
	
	Private IsHittingSession As Boolean = True
	Private Dev1IsTop As Boolean
	Private Dev2IsTop As Boolean
	Private Dev1IsBottom As Boolean
	Private Dev2IsBottom As Boolean
	
	' NPS TODO should use SessionHelper.SESSION_BOTTOM_NUM_SENSORS Or SESSION_TOP_NUM_SENSORS here
	' rather than hardcoding 15, or maybe use a list
	Private Dev1MaxValues(15) As Int
	Private Dev2MaxValues(15) As Int
	
	Private Dev1MinValues(15) As Int
	Private Dev2MinValues(15) As Int
	
	Private UpdateAvatarTimer As Timer
	
	' min value accepted to pass test for the muscle.
	Private Const MUSCLE_TEST_MIN_PASS As Int = 2
	
	Private MENU_MANUAL_CALIB_START As String = "Calibrate"
	
End Sub

'You can add more parameters here.
Public Sub Initialize As Object
	Return Me
End Sub

'This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	'load the layout to Root
	Root.LoadLayout(PageConsts.DEVICE_TEST_LAYOUT_NAME)
	
	' Set the page background color
	Root.Color = AppConsts.DEFAULT_PAGE_BG_RGB
	B4XPages.SetTitle(Me, PageConsts.DEVICE_TEST_PAGE_TITLE)
	
	' Setup the start test buttons
	Dim ButDraw As ColorDrawable
	ButDraw.Initialize(AppConsts.DEFAULT_BUTTON_BG_ARGB, AppConsts.DEFAULT_BUTTON_RADIUS)
	DevTestPageRecordButton.Background = ButDraw
	DevTestPageRecordButton.Height = AppConsts.DEFAULT_BUTTON_HEIGHT

	DevTestFrontAvatarPanel.Top = DevTestPageInstructionsLabel.Top + DevTestPageInstructionsLabel.Height + AppConsts.DEFAULT_CONTROL_SPACING
	DevTestFrontAvatarPanel.Width = 100%x / 2 - AppConsts.DEFAULT_CONTROL_SPACING
	DevTestFrontAvatarPanel.Left = AppConsts.DEFAULT_CONTROL_SPACING

	DevTestBackAvatarPanel.Top = DevTestFrontAvatarPanel.Top
	DevTestBackAvatarPanel.Width = 100%x / 2 - AppConsts.DEFAULT_CONTROL_SPACING
	DevTestBackAvatarPanel.Left = DevTestFrontAvatarPanel.Left + DevTestFrontAvatarPanel.Width

	SessFrontAvatar.Initialize(DevTestFrontAvatarPanel)
	SessFrontAvatar.LoadBitmapsAutoScale
	SessFrontAvatar.DrawWholeAvatar(True)
	
	SessBackAvatar.Initialize(DevTestBackAvatarPanel)
	SessBackAvatar.LoadBitmapsAutoScale
	SessBackAvatar.DrawWholeAvatar(True)

	Dim ArrIndex As Int
	For ArrIndex = 0 To Dev1MaxValues.Length-1
		Dev1MaxValues(ArrIndex) = 0
	Next

	For ArrIndex = 0 To Dev2MaxValues.Length-1
		Dev2MaxValues(ArrIndex) = 0
	Next

	For ArrIndex = 0 To Dev1MinValues.Length-1
		Dev1MinValues(ArrIndex) = AppConsts.MAX_INT
	Next
	
	For ArrIndex = 0 To Dev2MinValues.Length-1
		Dev2MinValues(ArrIndex) = AppConsts.MAX_INT
	Next
	
	' Setup menu helper for this page
	MenuHelper.Initialize(Me)
	
	Dim DevTestPageMenuItems() As String = Array As String(MenuHelper.MENU_BAR_HOME, MENU_MANUAL_CALIB_START, MenuHelper.MENU_ABOUT)
	MenuHelper.SetItems(DevTestPageMenuItems)

	
	UpdateAvatarTimer.Initialize("UpdateAvatarTimer", 1000)

End Sub

'You can see the list of page related events in the B4XPagesManager object. The event name is B4XPage.

Private Sub B4XPage_Appear
	ImpLog.LogPageAppear(B4XPages.GetPageId(Me))

	Dim ArrIndex As Int
	For ArrIndex = 0 To Dev1MaxValues.Length-1
		Dev1MaxValues(ArrIndex) = 0
	Next

	For ArrIndex = 0 To Dev2MaxValues.Length-1
		Dev2MaxValues(ArrIndex) = 0
	Next

	For ArrIndex = 0 To Dev1MinValues.Length-1
		Dev1MinValues(ArrIndex) = AppConsts.MAX_INT
	Next
	
	For ArrIndex = 0 To Dev2MinValues.Length-1
		Dev2MinValues(ArrIndex) = AppConsts.MAX_INT
	Next
	
	
	If (Not(Utilities.AthleteCurrentIsSet)) Then
		' NPS TODO do something when no current athlete has been set
		ImpLog.LogError("DeviceTestPage - no current athlete has been set")
		ImpToast.ShowError(Root, "DeviceTestPage - no current athlete has been set")
		Return
	End If
	IsHittingSession = Utilities.AthleteCurrentIsHitting
	Dev1IsTop = CI_CoreInterface.IsDev1Shirt
	Dev2IsTop = CI_CoreInterface.IsDev2Shirt
	Dev1IsBottom = CI_CoreInterface.IsDev1Pants
	Dev2IsBottom = CI_CoreInterface.IsDev2Pants

	If (IsHittingSession) Then
		SessionHelper.SetDefaultMapsToHitting
	Else
		' must be pitching session
		SessionHelper.SetDefaultMapsToPitching
	End If
	
	SessFrontAvatar.SetAllDefaultMuscleLevels(AppConsts.MUSCLE_LEVEL_LOW, True, True)
	SessBackAvatar.SetAllDefaultMuscleLevels(AppConsts.MUSCLE_LEVEL_LOW, True, True)

	If ((Not(Dev1IsTop)) And (Not(Dev1IsBottom))) Then
		ImpLog.LogWarn("Device Test page, Dev 1 isn't in a top or bottom its: " & CI_CoreInterface.GetDevConnType1)
	End If
	If ((Not(Dev2IsTop)) And (Not(Dev2IsBottom))) Then
		ImpLog.LogWarn("Device Test page, Dev 2 isn't in a top or bottom its: " & CI_CoreInterface.GetDevConnType2)
	End If
	
	If (Dev1IsTop) Then ImpLog.LogInfo("Device Test Page, Dev 1 is in Top")
	If (Dev1IsBottom) Then ImpLog.LogInfo("Device Test Page, Dev 1 is in Bottom")
	If (Dev2IsTop) Then ImpLog.LogInfo("Device Test Page, Dev 2 is in Top")
	If (Dev2IsBottom) Then ImpLog.LogInfo("Device Test Page, Dev 2 is in Bottom")

	CI_CoreInterface.EnableDataStreams(1)
	CI_CoreInterface.EnableDataStreams(2)
	
	UpdateAvatarTimer.Enabled = True
	
	Dim CalibPrompt As Boolean = AppVars.SettingsGetPromptIfNoAthleteCalib
	If (CalibPrompt) Then
		Dim AhtleteAppCalibMap As Map = Utilities.AthleteCurrentGetAppCalibMapFromDb(False)
		If (AhtleteAppCalibMap == Null Or (Not(AhtleteAppCalibMap.IsInitialized))) Then
			' prompt to calibrate
			Wait For (ShowCalibratePrompt) Complete (Result As Boolean)
			If (Result) Then
				B4XPages.ShowPage(PageConsts.CALIBRATE_PAGE_ID)
			End If
		End If
	End If
	
End Sub

Private Sub B4XPage_Disappear
	ImpLog.LogPageDisappear(B4XPages.GetPageId(Me))
	UpdateAvatarTimer.Enabled = False
End Sub


' The user tapped the Record Session button.
Private Sub DevTestPageRecordButton_Click
	
	If (AppVars.SettingsGetLandscapeRecordSession) Then
		' The setting to record sessions in landscape mode is on
		' so we may need to set the phone to landscape.  
		If (UiHelper.PhoneIsPortrait) Then
			' phone is portrait but user wants landscape so set it.
			' This will automatically close all pages and open the 
			' main page (dashboard page). that page will need to detect 
			' that we want it to open the record session page
			Dim DashboardPage As B4XMainPage = B4XPages.GetPage(PageConsts.DASHBOARD_PAGE_ID)
			DashboardPage.ForceOpenRecordSession
			UiHelper.PhoneSetToLandscape
		Else
			B4XPages.ShowPage(PageConsts.RECORD_SESSION_PAGE_ID)
		End If
	Else
		If (UiHelper.PhoneIsLandScape) Then
			' phone is landscape but user wants portrait so set it.
			' This will automatically close all pages and open the
			' main page (dashboard page). that page will need to detect
			' that we want it to open the record session page
			Dim DashboardPage As B4XMainPage = B4XPages.GetPage(PageConsts.DASHBOARD_PAGE_ID)
			DashboardPage.ForceOpenRecordSession
			UiHelper.PhoneSetToPortrait
		Else
			B4XPages.ShowPage(PageConsts.RECORD_SESSION_PAGE_ID)
		End If
	End If

End Sub


' Called periodically via the UpdateAvatarTimer.  This routines updates the avatar to reflect muscle sensors
Private Sub UpdateAvatarTimer_Tick
	ImpLog.LogVerbose("UpdateAvatarTimer_tick")
	
	If (Dev1IsTop) Then
		' Top
		UpdateDefaultAvatarsForDevice(Dev1MaxValues, False)
	Else If (Dev1IsBottom) Then
		' Bottom 
		UpdateDefaultAvatarsForDevice(Dev1MaxValues, True)
	Else
		' not top or bottom, probably in charger
	End If
	

	If (Dev2IsTop) Then
		' Top
		UpdateDefaultAvatarsForDevice(Dev2MaxValues, False)
	Else If (Dev2IsBottom) Then
		' Bottom
		UpdateDefaultAvatarsForDevice(Dev2MaxValues, True)
	Else
		' not top or bottom, probably in charger
	End If

End Sub

Sub b4xpage_MenuClick(Tag As String)
	
	If (Not(MenuHelper.HandleClick(Tag))) Then
		If (Tag == MENU_MANUAL_CALIB_START) Then
			B4XPages.ShowPage(PageConsts.CALIBRATE_PAGE_ID)
		End If
	End If

End Sub


Private Sub SaveMaxValues(DeviceSensorValArr() As Int, MaxSensorValArr() As Int, LogTag As String)
	Dim SensorIndex As Int
	For SensorIndex = 0 To DeviceSensorValArr.Length-1
		'ImpLog.LogInfo("Dev 2 Hitting Bottom Sensor " & SensorIndex & " = " & CI_CoreInterface.muscleData1(SensorIndex))
		If (DeviceSensorValArr(SensorIndex) > MaxSensorValArr(SensorIndex)) Then
			ImpLog.LogInfo("Device Test Page, " & LogTag & " Found max value for sensor " & SensorIndex & " val: " & DeviceSensorValArr(SensorIndex))
			MaxSensorValArr(SensorIndex) = DeviceSensorValArr(SensorIndex)	
		End If
	Next
End Sub


Private Sub SaveMinValues(DeviceSensorValArr() As Int, MinSensorValArr() As Int, LogTag As String)
	Dim SensorIndex As Int
	For SensorIndex = 0 To DeviceSensorValArr.Length-1
		'ImpLog.LogInfo("Dev 2 Hitting Bottom Sensor " & SensorIndex & " = " & CI_CoreInterface.muscleData1(SensorIndex))
		If ((DeviceSensorValArr(SensorIndex) <> 0) And (DeviceSensorValArr(SensorIndex) < MinSensorValArr(SensorIndex))) Then
			ImpLog.LogInfo("Device Test Page, " & LogTag & " Found min value for sensor " & SensorIndex & " val: " & DeviceSensorValArr(SensorIndex))
			MinSensorValArr(SensorIndex) = DeviceSensorValArr(SensorIndex)	
		End If
	Next
End Sub




' updates the avatar muscles for the default motion (Pitching or Hitting) to reflect device sensor values
Private Sub UpdateDefaultAvatarsForDevice(DeviceSensorValArr() As Int, IsBottom As Boolean)
	If (IsBottom) Then
		' Bottom core
		Dim SensorIndex As Int
		For SensorIndex = 0 To DeviceSensorValArr.Length-1
			'ImpLog.LogInfo("Dev 2 Hitting Bottom Sensor " & SensorIndex & " = " & CI_CoreInterface.muscleData1(SensorIndex))
			Dim MuscleLevelBot As Int = SessionHelper.SensorValueToMuscleLevel(DeviceSensorValArr(SensorIndex))
			If (DeviceSensorValArr(SensorIndex) >= MUSCLE_TEST_MIN_PASS) Then
				'ImpLog.LogInfo("Device Test Page Dev 2 (Bottom) Found active muscle at index: " & SensorIndex)
				Dim FrontAvatarMuscleId As Int = SessionHelper.MapDefaultBottomSensorIdToFrontAvatarMuscleId(SensorIndex)
				If (Not(FrontAvatarMuscleId == FrontAvatarHelper.FT_INVALID)) Then
					' muscle for front avatar
					'SessFrontAvatar.SetMuscleLevel(FrontAvatarMuscleId, AppConsts.MUSCLE_LEVEL_HIGH, True)
					SessFrontAvatar.SetMuscleLevel(FrontAvatarMuscleId, MuscleLevelBot, True)
					
				Else
					' muscle for back avatar
					Dim BackAvatarMuscleId As Int = SessionHelper.MapDefaultBottomSensorIdToBackAvatarMuscleId(SensorIndex)
					SessBackAvatar.SetMuscleLevel(BackAvatarMuscleId, MuscleLevelBot, True)
				End If
			End If
		Next
	Else 
		' top core
		Dim SensorIndex As Int
		For SensorIndex = 0 To DeviceSensorValArr.Length-1
			'ImpLog.LogInfo("Dev 2 Hitting Bottom Sensor " & SensorIndex & " = " & CI_CoreInterface.muscleData1(SensorIndex))
			Dim MuscleLevelTop As Int = SessionHelper.SensorValueToMuscleLevel(DeviceSensorValArr(SensorIndex))
			If (DeviceSensorValArr(SensorIndex) >= MUSCLE_TEST_MIN_PASS) Then
				'ImpLog.LogInfo("Device Test Page Dev 2 (top) Found active muscle at index: " & SensorIndex)
				
				'LogColor("Device Test Page (top) Found active muscle at index: " & SensorIndex, Colors.RGB(100, 100, 255))
				
				Dim FrontAvatarMuscleId As Int = SessionHelper.MapDefaultTopSensorIdToFrontAvatarMuscleId(SensorIndex)
				If (Not(FrontAvatarMuscleId == FrontAvatarHelper.FT_INVALID)) Then
					'must be muscle for front avatar
					SessFrontAvatar.SetMuscleLevel(FrontAvatarMuscleId, MuscleLevelTop, True)
				Else
					' must be muscle for back avatar
					Dim BackAvatarMuscleId As Int = SessionHelper.MapDefaultTopSensorIdToBackAvatarMuscleId(SensorIndex)
					SessBackAvatar.SetMuscleLevel(BackAvatarMuscleId, MuscleLevelTop, True)
				End If
			End If
		Next
		
	End If
		
End Sub


Private Sub LogBleDevTestInfo(Msg As String) 'ignore
	ImpLog.LogCatInfo(Msg, ImpLog.LOG_CAT_BLE_TESTING)
End Sub

Private Sub LogBleDevTestWarn(Msg As String) 'ignore
	ImpLog.LogCatWarn(Msg, ImpLog.LOG_CAT_BLE_TESTING)
End Sub


Private Sub LogBleDevTestError(Msg As String) 'ignore
	ImpLog.LogCatError(Msg, ImpLog.LOG_CAT_BLE_TESTING)
End Sub

Private Sub LogBleDevTestVerbose(Msg As String) 'ignore
	ImpLog.LogCatVerbose(Msg, ImpLog.LOG_CAT_BLE_TESTING)
End Sub



'Public Sub logBodyData
'	For i = 0 To 14
'		If  CI_CoreInterface.muscleData1(i) > 0 Then ImpLog.LogCatInfo("muscleData1-" & i & " = " & CI_CoreInterface.muscleData1(i), ImpLog.LOG_CAT_BLE)
'	Next
'	For i = 0 To 14
'		If  CI_CoreInterface.muscleData2(i) > 0 Then ImpLog.LogCatInfo("muscleData2-" & i & " = " & CI_CoreInterface.muscleData2(i), ImpLog.LOG_CAT_BLE)
'	Next
'	ImpLog.LogCatInfo("HR1 = " & CI_CoreInterface.hr1, ImpLog.LOG_CAT_BLE)
'	ImpLog.LogCatInfo("BR1 = " & CI_CoreInterface.br1, ImpLog.LOG_CAT_BLE)
'	ImpLog.LogCatInfo("HR2 = " & CI_CoreInterface.hr2, ImpLog.LOG_CAT_BLE)
'	ImpLog.LogCatInfo("BR2 = " & CI_CoreInterface.br2, ImpLog.LOG_CAT_BLE)
'End Sub

' Call like this: 
'    Wait For (ShowDisconnectMessage(1)) Complete (Result As Boolean)
' If Result is True then user confirmed
' If Result is False then user cancled
Private Sub ShowDisconnectMessage(DeviceNumber As Int) As ResumableSub
	Dim ConfirmMsgBox As Object = xui.Msgbox2Async("Core device " & DeviceNumber & " has disconnected." & CRLF & "Check the following and then re-pair devices:" & CRLF & _
									               "- Both devices have been firmly inserted into athlete's garment." & CRLF & _
												   "- Core devices are charged." & CRLF & _
												   "- Athlete wearing garment is within 20 feet of this app.", _
												   "Core Disconnected", "OK", "", "", Null)
	Wait For (ConfirmMsgBox) Msgbox_Result(Result As Int)
	'If (Not(Result == xui.DialogResponse_POSITIVE)) Then
	'	Return False
	'End If
	Return True

End Sub

' Call like this: 
'    Wait For (ShowCalibratePrompt) Complete (Result As Boolean)
' If Result is True then user wants to calibrate
' If Result is False then user does not want to calibrate
Private Sub ShowCalibratePrompt As ResumableSub
	Dim PromptMsgBox As Object = xui.Msgbox2Async("Athlete has not calibrated yet, calibrate now? " & CRLF & _
	                                              "The default calibration will be used until the athlete calibrates.", _
												  "No Athlete Calibration", "Yes", "No, don't ask this", "No",  Null)
	Wait For (PromptMsgBox) Msgbox_Result(Result As Int)
	If (Result == xui.DialogResponse_Positive) Then
		Return True
	Else if (Result == xui.DialogResponse_Cancel) Then
		' no and don't ask again
		AppVars.SettingsSetPromptIfNoAthleteCalib(False)
		Return False
	Else if (Result == xui.DialogResponse_Negative) Then
		Return False
	End If
	
	Return True
End Sub



''''''''''''''''''''' Subroutines for BLE comm with core device below here ''''''''''''''''''''''''''''''


Public Sub Manager1_DataAvailable (ServiceId As String, Characteristics As Map)
	LogBleDevTestVerbose("Device Test Page, Manager1_DataAvailable for service ID: " & ServiceId)
	CI_CoreInterface.Manager1_DataAvailable(ServiceId, Characteristics)
	
	
'	LogColor("DataFromManager1 Index 10: " & CI_CoreInterface.muscleData1(10), Colors.Red)
'	LogColor("DataFromManager1 Index 7: " & CI_CoreInterface.muscleData1(7), Colors.Red)
'	Log("-")
	
	SaveMaxValues(CI_CoreInterface.muscleData1, Dev1MaxValues, "Device 1")
	SaveMinValues(CI_CoreInterface.muscleData1, Dev1MinValues, "Device 1")
End Sub

Public Sub Manager2_DataAvailable (ServiceId As String, Characteristics As Map)
	LogBleDevTestVerbose("Device Test Page, Manager2_DataAvailable for service ID: " & ServiceId)
	CI_CoreInterface.Manager2_DataAvailable(ServiceId, Characteristics)
	SaveMaxValues(CI_CoreInterface.muscleData2, Dev2MaxValues, "Device 2")
	SaveMinValues(CI_CoreInterface.muscleData2, Dev2MinValues, "Device 2")
End Sub

Public Sub Manager1_Disconnected
	LogBleDevTestWarn("DeviceTestPage, Manager1_Disconnected")
	CI_CoreInterface.Manager1_Disconnected
	Wait For (ShowDisconnectMessage(1)) Complete (Result As Boolean)
	B4XPages.ClosePage(Me)
End Sub


Public Sub Manager2_Disconnected
	LogBleDevTestWarn("DeviceTestPage, Manager2_Disconnected")
	CI_CoreInterface.Manager2_Disconnected
	Wait For (ShowDisconnectMessage(2)) Complete (Result As Boolean)
	B4XPages.ClosePage(Me)
End Sub
