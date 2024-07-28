B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=12.8
@EndOfDesignText@
Sub Class_Globals
	Private Root As B4XView 'ignore
	Private xui As XUI 'ignore
	Private ViewSessionCameraPanel As Panel 'ignore
	Private ViewSessionStatusPanel As Panel 'ignore
	Private ViewSessionAvatarPanel As Panel 'ignore
	Private SessToView As Session
	
	Private MenuHelper As PageMenuHelper
	Private VidPlayer As SimpleExoPlayer
	Private ViewSessionSimpleExoPlayerView As SimpleExoPlayerView 'ignore
	Private ViewSessionVideoControlsPanel As Panel 'ignore
	Private ViewSessionVideoB4XSeekBar As B4XSeekBar 'ignore
	
	Private UpdateSeekbarTimer As Timer

	Private ViewSessionPlayPauseLabel As Label 'ignore
	

	Private ViewSessionFrontAvatarPanel As Panel 'ignore
'	Private FrontAvatarCanvas As B4XCanvas
'	Private RightForearmBitmap As B4XBitmap
'	Private RightDeltoidBitmap As B4XBitmap
'	Private RightBiceptBitmap As B4XBitmap
'	Private RightPeckBitmap As B4XBitmap
'	Private RightUpAbBitmap As B4XBitmap
'	Private RightLowAbBitmap As B4XBitmap
'	Private RightThighBitmap As B4XBitmap
'	Private RightTibBitmap As B4XBitmap
'	
'	Private LeftForearmBitmap As B4XBitmap
'	Private LeftDeltoidBitmap As B4XBitmap
'	Private LeftBiceptBitmap As B4XBitmap
'	Private LeftPeckBitmap As B4XBitmap
'	Private LeftUpAbBitmap As B4XBitmap
'	Private LeftLowAbBitmap As B4XBitmap
'	Private LeftThighBitmap As B4XBitmap
'	Private LeftTibBitmap As B4XBitmap
	
	Private ViewSessionBackAvatarPanel As Panel 'ignore
	
	Private SessFrontAvatar As FrontAvatar

End Sub

'You can add more parameters here.
Public Sub Initialize As Object
	Return Me
End Sub

