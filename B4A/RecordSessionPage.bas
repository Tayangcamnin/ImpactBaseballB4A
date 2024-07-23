B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=12.8
@EndOfDesignText@
Sub Class_Globals
	Private Root As B4XView 'ignore
	Private xui As XUI 'ignore
	
	Private RecordSessionRecordButton As Button 'ignore
	Private RecordSessionAvitarPanel As Panel 'ignore
	Private RecordSessionStatusPanel As Panel 'ignore
	Private RecordSessionCameraPanel As Panel 'ignore
	
	Private MenuHelper As PageMenuHelper
	
	' for camera2
	Private TheTaskIndex As Int
	Private Cam As CamEx2
	Private RunPerm As RuntimePermissions
	Private VideoFileDir As String
	Private VideoFileName As String
	
	
	Private ObscureCameraPanel As Panel 'ignore
End Sub

'You can add more parameters here.
Public Sub Initialize As Object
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

	' Setup the start recording button
	Dim ButDraw As ColorDrawable
	ButDraw.Initialize(Colors.RGB(255, 0, 0), 100)
	RecordSessionRecordButton.Background = ButDraw
	RecordSessionRecordButton.Height = AppConsts.DEFAULT_BUTTON_HEIGHT
	
	'Horizontally center the start recording button
	RecordSessionRecordButton.Left = (Root.Width / 2.0) - (RecordSessionRecordButton.Width/2.0)
	
	Dim MainPanelWidth As Int = Root.Width -(RecordSessionCameraPanel.Left*2)
	Dim MainPanelHeight As Int = Root.Height
	RecordSessionCameraPanel.Width = 100%x 'Root.Width 'MainPanelWidth
	ObscureCameraPanel.Width = 100%x  'Root.Width
	RecordSessionStatusPanel.Width = ObscureCameraPanel.Width - (AppConsts.DEFAULT_CONTROL_SPACING*2) 'MainPanelWidth
	RecordSessionAvitarPanel.Width = RecordSessionStatusPanel.Width 'MainPanelWidth
	RecordSessionStatusPanel.Left = AppConsts.DEFAULT_CONTROL_SPACING
	RecordSessionAvitarPanel.Left = AppConsts.DEFAULT_CONTROL_SPACING
	
	' Camera panel
	RecordSessionCameraPanel.Height = (Root.Height / 2.0) - (RecordSessionStatusPanel.Height/2.0) - (AppConsts.DEFAULT_CONTROL_SPACING*2) - (RecordSessionRecordButton.Height/2.0)
	
	' ObscureCameraPanel
	ObscureCameraPanel.Top = RecordSessionCameraPanel.Height ' + AppConsts.DEFAULT_CONTROL_SPACING
	ObscureCameraPanel.Height = MainPanelHeight - RecordSessionCameraPanel.Height
	
	' Status panel position
	'RecordSessionStatusPanel.Top = RecordSessionCameraPanel.Top + RecordSessionCameraPanel.Height + 10dip
	RecordSessionStatusPanel.Top = AppConsts.DEFAULT_CONTROL_SPACING
	
	'Avitar panel position
	RecordSessionAvitarPanel.Height = RecordSessionCameraPanel.Height
	RecordSessionAvitarPanel.Top = RecordSessionStatusPanel.Height + (AppConsts.DEFAULT_CONTROL_SPACING*2)
	'RecordSessionAvitarPanel.Top = RecordSessionStatusPanel.Top + RecordSessionStatusPanel.Height + 10dip
	
	
	' Obscure camera panel background and corners
	Dim ObscurePanelDraw As ColorDrawable
	ObscurePanelDraw.Initialize(AppConsts.DEFAULT_PAGE_BG_RGB, 0)
	ObscureCameraPanel.Background = ObscurePanelDraw
	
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
	
	' Record button position
	RecordSessionRecordButton.Top = RecordSessionAvitarPanel.Top + RecordSessionAvitarPanel.Height + AppConsts.DEFAULT_CONTROL_SPACING
	RecordSessionRecordButton.Width = RecordSessionRecordButton.Height

	' Setup menu helper for this page
	MenuHelper.Initialize(Me)
	MenuHelper.SetItems(MenuHelper.MENU_HOME_AND_ABOUT_ARR)

	' For Camera2 lib
	VideoFileDir = DataFactory.GetDataManager.GetTempDataFullPath ' RunPerm.GetSafeDirDefaultExternal("")  ' File.DirInternal
	VideoFileName = "video1.mp4"
	Cam.Initialize(RecordSessionCameraPanel)
	ImpLog.LogInfo("Camera supported HW Level: " & Cam.SupportedHardwareLevel)
	
'	Dim CamPreviewCropRect As Rect
'	CamPreviewCropRect.Initialize(0, 0, 500, 500)
'	Cam.PreviewCropRegion = CamPreviewCropRect

End Sub

'You can see the list of page related events in the B4XPagesManager object. The event name is B4XPage.

Sub b4xpage_MenuClick(Tag As String)
	MenuHelper.HandleClick(Tag)
End Sub


Sub CaptureVideo
	Try
		'SetState(openstate, True, VideoMode)
		If Cam.RecordingVideo = False Then
			Cam.StartVideoRecording (TheTaskIndex)
		Else
			Cam.StopVideoRecording (TheTaskIndex)
			File.Copy(VideoFileDir, "temp-" & VideoFileName, VideoFileDir, VideoFileName)
			ToastMessageShow($"Video file saved: $1.2{File.Size(VideoFileDir, VideoFileName) / 1024 / 1024} MB"$, True)
			Wait For (PrepareSurface) Complete (Success As Boolean)
			'SetState(openstate, False, VideoMode)
			
		End If
	Catch
		HandleError(LastException)
	End Try
