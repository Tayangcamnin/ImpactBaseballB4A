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
	
	Private Dev1MaxValues(15) As Int
	Private Dev2MaxValues(15) As Int
	Private UpdateAvatarTimer As Timer
	
	' min value accepted to pass test for the muscle.
	Private Const MUSCLE_TEST_MIN_PASS As Int = 2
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

	' Setup menu helper for this page
	MenuHelper.Initialize(Me)
	MenuHelper.SetItems(MenuHelper.MENU_HOME_AND_ABOUT_ARR)
	
	UpdateAvatarTimer.Initialize("UpdateAvatarTimer", 1000)

End Sub

'You can see the list of page related events in the B4XPagesManager object. The event name is B4XPage.

Private Sub B4XPage_Appear
	ImpLog.LogInfo("Dev Test Page Appear")
	
	Dim ArrIndex As Int
	For ArrIndex = 0 To Dev1MaxValues.Length-1
		Dev1MaxValues(ArrIndex) = 0
	Next

	For ArrIndex = 0 To Dev2MaxValues.Length-1
		Dev2MaxValues(ArrIndex) = 0
	Next

	
	
	If (Not(Utilities.AthleteCurrentIsSet)) Then
		' NPS TODO do something when no current athlete has been set
		ImpLog.LogError("DeviceTestPage - no current athlete has been set")
		ToastMessageShow("DeviceTestPage - no current athlete has been set", False)
		Return
	End If
	IsHittingSession = Utilities.AthleteCurrentIsHitting
	Dev1IsTop = CI_CoreInterface.IsDev1Shirt
	Dev2IsTop = CI_CoreInterface.IsDev2Shirt
	Dev1IsBottom = CI_CoreInterface.IsDev1Pants
	Dev2IsBottom = CI_CoreInterface.IsDev2Pants

	If (IsHittingSession) Then
		SessFrontAvatar.SetAllHittingMuscleLevels(AppConsts.MUSCLE_LEVEL_LOW, True, True)
		SessBackAvatar.SetAllHittingMuscleLevels(AppConsts.MUSCLE_LEVEL_LOW, True, True)
	Else
		' must be pitching session
		SessFrontAvatar.SetAllPitchingMuscleLevels(AppConsts.MUSCLE_LEVEL_LOW, True, True)
		SessBackAvatar.SetAllPitchingMuscleLevels(AppConsts.MUSCLE_LEVEL_LOW, True, True)
	End If


	If ((Not(Dev1IsTop)) And (Not(Dev1IsBottom))) Then
		ImpLog.LogError("Device Test page, Dev 1 isn't in a top or bottom its: " & CI_CoreInterface.devConnType1)
	End If
	If ((Not(Dev2IsTop)) And (Not(Dev2IsBottom))) Then
		ImpLog.LogError("Device Test page, Dev 2 isn't in a top or bottom its: " & CI_CoreInterface.devConnType2)
	End If
	
	If (Dev1IsTop) Then ImpLog.LogInfo("Device Test Page, Dev 1 is in Top")
	If (Dev1IsBottom) Then ImpLog.LogInfo("Device Test Page, Dev 1 is in Bottom")
	If (Dev2IsTop) Then ImpLog.LogInfo("Device Test Page, Dev 2 is in Top")
	If (Dev2IsBottom) Then ImpLog.LogInfo("Device Test Page, Dev 2 is in Bottom")

	CI_CoreInterface.EnableDataStreams(1)
	CI_CoreInterface.EnableDataStreams(2)
	
	UpdateAvatarTimer.Enabled = True
	
End Sub

Private Sub B4XPage_Disappear
	ImpLog.LogInfo("Dev Test Page Disapear")
	UpdateAvatarTimer.Enabled = False
End Sub

Private Sub DevTestPageRecordButton_Click
	B4XPages.ShowPage(PageConsts.RECORD_SESSION_PAGE_ID)
End Sub

Private Sub UpdateAvatarTimer_Tick
	ImpLog.LogInfo("UpdateAvatarTimer_tick")
	
	If (Dev1IsTop) Then
		' Top
		If (IsHittingSession) Then
			' Top Hitting
			UpdateHittingAvatarsForDevice(Dev1MaxValues, False)
		Else
			' Top Pitching
			UpdatePitchingAvatarsForDevice(Dev1MaxValues, False)
		End If
	Else If (Dev1IsBottom) Then
		' Bottom 
		If (IsHittingSession) Then
			' Bottom hitting
			UpdateHittingAvatarsForDevice(Dev1MaxValues, True)
		Else
			' Bottom Pitching
			UpdatePitchingAvatarsForDevice(Dev1MaxValues, True)
		End If
		
	Else
		' not top or bottom, probably in charger
	End If
	

	If (Dev2IsTop) Then
		' Top
		If (IsHittingSession) Then
			' Top Hitting
			UpdateHittingAvatarsForDevice(Dev2MaxValues, False)
		Else
			' Top Pitching
			UpdatePitchingAvatarsForDevice(Dev2MaxValues, False)
		End If
	Else If (Dev2IsBottom) Then
		' Bottom
		If (IsHittingSession) Then
			' Bottom hitting
			UpdateHittingAvatarsForDevice(Dev2MaxValues, True)
		Else
			' Bottom Pitching
			UpdatePitchingAvatarsForDevice(Dev2MaxValues, True)
		End If
	Else
		' not top or bottom, probably in charger
	End If

