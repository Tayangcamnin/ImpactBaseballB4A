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
	Private ViewSessionBackAvatarPanel As Panel 'ignore
	Private SessFrontAvatar As FrontAvatar
	
	Private Const VIEW_SESSION_MENU_TEST_FRONT_AVATAR As String = "Test Front Avatar"
	Private Const VIEW_SESIONS_DEV_MENU_OPTIONS() As String = Array As String(MenuHelper.MENU_BAR_HOME, MenuHelper.MENU_ABOUT, VIEW_SESSION_MENU_TEST_FRONT_AVATAR)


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
	If (AppVars.DeveloperMode) Then
		MenuHelper.SetItems(VIEW_SESIONS_DEV_MENU_OPTIONS)
	Else
		MenuHelper.SetItems(MenuHelper.MENU_HOME_AND_ABOUT_ARR)
	End If
	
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


Private Sub SetupBackAvatarPanel
	ViewSessionBackAvatarPanel.Width = ViewSessionAvatarPanel.Width / 2
	ViewSessionBackAvatarPanel.Height = ViewSessionAvatarPanel.Height
	ViewSessionBackAvatarPanel.Left = ViewSessionFrontAvatarPanel.Width
End Sub


Sub b4xpage_MenuClick(Tag As String)
	If (Not(MenuHelper.HandleClick(Tag))) Then
		If (Tag == VIEW_SESSION_MENU_TEST_FRONT_AVATAR) Then
			ImpLog.LogInfo("about to test front avatar")
			Wait for (TestFrontAvatar) Complete(Unused As String)
			ImpLog.LogInfo("back from testing front avatar")
		End If
	End If
End Sub

Sub TestFrontAvatar As ResumableSub
	ForceStopVideoPlayer
	
	Dim MuscleId As Int
	Dim MuscleLevel As Int
	For MuscleLevel = SessFrontAvatar.MUSCLE_LEVEL_FIRST To SessFrontAvatar.MUSCLE_LEVEL_LAST
		For MuscleId = FrontAvatarHelper.FT_FIRST To FrontAvatarHelper.FT_LAST
			SessFrontAvatar.SetMuscleLevel(MuscleId, MuscleLevel, True)
			Sleep(30)		
		Next
	Next
	
	' set everything back to none
	For MuscleId = FrontAvatarHelper.FT_FIRST To FrontAvatarHelper.FT_LAST
		SessFrontAvatar.SetMuscleLevel(MuscleId, SessFrontAvatar.MUSCLE_LEVEL_NONE, True)
		Sleep(20)
	Next
	
	RestartVideoPlayer
	Return ""
End Sub


Private Sub B4XPage_Appear
	If (AppVars.DeveloperMode) Then
		Dim TestFrontAvatarMenuItem As String = VIEW_SESSION_MENU_TEST_FRONT_AVATAR
		Dim NewMenuOptions() As String = Array As String(MenuHelper.MENU_BAR_HOME, MenuHelper.MENU_ABOUT, TestFrontAvatarMenuItem)
	
		MenuHelper.ChangeItems(Root, NewMenuOptions)
	End If
	RestartVideoPlayer
End Sub


Private Sub B4XPage_Disappear
	ForceStopVideoPlayer

End Sub


' updates the avatar to match muscle levels at UpdateSpot where
' UpdateSpot is a float from 0.0 to 1.0 indicating how far into the session
' the avatar should be updated to.
Private Sub UpdateFrontAvatar(UpdateSpot As Float)
	Dim TopTotalSamples As Int = SessToView.GetTopSensorSampleList.Size
	Dim TopSampleWanted As Int = TopTotalSamples * UpdateSpot
	Dim TheTopSample As SensorSampleData = SessToView.GetTopSensorSampleList.Get(TopSampleWanted)
	
	Dim BiceptValue As Int = TheTopSample.SensorValList.Get(0)
	Dim Level As Int = SessFrontAvatar.MUSCLE_LEVEL_NONE
	If (BiceptValue > 80) Then
		Level = SessFrontAvatar.MUSCLE_LEVEL_HIGH
	Else if (BiceptValue > 60) Then
		Level = SessFrontAvatar.MUSCLE_LEVEL_MED
	Else if (BiceptValue > 40) Then
		Level = SessFrontAvatar.MUSCLE_LEVEL_LOW
	End If
	SessFrontAvatar.SetMuscleLevel(FrontAvatarHelper.FT_LF_BICEPT, Level, False)
	
	SessFrontAvatar.ForceInvalidate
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
		UpdateFrontAvatar(VidPlayer.Position / VidPlayer.Duration)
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