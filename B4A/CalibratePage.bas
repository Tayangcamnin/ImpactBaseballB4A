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
	Private Const MENU_VIEW_CAPTURED_CALIBRATION As String = "View Captured Calibration Data"
	Private Const MENU_DELETE_ATHLETE_CALIBRATION As String = "Clear Athlete Calibration Data"
	Private Const MENU_VIEW_ATHLETE_CALIBRATION As String = "View Athlete Calibration Data"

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
	
	' this is an application Calibration map (muscle name Ids to CalibSensorData) captured by 
	' tapping start and then stop. Prior to tapping start and subsequently stop it will be empty.
	' the values in this map should not be adjusted with multipliers it should contain the 
	' values captured during calibration
	Private CapturedAppCalibMap As Map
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
	
	CapturedAppCalibMap.Initialize
	
	' Setup menu helper for this page
	MenuHelper.Initialize(Me)
	
	Dim MENU_CALIB_PAGE_ARR() As String = Array As String(MenuHelper.MENU_BAR_HOME, MENU_VIEW_CAPTURED_CALIBRATION, _
	                                                      MENU_VIEW_ATHLETE_CALIBRATION, MENU_DELETE_ATHLETE_CALIBRATION, MenuHelper.MENU_ABOUT)
	MenuHelper.SetItems(MENU_CALIB_PAGE_ARR)
	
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
		If (Tag == MENU_VIEW_CAPTURED_CALIBRATION) Then
			' user wants to see the currently captured calibration values.
			Wait For (ShowCurrentCalibMessage) Complete (Result As Boolean)
			
		Else If (Tag == MENU_DELETE_ATHLETE_CALIBRATION) Then
			If (Utilities.AthleteCurrentDeleteAppCalibMapFromDb) Then
				ImpToast.ShowSuccess(Root, "Athlete's calibration data deleted")
			Else
				ImpToast.ShowError(Root, "Could not delete Athlete's calibration data")
			End If
		Else If (Tag == MENU_VIEW_ATHLETE_CALIBRATION) Then
			Dim AppCalibMap As Map = Utilities.AthleteCurrentGetAppCalibMapFromDb(True)
			Wait For (ShowAppCalibMessage("Athlete Current Calibration Data", AppCalibMap)) Complete (Result As Boolean)
		
		Else
			' unexpected menu item 
			LogBleCalibError("CalibratePage - Unexpected menu item.")
		End If
	End If
End Sub


' Timer that is enabled when recording the calibration data via the start
' button and is disabled when the stop button is tapped.  The primary function 
' is to give an indication to the user that calibration is happening.
Private Sub CalibTimer_Tick
	
	Dim TimeLeftMs As Long = UpdateCounter
	'LogColor("Tick MS Left: " & TimeLeftMs, Colors.Blue)
	If (TimeLeftMs <= 100) Then
		' Less than 1/10th of a second left, video is basically over
		CalibTimer.Enabled = False
		Wait For (AskContinueCalibration) Complete (Result As Boolean)
        If (Result) Then
			CalibVidPlayer.Position = 0
			CalibTimer.Enabled = True
		Else
			DoStopCalib
		End If
	End If
End Sub


' Call like this: 
'    Wait For (AskContinueCalibration) Complete (Result As Boolean)
' If Result is True then user user wants to continue to loop calibration
' If Result is False then user wants to end calibration
Private Sub AskContinueCalibration As ResumableSub
	Dim ConfirmMsgBox As Object = xui.Msgbox2Async("Tap CONTINUE continue calibrating or tap DONE if you are done calibrating." &  CRLF & _
	                                               "If you continue you can tap Stop at any time. " & CRLF & _
												   "If you are done, you will still need To save.", _
												   "Continue Calibrating?", "CONTINUE", "", "DONE", Null)
	Wait For (ConfirmMsgBox) Msgbox_Result(Result As Int)
	
	Return (Result == xui.DialogResponse_Positive)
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

' Call like this: 
'    Wait For (ShowCurrentCalibMessage) Complete (Result As Boolean)
' If Result is Always True there is nothing to cancel
Private Sub ShowCurrentCalibMessage As ResumableSub
	Dim MsgStr As String = CalibrationHelper.CreateCalibDisplayMessage(CapturedAppCalibMap, True, True)
	Dim CalibMsgBox As Object = xui.Msgbox2Async(MsgStr, "Captured Calibration Values", "OK", "", "", Null)
	Wait For (CalibMsgBox) Msgbox_Result(Result As Int)
	Return True
