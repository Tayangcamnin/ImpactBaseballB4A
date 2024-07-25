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
	Private ViewSessionAvitarPanel As Panel 'ignore
	Private SessToView As Session
	
	Private MenuHelper As PageMenuHelper
	Private VidPlayer As SimpleExoPlayer
	Private ViewSessionSimpleExoPlayerView As SimpleExoPlayerView 'ignore
	Private ViewSessionVideoControlsPanel As Panel 'ignore
	Private ViewSessionVideoB4XSeekBar As B4XSeekBar 'ignore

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
	ViewSessionAvitarPanel.Width = 100%x - (AppConsts.DEFAULT_CONTROL_SPACING * 2)
	
	' Camera panel
	ViewSessionCameraPanel.Height = (Root.Height / 2.0) - (ViewSessionStatusPanel.Height/2.0) - (AppConsts.DEFAULT_CONTROL_SPACING*3)
	
	' Status panel position
	ViewSessionStatusPanel.Top = ViewSessionCameraPanel.Top + ViewSessionCameraPanel.Height + 10dip
	ViewSessionStatusPanel.Left = AppConsts.DEFAULT_CONTROL_SPACING
	
	'Avitar panel position
	ViewSessionAvitarPanel.Height = ViewSessionCameraPanel.Height
	ViewSessionAvitarPanel.Top = ViewSessionStatusPanel.Top + ViewSessionStatusPanel.Height + 10dip
	ViewSessionAvitarPanel.Left = AppConsts.DEFAULT_CONTROL_SPACING
	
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
	ViewSessionAvitarPanel.Background = AviPanelDraw

	' Setup menu helper for this page
	MenuHelper.Initialize(Me)
	MenuHelper.SetItems(MenuHelper.MENU_HOME_AND_ABOUT_ARR)
	
	'VidPlayer.Initialize("Player")
	'VidPlayer.Prepare(VidPlayer.CreateFileSource(File.DirAssets, "test_vid.mp4"))
	'ViewSessionSimpleExoPlayerView.UseController = False

	ViewSessionSimpleExoPlayerView.Width = 100%x
	ViewSessionSimpleExoPlayerView.Height = 122%y  'NPS TODO compute this value need to be big enough so the width fills screen
	
	ViewSessionSimpleExoPlayerView.Top = 0
	ViewSessionSimpleExoPlayerView.Left = (100%x / 2) - (ViewSessionSimpleExoPlayerView.Width/2)
	'ViewSessionSimpleExoPlayerView.Player = VidPlayer
	
	ViewSessionVideoB4XSeekBar.Color1 = Colors.LightGray
	ViewSessionVideoB4XSeekBar.Color2 = Colors.Gray
	ViewSessionVideoB4XSeekBar.MinValue = 0
	ViewSessionVideoB4XSeekBar.MaxValue = 100
	ViewSessionVideoB4XSeekBar.Value = 0
	ViewSessionVideoB4XSeekBar.Update
	
End Sub

'You can see the list of page related events in the B4XPagesManager object. The event name is B4XPage.

Sub b4xpage_MenuClick(Tag As String)
	MenuHelper.HandleClick(Tag)
End Sub

Private Sub B4XPage_Appear
	RestartVideoPlayer
End Sub

Private Sub B4XPage_Disappear
	ForceStopVideoPlayer
End Sub

Private Sub ViewSessionAvitarPanel_Click
	If (VidPlayer.IsPlaying) Then
		VidPlayer.Pause
	Else
		If (VidPlayer.Position >= VidPlayer.Duration) Then
			ResetVideoPlayer			
		End If
		VidPlayer.Play
	End If
	ViewSessionSimpleExoPlayerView.BringToFront
	ViewSessionVideoControlsPanel.BringToFront
End Sub

Private Sub ResetVideoPlayer
	ForceStopVideoPlayer
	RestartVideoPlayer
End Sub

Private Sub ForceStopVideoPlayer
	VidPlayer.Pause
	VidPlayer.Release
End Sub

Private Sub RestartVideoPlayer
	VidPlayer.Initialize("Player")
	Dim VidFullPath As String = Utilities.SessionGetVideoDirFullPath(SessToView)
	VidPlayer.Prepare(VidPlayer.CreateFileSource(VidFullPath, SessToView.GetVideoFileName))
	ViewSessionSimpleExoPlayerView.Player = VidPlayer
	VidPlayer.Position = 0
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