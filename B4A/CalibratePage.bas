B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
Sub Class_Globals
	Private Root As B4XView 'ignore
	Private xui As XUI 'ignore
	
	Private MenuHelper As PageMenuHelper

	Private CalibrateInstructionLabel As Label 'ignore
	Private CalibrateStartLabel As Label 'ignore
	Private CalibrateStopLabel As Label 'ignore
	Private CalibrateSaveLabel As Label 'ignore
	
	' Video player stuff
	Private CalibrateVideoPanel As Panel 'ignore
	Private CalibrateSimpleExoPlayerView As SimpleExoPlayerView 'ignore
	Private CalibVidPlayer As SimpleExoPlayer
	
	Private CalibrateCounterLabel As Label 'ignore

	Private CalibTimer As Timer
	Private Const CALIB_TIMER_INTERVAL_MS As Long = 1000   ' timer goes off every 1000ms (1 second)
End Sub

'You can add more parameters here.
Public Sub Initialize As Object
	Return Me
End Sub

'This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	
	'load the layout to Root
	Root.LoadLayout(PageConsts.CALIBRATE_LAYOUT_NAME)
	
	' Set the page background color
	Root.Color = AppConsts.DEFAULT_PAGE_BG_RGB
	B4XPages.SetTitle(Me, PageConsts.CALIBRATE_PAGE_TITLE)
	
	' Setup menu helper for this page
	MenuHelper.Initialize(Me)
	MenuHelper.SetItems(MenuHelper.MENU_HOME_AND_ABOUT_ARR)
	
	CalibTimer.Initialize("CalibTimer", CALIB_TIMER_INTERVAL_MS)
End Sub

Private Sub B4XPage_Appear
	ImpLog.LogPageAppear(B4XPages.GetPageId(Me))
	
	CalibVidPlayer.Initialize("CalibVidPlayer")
	CalibVidPlayer.Prepare(CalibVidPlayer.CreateFileSource(File.DirAssets, "calibrate_model_video.mp4"))
	CalibrateSimpleExoPlayerView.Player = CalibVidPlayer
	CalibVidPlayer.Position = 0
	CalibVidPlayer.Volume = 0.0

	UiHelper.LabelButtonEnable(CalibrateStartLabel, True)
	UiHelper.LabelButtonEnable(CalibrateStopLabel, False)
	UiHelper.LabelButtonEnable(CalibrateSaveLabel, False)
	
	CalibrateCounterLabel.Text = "00:00"
	
	CI_CoreInterface.CalibRawTrackingEnableDataStreams(1)
	CI_CoreInterface.CalibRawTrackingEnableDataStreams(2)
End Sub


Private Sub B4XPage_Disappear
	ImpLog.LogPageDisappear(B4XPages.GetPageId(Me))
	
	CI_CoreInterface.CalibRawTrackingDisableDataStreams(1)
	CI_CoreInterface.CalibRawTrackingDisableDataStreams(2)
	
	CalibVidPlayer.Pause
	CalibVidPlayer.Release
	CalibTimer.Enabled = False
	
End Sub


Sub b4xpage_MenuClick(Tag As String)
	If (Not(MenuHelper.HandleClick(Tag))) Then
		' unexpected menu item 
	End If

End Sub

Private Sub CalibTimer_Tick
	
	Dim TimeLeftMs As Long = UpdateCounter
	'LogColor("Tick MS Left: " & TimeLeftMs, Colors.Blue)
	If (TimeLeftMs <= 100) Then
		DoStopCalib
	End If
End Sub

' Call like this: 
'    Wait For (ShowDisconnectMessage(1)) Complete (Result As Boolean)
' If Result is True then user confirmed
' If Result is False then user cancled
Private Sub ShowDisconnectMessage(DeviceNumber As Int) As ResumableSub
	Dim ConfirmMsgBox As Object = xui.Msgbox2Async("Core device " & DeviceNumber & " has disconnected." & CRLF & "Check the following and then go back to re-pair devices:" & CRLF & _
									               "- Both devices have been firmly inserted into athlete's garment." & CRLF & _
												   "- Core devices are charged." & CRLF & _
												   "- Athlete wearing garment is within 20 feet of this app.", _
												   "Core Disconnected", "OK", "", "", Null)
	Wait For (ConfirmMsgBox) Msgbox_Result(Result As Int)
	Return True
End Sub

' Update the counter label with the number of minutes and seconds left 
' in the video.  
' Return the nubmer of MS left in the video
Private Sub UpdateCounter As Long
	Dim TotalMs As Long = CalibVidPlayer.Duration
	Dim CurrentMs As Long = CalibVidPlayer.Position
	Dim TimeLeftMs As Long = TotalMs - CurrentMs
	Dim TimeLeftSec As Long = Round(TimeLeftMs / 1000)
	Dim TimeLeftMin As Long = TimeLeftSec / 60
	TimeLeftSec = TimeLeftSec - (TimeLeftMin * 60)
	
	Dim CounterStr As String = NumberFormat(TimeLeftMin, 2, 0) & ":" & NumberFormat(TimeLeftSec, 2, 0)
	
	CalibrateCounterLabel.Text = CounterStr
	
	Return TimeLeftMs