'This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	
	'load the layout to Root
	Root.LoadLayout(PageConsts.VIEW_SESSION_LAYOUT_NAME)
	
	' Set the page background color
	Root.Color = AppConsts.DEFAULT_PAGE_BG_RGB
	B4XPages.SetTitle(Me, PageConsts.VIEW_SESSION_PAGE_TITLE)
	
	Dim MainPanelWidth As Int = Root.Width -(ViewSessionCameraPanel.Left*2)
	ViewSessionCameraPanel.Width = MainPanelWidth
	ViewSessionStatusPanel.Width = 100%x - (AppConsts.DEFAULT_CONTROL_SPACING * 2)
	ViewSessionAvatarPanel.Width = 100%x - (AppConsts.DEFAULT_CONTROL_SPACING * 2)
	
	' Camera panel
	ViewSessionCameraPanel.Height = (Root.Height / 2.0) - (ViewSessionStatusPanel.Height/2.0) - (AppConsts.DEFAULT_CONTROL_SPACING*3)
	
	' Status panel position
	ViewSessionStatusPanel.Top = ViewSessionCameraPanel.Top + ViewSessionCameraPanel.Height + 10dip
	ViewSessionStatusPanel.Left = AppConsts.DEFAULT_CONTROL_SPACING
	
	'Avitar panel position
	ViewSessionAvatarPanel.Height = ViewSessionCameraPanel.Height
	ViewSessionAvatarPanel.Top = ViewSessionStatusPanel.Top + ViewSessionStatusPanel.Height + 10dip
	ViewSessionAvatarPanel.Left = AppConsts.DEFAULT_CONTROL_SPACING
	
	' Status panel background and round corners
	Dim StatPanelDraw As ColorDrawable
	StatPanelDraw.Initialize(AppConsts.CORE_IMPACT_GREEN_ARGB, AppConsts.DEFAULT_BUTTON_RADIUS)
	ViewSessionStatusPanel.Background = StatPanelDraw
	
	' Camera panel background and corners
	Dim CamPanelDraw As ColorDrawable
	CamPanelDraw.Initialize(Colors.LightGray, 0)
	'CamPanelDraw.Initialize(Colors.LightGray, AppConsts.DEFAULT_BUTTON_RADIUS)
	ViewSessionCameraPanel.Background = CamPanelDraw

	' Avitar panel background and round corners
	Dim AviPanelDraw As ColorDrawable
	AviPanelDraw.Initialize(Colors.White, AppConsts.DEFAULT_BUTTON_RADIUS)
	ViewSessionAvatarPanel.Background = AviPanelDraw

	' Setup menu helper for this page
	MenuHelper.Initialize(Me)
	MenuHelper.SetItems(MenuHelper.MENU_HOME_AND_ABOUT_ARR)
	
	ViewSessionSimpleExoPlayerView.Width = 100%x
	ViewSessionSimpleExoPlayerView.Height = 122%y  'NPS TODO compute this value need to be big enough so the width fills screen
	
	ViewSessionSimpleExoPlayerView.Top = 0
	ViewSessionSimpleExoPlayerView.Left = (100%x / 2) - (ViewSessionSimpleExoPlayerView.Width/2)

	' Center the video controls panel and place at bottom of video view	
	ViewSessionVideoControlsPanel.Left = ViewSessionSimpleExoPlayerView.Left + 3
	ViewSessionVideoControlsPanel.Width = ViewSessionSimpleExoPlayerView.Width - 6
	ViewSessionVideoControlsPanel.Top = ViewSessionStatusPanel.Top - ViewSessionVideoControlsPanel.Height - AppConsts.DEFAULT_CONTROL_SPACING
	
	' Resize and center the seekbar scrubber within the video controls panel
	ViewSessionVideoB4XSeekBar.Base_Resize(ViewSessionVideoControlsPanel.Width - (2*AppConsts.DEFAULT_CONTROL_SPACING), 20)
	ViewSessionVideoB4XSeekBar.mBase.Left = AppConsts.DEFAULT_CONTROL_SPACING
	
	' Center pause/play button in middle of video controls panel
	ViewSessionPlayPauseLabel.Left = (ViewSessionVideoControlsPanel.Width / 2) - (ViewSessionPlayPauseLabel.Width/2)
	
	' Set the colors Range and current value for the seekbar scrubber	
	ViewSessionVideoB4XSeekBar.Color1 = Colors.LightGray ' left of current position indicator (already played area)
	ViewSessionVideoB4XSeekBar.Color2 = Colors.Gray      ' Right of the current position (yet to be played portion)
	ViewSessionVideoB4XSeekBar.MinValue = 0	             ' 0 to 100 values
	ViewSessionVideoB4XSeekBar.MaxValue = 100            ' 0 to 100 values
	ViewSessionVideoB4XSeekBar.Value = 0                 ' start at 0 value
	ViewSessionVideoB4XSeekBar.Update
	
	'FrontAvatarCanvas.Initialize(ViewSessionFrontAvatarPanel)
	SetupFrontAvatarPanel
	SetupBackAvatarPanel
	
	SessFrontAvatar.Initialize(ViewSessionFrontAvatarPanel)
	SessFrontAvatar.LoadBitmapsAutoScale
	SessFrontAvatar.DrawWholeAvatar(True)
	
	UpdateSeekbarTimer.Initialize("UpdateSeekbar", 50)
	
End Sub

Private Sub SetupFrontAvatarPanel
	Dim TotPanWidth As Int = ViewSessionAvatarPanel.Width / 2
	Dim TotPanHeight As Int = ViewSessionAvatarPanel.Height

	ViewSessionFrontAvatarPanel.Width = TotPanWidth
	ViewSessionFrontAvatarPanel.Height = TotPanHeight
End Sub

