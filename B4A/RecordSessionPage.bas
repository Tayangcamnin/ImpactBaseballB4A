B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=12.8
@EndOfDesignText@
Sub Class_Globals
	Private Root As B4XView 'ignore
	Private xui As XUI 'ignore
	
	'Private RecordSessionRecordButton As Button 'ignore
	Private RecordSessionAvitarPanel As Panel 'ignore
	Private RecordSessionStatusPanel As Panel 'ignore
	Private RecordSessionCameraPanel As Panel 'ignore
	Private RecordSessionFrontAvatarPanel As Panel 'ignore
	Private RecordSessionBackAvatarpanel As Panel 'ignore
	Private RecordSessionObscureCameraPanel As Panel 'ignore
	Private RecordSessionStartStopLabel As Label 'ignore
	Private RecordSessionWaitingLabel As Label 'ignore
	Private RecordSessionLengthB4XPlusMinus As B4XPlusMinus 'ignore

	
	Private RecordSessionHeartB4XImageView As B4XImageView 'ignore
	Private RecordSessionHeartRateLabel As Label 'ignore
	Private RecordSessionLungB4XImageView As B4XImageView 'ignore
	Private RecordSessionRespitoryRateLabel As Label 'ignore
	
	Private MenuHelper As PageMenuHelper
	
	' for camera2
	Private TheTaskIndex As Int
	Private Cam As CamEx2
	Private VideoTempDirFullPath As String
	Private VideoTempFileName As String
	Private PREVIEW_WIDTH_PORTRAIT As Int = 1080    ' cam preview width
	Private PREVIEW_HEIGHT_PORTRAIT As Int = 1080   ' cam preview height
	Private PREVIEW_WIDTH_LANDSCAPE As Int = 1080    ' cam preview width
	Private PREVIEW_HEIGHT_LANDSCAPE As Int = 1080   ' cam preview height

	Private IsRecordingNow As Boolean = False
	Private RecordingStartTicks As Long
	Private RecordingTimeoutTicks As Long
	Private RecordingEndTicks As Long
	
	Private SessFrontAvatar As FrontAvatar
	Private SessBackAvatar As BackAvatar
	Private IsHittingSession As Boolean = True
	Private Dev1IsTop As Boolean
	Private Dev2IsTop As Boolean
	Private Dev1IsBottom As Boolean
	Private Dev2IsBottom As Boolean
	Private Dev1DataExpected As Boolean
	Private Dev2DataExpected As Boolean
	
	Private Dev1SampList As List
	Private Dev2SampList As List
	
	Private UpdateAvatarTimer As Timer
	Private Dev1LastValues(15) As Int
	Private Dev2LastValues(15) As Int
	Private Dev1LastHeartRate As Int
	Private Dev1LastRespRate As Int
	Private Dev2LastHeartRate As Int
	Private Dev2LastRespRate As Int
	
	Private RECORDING_SESSION_MENU_SIMULATE_EMG As String = "Simulate EMG Data"
	Private RECORDING_SESSION_MENU_REAL_EMG As String = "Use Sensor EMG Data"

	Private HaveDev1Data As Boolean
	Private HaveDev2Data As Boolean

	Private RecordSessionLogoB4XImageView As B4XImageView 'ignore
	
	Type RecordCameraSize(Width As Long, Height As Long)
	
End Sub

'You can add more parameters here.
Public Sub Initialize As Object
	Dev1SampList = Null
	Dev2SampList = Null
	Return Me
End Sub

'This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	
	'load the layout to Root
	Root.LoadLayout(PageConsts.RECORD_SESSION_LAYOUT_NAME)
	
	' Set the page background color
	Root.Color = AppConsts.DEFAULT_PAGE_BG_RGB
	B4XPages.SetTitle(Me, PageConsts.RECORD_SESSION_PAGE_TITLE)

	RecordSessionStartStopLabel.Text = "" ' Start recording Icon
	'RecordSessionStartStopLabel.Text = "" ' Stop Recording Icon

	' Setup the start recording button
	Dim ButDraw As ColorDrawable
	ButDraw.Initialize(Colors.RGB(255, 0, 0), 100)
	
	'Horizontally center the start recording button
	UiHelper.HorizCenterViews(RecordSessionStartStopLabel, Root)
	UiHelper.HorizCenterViews(RecordSessionWaitingLabel, Root)
	
	RecordSessionCameraPanel.Width = 100%x 
	RecordSessionObscureCameraPanel.Width = 100%x
	RecordSessionStatusPanel.Width = RecordSessionObscureCameraPanel.Width - (AppConsts.DEFAULT_CONTROL_SPACING*2) 'MainPanelWidth
	RecordSessionAvitarPanel.Width = RecordSessionStatusPanel.Width 'MainPanelWidth
	RecordSessionStatusPanel.Left = AppConsts.DEFAULT_CONTROL_SPACING
	RecordSessionAvitarPanel.Left = AppConsts.DEFAULT_CONTROL_SPACING
	
	' Camera panel
	RecordSessionCameraPanel.Height = (Root.Height / 2.0) - (RecordSessionStatusPanel.Height/2.0) - (AppConsts.DEFAULT_CONTROL_SPACING*2) - (RecordSessionStartStopLabel.Height/2.0)
	
	' ObscureCameraPanel
	RecordSessionObscureCameraPanel.Top = RecordSessionCameraPanel.Height ' + AppConsts.DEFAULT_CONTROL_SPACING
	RecordSessionObscureCameraPanel.Height = 100%y - RecordSessionCameraPanel.Height
	
	' Status panel position
	RecordSessionStatusPanel.Top = AppConsts.DEFAULT_CONTROL_SPACING ' this far down from the top of the obscure panel
	
	'Avitar panel position
	RecordSessionAvitarPanel.Height = RecordSessionCameraPanel.Height
	RecordSessionAvitarPanel.Top = RecordSessionStatusPanel.Height + (AppConsts.DEFAULT_CONTROL_SPACING*2)

	' Obscure camera panel background and corners
	Dim ObscurePanelDraw As ColorDrawable
	ObscurePanelDraw.Initialize(AppConsts.DEFAULT_PAGE_BG_RGB, 0)
	RecordSessionObscureCameraPanel.Background = ObscurePanelDraw
	
	' Status panel background and round corners
	Dim StatPanelDraw As ColorDrawable
	StatPanelDraw.Initialize(AppConsts.CORE_IMPACT_GREEN_ARGB, AppConsts.DEFAULT_BUTTON_RADIUS)
	RecordSessionStatusPanel.Background = StatPanelDraw
	
	' Camera panel background and round corners
	Dim CamPanelDraw As ColorDrawable
	CamPanelDraw.Initialize(Colors.LightGray, 0) ' AppConsts.DEFAULT_BUTTON_RADIUS)
	RecordSessionCameraPanel.Background = CamPanelDraw

	' Avitar panel background and round corners
	Dim AviPanelDraw As ColorDrawable
	AviPanelDraw.Initialize(Colors.White, AppConsts.DEFAULT_BUTTON_RADIUS)
	RecordSessionAvitarPanel.Background = AviPanelDraw
	
	' Record start/stop label position
	RecordSessionStartStopLabel.Top = RecordSessionAvitarPanel.Top + RecordSessionAvitarPanel.Height + AppConsts.DEFAULT_CONTROL_SPACING
	RecordSessionStartStopLabel.Width = RecordSessionStartStopLabel.Height
	RecordSessionWaitingLabel.Top = RecordSessionStartStopLabel.Top
	RecordSessionWaitingLabel.Height = RecordSessionStartStopLabel.Height
	
	' Setup B4X Plus Minus
	RecordSessionLengthB4XPlusMinus.lblMinus.TextColor = Colors.Black
	RecordSessionLengthB4XPlusMinus.lblPlus.TextColor = Colors.Black
	RecordSessionLengthB4XPlusMinus.SetStringItems(AppConsts.SESSION_MAX_SECS_LIST)

	' Setup menu helper for this page
	MenuHelper.Initialize(Me)
	MenuHelper.SetItems(MenuHelper.MENU_HOME_AND_ABOUT_ARR)

	' For Camera2 lib
	VideoTempDirFullPath = FileHelper.GetTempDirPath
	VideoTempFileName = FileHelper.GetUniqueTempFileNameWithPrePost("TempSessVid_", ".mp4")
	
	Cam.Initialize(RecordSessionCameraPanel)
	ImpLog.LogInfo("Camera supported HW Level: " & Cam.SupportedHardwareLevel)
	
	
	RecordSessionFrontAvatarPanel.Top = 0
	RecordSessionFrontAvatarPanel.Width = RecordSessionAvitarPanel.Width / 2 
	RecordSessionFrontAvatarPanel.Left = 0
	RecordSessionFrontAvatarPanel.Height = RecordSessionAvitarPanel.Height

	RecordSessionBackAvatarpanel.Top = 0 
	RecordSessionBackAvatarpanel.Width = RecordSessionAvitarPanel.Width / 2 
	RecordSessionBackAvatarpanel.Left = RecordSessionFrontAvatarPanel.Left + RecordSessionFrontAvatarPanel.Width
	RecordSessionBackAvatarpanel.Height = RecordSessionAvitarPanel.Height

	SessFrontAvatar.Initialize(RecordSessionFrontAvatarPanel)
	SessFrontAvatar.LoadBitmapsAutoScale
	SessFrontAvatar.DrawWholeAvatar(True)
	
	SessBackAvatar.Initialize(RecordSessionBackAvatarpanel)
	SessBackAvatar.LoadBitmapsAutoScale
	SessBackAvatar.DrawWholeAvatar(True)

	UpdateAvatarTimer.Initialize("UpdateAvatarTimer", 100)
	
	Dev1LastHeartRate = 0
	Dev1LastRespRate = 0
	Dim ArrIndex As Int
	For ArrIndex = 0 To Dev1LastValues.Length-1
		Dev1LastValues(ArrIndex) = 0
	Next

	Dev2LastHeartRate = 0
	Dev2LastRespRate = 0
	For ArrIndex = 0 To Dev2LastValues.Length-1
		Dev2LastValues(ArrIndex) = 0
	Next

	SetupItemsInStatusPanel

	' the company logo
	Dim imgViewWidth As Int = 100%x * 0.2
	Dim imgViewHeight As Int = RecordSessionLogoB4XImageView.mBase.Height
	RecordSessionLogoB4XImageView.Bitmap = xui.LoadBitmapResize(File.DirAssets, AppConsts.ASSETS_COMPANY_NAME_LOGO_BLACK_FILENAME, imgViewWidth, imgViewHeight, True)
	RecordSessionLogoB4XImageView.mBase.BringToFront