End Sub

'''''''''''''''''''' Logging subroutines for this page '''''''''''''''''''''''''''''''''''''''''''''''''

Private Sub LogBleCalibInfo(Msg As String) 'ignore
	ImpLog.LogCatInfo(Msg, ImpLog.LOG_CAT_BLE_TESTING)
End Sub

Private Sub LogBleCalibWarn(Msg As String) 'ignore
	ImpLog.LogCatWarn(Msg, ImpLog.LOG_CAT_BLE_TESTING)
End Sub


Private Sub LogBleCalibError(Msg As String) 'ignore
	ImpLog.LogCatError(Msg, ImpLog.LOG_CAT_BLE_TESTING)
End Sub

Private Sub LogBleCalibVerbose(Msg As String) 'ignore
	ImpLog.LogCatVerbose(Msg, ImpLog.LOG_CAT_BLE_TESTING)
End Sub


''''''''''''''''''''' Subroutines for BLE comm with core device below here ''''''''''''''''''''''''''''''


Public Sub Manager1_DataAvailable (ServiceId As String, Characteristics As Map)
	LogBleCalibVerbose("Calibrate Page, Manager1_DataAvailable for service ID: " & ServiceId)
	CI_CoreInterface.Manager1_DataAvailable(ServiceId, Characteristics)
	
	
'	LogColor("DataFromManager1 Index 10: " & CI_CoreInterface.muscleData1(10), Colors.Red)
'	LogColor("DataFromManager1 Index 7: " & CI_CoreInterface.muscleData1(7), Colors.Red)
'	Log("-")
	
'	SaveMaxValues(CI_CoreInterface.muscleData1, Dev1MaxValues, "Device 1")
'	SaveMinValues(CI_CoreInterface.muscleData1, Dev1MinValues, "Device 1")
End Sub

Public Sub Manager2_DataAvailable (ServiceId As String, Characteristics As Map)
	LogBleCalibVerbose("Calibrate Page, Manager2_DataAvailable for service ID: " & ServiceId)
	CI_CoreInterface.Manager2_DataAvailable(ServiceId, Characteristics)
	'SaveMaxValues(CI_CoreInterface.muscleData2, Dev2MaxValues, "Device 2")
	'SaveMinValues(CI_CoreInterface.muscleData2, Dev2MinValues, "Device 2")
End Sub

Public Sub Manager1_Disconnected
	LogBleCalibWarn("Calibrate Page, Manager1_Disconnected")
	CI_CoreInterface.Manager1_Disconnected
	Wait For (ShowDisconnectMessage(1)) Complete (Result As Boolean)
	'B4XPages.ClosePage(Me)
End Sub


Public Sub Manager2_Disconnected
	LogBleCalibWarn("Calibrate Page, Manager2_Disconnected")
	CI_CoreInterface.Manager2_Disconnected
	Wait For (ShowDisconnectMessage(2)) Complete (Result As Boolean)
	'B4XPages.ClosePage(Me)
End Sub


''''''''''''''''''''''''''''''' UI handlers '''''''''''''''''''''''''''''''''
Private Sub DoStartCalib

	CalibVidPlayer.Position = 0.0
	CalibVidPlayer.Play
	
	UiHelper.LabelButtonEnable(CalibrateStartLabel, False)
	UiHelper.LabelButtonEnable(CalibrateStopLabel, True)
	UiHelper.LabelButtonEnable(CalibrateSaveLabel, False)
	
	CalibTimer.Enabled = True
	
	CI_CoreInterface.CalibRawTrackingStart
	
	UpdateCounter
End Sub


Private Sub CalibrateStartLabel_Click
	DoStartCalib
End Sub


Private Sub DoStopCalib
	CI_CoreInterface.CalibRawTrackingStop
	CalibVidPlayer.Pause
	CalibVidPlayer.Position = 0.0
	
	UiHelper.LabelButtonEnable(CalibrateStartLabel, True)
	UiHelper.LabelButtonEnable(CalibrateStopLabel, False)
	UiHelper.LabelButtonEnable(CalibrateSaveLabel, True)
	
	CalibTimer.Enabled = False
	UpdateCounter
	
	Dim CalibDevMap As Map = CI_CoreInterface.CalibRawTrackingDeviceMap
	
	LogColor("-----------", Colors.Red)
	Dim CalibAppMap As Map = CalibrationHelper.DeviceMapToAppMap(CalibDevMap)
	For Each OneKey As String In CalibAppMap.Keys
		Dim OneVal As CalibSensorData = CalibAppMap.Get(OneKey)
		LogColor(OneKey & " -> (" & NumberFormat(OneVal.MinVal, 1, 2) & ", " & NumberFormat(OneVal.MaxVal, 1, 2) & ")", Colors.Red)
	Next
	
End Sub


Private Sub CalibrateStopLabel_Click
	DoStopCalib
End Sub


Private Sub CalibrateSaveLabel_Click
	UiHelper.LabelButtonEnable(CalibrateStartLabel, True)
	UiHelper.LabelButtonEnable(CalibrateStopLabel, False)
	UiHelper.LabelButtonEnable(CalibrateSaveLabel, False)
End Sub