'Private Sub SetupFrontAvatar
'	Dim AvaNativeWidth As Int = 370
'	Dim AvaNativeHeight As Int = 730
'	
'	Dim TotPanWidth As Int = ViewSessionAvatarPanel.Width / 2
'	Dim TotPanHeight As Int = ViewSessionAvatarPanel.Height
'
'	' Use Scale to make avatar fit in panel
'	Dim Scale As Float = TotPanHeight / AvaNativeHeight
'
'	ViewSessionFrontAvatarPanel.Width = TotPanWidth
'	ViewSessionFrontAvatarPanel.Height = TotPanHeight
'
'	Dim AvatarTop As Int = (ViewSessionFrontAvatarPanel.Height / 2.0) - ((AvaNativeHeight * Scale)/2.0)
'	Dim AvatarLeft As Int =  (ViewSessionFrontAvatarPanel.Width / 2.0) - ((AvaNativeWidth * Scale)/2.0)
'
'	' Right forearm
'	RightForearmBitmap = LoadAndScaleBitmap(File.DirAssets, "right_forearm.png", Scale)
'	Dim RightForearmRect As B4XRect = MakeBitmapRect(RightForearmBitmap, AvatarLeft, AvatarTop)
'	FrontAvatarCanvas.DrawBitmap(RightForearmBitmap, RightForearmRect)
'	
'	' Right Deltoid
'	RightDeltoidBitmap = LoadAndScaleBitmap(File.DirAssets, "right_deltoid.png", Scale)
'	Dim RightDeltRect As B4XRect =  MakeBitmapRect(RightDeltoidBitmap, RightForearmRect.Right, AvatarTop)
'	FrontAvatarCanvas.DrawBitmap(RightDeltoidBitmap, RightDeltRect)
'
'	' Right Bicept
'	RightBiceptBitmap = LoadAndScaleBitmap(File.DirAssets, "right_bicept.png", Scale)
'	Dim RightBiceptRect As B4XRect = MakeBitmapRect(RightBiceptBitmap, RightForearmRect.Right, RightDeltRect.Bottom)
'	FrontAvatarCanvas.DrawBitmap(RightBiceptBitmap, RightBiceptRect)
'	
'	' Right Peck
'	RightPeckBitmap = LoadAndScaleBitmap(File.DirAssets, "right_peck.png", Scale)
'	Dim PeckRect As B4XRect = MakeBitmapRect(RightPeckBitmap, RightDeltRect.Right, AvatarTop)
'	FrontAvatarCanvas.DrawBitmap(RightPeckBitmap, PeckRect)
'	
'	' Right Upper Ab
'	RightUpAbBitmap = LoadAndScaleBitmap(File.DirAssets, "right_upper_ab.png", Scale)
'	Dim UpAbRect As B4XRect = MakeBitmapRect(RightUpAbBitmap, RightBiceptRect.Right, PeckRect.Bottom)
'	FrontAvatarCanvas.DrawBitmap(RightUpAbBitmap, UpAbRect)
'	
'	' Right Lower Ab
'	RightLowAbBitmap = LoadAndScaleBitmap(File.DirAssets, "right_lower_ab.png", Scale)
'	Dim LowAbRect As B4XRect = MakeBitmapRect(RightLowAbBitmap, RightBiceptRect.Right, UpAbRect.Bottom)
'	FrontAvatarCanvas.DrawBitmap(RightLowAbBitmap, LowAbRect)
'	
'	' Right Thigh
'	RightThighBitmap = LoadAndScaleBitmap(File.DirAssets, "right_thigh.png", Scale)
'	Dim ThighRect As B4XRect = MakeBitmapRect(RightThighBitmap, RightBiceptRect.Right, LowAbRect.Bottom)
'	FrontAvatarCanvas.DrawBitmap(RightThighBitmap, ThighRect)
'	
'	' Right Tib
'	RightTibBitmap = LoadAndScaleBitmap(File.DirAssets, "right_tib.png", Scale)
'	Dim TibRect As B4XRect = MakeBitmapRect(RightTibBitmap, RightBiceptRect.Right, ThighRect.Bottom)
'	FrontAvatarCanvas.DrawBitmap(RightTibBitmap, TibRect)
'	
'	' Left Peck
'	LeftPeckBitmap = LoadAndScaleBitmap(File.DirAssets, "left_peck.png", Scale)
'	Dim LfPeckRect As B4XRect = MakeBitmapRect(LeftPeckBitmap, PeckRect.Right, AvatarTop)
'	FrontAvatarCanvas.DrawBitmap(LeftPeckBitmap, LfPeckRect)
'	
'	
'	' Left Upper ab
'	LeftUpAbBitmap = LoadAndScaleBitmap(File.DirAssets, "left_upper_ab.png", Scale)
'	Dim LfUpAbRect As B4XRect = MakeBitmapRect(LeftUpAbBitmap, UpAbRect.Right, LfPeckRect.Bottom)
'	FrontAvatarCanvas.DrawBitmap(LeftUpAbBitmap, LfUpAbRect)
'	
'	' Left Lower ab
'	LeftLowAbBitmap = LoadAndScaleBitmap(File.DirAssets, "left_lower_ab.png", Scale)
'	Dim LfLowAbRect As B4XRect = MakeBitmapRect(LeftLowAbBitmap, LowAbRect.Right, LfUpAbRect.Bottom)
'	FrontAvatarCanvas.DrawBitmap(LeftLowAbBitmap, LfLowAbRect)
'
'	' Left thigh
'	LeftThighBitmap = LoadAndScaleBitmap(File.DirAssets, "left_thigh.png", Scale)
'	Dim LfThighRect As B4XRect = MakeBitmapRect(LeftThighBitmap, ThighRect.Right, LfLowAbRect.Bottom)
'	FrontAvatarCanvas.DrawBitmap(LeftThighBitmap, LfThighRect)
'	
'	' Left Tib
'	LeftTibBitmap = LoadAndScaleBitmap(File.DirAssets, "left_tib.png", Scale)
'	Dim LfTibRect As B4XRect = MakeBitmapRect(LeftTibBitmap, TibRect.Right, LfThighRect.Bottom)
'	FrontAvatarCanvas.DrawBitmap(LeftTibBitmap, LfTibRect)
'
'
'	' Left Delt
'	LeftDeltoidBitmap = LoadAndScaleBitmap(File.DirAssets, "left_deltoid.png", Scale)
'	Dim LfDeltRect As B4XRect = MakeBitmapRect(LeftDeltoidBitmap, LfPeckRect.Right, AvatarTop)
'	FrontAvatarCanvas.DrawBitmap(LeftDeltoidBitmap, LfDeltRect)
'	
'	' Left Bicept
'	LeftBiceptBitmap = LoadAndScaleBitmap(File.DirAssets, "left_bicept.png", Scale)
'	Dim LfBiRect As B4XRect = MakeBitmapRect(LeftBiceptBitmap, LfPeckRect.Right, LfDeltRect.Bottom)
'	FrontAvatarCanvas.DrawBitmap(LeftBiceptBitmap, LfBiRect)
'
'	' Left Forearm
'	LeftForearmBitmap = LoadAndScaleBitmap(File.DirAssets, "left_forearm.png", Scale)
'	Dim LfForeRect As B4XRect = MakeBitmapRect(LeftForearmBitmap, LfBiRect.Right, AvatarTop)
'	FrontAvatarCanvas.DrawBitmap(LeftForearmBitmap, LfForeRect)
'
'	
'	
'	
'	FrontAvatarCanvas.Invalidate
'	
''	Dim RtForearmImage As B4XImageView
''	RtForearmImage.Initialize(Me, "RForearmImage")
''	RtForearmImage.mBase.Left = 0
''	RtForearmImage.Bitmap = xui.LoadBitmapResize(File.DirAssets, "right_forearm.png", RtForearmImage.mBase.Width, ViewSessionFrontAvatarPanel.Height, True)
''	ViewSessionFrontAvatarPanel.AddView(RtForearmImage.mBase, 0, 0, RtForearmImage.mBase.Width, RtForearmImage.mBase.Height)
'	
'End Sub