End Sub


' Sets up all the controls within the page for portrait operation.
' Also initialized the camera for the new sized camera panel RecordSessionCameraPanel
Private Sub SetupUiPortrait

	'''''' Camera panel
	RecordSessionCameraPanel.Width = 100%x
	RecordSessionCameraPanel.Height = (Root.Height / 2.0) - _
	                                  (RecordSessionStatusPanel.Height/2.0) - _
									  (AppConsts.DEFAULT_CONTROL_SPACING*2) - _
									  (RecordSessionStartStopLabel.Height/2.0)
	RecordSessionCameraPanel.Left = 0
	RecordSessionCameraPanel.Top = 0
	
	' Camera panel background and round corners
'	Dim CamPanelDraw As ColorDrawable
'	CamPanelDraw.Initialize(Colors.Green, AppConsts.DEFAULT_BUTTON_RADIUS)
'	RecordSessionCameraPanel.Background = CamPanelDraw
	Cam.Initialize(RecordSessionCameraPanel)
	

	'''''' obscure camera panel
'	Dim ObscurePanelDraw As ColorDrawable
'	ObscurePanelDraw.Initialize(Colors.Blue, 0) ' AppConsts.DEFAULT_BUTTON_RADIUS)
'	RecordSessionObscureCameraPanel.Background = ObscurePanelDraw
	RecordSessionObscureCameraPanel.Width = RecordSessionCameraPanel.Width
	RecordSessionObscureCameraPanel.Top = RecordSessionCameraPanel.Height ' + AppConsts.DEFAULT_CONTROL_SPACING
	RecordSessionObscureCameraPanel.Height = 100%y - RecordSessionCameraPanel.Height
	RecordSessionObscureCameraPanel.Left = 0
	
	' Status panel background and round corners
	RecordSessionStatusPanel.Width = RecordSessionObscureCameraPanel.Width - _
	                                 (AppConsts.DEFAULT_CONTROL_SPACING*2) 
	RecordSessionStatusPanel.Left = AppConsts.DEFAULT_CONTROL_SPACING
	Dim StatPanelDraw As ColorDrawable
	StatPanelDraw.Initialize(AppConsts.CORE_IMPACT_GREEN_ARGB, AppConsts.DEFAULT_BUTTON_RADIUS)
	RecordSessionStatusPanel.Background = StatPanelDraw
	SetupItemsInStatusPanel


	'''''' Avatar panel
	RecordSessionAvitarPanel.Width = RecordSessionStatusPanel.Width
	RecordSessionAvitarPanel.Height = RecordSessionCameraPanel.Height
	RecordSessionAvitarPanel.Top = RecordSessionStatusPanel.Height + _
	                               (AppConsts.DEFAULT_CONTROL_SPACING*2)
	RecordSessionAvitarPanel.Left = AppConsts.DEFAULT_CONTROL_SPACING
	'Dim AvatarPanelDraw As ColorDrawable
	'AvatarPanelDraw.Initialize2(Colors.Cyan, 0, 3, Colors.Black) ' AppConsts.DEFAULT_BUTTON_RADIUS)
	'RecordSessionAvitarPanel.Background = AvatarPanelDraw

	'''''' Avatar Front Panel
	RecordSessionFrontAvatarPanel.Top = 0
	RecordSessionFrontAvatarPanel.Width = RecordSessionAvitarPanel.Width / 2
	RecordSessionFrontAvatarPanel.Left = 0
	RecordSessionFrontAvatarPanel.Height = RecordSessionAvitarPanel.Height
	If (SessFrontAvatar.IsInitialized) Then
		SessFrontAvatar.EraseAvatar
		Dim NewFrontAvatar As FrontAvatar
		NewFrontAvatar.Initialize(RecordSessionFrontAvatarPanel)
		SessFrontAvatar = NewFrontAvatar
		SessFrontAvatar.LoadBitmapsAutoScale
		SessFrontAvatar.DrawWholeAvatar(True)
	End If
	
	'''''' Avatar Back Panel
	RecordSessionBackAvatarpanel.Top = 0
	RecordSessionBackAvatarpanel.Width = RecordSessionAvitarPanel.Width / 2
	RecordSessionBackAvatarpanel.Left = RecordSessionFrontAvatarPanel.Left + RecordSessionFrontAvatarPanel.Width
	RecordSessionBackAvatarpanel.Height = RecordSessionAvitarPanel.Height
	If (SessBackAvatar.IsInitialized) Then
		SessBackAvatar.EraseAvatar
		Dim NewBackAvatar As BackAvatar
		NewBackAvatar.Initialize(RecordSessionBackAvatarpanel)
		SessBackAvatar = NewBackAvatar
		SessBackAvatar.LoadBitmapsAutoScale
		SessBackAvatar.DrawWholeAvatar(True)
	End If

	'''''' Start Stop Label & Session Length PlusMinus
	RecordSessionStartStopLabel.Top = RecordSessionAvitarPanel.Top + _
	                                  RecordSessionAvitarPanel.Height + _
	                                  AppConsts.DEFAULT_CONTROL_SPACING
	RecordSessionStartStopLabel.Width = RecordSessionStartStopLabel.Height
	Dim pmBase As B4XView = RecordSessionLengthB4XPlusMinus.mBase
	pmBase.Height = RecordSessionStartStopLabel.Height
	pmBase.Width = 220dip
	pmBase.Top = RecordSessionStartStopLabel.Top
	RecordSessionLengthB4XPlusMinus.Base_Resize(pmBase.Width, pmBase.Height)
	UiHelper.HorizCenterTwoInParent(RecordSessionStartStopLabel, pmBase)
	RecordSessionWaitingLabel.Height = RecordSessionStartStopLabel.Height
	UiHelper.HorizCenterViews(RecordSessionWaitingLabel, RecordSessionAvitarPanel)
	UiHelper.VertPositionViewInRange(RecordSessionWaitingLabel, 0.5, RecordSessionAvitarPanel.Top, _
	                                  RecordSessionAvitarPanel.Top + RecordSessionAvitarPanel.Height, _
									 False)
	Dim WaitingPanelDraw As ColorDrawable
	WaitingPanelDraw.Initialize2(AppConsts.CORE_IMPACT_GREEN_SEMI_TRANS_ARGB, AppConsts.DEFAULT_BUTTON_RADIUS, _
	                               2, Colors.Black) 
	RecordSessionWaitingLabel.Background = WaitingPanelDraw
	pmBase.BringToFront
	RecordSessionStartStopLabel.BringToFront
								 

	'''''' Logo image
	RecordSessionLogoB4XImageView.mBase.Left = RecordSessionCameraPanel.Left + _
											   RecordSessionCameraPanel.Width - _
											   RecordSessionLogoB4XImageView.mBase.Width - _
											   AppConsts.DEFAULT_CONTROL_SPACING
	RecordSessionLogoB4XImageView.mBase.Top = RecordSessionCameraPanel.Top + AppConsts.DEFAULT_CONTROL_SPACING
	RecordSessionLogoB4XImageView.mBase.BringToFront