'	SessFrontAvatar.DrawWholeAvatar(True)
'	SessBackAvatar.DrawWholeAvatar(True)
End Sub

Sub b4xpage_MenuClick(Tag As String)
	MenuHelper.HandleClick(Tag)
End Sub

Public Sub Manager1_DataAvailable (ServiceId As String, Characteristics As Map)
	CI_CoreInterface.Manager1_DataAvailable(ServiceId, Characteristics)
	'ImpLog.LogInfo("Dev Test Page, Manager1 - data available")
	'logBodyData
	SaveMaxValues(CI_CoreInterface.muscleData1, Dev1MaxValues, "Device 1")
	
'	If (Dev1IsTop) Then
'		' top 
'		If (IsHittingSession) Then
'			' top hitting
'			UpdateHittingAvatarsForDevice(CI_CoreInterface.muscleData1, False)
'		Else
'			' top pitching
'		End If
'	Else If Dev1IsBottom Then
'		' bottom
'		If (IsHittingSession) Then
'			' bottom hitting
'			UpdateHittingAvatarsForDevice(CI_CoreInterface.muscleData1, True)
'		Else
'			' Bottom pitching
'		End If
'	Else 
'		' Dev 1 not top or bottom maybe its charging
'	End If
'	Sleep(0)
	
End Sub

Public Sub Manager2_DataAvailable (ServiceId As String, Characteristics As Map)
	
	CI_CoreInterface.Manager2_DataAvailable(ServiceId, Characteristics)
	
	
	'ImpLog.LogInfo("Dev Test Page, Manager2 - data available")
	'logBodyData
	SaveMaxValues(CI_CoreInterface.muscleData2, Dev2MaxValues, "Device 2")
	
'	If (Dev2IsTop) Then
'		' top
'		If (IsHittingSession) Then
'			UpdateHittingAvatarsForDevice(CI_CoreInterface.muscleData2, False)
'		Else
'			' top pitching
'		End If
'	Else If Dev2IsBottom Then
'		' bottom
'		If (IsHittingSession) Then
'			' bottom hitting
'			UpdateHittingAvatarsForDevice(CI_CoreInterface.muscleData2, True)
'		Else
'			' Bottom pitching
'		End If
'	Else
'		' dev 2 not top or bottom, maybe its charging
'	End If
'
'	Sleep(0)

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

Private Sub UpdateHittingAvatarsForDevice(DeviceSensorValArr() As Int, IsBottom As Boolean)
	If (IsBottom) Then
		' Bottom core
		Dim SensorIndex As Int
		For SensorIndex = 0 To DeviceSensorValArr.Length-1
			'ImpLog.LogInfo("Dev 2 Hitting Bottom Sensor " & SensorIndex & " = " & CI_CoreInterface.muscleData1(SensorIndex))
			If (DeviceSensorValArr(SensorIndex) >= MUSCLE_TEST_MIN_PASS) Then
				'ImpLog.LogInfo("Device Test Page Dev 2 (Bottom) Found active muscle at index: " & SensorIndex)
				Dim FrontAvatarMuscleId As Int = SessionHelper.MapHitterBottomSensorIdToFrontAvatarMuscleId(SensorIndex)
				If (Not(FrontAvatarMuscleId == FrontAvatarHelper.FT_INVALID)) Then
					' muscle for front avatar
					SessFrontAvatar.SetMuscleLevel(FrontAvatarMuscleId, AppConsts.MUSCLE_LEVEL_HIGH, True)
				Else
					' muscle for back avatar
					Dim BackAvatarMuscleId As Int = SessionHelper.MapHitterBottomSensorIdToBackAvatarMuscleId(SensorIndex)
					SessBackAvatar.SetMuscleLevel(BackAvatarMuscleId, AppConsts.MUSCLE_LEVEL_HIGH, True)
				End If
			End If
		Next
	Else 
		' top core
		Dim SensorIndex As Int
		For SensorIndex = 0 To DeviceSensorValArr.Length-1
			'ImpLog.LogInfo("Dev 2 Hitting Bottom Sensor " & SensorIndex & " = " & CI_CoreInterface.muscleData1(SensorIndex))
			If (DeviceSensorValArr(SensorIndex) >= MUSCLE_TEST_MIN_PASS) Then
				'ImpLog.LogInfo("Device Test Page Dev 2 (top) Found active muscle at index: " & SensorIndex)
				Dim FrontAvatarMuscleId As Int = SessionHelper.MapHitterTopSensorIdToFrontAvatarMuscleId(SensorIndex)
				If (Not(FrontAvatarMuscleId == FrontAvatarHelper.FT_INVALID)) Then
					'must be muscle for front avatar
					SessFrontAvatar.SetMuscleLevel(FrontAvatarMuscleId, AppConsts.MUSCLE_LEVEL_HIGH, True)
				Else
					' must be muscle for back avatar
					Dim BackAvatarMuscleId As Int = SessionHelper.MapHitterTopSensorIdToBackAvatarMuscleId(SensorIndex)
					SessBackAvatar.SetMuscleLevel(BackAvatarMuscleId, AppConsts.MUSCLE_LEVEL_HIGH, True)
				End If
			End If
		Next
		
	End If
		