End Sub


Sub HandleError (Error As Exception)
	ImpLog.LogError("Exception is: " & Error)
	ToastMessageShow(Error, True)
	OpenCamera(False)
End Sub


Private Sub ResizePreviewPanelBasedPreviewSize
	Dim pw = Cam.PreviewSize.Height, ph = Cam.PreviewSize.Width As Int
	Dim r As Float = Max(Root.Width / pw, Root.Height / ph)  'FILL_NO_DISTORTIONS (change to Min for FIT)
	Dim w As Int = pw * r
	Dim h As Int = ph * r
	RecordSessionCameraPanel.SetLayoutAnimated(0, Round(Root.Width / 2 - w / 2), Round(Root.Height / 2 - h / 2), Round(w), Round(h))
End Sub


Sub PrepareSurface As ResumableSub
	'SetState(False, busystate, VideoMode)
	'sizes can be modified here
	
	ImpLog.LogInfo("PrepareSurface, sub start")
	ImpLog.LogInfo("PrepareSurface, preview width: is " & Cam.PreviewSize.Width & " height is: " & Cam.PreviewSize.Height)
	'ImpLog.LogInfo("PrepareSurface, preview crop width: is " & Cam.PreviewCropRegion & " height is: " & Cam.PreviewSize.Height)
	'Cam.PreviewSize.Initialize(640, 480)
	Cam.PreviewSize.Initialize(1920, 1080)
'	Dim CamPreviewCropRect As Rect
'	CamPreviewCropRect.Initialize(0, 0, 500, 500)
'	Cam.PreviewCropRegion = CamPreviewCropRect
	
	ImpLog.LogInfo("PrepareSurface, about to call ResizePreviewPanelBasedPreviewSize")
	ResizePreviewPanelBasedPreviewSize
	ImpLog.LogInfo("PrepareSurface, back from ResizePreviewPanelBasedPreviewSize")

	'Using a temporary file to store the video.
	
	ImpLog.LogInfo("PrepareSurface, calling Cam.PrepareSurfaceForVideo")
	Wait For (Cam.PrepareSurfaceForVideo(TheTaskIndex, VideoFileDir, "temp-" & VideoFileName)) Complete (Success As Boolean)
	ImpLog.LogInfo("PrepareSurface, back from Cam.PrepareSurfaceForVideo")
	
	If Success Then 
		ImpLog.LogInfo("PrepareSurface, calling Cam.StartPreview")
		Cam.StartPreview(TheTaskIndex, True)
		ImpLog.LogInfo("PrepareSurface, back from Cam.startPreview camera preview")
	Else
		ImpLog.LogError("PrepareSurface, not starting preview")
	End If
	'SetState(Success, busystate, VideoMode)
	ImpLog.LogInfo("PrepareSurface, sub end")
	Return Success
End Sub


Sub OpenCamera (front As Boolean)
	ImpLog.LogInfo("OpenCamera, sub start")
	RunPerm.CheckAndRequest(RunPerm.PERMISSION_CAMERA)
	RunPerm.CheckAndRequest(RunPerm.PERMISSION_RECORD_AUDIO)
	
	Wait For B4XPage_PermissionResult (Permission As String, Result As Boolean)
	If Result = False Then
		ImpLog.LogError("OpenCamera, did not get PERMISSION_CAMERA")
		ToastMessageShow("No permission!", True)
		Return
	End If
	ImpLog.LogInfo("Did get PERMISSION_CAMERA")
	
	'SetState(False, False, VideoMode)
	Wait For (Cam.OpenCamera(front)) Complete (TaskIndex As Int)
	If TaskIndex > 0 Then
		TheTaskIndex = TaskIndex 'hold this index. It will be required in later calls.
		Wait For(PrepareSurface) Complete (Success As Boolean)
	End If
	ImpLog.LogInfo("OpenCamera, Start success: " & Success)
	'SetState(Success, False, VideoMode)
	If Success = False Then
		ImpLog.LogError("OpenCamera failed")
		ToastMessageShow("Failed to open camera", True)
	End If
End Sub


Sub B4XPage_Foreground
	OpenCamera(False)
End Sub

Sub B4XPage_Background
	Cam.Stop
End Sub

Sub B4XPage_Appear
	'OpenCamera(False)
End Sub

Private Sub RecordSessionRecordButton_Click
	
'	Dim Ath As Athlete
'	Ath.Initialize
'	Utilities.AthleteCurrentCopyTo(Ath)
'	
'	Dim SessDurMin As Int = 1
'	Dim SessDurSecs As Int = (SessDurMin * 60) + Rnd(-30, 31)
'	Dim SessSampPerSec As Int = 20
'	Dim NumSamples As Int = SessSampPerSec * SessDurSecs
'	Dim Sess As Session = SessionHelper.SessionCreateRandom(Ath, NumSamples, 20)
'	Utilities.SessionAddSessionForCurAthlete(Sess)
'	ToastMessageShow("Session Saved for Athlete: " & Sess.GetSessionAthleteId  & " Session ID: " & Sess.GetSessionId, False)
	'ObscureCameraPanel.BringToFront
	CaptureVideo
	'ObscureCameraPanel.BringToFront

End Sub

Private Sub RecordSessionCameraPanel_Click
	ImpLog.LogInfo("camera panel clicked, opening camera")
	ObscureCameraPanel.BringToFront
	OpenCamera(False)
	ObscureCameraPanel.BringToFront
	ImpLog.LogInfo("Done opening camera")
End Sub