End Sub


' Sets up all the controls within the page for landscape operation.
' Also initialized the camera for the new sized camera panel RecordSessionCameraPanel
Private Sub SetupUiLandscape

	Dim HeightWithBottomPad As Int = 100%Y - 20dip ' -20 for bottom nav bar

	'''''' Camera panel
	RecordSessionCameraPanel.Width = 100%X / 2.0 - (AppConsts.DEFAULT_CONTROL_SPACING * 2)
	RecordSessionCameraPanel.Height = HeightWithBottomPad
	RecordSessionCameraPanel.Left = AppConsts.DEFAULT_CONTROL_SPACING
	RecordSessionCameraPanel.Top = AppConsts.DEFAULT_CONTROL_SPACING
	
	' Camera panel background and round corners
'	Dim CamPanelDraw As ColorDrawable
'	CamPanelDraw.Initialize(Colors.Green, AppConsts.DEFAULT_BUTTON_RADIUS)
'	RecordSessionCameraPanel.Background = CamPanelDraw
	Cam.Initialize(RecordSessionCameraPanel)

	

	'''''' obscure camera panel
'	Dim ObscurePanelDraw As ColorDrawable
'	ObscurePanelDraw.Initialize(Colors.Blue, 0) ' AppConsts.DEFAULT_BUTTON_RADIUS)
'	RecordSessionObscureCameraPanel.Background = ObscurePanelDraw
	RecordSessionObscureCameraPanel.Width = RecordSessionCameraPanel.Width
	RecordSessionObscureCameraPanel.Height = HeightWithBottomPad
	RecordSessionObscureCameraPanel.Top = AppConsts.DEFAULT_CONTROL_SPACING
	RecordSessionObscureCameraPanel.Left = RecordSessionCameraPanel.Left + _
	                                       RecordSessionCameraPanel.Width + _
										   (AppConsts.DEFAULT_CONTROL_SPACING * 2)
	
	' Status panel background and round corners
	RecordSessionStatusPanel.Width = RecordSessionObscureCameraPanel.Width - _
	                                 (AppConsts.DEFAULT_CONTROL_SPACING*2) - _
									 RecordSessionStartStopLabel.Width
	RecordSessionStatusPanel.Left = AppConsts.DEFAULT_CONTROL_SPACING
	Dim StatPanelDraw As ColorDrawable
	StatPanelDraw.Initialize(AppConsts.CORE_IMPACT_GREEN_ARGB, AppConsts.DEFAULT_BUTTON_RADIUS)
	RecordSessionStatusPanel.Background = StatPanelDraw
	SetupItemsInStatusPanel

	'''''' Avatar panel
	RecordSessionAvitarPanel.Width = RecordSessionObscureCameraPanel.Width - _
	                                 (AppConsts.DEFAULT_CONTROL_SPACING * 2) - _
									 RecordSessionStartStopLabel.Width
	RecordSessionAvitarPanel.Height = RecordSessionObscureCameraPanel.Height - (RecordSessionStatusPanel.Height + (3*AppConsts.DEFAULT_CONTROL_SPACING))
	RecordSessionAvitarPanel.Left = AppConsts.DEFAULT_CONTROL_SPACING
	RecordSessionAvitarPanel.Top = RecordSessionStatusPanel.Top + RecordSessionStatusPanel.Height + AppConsts.DEFAULT_CONTROL_SPACING
	'Dim AvatarPanelDraw As ColorDrawable
	'AvatarPanelDraw.Initialize2(Colors.Cyan, 0, 3, Colors.Black) ' AppConsts.DEFAULT_BUTTON_RADIUS)
	'RecordSessionAvitarPanel.Background = AvatarPanelDraw

	'''''' Avatar Front Panel
	RecordSessionFrontAvatarPanel.Width = RecordSessionAvitarPanel.Width /2
	RecordSessionFrontAvatarPanel.Height = RecordSessionAvitarPanel.Height
	RecordSessionFrontAvatarPanel.Left = 0
	RecordSessionFrontAvatarPanel.Top = 0
	If (SessFrontAvatar.IsInitialized) Then
		SessFrontAvatar.EraseAvatar
		Dim NewFrontAvatar As FrontAvatar
		NewFrontAvatar.Initialize(RecordSessionFrontAvatarPanel)
		SessFrontAvatar = NewFrontAvatar
		SessFrontAvatar.LoadBitmapsAutoScale
		SessFrontAvatar.DrawWholeAvatar(True)
	End If
	
	'''''' Avatar Back Panel
	RecordSessionBackAvatarpanel.Width = RecordSessionAvitarPanel.Width /2
	RecordSessionBackAvatarpanel.Height = RecordSessionAvitarPanel.Height
	RecordSessionBackAvatarpanel.Left = RecordSessionFrontAvatarPanel.Left + RecordSessionFrontAvatarPanel.Width
	RecordSessionBackAvatarpanel.Top = 0
	If (SessBackAvatar.IsInitialized) Then
		SessBackAvatar.EraseAvatar
		Dim NewBackAvatar As BackAvatar
		NewBackAvatar.Initialize(RecordSessionBackAvatarpanel)
		SessBackAvatar = NewBackAvatar
		SessBackAvatar.LoadBitmapsAutoScale
		SessBackAvatar.DrawWholeAvatar(True)
	End If

	'''''' Start Stop Label & Session Length PlusMinus
	Dim pmBase As B4XView = RecordSessionLengthB4XPlusMinus.mBase
	pmBase.Width = 180dip ' Slightly narrower for Landscape
	pmBase.Height = RecordSessionStartStopLabel.Height
	
	' Position Button on the right
	RecordSessionStartStopLabel.Left = RecordSessionObscureCameraPanel.Width - RecordSessionStartStopLabel.Width - AppConsts.DEFAULT_CONTROL_SPACING
	UiHelper.VertCenterViewInParent(RecordSessionStartStopLabel)
	
	' Position PlusMinus to the LEFT of the button in Landscape
	pmBase.Left = RecordSessionStartStopLabel.Left - pmBase.Width - AppConsts.DEFAULT_CONTROL_SPACING
	pmBase.Top = RecordSessionStartStopLabel.Top
	
	' Refresh internal layout
	RecordSessionLengthB4XPlusMinus.Base_Resize(pmBase.Width, pmBase.Height)
	
	pmBase.BringToFront
	RecordSessionStartStopLabel.BringToFront
	
	'''''' Waiting Label
	RecordSessionWaitingLabel.Top = RecordSessionAvitarPanel.Top
	Dim WaitingPanelDraw As ColorDrawable
	WaitingPanelDraw.Initialize2(AppConsts.CORE_IMPACT_GREEN_SEMI_TRANS_ARGB, AppConsts.DEFAULT_BUTTON_RADIUS, _
	                             2, Colors.Black) 
	RecordSessionWaitingLabel.Background = WaitingPanelDraw
	UiHelper.HorizCenterViews(RecordSessionWaitingLabel, RecordSessionAvitarPanel)
	UiHelper.VertPositionViewInRange(RecordSessionWaitingLabel, 0.5, RecordSessionAvitarPanel.Top, _
	                                 RecordSessionAvitarPanel.Top + RecordSessionAvitarPanel.Height, _
									 False)
									 
	'''''' Logo image
	RecordSessionLogoB4XImageView.mBase.Left = RecordSessionCameraPanel.Left + _
											   RecordSessionCameraPanel.Width - _
											   RecordSessionLogoB4XImageView.mBase.Width - _
											   AppConsts.DEFAULT_CONTROL_SPACING
	RecordSessionLogoB4XImageView.mBase.Top = RecordSessionCameraPanel.Top + AppConsts.DEFAULT_CONTROL_SPACING
	RecordSessionLogoB4XImageView.mBase.BringToFront

		