'Private Sub LoadAndScaleBitmap(DirPath As String, FileName As String, Scale As Float) As B4XBitmap
'	Dim TempBitmap As B4XBitmap
'	TempBitmap = xui.LoadBitmap(DirPath, FileName)
'	Return TempBitmap.Resize(TempBitmap.Width * Scale, TempBitmap.Height * Scale, True)
'End Sub
'
'Private Sub MakeBitmapRect(TheBitmap As B4XBitmap, Left As Float, Top As Float) As B4XRect
'	Dim BmWidth As Float = TheBitmap.Width
'	Dim BmHeight As Float = TheBitmap.Height
'	Dim RetRect As B4XRect
'	RetRect.Initialize(Left, Top, Left + BmWidth, Top + BmHeight)
'	Return RetRect
'End Sub

Private Sub SetupBackAvatarPanel
	ViewSessionBackAvatarPanel.Width = ViewSessionAvatarPanel.Width / 2
	ViewSessionBackAvatarPanel.Height = ViewSessionAvatarPanel.Height
	ViewSessionBackAvatarPanel.Left = ViewSessionFrontAvatarPanel.Width
End Sub

Sub b4xpage_MenuClick(Tag As String)
	MenuHelper.HandleClick(Tag)
End Sub

Private Sub B4XPage_Appear
	RestartVideoPlayer