End Sub

Private Sub UpdatePitchingAvatarsForDevice(DeviceSensorValArr() As Int, IsBottom As Boolean)
	If (IsBottom) Then
		' Bottom core
		Dim SensorIndex As Int
		For SensorIndex = 0 To DeviceSensorValArr.Length-1
			'ImpLog.LogInfo("Dev 2 Hitting Bottom Sensor " & SensorIndex & " = " & CI_CoreInterface.muscleData1(SensorIndex))
			If (DeviceSensorValArr(SensorIndex) >= MUSCLE_TEST_MIN_PASS) Then
				'ImpLog.LogInfo("Device Test Page Dev 2 (Bottom) Found active muscle at index: " & SensorIndex)
				Dim FrontAvatarMuscleId As Int = SessionHelper.MapPitcherBottomSensorIdToFrontAvatarMuscleId(SensorIndex)
				If (Not(FrontAvatarMuscleId == FrontAvatarHelper.FT_INVALID)) Then
					' muscle for front avatar
					SessFrontAvatar.SetMuscleLevel(FrontAvatarMuscleId, AppConsts.MUSCLE_LEVEL_HIGH, True)
				Else
					' muscle for back avatar
					Dim BackAvatarMuscleId As Int = SessionHelper.MapPitcherBottomSensorIdToBackAvatarMuscleId(SensorIndex)
					SessBackAvatar.SetMuscleLevel(BackAvatarMuscleId, AppConsts.MUSCLE_LEVEL_HIGH, True)
				End If
			End If
		Next
	Else 
		' top core
		Dim SensorIndex As Int
		For SensorIndex = 0 To DeviceSensorValArr.Length-1
			'ImpLog.LogInfo("Dev 2 Hitting Bottom Sensor " & SensorIndex & " = " & CI_CoreInterface.muscleData1(SensorIndex))
			If (DeviceSensorValArr(SensorIndex) >= MUSCLE_TEST_MIN_PASS) Then
				'ImpLog.LogInfo("Device Test Page Dev 2 (top) Found active muscle at index: " & SensorIndex)
				Dim FrontAvatarMuscleId As Int = SessionHelper.MapPitcherTopSensorIdToFrontAvatarMuscleId(SensorIndex)
				If (Not(FrontAvatarMuscleId == FrontAvatarHelper.FT_INVALID)) Then
					'must be muscle for front avatar
					SessFrontAvatar.SetMuscleLevel(FrontAvatarMuscleId, AppConsts.MUSCLE_LEVEL_HIGH, True)
				Else
					' must be muscle for back avatar
					Dim BackAvatarMuscleId As Int = SessionHelper.MapPitcherTopSensorIdToBackAvatarMuscleId(SensorIndex)
					SessBackAvatar.SetMuscleLevel(BackAvatarMuscleId, AppConsts.MUSCLE_LEVEL_HIGH, True)
				End If
			End If
		Next
		
	End If
		
End Sub



Public Sub logBodyData
	For i = 0 To 14
		If  CI_CoreInterface.muscleData1(i) > 0 Then ImpLog.LogCatInfo("muscleData1-" & i & " = " & CI_CoreInterface.muscleData1(i), ImpLog.LOG_CAT_BLE)
	Next
	For i = 0 To 14
		If  CI_CoreInterface.muscleData2(i) > 0 Then ImpLog.LogCatInfo("muscleData2-" & i & " = " & CI_CoreInterface.muscleData2(i), ImpLog.LOG_CAT_BLE)
	Next
	ImpLog.LogCatInfo("HR1 = " & CI_CoreInterface.hr1, ImpLog.LOG_CAT_BLE)
	ImpLog.LogCatInfo("BR1 = " & CI_CoreInterface.br1, ImpLog.LOG_CAT_BLE)
	ImpLog.LogCatInfo("HR2 = " & CI_CoreInterface.hr2, ImpLog.LOG_CAT_BLE)
	ImpLog.LogCatInfo("BR2 = " & CI_CoreInterface.br2, ImpLog.LOG_CAT_BLE)
End Sub