End Sub


' Sets up the position and size of the items in the status panel
' based on the size of the RecordSesssionStatusPanel the items within
' this panel will be spaced appropriately here.  There is an assumption
' That the status pannel is longer than it is tall.
Private Sub SetupItemsInStatusPanel
	
	' Setup heart image
	Dim StatusHeight As Int = RecordSessionStatusPanel.Height
	Dim InsideStatusHeight As Int = StatusHeight - AppConsts.DEFAULT_CONTROL_SPACING * 2
	RecordSessionHeartB4XImageView.mBase.Height = InsideStatusHeight
	RecordSessionHeartB4XImageView.mBase.Width = RecordSessionHeartB4XImageView.mBase.Height
	RecordSessionHeartB4XImageView.mBase.Left = (RecordSessionStatusPanel.Width / 4) - (RecordSessionHeartB4XImageView.mBase.Width / 2)
	UiHelper.VertCenterViewInParent(RecordSessionHeartB4XImageView.mBase)
	RecordSessionHeartB4XImageView.Bitmap = xui.LoadBitmapResize(File.DirAssets, "heart_w_bolt.png", InsideStatusHeight, InsideStatusHeight, True)
	
	' Setup HeartRate label
	RecordSessionHeartRateLabel.Left = RecordSessionHeartB4XImageView.mBase.Left + RecordSessionHeartB4XImageView.mBase.Width + AppConsts.DEFAULT_CONTROL_SPACING
	RecordSessionHeartRateLabel.Height = InsideStatusHeight
	UiHelper.VertCenterViewInParent(RecordSessionHeartRateLabel)
	RecordSessionHeartRateLabel.Text = "75"
	

	' Setup Respitory Rate lung image
	RecordSessionLungB4XImageView.mBase.Height = InsideStatusHeight
	RecordSessionLungB4XImageView.mBase.Width = RecordSessionLungB4XImageView.mBase.Height
	RecordSessionLungB4XImageView.mBase.Left = ((RecordSessionStatusPanel.Width / 4)*3) - (RecordSessionLungB4XImageView.mBase.Width / 2)
	UiHelper.VertCenterViewInParent(RecordSessionLungB4XImageView.mBase)
	RecordSessionLungB4XImageView.Bitmap = xui.LoadBitmapResize(File.DirAssets, "lung.png", InsideStatusHeight, InsideStatusHeight, True)
	
	' Setup Respitory Rate Label
	RecordSessionRespitoryRateLabel.Left = RecordSessionLungB4XImageView.mBase.Left + RecordSessionLungB4XImageView.mBase.Width + AppConsts.DEFAULT_CONTROL_SPACING
	RecordSessionRespitoryRateLabel.Height = InsideStatusHeight
	UiHelper.VertCenterViewInParent(RecordSessionRespitoryRateLabel)
	RecordSessionRespitoryRateLabel.Text = "15"
	
End Sub

Sub InitDataFlags
	
	HaveDev1Data = False
	If (Not(Dev1DataExpected)) Then
		' We don't expect Data from device 1 so just set it to true as though we got the data.
		HaveDev1Data = True
	End If
	
	HaveDev2Data = False
	If (Not(Dev2DataExpected)) Then
		' We don't expect Data from device 2 so just set it to true as though we got the data.
		HaveDev2Data = True
	End If
	
	
End Sub

'You can see the list of page related events in the B4XPagesManager object. The event name is B4XPage.

Sub b4xpage_MenuClick(Tag As String)
	If (MenuHelper.HandleClick(Tag)) Then
		Return
	End If
	
	If (Tag == RECORDING_SESSION_MENU_SIMULATE_EMG) Or (Tag == RECORDING_SESSION_MENU_REAL_EMG) Then
		'toggle between simulated and real EMG data
		AppVars.SettingsSetSessionRecordSimulateEmg(Not(AppVars.SettingsGetSessionRecordSimulateEmg))
		
		SetMenuItems
		If (Not(AppVars.SettingsGetSessionRecordSimulateEmg)) Then
			ImpToast.Show(Root, "Recording will use real EMG data")
			RecordSessionStartStopLabel.Visible = False
			RecordSessionWaitingLabel.Visible = True
			InitDataFlags
			CI_CoreInterface.EnableDataStreams(1)
			CI_CoreInterface.EnableDataStreams(2)
		Else
			ImpToast.Show(Root, "Recording will use simulated EMG data")
			RecordSessionStartStopLabel.Visible = True
			RecordSessionWaitingLabel.Visible = False
			InitDataFlags
			CI_CoreInterface.DisableDataStreams(1)
			CI_CoreInterface.DisableDataStreams(2)
		End If
	End If
	
End Sub



Private Sub StopVideoRecording
	Try 
		Cam.StopVideoRecording (TheTaskIndex)
		'IsRecordingNow = False
		ImpLog.LogInfo($"Video file saved: $1.2{File.Size(GetVideoTempDirFullPath, GetVideoTempFileName) / 1024 / 1024} MB"$)
		'ImpToast.Show(Root, $"Video file saved: $1.2{File.Size(GetVideoTempDirFullPath, GetVideoTempFileName) / 1024 / 1024} MB"$)
		Wait For (PrepareSurface) Complete (Success As Boolean)
	Catch
		HandleError(LastException)
	End Try
End Sub


Private Sub StartVideoRecording
	Try
		Cam.StartVideoRecording (TheTaskIndex)
		'IsRecordingNow = True
	Catch
		HandleError(LastException)
	End Try
End Sub


'Private Sub CaptureVideoToggle
'	Try
'		If Cam.RecordingVideo = False Then
'			Cam.StartVideoRecording (TheTaskIndex)
'			IsRecordingNow = True
'		Else
'			Cam.StopVideoRecording (TheTaskIndex)
'			IsRecordingNow = False
'			ImpLog.LogInfo($"Video file saved: $1.2{File.Size(GetVideoTempDirFullPath, GetVideoTempFileName) / 1024 / 1024} MB"$)
'			'ImpToast.Show(Root, $"Video file saved: $1.2{File.Size(GetVideoTempDirFullPath, GetVideoTempFileName) / 1024 / 1024} MB"$)
'			Wait For (PrepareSurface) Complete (Success As Boolean)
'		End If
'	Catch
'		HandleError(LastException)
'	End Try
'End Sub


Sub HandleError (Error As Exception)
	ImpLog.LogError("Exception is: " & Error)
	ImpToast.ShowError(Root, Error)
	OpenCamera(False)
	RecordSessionObscureCameraPanel.BringToFront
End Sub


' Resize the preview panel based on the preview size of the camera for
' portrait mode.
Private Sub ResizePreviewPanelBasedPreviewSizePortrait
	Dim pw = Cam.PreviewSize.Height, ph = Cam.PreviewSize.Width As Int
	Dim r As Float = Max(Root.Width / pw, Root.Height / ph)  'FILL_NO_DISTORTIONS (change to Min for FIT)
	Dim w As Int = pw * r
	Dim h As Int = ph * r
	RecordSessionCameraPanel.SetLayoutAnimated(0, Round(Root.Width / 2 - w / 2), Round(Root.Height / 2 - h / 2), Round(w), Round(h))
End Sub


' Resizes the preview panel based on the preview size of the camera
' for landscape mode
Private Sub ResizePreviewPanelBasedPreviewSizeLandscape
'	Dim PreviewWidth As Int = Cam.PreviewSize.Width
'	Dim PreviewHeight As Int = Cam.PreviewSize.Height

'	ImpLog.LogDebug("Root Width: " & Root.Width)
'	ImpLog.LogDebug("Root Height: " & Root.Height)
'
'	ImpLog.LogDebug("100%X: " & 100%X)
'	ImpLog.LogDebug("100%Y: " & 100%Y)
'
'	ImpLog.LogDebug("Activity Width: " & UiHelper.ActivityWidth)
'	ImpLog.LogDebug("Activity Height: " & UiHelper.ActivityHeight)

'	Dim sizeList As List = Cam.Camera.GetSupportedVideoSizes(0)
'	For Each item In sizeList
'		ImpLog.LogDebug(item.As(String))
'	Next

	'Use Max for FILL_NO_DISTORTIONS or use Min for FIT