End Sub

' Call like this: 
'    Wait For (ShowAppCalibMessage(TitleStr, AppCalibMap)) Complete (Result As Boolean)
' If Result is Always True there is nothing to cancel
Private Sub ShowAppCalibMessage(TitleStr As String, AppCalibMap As Map) As ResumableSub
	Dim MsgStr As String = CalibrationHelper.CreateCalibDisplayMessage(AppCalibMap, False, True)
	Dim CalibMsgBox As Object = xui.Msgbox2Async(MsgStr, TitleStr, "OK", "", "", Null)
	Wait For (CalibMsgBox) Msgbox_Result(Result As Int)
	Return True
End Sub


' Verify that the user wants to save the calibration settings.
' Call like this: 
'    Wait For (ConfirmSaveCalibMessage) Complete (Result As Boolean)
' Result will be True if the calibration data should be saved
' It will be False if it should not be saved
Private Sub ConfirmSaveCalibMessage As ResumableSub
	Dim MsgStr As String = CalibrationHelper.CreateCalibDisplayMessage(CapturedAppCalibMap, False, False)
	Dim ConfirmStr As String = "Tap OK below to save these calibration values.  Any existing calibration will be overwritten." & CRLF & CRLF & MsgStr
	Dim CalibMsgBox As Object = xui.Msgbox2Async(ConfirmStr, "Save Calibration", "OK", "Cancel", "", Null)
	Wait For (CalibMsgBox) Msgbox_Result(Result As Int)
	
	Return (Result == xui.DialogResponse_Positive)
End Sub


'' Creates a string that can be displayed to user with all the calibration values from
'' the CapturedAppCalibMap
'Private Sub CreateCalibMessage(IncludeSummary As Boolean, IncludeTooLow As Boolean) As String
'	Dim Msg As StringBuilder
'	Msg.Initialize
'	Msg.Append("------ Calibration Values -------" & CRLF)
'	Dim TotalMuscleCount As Int = 0
'	Dim MaxOkMuscleCount As Int = 0
'	
'	For Each OneKey As String In CapturedAppCalibMap.Keys
'		Dim OneVal As CalibSensorData = CapturedAppCalibMap.Get(OneKey)
'		Dim OneKeyDisplay As String = SessionHelper.MapMuscleNameIdToMuscleDisplayName(OneKey)
'		If (IncludeTooLow Or OneVal.MaxVal >= AppConsts.CALIB_LOWEST_MAX_OK) Then
'			Msg.Append(OneKeyDisplay & " -> (" & NumberFormat(OneVal.MinVal, 1, 2) & ", " & NumberFormat(OneVal.MaxVal, 1, 2) & ")" & CRLF)
'		End If
'		TotalMuscleCount = TotalMuscleCount + 1
'		If (OneVal.MaxVal >= AppConsts.CALIB_LOWEST_MAX_OK) Then
'			MaxOkMuscleCount = MaxOkMuscleCount + 1
'		End If
'		
'	Next
'	
'	Msg.Append("---------------------------------" & CRLF)
'
'	If (IncludeSummary) Then
'		' give a summary line at the top of the message.
'		Msg.Insert(0, "Captured valid values for " & MaxOkMuscleCount & " out of " & TotalMuscleCount & " sensors."  & CRLF & CRLF)
'	End If
'
'	Return Msg.ToString
'End Sub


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
End Sub

Public Sub Manager2_DataAvailable (ServiceId As String, Characteristics As Map)
	LogBleCalibVerbose("Calibrate Page, Manager2_DataAvailable for service ID: " & ServiceId)
	CI_CoreInterface.Manager2_DataAvailable(ServiceId, Characteristics)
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