End Sub

Private Sub B4XPage_Disappear
	ForceStopVideoPlayer

End Sub

Sub UpdateSeekbar_Tick
	If (VidPlayer.IsPlaying) Then
		Dim NewValue As Int = (VidPlayer.Position / VidPlayer.Duration) * 100
		' Sometimes timer is disabled before seekbar is at 100
		' but video is stopped.  This fudge will push it to 100
		' a better solution might be to run the timer another tick or two
		If (NewValue > 97) Then
			NewValue = 100
		End If
		ViewSessionVideoB4XSeekBar.Value = NewValue
	End If
End Sub


Private Sub ViewSessionAvitarPanel_Click
End Sub

Private Sub ResetVideoPlayer
	ForceStopVideoPlayer
	RestartVideoPlayer
End Sub

Private Sub ForceStopVideoPlayer
	UpdateSeekbarTimer.Enabled = False
	VidPlayer.Pause
	VidPlayer.Release
	ViewSessionPlayPauseLabel.Text = "" 'Play
	ViewSessionVideoB4XSeekBar.Value = 0
	ViewSessionVideoB4XSeekBar.Update
End Sub

Private Sub RestartVideoPlayer
	VidPlayer.Initialize("Player")
	Dim VidFullPath As String = Utilities.SessionGetVideoDirFullPath(SessToView)
	VidPlayer.Prepare(VidPlayer.CreateFileSource(VidFullPath, SessToView.GetVideoFileName))
	ViewSessionSimpleExoPlayerView.Player = VidPlayer
	VidPlayer.Position = 0
	UpdateSeekbarTimer.Enabled = True
	ViewSessionPlayPauseLabel.Text = "" 'Play
End Sub

Public Sub SessionToViewAssignFrom(SrcSess As Session)
	If (SessToView.IsInitialized == False) Then
		SessToView.Initialize
	End If
	SessToView.AssignFrom(SrcSess)
End Sub

Private Sub ViewSessionCameraPanel_Click
	ImpLog.LogInfo("camera panel clicked")

	ViewSessionSimpleExoPlayerView.BringToFront
	VidPlayer.Play
	ViewSessionVideoControlsPanel.BringToFront
End Sub




Private Sub ViewSessionVideoB4XSeekBar_ValueChanged (Value As Int)
	'ImpLog.LogInfo("Seekbar value changed to :" & Value)
	
	ImpLog.LogInfo("Vid duration is: " & VidPlayer.Duration)
	Dim NewVidPos As Long = (Value / 100) * VidPlayer.Duration
	ImpLog.LogInfo("scrubbing video to: " & Value & "%")
	ImpLog.LogInfo("new position is: " & NewVidPos)
	VidPlayer.Position = NewVidPos
	
End Sub

Private Sub ViewSessionVideoB4XSeekBar_TouchStateChanged (Pressed As Boolean)
	If Pressed == True Then
		ImpLog.LogInfo("Seekbar Pressed")
	Else
		ImpLog.LogInfo("Seekbar Released")
	End If

	
End Sub

Private Sub ViewSessionPlayPauseLabel_Click
	If (VidPlayer.IsPlaying) Then
		VidPlayer.Pause
		ViewSessionPlayPauseLabel.Text = "" 'Play
	Else
		If (VidPlayer.Position >= VidPlayer.Duration) Then
			ResetVideoPlayer
		End If
		VidPlayer.Play
		ViewSessionPlayPauseLabel.Text = "" 'Pause Icon
	End If
	ViewSessionSimpleExoPlayerView.BringToFront
	ViewSessionVideoControlsPanel.BringToFront
End Sub