'	Dim Mult As Float = Max(Root.Width / PreviewWidth, Root.Height / PreviewHeight)  
'	Dim PanelWidth As Int = PreviewWidth * Mult
'	Dim PanelHeight As Int = PreviewHeight * Mult
'	RecordSessionCameraPanel.SetLayoutAnimated(0, _                                        'Duration
'											   0, _   'Left
'	                                           0, _   'Top
'											   Round(PanelWidth), _                        'Width
'											   Round(PanelHeight))                         'Height
End Sub


' Find the best supported camera size for Cam for session recording.
' PREVIEW_WIDTH_LANDSCAPE or PREVIEW_WIDTH_PORTRAIT are used as the goal width 
' and PREVIEW_HEIGHT_LANDSCAPE or PREVIEW_HEIGHT_PORTRAIT are the goal height
' the "Best" size is one that is as close as possible to the goal width to goal height 
' ratio and then as close as possible to the goal width plus goal height sum.
' regardless of the goal size a supported size will be returned even if it is way
' off from the goal, it will be the closest to the goal. 
Private Sub FindBestCameraSize(ForLandscape As Boolean) As RecordCameraSize
	
	Dim GoalSize As RecordCameraSize
	GoalSize.Initialize
	If (ForLandscape) Then
		GoalSize.Width = PREVIEW_WIDTH_LANDSCAPE
		GoalSize.Height = PREVIEW_HEIGHT_LANDSCAPE
	Else
		GoalSize.Width = PREVIEW_WIDTH_PORTRAIT
		GoalSize.Height = PREVIEW_HEIGHT_PORTRAIT
	End If
	Dim GoalWidthToHeightRatio As Double = GoalSize.Width / GoalSize.Height
	Dim GoalWidthPlusHeight As Int = GoalSize.Width + GoalSize.Height

	Dim BestSize As RecordCameraSize
	Dim SizeList As List = Cam.Camera.GetSupportedVideoSizes(0)
	For Each Item In SizeList
		' Item is a supported camera size, not sure its type but
		' when converted to a string it looks like this: "640x480"
		ImpLog.LogInfo("RecordSessionPage - Supported Camera Size: " & Item)
		Dim OneSizeStr() As String = Regex.Split("x", Item)
		If (OneSizeStr.Length <> 2) Then
			' found a weird size
			ImpLog.LogWarn("RecordSessionPage - FindBestCameraSize - Unexpected size string: " & Item)
			Continue
		End If
		Dim OneSize As RecordCameraSize
		OneSize.Initialize
		OneSize.Width = OneSizeStr(0)
		OneSize.Height = OneSizeStr(1)
		If (Not(BestSize.IsInitialized)) Then
			' This is the first size so it will start as the best.
			BestSize.Initialize
			BestSize.Width = OneSize.Width
			BestSize.Height = OneSize.Height
		Else
			' not the first size in the list of supported sizes
			' so we will determine the width to height ratio and 
			' compare that against the goal ratio.  if its closer
			' than the current best size then we have a new best size
			Dim OneRatio As Double = OneSize.Width / OneSize.Height
			Dim OneDeltaRatio As Double = Abs(OneRatio - GoalWidthToHeightRatio)
			Dim CurBestRatio As Double = BestSize.Width / BestSize.Height
			Dim CurBestDeltaRatio As Double = Abs(CurBestRatio - GoalWidthToHeightRatio)
			If (OneDeltaRatio < CurBestDeltaRatio) Then
				' this one size has a better ratio than current best size
				' so this is our new best size.
				BestSize.Width = OneSize.Width
				BestSize.Height = OneSize.Height
			Else If (OneDeltaRatio == CurBestDeltaRatio) Then
				' this one size has the same ratio as the current best size
				' so check the width plus height and see if that is better
				' than the current best size, if so then this will be the new
				' best size
				Dim OneWidthPlusHeight As Int = OneSize.Width + OneSize.Height
				Dim BestWidthPlusHeight As Int = BestSize.Width + BestSize.Height
				Dim OneDeltaWidthPlusHeight As Int = Abs(OneWidthPlusHeight - GoalWidthPlusHeight)
				Dim BestDeltaWidthPlusHeight As Int = Abs(BestWidthPlusHeight - GoalWidthPlusHeight)
				If (OneDeltaWidthPlusHeight < BestDeltaWidthPlusHeight) Then
					' yep, this one has a better fit of width+height
					BestSize.Width = OneSize.Width
					BestSize.Height = OneSize.Height
				End If
			End If
		End If
	Next
	
	Return BestSize
End Sub


' Prepare the camera surface for recording including setting the camera preview/recording size
Sub PrepareSurface As ResumableSub
	ImpLog.LogInfo("RecordSessionPage - PrepareSurface, starting preview width: " & Cam.PreviewSize.Width & " height: " & Cam.PreviewSize.Height)
	Dim InLandscape As Boolean = UiHelper.PhoneIsLandscape
	Dim SizeToUse As RecordCameraSize = FindBestCameraSize(InLandscape)
	Cam.PreviewSize.Initialize(SizeToUse.Width, SizeToUse.Height)
	If (InLandscape) Then
		ResizePreviewPanelBasedPreviewSizeLandscape
	Else
		ResizePreviewPanelBasedPreviewSizePortrait
	End If

	ImpLog.LogInfo("RecordSessionPage - PrepareSurface, new preview width: " & Cam.PreviewSize.Width & " height: " & Cam.PreviewSize.Height)
	
	'Using a temporary file to store the video.
	Wait For (Cam.PrepareSurfaceForVideo(TheTaskIndex, GetVideoTempDirFullPath, GetVideoTempFileName)) Complete (Success As Boolean)
	
	If Success Then 
		Cam.StartPreview(TheTaskIndex, True)
		ImpLog.LogInfo("RecordSessionPage - PrepareSurface preview started")
	Else
		ImpLog.LogError("RecordSessionPage - PrepareSurface not starting preview")
	End If

	ImpLog.LogInfo("RecordSessionPage - PrepareSurface returning: " & Success)
	Return Success
End Sub


' get the temp file name used to initially save the recorded video 
' before it gets saved into an athletes sessions.
Private Sub GetVideoTempFileName As String
	Return VideoTempFileName
End Sub


' get the directory in which the temp file is saved. this file is
' used to initially save the recorded video before it gets saved 
' into an athletes sessions.
Private Sub GetVideoTempDirFullPath As String
	Return VideoTempDirFullPath
End Sub


' Requests camera permissions and if gets them will then open
' the camera and prepare the surface.
Sub OpenCamera (front As Boolean)

' Camera permissions now checked in dashboard page
'	RunPerm.CheckAndRequest(RunPerm.PERMISSION_CAMERA)
'	Wait For B4XPage_PermissionResult (Permission As String, Result As Boolean)
'	If Result = False Then
'		ImpLog.LogError("OpenCamera, did not get PERMISSION_CAMERA")
'		ImpToast.ShowError(Root, "No Camera permission!")
'		Return
'	End If
'	ImpLog.LogInfo("Did get PERMISSION_CAMERA")
'	
'	
'	RunPerm.CheckAndRequest(RunPerm.PERMISSION_RECORD_AUDIO)
'	Wait For B4XPage_PermissionResult (Permission As String, Result As Boolean)
'	If Result = False Then
'		ImpLog.LogError("OpenCamera, did not get PERMISSION_RECORD_AUDIO")
'		ImpToast.ShowError(Root, "No Audio permission!")
'		Return
'	End If
'	ImpLog.LogInfo("Did get PERMISSION_RECORD_AUDIO")
	
	
	Wait For (Cam.OpenCamera(front)) Complete (TaskIndex As Int)
	If TaskIndex > 0 Then
		TheTaskIndex = TaskIndex 'hold this index. It will be required in later calls.
		Wait For(PrepareSurface) Complete (Success As Boolean)
	End If
	ImpLog.LogInfo("OpenCamera, Start success: " & Success)

	If Success = False Then
		ImpLog.LogError("OpenCamera failed")
		'ImpToast.ShowError(Root, "Failed to open camera")
	End If
End Sub