' Starts the calibration process including starting the video and updating the 
' button statuses and starting to track the raw streams in CI_CoreInterface
' Return True if worked or False if didn't work (devices not connected etc)
Private Sub DoStartCalib As Boolean
	
	Dim SampleSize As Int = AppVars.SettingsGetCalibNumMovAvgSamples
	Dim TrackingStarted As Boolean = CI_CoreInterface.CalibRawTrackingStart(SampleSize)
	If (Not(TrackingStarted)) Then
		' no devices connected or otherwise couldn't start tracking
		ImpLog.LogError("CalibratePage - DoStartCalib. Could not start calibration. Verify core devices are connected.")
		ImpToast.ShowError(Root, "Could not start calibration. Verify core devices are connected.")
		Return False
	End If

	' update the movie and start playing
	CalibVidPlayer.Position = 0.0
	CalibVidPlayer.Play
	
	' Update the buttons
	UiHelper.LabelButtonEnable(CalibrateStartLabel, False)
	UiHelper.LabelButtonEnable(CalibrateStopLabel, True)
	UiHelper.LabelButtonEnable(CalibrateSaveLabel, False)
	
	' Enable the timer to provide user feedback
	CalibTimer.Enabled = True
	
	' Update the counter the first time rather than wait for it to fire.
	UpdateCounter
	
	Return True
End Sub


' Handle the Start button click
Private Sub CalibrateStartLabel_Click
	DoStartCalib
End Sub


' Stops the calibration process including stopping the video and updating the 
' button statuses and stopping the tracking of the raw streams in CI_CoreInterface
' Return True if worked or False if didn't work (devices not connected etc)
' Note that the class variable CapturedAppCalibMap will be set according to the 
'      calibration values that were just recored upon return 
Private Sub DoStopCalib
	Dim TrackingStoppedOk As Boolean = CI_CoreInterface.CalibRawTrackingStop
	If (Not(TrackingStoppedOk)) Then
		' no devices connected or otherwise couldn't stop tracking
		ImpLog.LogError("CalibratePage - DoStopCalib Encountered error, devices may have disonnected.")
	End If

	' Stop the timer, no need to update while calibration as stopped.
	CalibTimer.Enabled = False
	
	' Stop the video and reset it back to the beginning.
	CalibVidPlayer.Pause
	CalibVidPlayer.Position = 0.0
	
	' Update buttons in the UI, the user can start again or save the current calibration.
	UiHelper.LabelButtonEnable(CalibrateStartLabel, True)
	UiHelper.LabelButtonEnable(CalibrateStopLabel, False)
	UiHelper.LabelButtonEnable(CalibrateSaveLabel, True)
	
	' Update the counter 
	UpdateCounter
	
	
	' Gather all the calibration values saved during calibration in a 
	' Device calibration map
	Dim CalibDevMap As Map = CI_CoreInterface.CalibRawTrackingDeviceMap
	
	' Convert the device calibration map to an App Calibration map.
	CapturedAppCalibMap = CalibrationHelper.DeviceMapToAppMap(CalibDevMap)

	' Log all the Calibration values just created.
	LogBleCalibInfo("------ Calibration Values -------")
	For Each OneKey As String In CapturedAppCalibMap.Keys
		Dim OneVal As CalibSensorData = CapturedAppCalibMap.Get(OneKey)
		LogBleCalibInfo(OneKey & " -> (" & NumberFormat(OneVal.MinVal, 1, 2) & ", " & NumberFormat(OneVal.MaxVal, 1, 2) & ")")
	Next
	LogBleCalibInfo("---------------------------------")
	
End Sub


' Handle the stop button being tapped.
Private Sub CalibrateStopLabel_Click
	DoStopCalib
	Wait For (ShowCurrentCalibMessage) Complete (Result As Boolean)
	
End Sub


Private Sub CalibrateSaveLabel_Click
	Wait For (ConfirmSaveCalibMessage) Complete (Result As Boolean)

	If (Result) Then
		' User wants to save the calibration map
		ImpToast.Show(Root, "Saving Athlete Calibration.")
		Sleep(1000) ' only to make sure the toast above can be read.
		If (Utilities.AthleteCurrentSaveAppCalibMapToDb(CapturedAppCalibMap)) Then
			' worked
			UiHelper.LabelButtonEnable(CalibrateStartLabel, True)
			UiHelper.LabelButtonEnable(CalibrateStopLabel, False)
			UiHelper.LabelButtonEnable(CalibrateSaveLabel, False)

			ImpToast.ShowSuccess(Root, "Calibration saved.")
			Sleep(0)
			If (Not(CalibrationHelper.AthleteCurrentCalib)) Then
				ImpToast.ShowError(Root, "Could not update core devices.")
			End If
		Else
			' Error saving
			ImpToast.ShowError(Root, "Error saving calibration")
		End If
	End If
	
End Sub