' Called whenever this page appears for the user.
Sub B4XPage_Appear
	ImpLog.LogPageAppear(B4XPages.GetPageId(Me))

	If (UiHelper.PhoneIsLandscape) Then
		SetupUiLandscape
	Else
		SetupUiPortrait
	End If
	
	RecordSessionObscureCameraPanel.BringToFront
	OpenCamera(False)
	RecordSessionObscureCameraPanel.BringToFront
	
	RecordSessionStartStopLabel.Text = "" ' Start recording Icon
	
	Dev1IsTop = CI_CoreInterface.IsDev1Shirt
	Dev2IsTop = CI_CoreInterface.IsDev2Shirt
	Dev1IsBottom = CI_CoreInterface.IsDev1Pants
	Dev2IsBottom = CI_CoreInterface.IsDev2Pants
	
	Dev1DataExpected = False
	If (CI_CoreInterface.IsDev1Connected And (Dev1IsTop Or Dev1IsBottom)) Then 
		Dev1DataExpected = True
	End If

	Dev2DataExpected = False
	If (CI_CoreInterface.IsDev2Connected And (Dev2IsTop Or Dev2IsBottom)) Then
		Dev2DataExpected = True
	End If
	
	If (Dev1SampList == Null) Then 
		Dim NewList1 As List
		Dev1SampList = NewList1
	End If
	
	If (Dev2SampList == Null) Then
		Dim NewList2 As List
		Dev2SampList = NewList2
	End If
	
	If (Not(Dev1SampList.IsInitialized)) Then
		Dev1SampList.Initialize
	End If
	
	If (Not(Dev2SampList.IsInitialized)) Then
		Dev2SampList.Initialize
	End If
	
	IsHittingSession = Utilities.AthleteCurrentIsHitting
	
	If (IsHittingSession) Then
		SessionHelper.SetDefaultMapsToHitting
	Else
		' must be pitching session
		SessionHelper.SetDefaultMapsToPitching
	End If

	SessFrontAvatar.SetAllDefaultMuscleLevels(AppConsts.MUSCLE_LEVEL_NONE, True, True)
	SessBackAvatar.SetAllDefaultMuscleLevels(AppConsts.MUSCLE_LEVEL_NONE, True, True)
	RecordSessionHeartRateLabel.Text = ""
	RecordSessionRespitoryRateLabel.Text = ""

	
	If (Dev1IsTop) Then ImpLog.LogInfo("Record Session Page, Dev 1 is in Top")
	If (Dev1IsBottom) Then ImpLog.LogInfo("Record Session Page, Dev 1 is in Bottom")
	If (Dev2IsTop) Then ImpLog.LogInfo("Record Session Page, Dev 2 is in Top")
	If (Dev2IsBottom) Then ImpLog.LogInfo("Record Session Page, Dev 2 is in Bottom")
	
	Dev1LastHeartRate = 0
	Dev1LastRespRate = 0
	Dim ArrIndex As Int
	For ArrIndex = 0 To Dev1LastValues.Length-1
		Dev1LastValues(ArrIndex) = 0
	Next

	Dev2LastHeartRate = 0
	Dev2LastRespRate = 0
	For ArrIndex = 0 To Dev2LastValues.Length-1
		Dev2LastValues(ArrIndex) = 0
	Next
	
	SetMenuItems
		
	'CI_CoreInterface.DisableDataStreams(1)
	'CI_CoreInterface.DisableDataStreams(2)
	If (AppVars.SettingsGetSessionRecordSimulateEmg) Then
		ImpLog.LogInfo("Setting start stop Visible true (Simulating EMG data)")
		RecordSessionStartStopLabel.Visible = True
		RecordSessionWaitingLabel.Visible = False
	Else
		ImpLog.LogInfo("Setting start stop Visible false")
		RecordSessionStartStopLabel.Visible = False
		RecordSessionWaitingLabel.Visible = True
	End If

	InitDataFlags	
	
	CI_CoreInterface.EnableDataStreams(1)
	CI_CoreInterface.EnableDataStreams(2)
	
End Sub


' Setup menu items for the page.  When in developer mode we have extra options
Private Sub SetMenuItems
	If (AppVars.SettingsGetDevMode) Then
		Dim EmgDataMenuItem As String
		If (Not(AppVars.SettingsGetSessionRecordSimulateEmg)) Then
			' Using real EMG data so menu to toggle is for random
			EmgDataMenuItem = RECORDING_SESSION_MENU_SIMULATE_EMG
		Else
			' using random EMG data so menu to toggle is for real
			EmgDataMenuItem = RECORDING_SESSION_MENU_REAL_EMG
		End If
		Dim NewMenuOptions() As String = Array As String(MenuHelper.MENU_BAR_HOME, MenuHelper.MENU_ABOUT, EmgDataMenuItem)
		MenuHelper.ChangeItems(Root, NewMenuOptions)
	Else
		Dim NewMenuOptions() As String = Array As String(MenuHelper.MENU_BAR_HOME, MenuHelper.MENU_ABOUT)
		MenuHelper.ChangeItems(Root, NewMenuOptions)
	End If
End Sub

' Called when ever the page goes away for the user for another page or other app etc.
Sub B4XPage_Disappear
	ImpLog.LogPageDisappear(B4XPages.GetPageId(Me))

	Cam.Stop
	IsRecordingNow = False
	CI_CoreInterface.DisableDataStreams(1)
	CI_CoreInterface.DisableDataStreams(2)
	RecordSessionStartStopLabel.Text = "" ' Start recording Icon
	UpdateAvatarTimer.Enabled = False
	
	' If we are recording in landscape mode
	' we will set it portrait when leaving the page.
	If (UiHelper.PhoneIsLandscape) Then
		UiHelper.PhoneSetToPortrait
	End If
	
End Sub


Private Sub DoStartRecordingButton
	RecordingStartTicks = DateTime.Now
	ImpLog.LogInfo("Starting video recording: " & (DateTime.Now - RecordingStartTicks) & " Absolute Ticks: " & DateTime.Now)
	ImpToast.HideAllToasts(Root)
	StartVideoRecording
	
	If (Cam.RecordingVideo) Then
		IsRecordingNow = True
		Dev1SampList.Clear
		Dev2SampList.Clear
		ImpLog.LogInfo("Starting Sensor Sample recording "  & (DateTime.Now - RecordingStartTicks)& " Absolute Ticks: " & DateTime.Now)
		CI_CoreInterface.StartRecordingSensorSampleData(Dev1SampList, Dev2SampList)
		'RecordingStartTicks = DateTime.Now
		RecordingTimeoutTicks = AppVars.SettingsGetMaxSessionSeconds * DateTime.TicksPerSecond + RecordingStartTicks

		'ImpToast.Show(Root, "Recording now")
		ImpToast.Show(Root, "Recording now")
		RecordSessionStartStopLabel.Text = "" ' Stop Recording Icon
		UpdateAvatarTimer.Enabled = True
	Else
		' Error starting camera recording
		ImpLog.LogError("RecordSessionPage, Camera recording failed")
		ImpToast.ShowError(Root, "Camera failed to record")
	End If

End Sub


Private Sub DoStopRecordingButton
	ImpLog.LogInfo("Stopping video recording "   & (DateTime.Now - RecordingStartTicks) & " Absolute Ticks: " & DateTime.Now)
	StopVideoRecording
	IsRecordingNow = False
		
	' Done Recording Create a random session for the video for now.
	RecordingEndTicks = DateTime.Now
	UpdateAvatarTimer.Enabled = False
	ImpLog.LogInfo("Stopping sensor sample recording "  & (DateTime.Now - RecordingStartTicks) & " Absolute Ticks: " & DateTime.Now)
	CI_CoreInterface.StopRecordingSensorSampleData
'	CI_CoreInterface.DisableDataStreams(1)
'	CI_CoreInterface.DisableDataStreams(2)
	Dim IntermediateFileName As String = FileHelper.GetUniqueTempFileNameWithPostfix(".mp4")
		
	RecordSessionStartStopLabel.Text = "" ' Start recording Icon
	RecordSessionHeartRateLabel.Text = ""
	RecordSessionRespitoryRateLabel.Text = ""
	'RecordSessionStartStopLabel.Text = "" ' Stop Recording Icon
		
	' NPS TODO: Figure out why this intermediate move of the video file is required.
	' Its only needed when the SaveNameDialog is shown.  If we show the savenamedialog before
	' copying the video file that was recorded to the session then gets corrupted or for some
	' other reason only displays a black screen.  But if we copy the recorded video file to
	' an intermediate file before showing the savenamedialog then save the intermediate file to
	' the session it works.  Perhaps a new custom dialog wouldn't would not have this problem
	' or perhaps we could save the file to the session directory before the rest of the session
	' created.
	'File.Copy(GetVideoTempDirFullPath, GetVideoTempFileName, FileHelper.GetTempDirPath, IntermediateFileName)
	FileHelper.MoveFile(GetVideoTempDirFullPath, GetVideoTempFileName, FileHelper.GetTempDirPath, IntermediateFileName)
			
	Dim SaveNameDialog As B4XDialog
	SaveNameDialog.Initialize(Root)
		
	Dim InputTemplate As B4XInputTemplate
	InputTemplate.Initialize
		
	' make the input dialog wider to accomodate a longer session name
	InputTemplate.mBase.Width = 70%x  ' make the dialog 70% of screen width
	InputTemplate.lblTitle.Width = 0.94 * InputTemplate.mBase.Width ' make title 94% of dialog width
	InputTemplate.lblTitle.Left = 0.03 * InputTemplate.mBase.Width  ' make title left edge at 3% of dialog width
		
	' Allow min of 1 char, max of 40 characters where each char is one of Alphanumeric (upper or lower), underscore,
	' space, colon, dash, or period
	InputTemplate.RegexPattern = AppConsts.SESSION_NAME_REGEX   '"^[\w :\-,\.]{1,40}$"
		
	' Find the edittext child view and expand it to be 94% of dialog width and
	' put its left edge at 3% of the width of the dialog to be aligned with title left edge
	For Each ChildView As B4XView In InputTemplate.mBase.GetAllViewsRecursive
		If (ChildView Is EditText) Then
			ChildView.Width = 0.94 * InputTemplate.mBase.Width
			ChildView.Left = 0.03 * InputTemplate.mBase.Width
		End If
	Next

	InputTemplate.lblTitle.Text = "Enter Session Name"
		
	' Setup default session name to use for the new session
	Dim SessNextId As Int = Utilities.AthleteCurrentGetNextSessionNumber
	If (SessNextId >= 1) Then
		' Use "Sesssion " plus the (largest session number +1) as the default name
		Dim SessNameToUse As String = "Session " & SessNextId
	Else
		' If we get a negative number then something went pretty wrong.  use a date instead.
		Dim SaveFormat As String = DateTime.DateFormat
		DateTime.DateFormat = "yyyy-MM-dd"
		Dim SessNameToUse As String = "Session on " & DateTime.Date(RecordingEndTicks) & " " & DateTime.Time(RecordingEndTicks)
		DateTime.DateFormat = SaveFormat
	End If
	InputTemplate.Text = SessNameToUse
	
	ImpToast.HideTextToast(Root)
		
	Wait For (SaveNameDialog.ShowTemplate(InputTemplate, "OK", "", "Discard Session")) Complete (Result As Int)
	SaveNameDialog.Close(Result)
	If (Result == xui.DialogResponse_Positive) Then
		InputTemplate.Text = InputTemplate.Text.Trim
		If (Not(ImpStr.StrNullOrEmpty(InputTemplate.Text.Trim))) Then
			SessNameToUse = InputTemplate.Text.Trim
		End If
		ImpLog.LogInfo("Session Name is: " & SessNameToUse)

	Else
		ImpLog.LogInfo("User discarded session before saving.")
		ImpToast.Show(Root, "Session Not Saved")
		Return
	End If
		
	'ImpToast.Show(Root, "Saving Session")

	Dim Ath As Athlete
	Ath.Initialize
	Utilities.AthleteCurrentCopyTo(Ath)
		
	If (AppVars.SettingsGetSessionRecordSimulateEmg) Then
		' This is a developer mode option in which case we'll generate some random data
		' rather than use the sensor data that was collected.
		Dim SessDurTicks As Long = RecordingEndTicks - RecordingStartTicks
		Dim SessDurSecs As Int = SessDurTicks / DateTime.TicksPerSecond
		Dim SessSampPerSec As Int = 20
		Dim NumSamples As Int = SessSampPerSec * SessDurSecs
		Dim Sess As Session = SessionHelper.SessionCreateRandom2(Ath, NumSamples, 20)
		'Sess.SetVideoFileName("SessionVideo" & ".mp4")
		Sess.SetName(SessNameToUse)
		Utilities.SessionAddSessionForCurAthlete(Sess)
		Utilities.SessionSaveVideoFileToDb(Sess, FileHelper.GetTempDirPath, IntermediateFileName, True)

		Dim SessScore As Int = SessionHelper.CalcSessionScore(Sess)
		'ImpToast.ShowScore(Root, SessScore, "Saved, Score:")
		ImpToast.ShowScore(Root, SessScore)
		Return
	End If
		
	Dim Sess As Session
	Sess.Initialize
	Dim SessMotion As Int
	If (Ath.IsMotionPitching) Then
		SessMotion = AppConsts.MOTION_PITCHING
	Else
		SessMotion = AppConsts.MOTION_HITTING
	End If
		
	Dim SessHanded As Int
	If (Ath.IsLeftHanded) Then
		SessHanded = AppConsts.HANDED_LEFT
	Else
		SessHanded = AppConsts.HANDED_RIGHT
	End If
	
	'Dim SessVideoFilenameToUse As String = "SessionVideo" & ".mp4"
	Sess.SetAllExceptSamples(AppConsts.SESSION_INVALID_ID, SessNameToUse, SessHanded, SessMotion, Ath.GetAthleteId, RecordingStartTicks, AppVars.SettingsGetSensorConfigVer)
		
	' set top to an empty list in case no device was in a top
	Dim EmptyListTop As List
	EmptyListTop.Initialize
	Sess.SetTopSensorSampleList(EmptyListTop)
		
	' set bottom to an empty list in case no device was in a bottom
	Dim EmptyListBot As List
	EmptyListBot.Initialize
	Sess.SetBottomSensorSampleList(EmptyListBot)

	If (Dev1IsTop) Then
		Sess.SetTopSensorSampleList(Dev1SampList)
	Else if (Dev1IsBottom) Then
		Sess.SetBottomSensorSampleList(Dev1SampList)
	Else
		' Dev1 not in a garment so add the list to which ever dev 2 isn't
		ImpLog.LogError("RecordSessionPage, Dev1 not in top or bottom")
	End If

	If (Dev2IsTop) Then
		Sess.SetTopSensorSampleList(Dev2SampList)
	Else if (Dev2IsBottom) Then
		Sess.SetBottomSensorSampleList(Dev2SampList)
	Else
		ImpLog.LogError("RecordSessionPage, Dev2 not in top or bottom")
	End If
		
	Utilities.SessionAddSessionForCurAthlete(Sess)
	Utilities.SessionSaveVideoFileToDb(Sess, FileHelper.GetTempDirPath, IntermediateFileName, True)

	'Dim SessScore As Int = SessionHelper.CalcSessionScore(Sess)
	'ImpToast.Show(Root, "Session Saved for Athlete: " & Sess.GetSessionAthleteId  & " Session ID: " & Sess.GetSessionId)
	'ImpToast.ShowScore(Root, SessScore, "Saved, Score:")

End Sub


' Called when the start/stop recording "button" is clicked.  This 
' routine will toggle from recording to not recording and not recording to recording.
Private Sub RecordSessionStartStopLabel_Click
	' CaptureVideo will start or stop the recording to temp file
	' We can check IsRecordingNow to know which state we are in.
	
	If (Not(IsRecordingNow)) Then
		If (Utilities.AthleteCurrentGetSessionCount >= AppVars.SettingsGetMaxSessionsPerAthlete) Then
			ImpToast.ShowError(Root, "Athlete has max sessions. ")
			B4XPages.ShowPageAndRemovePreviousPages(PageConsts.DASHBOARD_PAGE_ID)
		End If
	End If
	
	' This sets the IsRecordingNow Appropriately
	'CaptureVideoToggle
	
	If (Not(IsRecordingNow)) Then
		DoStartRecordingButton
	Else
		DoStopRecordingButton
	End If
	
End Sub

' Save the last sensor values.
' DeviceSensorVallArr should be the sensor values as reported by the core device
' SaveToSensorValArr is an array that must be the same size as DeviceSensorValArr 
' which will get all its elements set to match the the values from DeviceSensorValArr.
Private Sub SaveLastSensorValues(DeviceSensorValArr() As Int, SaveToSensorValArr() As Int, LogTag As String) 'ignore
	'ImpLog.LogInfo("Saving Sensor values " & LogTag)
	Dim SensorIndex As Int
	For SensorIndex = 0 To DeviceSensorValArr.Length-1
		SaveToSensorValArr(SensorIndex) = DeviceSensorValArr(SensorIndex)
	Next
End Sub


' Updates the avatars for the device sensor values using the default motion (pitching or hitting) as set in
' SessionHelper.  
' DeviceSensorValArr is an array of sensor values used to determine the color of each muscle
' IsBottom should be True if the sensor values are for the bottom core (pants) or
'   it can be True if the sensor values are for a top core device.
Private Sub UpdateDefaultAvatarsForDevice(DeviceSensorValArr() As Int, IsBottom As Boolean)
	If (IsBottom) Then
		' Bottom core
		Dim SensorIndex As Int
		For SensorIndex = 0 To DeviceSensorValArr.Length-1
			Dim Level As Int = SessionHelper.SensorValueToMuscleLevel(DeviceSensorValArr(SensorIndex))
			'ImpLog.LogInfo("Dev 2 Hitting Bottom Sensor " & SensorIndex & " = " & CI_CoreInterface.muscleData1(SensorIndex))
			Dim FrontAvatarMuscleId As Int = SessionHelper.MapDefaultBottomSensorIdToFrontAvatarMuscleId(SensorIndex)
			If (Not(FrontAvatarMuscleId == FrontAvatarHelper.FT_INVALID)) Then
				' muscle for front avatar
				SessFrontAvatar.SetMuscleLevel(FrontAvatarMuscleId, Level, True)
			Else
				' muscle for back avatar
				Dim BackAvatarMuscleId As Int = SessionHelper.MapDefaultBottomSensorIdToBackAvatarMuscleId(SensorIndex)
				SessBackAvatar.SetMuscleLevel(BackAvatarMuscleId, Level, True)
			End If
		Next
	Else
		' top core
		Dim SensorIndex As Int
		For SensorIndex = 0 To DeviceSensorValArr.Length-1
			Dim Level As Int = SessionHelper.SensorValueToMuscleLevel(DeviceSensorValArr(SensorIndex))
			'ImpLog.LogInfo("Dev 2 Hitting Bottom Sensor " & SensorIndex & " = " & CI_CoreInterface.muscleData1(SensorIndex))
			Dim FrontAvatarMuscleId As Int = SessionHelper.MapDefaultTopSensorIdToFrontAvatarMuscleId(SensorIndex)
			If (Not(FrontAvatarMuscleId == FrontAvatarHelper.FT_INVALID)) Then
				'must be muscle for front avatar
				SessFrontAvatar.SetMuscleLevel(FrontAvatarMuscleId, Level, True)
			Else
				' must be muscle for back avatar
				Dim BackAvatarMuscleId As Int = SessionHelper.MapDefaultTopSensorIdToBackAvatarMuscleId(SensorIndex)
				SessBackAvatar.SetMuscleLevel(BackAvatarMuscleId, Level, True)
			End If
		Next
	End If
End Sub



' Called periodically via the UpdateAvatarTimer this subroutine updates the avatar muscles 
' match the last values reported from the sensors.
Private Sub UpdateAvatarTimer_Tick
	ImpLog.LogVerbose("RecordSessionPage UpdateAvatarTimer_tick")
	
	If (Dev1IsTop) Then
		' Top
		UpdateDefaultAvatarsForDevice(Dev1LastValues, False)
		RecordSessionHeartRateLabel.Text = Dev1LastHeartRate
		RecordSessionRespitoryRateLabel.Text = Dev1LastRespRate

	Else If (Dev1IsBottom) Then
		' Bottom
		UpdateDefaultAvatarsForDevice(Dev1LastValues, True)
	Else
		' not top or bottom, probably in charger
	End If
	

	If (Dev2IsTop) Then
		' Top
		UpdateDefaultAvatarsForDevice(Dev2LastValues, False)
		RecordSessionHeartRateLabel.Text = Dev2LastHeartRate
		RecordSessionRespitoryRateLabel.Text = Dev2LastRespRate
		
	Else If (Dev2IsBottom) Then
		' Bottom
		UpdateDefaultAvatarsForDevice(Dev2LastValues, True)
	Else
		' not top or bottom, probably in charger
	End If

	SessFrontAvatar.DrawWholeAvatar(True)
	SessBackAvatar.DrawWholeAvatar(True)
	
	If (DateTime.Now > RecordingTimeoutTicks) Then
		' Recording has gone on too long, force it to end.
		ImpToast.Show(Root, "Recording max length (" & AppVars.SettingsGetMaxSessionSeconds & " seconds) reached.")
		DoStopRecordingButton
	End If
	
End Sub


Private Sub LogBleRecSessInfo(Msg As String) 'ignore
	ImpLog.LogCatInfo(Msg, ImpLog.LOG_CAT_BLE_RECORD)
End Sub

Private Sub LogBleRecSessWarn(Msg As String) 'ignore
	ImpLog.LogCatWarn(Msg, ImpLog.LOG_CAT_BLE_RECORD)
End Sub


Private Sub LogBleRecSessError(Msg As String) 'ignore
	ImpLog.LogCatError(Msg, ImpLog.LOG_CAT_BLE_RECORD)
End Sub

Private Sub LogBleRecSessVerbose(Msg As String) 'ignore
	ImpLog.LogCatVerbose(Msg, ImpLog.LOG_CAT_BLE_RECORD)
End Sub

' Call like this: 
'    Wait For (ShowDisconnectMessage(1)) Complete (Result As Boolean)
' If Result is True then user confirmed
' If Result is False then user cancled
Private Sub ShowDisconnectMessage(DeviceNumber As Int) As ResumableSub
	Dim ConfirmMsgBox As Object = xui.Msgbox2Async("Core device " & DeviceNumber & " has disconnected." & CRLF & "Please check the following and then re-pair devices:" & CRLF & _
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

''''''''''''''''''''' Subroutines for BLE comm with core device below here ''''''''''''''''''''''''''''''
Public Sub Manager1_Disconnected
	LogBleRecSessWarn("RecordingSessionPage, Manager1_Disconnected")
	CI_CoreInterface.Manager1_Disconnected
	Wait For (ShowDisconnectMessage(1)) Complete (Result As Boolean)
	B4XPages.ClosePage(Me)
	B4XPages.ClosePage(B4XPages.GetManager.GetPage(PageConsts.DEVICE_TEST_PAGE_ID))

End Sub


Public Sub Manager2_Disconnected
	LogBleRecSessWarn("RecordingSessionPage, Manager2_Disconnected")
	CI_CoreInterface.Manager2_Disconnected
	Wait For (ShowDisconnectMessage(2)) Complete (Result As Boolean)
	B4XPages.ClosePage(Me)
	B4XPages.ClosePage(B4XPages.GetManager.GetPage(PageConsts.DEVICE_TEST_PAGE_ID))
End Sub


Public Sub Manager1_DataAvailable (ServiceId As String, Characteristics As Map)
	LogBleRecSessVerbose("RecordingSessionPage, Manager1_DataAvailable")
	CI_CoreInterface.Manager1_DataAvailable(ServiceId, Characteristics)
	SaveLastSensorValues(CI_CoreInterface.muscleData1, Dev1LastValues, "Device 1")
	Dev1LastHeartRate = CI_CoreInterface.hr1
	Dev1LastRespRate = CI_CoreInterface.br1
	If (Not(RecordSessionStartStopLabel.Visible)) Then
		ImpLog.LogInfo("Manager1_DataAvailable Setting HaveDev1Data to true")
		HaveDev1Data = True
		If (HaveDev1Data And HaveDev2Data) Then
			RecordSessionStartStopLabel.Visible = True
			RecordSessionWaitingLabel.Visible = False
			ImpLog.LogInfo("Manager1_DataAvailable Setting start stop Visible true")
		End If
	End If
End Sub

Public Sub Manager2_DataAvailable (ServiceId As String, Characteristics As Map)
	LogBleRecSessVerbose("RecordingSessionPage, Manager2_DataAvailable")
	CI_CoreInterface.Manager2_DataAvailable(ServiceId, Characteristics)
	SaveLastSensorValues(CI_CoreInterface.muscleData2, Dev2LastValues, "Device 2")
	Dev2LastHeartRate = CI_CoreInterface.hr2
	Dev2LastRespRate = CI_CoreInterface.br2
	If (Not(RecordSessionStartStopLabel.Visible)) Then
		ImpLog.LogInfo("Manager2_DataAvailable Setting HaveDev2Data to true")
		HaveDev2Data = True
		If (HaveDev1Data And HaveDev2Data) Then
			ImpLog.LogInfo("Manager2_DataAvailable Setting start stop Visible true")
			RecordSessionStartStopLabel.Visible = True
			RecordSessionWaitingLabel.Visible = False
		End If
	End If
End Sub

