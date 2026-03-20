B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=12.8
@EndOfDesignText@
Sub Class_Globals
	Private Root As B4XView 'ignore
	Private xui As XUI 'ignore
	
	' When the user touches the camera view we use the last Y position to determine if
	' we need to drag the video player up or down.
	Private CamViewLastY As Int = 0
	Private CamViewDownX As Int = 0
	Private ExoPlayerDownLeft As Int = 0
	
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
	Private SessBackAvatar As BackAvatar
	
	Private ShowAvatarMaxValues As Boolean = False
'	Private Const SCORE_SCALE_BASE_FILE_NAME As String = "score_scale.png"
'	Private CurScoreScaleVariant As Int = 4
'	Private Const SCORE_SCALE_VARIANT_FIRST As Int = 0
'	Private Const SCORE_SCALE_VARIANT_LAST As Int = 4
	
	
	
	
	''''''''''''''' Developer mode stuff below here
	Private Const VIEW_SESSION_MENU_TEST_AVATARS As String = "Test Avatars"
	Private Const VIEW_SESSION_MENU_AVATARS_VERY_LOW As String = 	"Set Avatars Very Low"
	Private Const VIEW_SESSION_MENU_AVATARS_LOW As String = 		"Set Avatars Low"
	Private Const VIEW_SESSION_MENU_AVATARS_MED As String = 		"Set Avatars Med"
	Private Const VIEW_SESSION_MENU_AVATARS_HIGH As String = 		"Set Avatars High"
	Private Const VIEW_SESSION_MENU_AVATARS_NONE As String = 		"Clear Avatars"
	Private Const VIEW_SESSION_MENU_EXPORT_SESSION As String = 		"Export Full Session"
	Private Const VIEW_SESSION_MENU_EXPORT_TOP_DATA As String = 	"Export Top Sensor Data"
	Private Const VIEW_SESSION_MENU_EXPORT_BOTTOM_DATA As String = 	"Export Bottom Sensor Data"
	Private Const VIEW_SESSION_MENU_RENAME_SESSION As String = 		"Rename Session"
	Private Const VIEW_SESSION_MENU_DELETE_SESSION As String = 		"Delete Session"
	Private Const VIEW_SESSION_MENU_TOGGLE_TRANS As String =        "Toggle Transparency"
	Private Const VIEW_SESSION_MENU_SET_TRANS_STATUS_ONLY As String =   "Set Transparent Status Bar Only"
	Private Const VIEW_SESSION_MENU_SET_ALL_TRANS As String =           "Set Transparent All "
	Private Const VIEW_SESSION_MENU_FORCE_PITCHING As String =          "Force Session to Pitching"
	Private Const VIEW_SESSION_MENU_FORCE_HITTING As String =           "Force Session to Hitting"
	
	
	
	
	Private VIEW_SESIONS_DEV_MENU_OPTIONS() As String' = Array As String(MenuHelper.MENU_BAR_HOME, VIEW_SESSION_MENU_RENAME_SESSION, VIEW_SESSION_MENU_DELETE_SESSION, MenuHelper.MENU_ABOUT, VIEW_SESSION_MENU_TEST_AVATARS, _
	                                                                           'VIEW_SESSION_MENU_AVATARS_VERY_LOW, VIEW_SESSION_MENU_AVATARS_LOW, _
																			   'VIEW_SESSION_MENU_AVATARS_MED, VIEW_SESSION_MENU_AVATARS_HIGH, _
																			   'VIEW_SESSION_MENU_AVATARS_NONE)
	Private VIEW_SESIONS_REGULAR_MENU_OPTIONS() As String' = Array As String(MenuHelper.MENU_BAR_HOME, VIEW_SESSION_MENU_RENAME_SESSION, VIEW_SESSION_MENU_DELETE_SESSION, MenuHelper.MENU_ABOUT)

	''''''''''''' End developer mode stuff
	
	Private Const TO_HEAT_MAP_MAX_INSTRUCTIONS As String = "Tap & hold for max"
	Private Const TO_HEAT_MAP_VIDEO_SYNC_INSTRUCTIONS As String = "Tap for video sync"
	
	
	Private Const SCORE_BADAGE_DEFAULT_WIDTH As Int = 115dip
	
	'Private Const FontAwesomeHeart As String = ""
	Private ViewSessionHeartRateLabel As Label 'ignore
	Private ViewSessionRespitoryRateLabel As Label 'ignore
	
	Private ViewSessionHeartB4XImageView As B4XImageView 'ignore
	Private ViewSessionLungB4XImageView As B4XImageView 'ignore
	Private HeatMapLabel As Label 'ignore
	Private TapAndHoldLabel As Label 'ignore
	Private ViewSessionShortForwardLabel As Label 'ignore
	Private ViewSessionShortBackLabel As Label 'ignore
	
	' number of ticks to step forward or back for the short forward and short back label clicks
	Private STEP_TICKS As Long
	Private TopSampleList As List = Null
	Private BottomSampleList As List = Null
	
	Private ViewSessionLogoB4XImageView As B4XImageView 'ignore
	
	Private CameraPanel2 As Panel 'ignore
	
	
	Private ScoreBadgeLastX As Int = 0
	Private ScoreBadgeDownX As Int = 0
	Private ScoreBadgeDownTick As Long
	Private ScoreBadgeMovementDone As Boolean = False
	Private ScorePanel As Panel 'ignore
	Private ScoreUi As ScoreVis 
	'Private TextEngine As BCTextEngine
	Private ScoreBackB4XImageView As B4XImageView 'ignore
	
	Private SessScore As Int = 0
	
	Private ViewSessionScoreScalePanel As Panel 'ignore
	Dim ScoreScaleVariantToBitmapMap As Map
	
	' an indicator that lines up with the score within the scorescale panel
	Private ScoreIndicatorPanel As Panel 'ignore  
	
	Private ViewSessionSegmentedTab As ASSegmentedTab
	Private ViewSessionVideoContentPanel As Panel 'ignore
	Private ViewSessionHeatMapsContentPanel As Panel 'ignore
	
	Private ViewSessionHeatMapsFilterSegmentedTab As ASSegmentedTab 'ignore
	Private ViewSessionHeatMapsTabStrip As TabStrip
	Private ViewSessionHeatMapsFrontIndicatorPanel As Panel 'ignore
	Private ViewSessionHeatMapsBackIndicatorPanel As Panel 'ignore
	Private HeatMapFrontImagePanel As Panel 'ignore
	Private HeatMapBackImagePanel As Panel 'ignore
	
	Private ViewSessionHeatMapsSelectedMusclePanel As Panel 'ignore
	
	Private ViewSessionHeatMapsMuscleNameLabel As Label 'ignore
	Private ViewSessionHeatMapsMuscleIconImageView As B4XImageView 'ignore
	Private ViewSessionHeatMapsMuscleActivationValueLabel As Label 'ignore
	Private ViewSessionHeatMapsMuscleActivationLabel As Label 'ignore
	Private ViewSessionHeatMapsImpactScoreImageView As B4XImageView 'ignore
	Private ViewSessionHeatMapsImpactScoreValueLabel As Label 'ignore
	Private ViewSessionHeatMapsImpactScoreLabel As Label 'ignore
	Private ViewSessionHeatMapsHeartRateImageView As B4XImageView 'ignore
	Private ViewSessionHeatMapsHeartRateValueLabel As Label 'ignore
	Private ViewSessionHeatMapsHeartRateLabel As Label 'ignore
	Private ViewSessionHeatMapsBreathingRateImageView As B4XImageView 'ignore
	Private ViewSessionHeatMapsBreathingRateValueLabel As Label 'ignore
	Private ViewSessionHeatMapsBreathingRateLabel As Label 'ignore
	Private ViewSessionScrollView As B4XView 'ignore
	
End Sub

'You can add more parameters here.
Public Sub Initialize As Object
	ScoreScaleVariantToBitmapMap.Initialize
	Return Me
End Sub

'This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1

	Dim FramesPerSecond As Double = 24.0 ' just a guess at fps
	Dim TicksPerFrame As Double = DateTime.TicksPerSecond / FramesPerSecond
	STEP_TICKS = Round(TicksPerFrame)


	'load the layout to Root
	Root.LoadLayout(PageConsts.VIEW_SESSION_LAYOUT_NAME)
	
	ViewSessionShortForwardLabel.Text = "" 'font awesome step forward
	ViewSessionShortBackLabel.Text = ""    'font awesome step backward
	
	' Set the page background color
	Root.Color = AppConsts.DEFAULT_PAGE_BG_RGB
	'B4XPages.SetTitle(Me, PageConsts.VIEW_SESSION_PAGE_TITLE)
	SetTitleForSessToView
	
	Dim MainPanelWidth As Int = Root.Width -(ViewSessionCameraPanel.Left*2)
	ViewSessionCameraPanel.Width = MainPanelWidth
	ViewSessionStatusPanel.Width = 100%x - (AppConsts.DEFAULT_CONTROL_SPACING * 2)
	ViewSessionAvatarPanel.Width = 100%x - (AppConsts.DEFAULT_CONTROL_SPACING * 2)
	
	' Camera panel
	ViewSessionCameraPanel.Height = (Root.Height / 2.0) - (ViewSessionStatusPanel.Height/2.0) - (AppConsts.DEFAULT_CONTROL_SPACING*5) - (ViewSessionSegmentedTab.mBase.Height/2.0)
	
	
	' camera panel 2
	CameraPanel2.Width = ViewSessionCameraPanel.Width
	CameraPanel2.Height = ViewSessionCameraPanel.Height - ViewSessionVideoControlsPanel.Height
	CameraPanel2.Top = ViewSessionCameraPanel.Top
	CameraPanel2.Left = ViewSessionCameraPanel.Left
	CameraPanel2.BringToFront
	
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
	VIEW_SESIONS_DEV_MENU_OPTIONS = Array As String(MenuHelper.MENU_BAR_HOME, VIEW_SESSION_MENU_EXPORT_SESSION, VIEW_SESSION_MENU_EXPORT_TOP_DATA, VIEW_SESSION_MENU_EXPORT_BOTTOM_DATA, _
																			  VIEW_SESSION_MENU_RENAME_SESSION, VIEW_SESSION_MENU_DELETE_SESSION, _
	                                                                          MenuHelper.MENU_ABOUT, VIEW_SESSION_MENU_TEST_AVATARS, _
	                                                                          VIEW_SESSION_MENU_AVATARS_VERY_LOW, VIEW_SESSION_MENU_AVATARS_LOW, _
																			  VIEW_SESSION_MENU_AVATARS_MED, VIEW_SESSION_MENU_AVATARS_HIGH, _
																			  VIEW_SESSION_MENU_AVATARS_NONE)
	VIEW_SESIONS_REGULAR_MENU_OPTIONS = Array As String(MenuHelper.MENU_BAR_HOME, VIEW_SESSION_MENU_EXPORT_SESSION, VIEW_SESSION_MENU_EXPORT_TOP_DATA, VIEW_SESSION_MENU_EXPORT_BOTTOM_DATA, VIEW_SESSION_MENU_RENAME_SESSION, _
	                                                    VIEW_SESSION_MENU_DELETE_SESSION, MenuHelper.MENU_ABOUT)

	If (AppVars.SettingsGetDevMode) Then
		MenuHelper.SetItems(VIEW_SESIONS_DEV_MENU_OPTIONS)
	Else
		MenuHelper.SetItems(VIEW_SESIONS_REGULAR_MENU_OPTIONS)
	End If
	
	ViewSessionSimpleExoPlayerView.Width = 100%x
	ViewSessionSimpleExoPlayerView.Height = 122%y  'NPS TODO compute this value need to be big enough so the width fills screen
	
	ViewSessionSimpleExoPlayerView.Top = AppVars.SettingsGetLastVideoPlayerTop
	ViewSessionSimpleExoPlayerView.Left = (100%x / 2) - (ViewSessionSimpleExoPlayerView.Width/2)

	' Center the video controls panel and place at bottom of video view	
	ViewSessionVideoControlsPanel.Left = ViewSessionSimpleExoPlayerView.Left  ' ViewSessionSimpleExoPlayerView.Left + 6 ' 3
	ViewSessionVideoControlsPanel.Width = ViewSessionSimpleExoPlayerView.Width ' - 12  ' 6
	ViewSessionVideoControlsPanel.Height = ViewSessionSimpleExoPlayerView.Height * 0.05
	ViewSessionVideoControlsPanel.Top = ViewSessionStatusPanel.Top - ViewSessionVideoControlsPanel.Height - AppConsts.DEFAULT_CONTROL_SPACING
	
	ViewSessionSimpleExoPlayerView.UseController = False
	
	
	' Resize and center the seekbar scrubber within the video controls panel
	ViewSessionVideoB4XSeekBar.Base_Resize(ViewSessionVideoControlsPanel.Width - (2*AppConsts.DEFAULT_CONTROL_SPACING), 0.5 * ViewSessionVideoControlsPanel.Height) '20)
	ViewSessionVideoB4XSeekBar.mBase.Left = AppConsts.DEFAULT_CONTROL_SPACING
	ViewSessionVideoB4XSeekBar.mBase.Top = 0
	
'	Log("Radius 1 is: " & ViewSessionVideoB4XSeekBar.Radius1)
'	Log("Radius 2 is: " & ViewSessionVideoB4XSeekBar.Radius2)
'	Log("Size 1 is: " & ViewSessionVideoB4XSeekBar.Size1)
'	Log("Size 2 is: " & ViewSessionVideoB4XSeekBar.Size2)
	ViewSessionVideoB4XSeekBar.Radius1 = 20
	''ViewSessionVideoB4XSeekBar.Radius2 = 90
	ViewSessionVideoB4XSeekBar.Size1 = 9
	ViewSessionVideoB4XSeekBar.Size2 = 9

	
	
	
	' Center pause/play button in middle of video controls panel
	ViewSessionPlayPauseLabel.Left = (ViewSessionVideoControlsPanel.Width / 2) - (ViewSessionPlayPauseLabel.Width/2)
	ViewSessionPlayPauseLabel.Top = ViewSessionVideoControlsPanel.Height - ViewSessionPlayPauseLabel.Height
	
	ViewSessionShortBackLabel.Left = ViewSessionPlayPauseLabel.Left - (ViewSessionPlayPauseLabel.Width*2)
	ViewSessionShortBackLabel.Top = ViewSessionVideoControlsPanel.Height - ViewSessionShortBackLabel.Height
	
	ViewSessionShortForwardLabel.Left = ViewSessionPlayPauseLabel.Left + (ViewSessionPlayPauseLabel.Width*2)
	ViewSessionShortForwardLabel.Top = ViewSessionVideoControlsPanel.Height - ViewSessionShortForwardLabel.Height

	
	' Set the colors Range and current value for the seekbar scrubber	
	ViewSessionVideoB4XSeekBar.Color1 = Colors.LightGray ' left of current position indicator (already played area)
	ViewSessionVideoB4XSeekBar.Color2 = Colors.Gray      ' Right of the current position (yet to be played portion)
	ViewSessionVideoB4XSeekBar.MinValue = 0	             ' 0 to 100 values
	ViewSessionVideoB4XSeekBar.MaxValue = 100            ' 0 to 100 values
	ViewSessionVideoB4XSeekBar.Value = 0                 ' start at 0 value
	ViewSessionVideoB4XSeekBar.Update
	

	SetupFrontAvatarPanel
	SetupBackAvatarPanel
	
	SessFrontAvatar.Initialize(ViewSessionFrontAvatarPanel)
	SessFrontAvatar.LoadBitmapsAutoScale
	SessFrontAvatar.DrawWholeAvatar(True)
	
	SessBackAvatar.Initialize(ViewSessionBackAvatarPanel)
	SessBackAvatar.LoadBitmapsAutoScale
	SessBackAvatar.DrawWholeAvatar(True)
	
	UpdateSeekbarTimer.Initialize("UpdateSeekbar", 50)
	SetShowAvatarMaxValues(False)

	SetupItemsInStatusPanel
	
	HeatMapLabel.Top = ViewSessionAvatarPanel.Top
	UiHelper.HorizCenterInParent(HeatMapLabel)
	
	TapAndHoldLabel.Top = HeatMapLabel.Top + HeatMapLabel.Height
	UiHelper.HorizCenterInParent(TapAndHoldLabel)
	SetTapAndHoldLabel
	
	' the company logo in the video playback area
	Dim imgViewWidth As Int = 100%x * 0.2 
	Dim imgViewHeight As Int = ViewSessionLogoB4XImageView.mBase.Height
	ViewSessionLogoB4XImageView.Bitmap = xui.LoadBitmapResize(File.DirAssets, AppConsts.ASSETS_COMPANY_NAME_LOGO_BLACK_FILENAME, imgViewWidth, imgViewHeight, True)
	

	' setup the scale for the score	
	ViewSessionScoreScalePanel.Height = ViewSessionAvatarPanel.Height - HeatMapLabel.Height - TapAndHoldLabel.Height - (AppConsts.DEFAULT_CONTROL_SPACING*2)
	
	'UiHelper.HorizCenterAndSetWidthInParent(ViewSessionScoreScalePanel, 0.15 * ViewSessionFrontAvatarPanel.Width)
	ViewSessionScoreScalePanel.Width = 0.08 * ViewSessionFrontAvatarPanel.Width
	ViewSessionScoreScalePanel.Left = ViewSessionFrontAvatarPanel.Left + ViewSessionFrontAvatarPanel.Width - ViewSessionScoreScalePanel.Width
	
	ViewSessionScoreScalePanel.Top = TapAndHoldLabel.Top + TapAndHoldLabel.Height + AppConsts.DEFAULT_CONTROL_SPACING

	'ScoreIndicatorPanel.Width = Round(0.4 * ViewSessionScoreScalePanel.Width)
	
	Dim IndicatorBitmap As B4XBitmap
	IndicatorBitmap = xui.LoadBitmapResize(ScoreVisHelper.GetScoreVisSubDir, "score_scale_indicator.png", ScoreIndicatorPanel.Width, ScoreIndicatorPanel.Height, True)
	UiHelper.HorizCenterAndSetWidthInParent(ScoreIndicatorPanel, 0.5 * ViewSessionScoreScalePanel.Width)
	ScoreIndicatorPanel.Height = ScoreIndicatorPanel.Width
	ScoreIndicatorPanel.SetBackgroundImage(IndicatorBitmap)
	ScoreIndicatorPanel.Visible = False

	SetScoreScaleBackground
	
	ScorePanel.Width = SCORE_BADAGE_DEFAULT_WIDTH * AppVars.GetWidthFactorPages
	ScorePanel.Height = ScorePanel.Width
	
	UiHelper.HorizCenterInParent(ScorePanel)
	ScoreUi.Initialize(ScorePanel)
	UiHelper.VertPositionViewInRange(ScorePanel, 0.5, ViewSessionScoreScalePanel.Top, ViewSessionScoreScalePanel.Top + ViewSessionScoreScalePanel.Height, False)

	ScorePanel.BringToFront
	
	ViewSessionSegmentedTab.ItemTextProperties.TextColor = Colors.Black
	ViewSessionSegmentedTab.AddTab("Video",Null)
	ViewSessionSegmentedTab.AddTab("Heat Maps",Null)
	ViewSessionSegmentedTab.SelectionColor = Colors.White
	ViewSessionSegmentedTab.BackgroundColor = Colors.Gray
	ViewSessionSegmentedTab.mBase.BringToFront
	
	
	ViewSessionHeatMapsFilterSegmentedTab.BackgroundColor = AppConsts.MUSCLE_LEVEL_ARGB_ARR(1)
	ViewSessionHeatMapsFilterSegmentedTab.ItemTextProperties.TextFont = xui.CreateDefaultBoldFont(UiHelper.ScaleText(10))
	ViewSessionHeatMapsFilterSegmentedTab.AddTab("PEAK", Null)
	ViewSessionHeatMapsFilterSegmentedTab.AddTab("HIGH", Null)
	ViewSessionHeatMapsFilterSegmentedTab.AddTab("MODERATE", Null)
	ViewSessionHeatMapsFilterSegmentedTab.AddTab("LOW", Null)

	For tabIndex = 0 To ViewSessionHeatMapsFilterSegmentedTab.BackgroundPanel.NumberOfViews - 1
		Dim tabBackgroundPanel As B4XView = ViewSessionHeatMapsFilterSegmentedTab.BackgroundPanel.GetView(tabIndex)
		
		' Muscle levels are 4 → 1 corresponding to tabIndex 0 → 3
		Dim MuscleLevel As Int = 4 - tabIndex
		
		' Ensure MuscleLevel is within valid bounds
		If MuscleLevel >= 1 And MuscleLevel <= 4 Then
			tabBackgroundPanel.Color = AppConsts.MUSCLE_LEVEL_ARGB_ARR(MuscleLevel)
		End If
	Next
	
	ViewSessionHeatMapsTabStrip.LoadLayout("HeatMapFrontLayout", "")
	ViewSessionHeatMapsTabStrip.LoadLayout("HeatMapBackLayout", "")

	SetupSelectedMuscleView
	
	Dim TempScrollView As ScrollView = ViewSessionScrollView
	ViewSessionHeatMapsContentPanel.RemoveView
	TempScrollView.Panel.AddView(ViewSessionHeatMapsContentPanel, 0, 0, ViewSessionScrollView.Width, 120%y)
	ViewSessionScrollView.ScrollViewContentHeight = ViewSessionHeatMapsContentPanel.Height
End Sub

Private Sub SetupSelectedMuscleView
	Dim ViewSessionHeatMapsSelectedMusclePanelView As B4XView = ViewSessionHeatMapsSelectedMusclePanel
	ViewSessionHeatMapsSelectedMusclePanelView.SetColorAndBorder(Colors.Black, 0, Colors.Transparent, 16dip)
	ViewSessionHeatMapsSelectedMusclePanelView.Visible = False
	
	ViewSessionHeatMapsMuscleIconImageView.Load(File.DirAssets, "muscle_activation.png")
	ViewSessionHeatMapsImpactScoreImageView.Load(File.DirAssets, "impact_score.png")
	ViewSessionHeatMapsHeartRateImageView.Load(File.DirAssets, "heart_rate.png")
	ViewSessionHeatMapsBreathingRateImageView.Load(File.DirAssets, "breathing_rate.png")
	
	ViewSessionHeatMapsMuscleNameLabel.TextSize = UiHelper.ScaleText(21)
	ViewSessionHeatMapsMuscleActivationValueLabel.TextSize = UiHelper.ScaleText(14)
	ViewSessionHeatMapsMuscleActivationLabel.TextSize = UiHelper.ScaleText(14)
	ViewSessionHeatMapsImpactScoreValueLabel.TextSize = UiHelper.ScaleText(14)
	ViewSessionHeatMapsImpactScoreLabel.TextSize = UiHelper.ScaleText(14)
	ViewSessionHeatMapsHeartRateValueLabel.TextSize = UiHelper.ScaleText(14)
	ViewSessionHeatMapsHeartRateLabel.TextSize = UiHelper.ScaleText(14)
	ViewSessionHeatMapsBreathingRateValueLabel.TextSize = UiHelper.ScaleText(14)
	ViewSessionHeatMapsBreathingRateLabel.TextSize = UiHelper.ScaleText(14)
	
End Sub

' Create and display the Front HeatMap image grid.
' Images are loaded from the FrontHeatMap pack directory and arranged in a 4x3 grid.
' Each image represents a muscle group and the border color indicates the muscle activity level.
Private Sub SetupHeatMapFrontImages
    
	HeatMapFrontImagePanel.RemoveAllViews
    
	Dim BITMAP_DIR_PATH As String = File.Combine(File.DirInternal, FrontAvatarHelper.GetFrontHeatMapSubDir)
    
	Dim spacing As Int = UiHelper.ScaleLengthByScreen(10dip)
	Dim borderWidth As Int = UiHelper.ScaleLengthByScreen(8dip)

	Dim panelWidth As Int = HeatMapFrontImagePanel.Width
    
	Dim FrontMuscleIdMatrix() As Object = Array( _
        Array As Int(FrontAvatarHelper.FT_RT_DELT, FrontAvatarHelper.FT_RT_PECK, FrontAvatarHelper.FT_LF_PECK, FrontAvatarHelper.FT_LF_DELT), _
        Array As Int(FrontAvatarHelper.FT_RT_BICEPT, FrontAvatarHelper.FT_RT_UP_AB, FrontAvatarHelper.FT_LF_UP_AB, FrontAvatarHelper.FT_LF_BICEPT), _
        Array As Int(FrontAvatarHelper.FT_RT_FOREARM, FrontAvatarHelper.FT_RT_LOW_AB, FrontAvatarHelper.FT_LF_LOW_AB, FrontAvatarHelper.FT_LF_FOREARM), _
        Array As Int(FrontAvatarHelper.FT_RT_THIGH, FrontAvatarHelper.FT_LF_THIGH), _
        Array As Int(FrontAvatarHelper.FT_RT_TIB, FrontAvatarHelper.FT_LF_TIB) _
    )
    
	Dim FrontMuscleImgMatrix() As Object = Array( _
        Array As String(FrontAvatarHelper.IMG_FT_RT_DELT, FrontAvatarHelper.IMG_FT_RT_PECK, FrontAvatarHelper.IMG_FT_LF_PECK, FrontAvatarHelper.IMG_FT_LF_DELT), _
        Array As String(FrontAvatarHelper.IMG_FT_RT_BICEPT, FrontAvatarHelper.IMG_FT_RT_UP_AB, FrontAvatarHelper.IMG_FT_LF_UP_AB, FrontAvatarHelper.IMG_FT_LF_BICEPT), _
        Array As String(FrontAvatarHelper.IMG_FT_RT_FOREARM, FrontAvatarHelper.IMG_FT_RT_LOW_AB, FrontAvatarHelper.IMG_FT_LF_LOW_AB, FrontAvatarHelper.IMG_FT_LF_FOREARM), _
        Array As String(FrontAvatarHelper.IMG_FT_RT_THIGH, FrontAvatarHelper.IMG_FT_LF_THIGH), _
        Array As String(FrontAvatarHelper.IMG_FT_RT_TIB, FrontAvatarHelper.IMG_FT_LF_TIB) _
    )
    
	Dim rows As Int = FrontMuscleImgMatrix.Length
    
	' item size cố định dựa trên 4 columns max
	Dim maxColumns As Int = 4
	Dim totalSpacing As Int = spacing * (maxColumns + 1)
	Dim itemSize As Int = (panelWidth - totalSpacing) / maxColumns
    
	For row = 0 To rows - 1
        
		Dim rowList() As String = FrontMuscleImgMatrix(row)
		Dim rowIdList() As Int = FrontMuscleIdMatrix(row)
		Dim columns As Int = rowList.Length
        
		' width của row hiện tại
		Dim rowWidth As Int = columns * itemSize + (columns - 1) * spacing
        
		' căn giữa
		Dim startX As Int = (panelWidth - rowWidth) / 2
        
		For col = 0 To columns - 1
            
			Dim imgViewContent As B4XView = xui.CreatePanel("imgViewContent")
            
			Dim imgView As B4XImageView = XUIViewsUtils.CreateB4XImageView
			imgView.ResizeMode = "FILL_NO_DISTORTIONS"
            
			Dim left As Int = startX + col * (itemSize + spacing)
			Dim top As Int = spacing + row * (itemSize + spacing)

			HeatMapFrontImagePanel.AddView(imgViewContent, left, top, itemSize, itemSize)
            
			imgViewContent.AddView(imgView.mBase, borderWidth, borderWidth, itemSize - borderWidth * 2, itemSize - borderWidth * 2)
            
			imgView.Load(BITMAP_DIR_PATH, rowList(col) & ".png")
            
			Dim MuscleId As Int = rowIdList(col)
			Dim colorLevel As Int = SessFrontAvatar.GetMuscleLevel(MuscleId)
            
			Dim invalidLevel As Boolean = colorLevel == 0
			Dim borderColor As Int = SessionHelper.MuscleLevelToARGB(colorLevel, AppConsts.MUSCLE_LEVEL_NONE)
			
			If invalidLevel Then
				imgView.mBase.Alpha = 0.5
				borderColor = Colors.Transparent
			End If
            
			imgView.RoundedImage = True
            
			imgViewContent.SetColorAndBorder(Colors.Transparent, borderWidth, borderColor, itemSize / 2)
            
			imgViewContent.Tag = MuscleId
			imgViewContent.Enabled = Not(invalidLevel)
            
		Next
        
	Next
    
End Sub

' Create and display the Back HeatMap image grid.
' Images are loaded from the BackHeatMap pack directory.
' The first row shows 4 upper-body muscles, while the remaining rows show 2 centered lower-body muscles.
' Each image represents a muscle group and the border color indicates the muscle activity level.
Private Sub SetupHeatMapBackImages
    
	HeatMapBackImagePanel.RemoveAllViews
    
	Dim BITMAP_DIR_PATH As String = File.Combine(File.DirInternal, BackAvatarHelper.GetBackHeatMapSubDir)
    
	Dim spacing As Int = UiHelper.ScaleLengthByScreen(10dip)
	Dim borderWidth As Int = UiHelper.ScaleLengthByScreen(8dip)
    
	Dim panelWidth As Int = HeatMapBackImagePanel.Width
    
	Dim BackMuscleIdMatrix() As Object = Array( _
        Array As Int(BackAvatarHelper.BK_LF_TRICEPT, BackAvatarHelper.BK_LF_TRAP, BackAvatarHelper.BK_RT_TRAP, BackAvatarHelper.BK_RT_TRICEPT), _
        Array As Int(BackAvatarHelper.BK_LF_GLUTE, BackAvatarHelper.BK_RT_GLUTE), _
        Array As Int(BackAvatarHelper.BK_LF_THIGH, BackAvatarHelper.BK_RT_THIGH), _
        Array As Int(BackAvatarHelper.BK_LF_CALF, BackAvatarHelper.BK_RT_CALF) _
    )
    
	Dim BackMuscleImgMatrix() As Object = Array( _
        Array As String(BackAvatarHelper.IMG_BK_LF_TRICEPT, BackAvatarHelper.IMG_BK_LF_TRAP, BackAvatarHelper.IMG_BK_RT_TRAP, BackAvatarHelper.IMG_BK_RT_TRICEPT), _
        Array As String(BackAvatarHelper.IMG_BK_LF_GLUTE, BackAvatarHelper.IMG_BK_RT_GLUTE), _
        Array As String(BackAvatarHelper.IMG_BK_LF_THIGH, BackAvatarHelper.IMG_BK_RT_THIGH), _
        Array As String(BackAvatarHelper.IMG_BK_LF_CALF, BackAvatarHelper.IMG_BK_RT_CALF) _
    )

	Dim rows As Int = BackMuscleImgMatrix.Length
    
	' Item size cố định theo max columns
	Dim maxColumns As Int = 4
	Dim totalSpacing As Int = spacing * (maxColumns + 1)
	Dim itemSize As Int = (panelWidth - totalSpacing) / maxColumns
    
	For row = 0 To rows - 1
        
		Dim rowIdList() As Int = BackMuscleIdMatrix(row)
		Dim rowList() As String = BackMuscleImgMatrix(row)
		Dim columns As Int = rowList.Length
        
		' Tính width của row
		Dim rowWidth As Int = columns * itemSize + (columns - 1) * spacing
        
		' Center row
		Dim startX As Int = (panelWidth - rowWidth) / 2
        
		For col = 0 To columns - 1
            
			Dim imgViewContent As B4XView = xui.CreatePanel("imgViewContent")
            
			Dim imgView As B4XImageView = XUIViewsUtils.CreateB4XImageView
			imgView.ResizeMode = "FILL_NO_DISTORTIONS"
            
			Dim left As Int = startX + col * (itemSize + spacing)
			Dim top As Int = spacing + row * (itemSize + spacing)
            
			HeatMapBackImagePanel.AddView(imgViewContent, left, top, itemSize, itemSize)
            
			imgViewContent.AddView(imgView.mBase, borderWidth, borderWidth, itemSize - borderWidth * 2, itemSize - borderWidth * 2)

			imgView.Load(BITMAP_DIR_PATH, rowList(col) & ".png")
            
			Dim MuscleId As Int = rowIdList(col)
			Dim colorLevel As Int = SessBackAvatar.GetMuscleLevel(MuscleId)
            
			Dim invalidLevel As Boolean = colorLevel == 0
			Dim borderColor As Int = SessionHelper.MuscleLevelToARGB(colorLevel, AppConsts.MUSCLE_LEVEL_NONE)
			
			If invalidLevel Then
				imgView.mBase.Alpha = 0.5
				borderColor = Colors.Transparent
			End If
			
			imgView.RoundedImage = True
            
			imgViewContent.SetColorAndBorder(Colors.Transparent, borderWidth, borderColor, itemSize / 2)
            
			imgViewContent.Tag = SessionHelper.SESSION_TOP_NUM_SENSORS + MuscleId
            
			imgViewContent.Enabled = Not(invalidLevel)
            
		Next
        
	Next
    
End Sub

'------------------------------
' Handle Muscle Image Click Event
' Input:
'   Sender - The clicked image view (B4XView)
'            Tag property must contain MuscleId (Int)
' Description:
'   Retrieves muscle data based on the clicked image,
'   then updates the UI to display muscle name and activation level.
'------------------------------
Private Sub imgViewContent_Click
	Dim p As B4XView = Sender
	Dim MuscleId As Int = p.Tag
	Dim MuscleData As Map = SessionHelper.GetMuscleInfoFromAvatarMuscleId(MuscleId, SessToView)
	
	ViewSessionHeatMapsSelectedMusclePanel.Visible = True
	ViewSessionHeatMapsMuscleNameLabel.Text = MuscleData.Get("MuscleName")
	ViewSessionHeatMapsMuscleActivationValueLabel.Text = MuscleData.Get("MuscleActivation")
End Sub

'------------------------------
' Handle Segmented Tab Change
' Input:
'   index - Selected tab index (Int)
'           0 = Video tab
'           1 = Heatmap tab
' Description:
'   Toggles visibility of content panels based on selected tab.
'   - When Heatmap tab is selected:
'       • Updates avatar to max sensor values
'       • Initializes front and back heatmap images
'   - When switching away (and not showing max values):
'       • Resets avatar muscle levels to none
'------------------------------
Private Sub ViewSessionSegmentedTab_TabChanged(index As Int)
	ViewSessionVideoContentPanel.Visible = index == 0
	ViewSessionHeatMapsContentPanel.Visible = index == 1
	
	If (index == 1) Then
		SetAvatarAndStatusToMaxSensorValues
		SetupHeatMapFrontImages
		SetupHeatMapBackImages
	Else If (Not(ShowAvatarMaxValues)) Then
		SessFrontAvatar.SetAllMuscleLevels(AppConsts.MUSCLE_LEVEL_NONE, True)
		SessBackAvatar.SetAllMuscleLevels(AppConsts.MUSCLE_LEVEL_NONE, True)
	End If
	
End Sub

'------------------------------
' Handle Heatmap Tab Page Selection
' Input:
'   Position - Selected page index (Int)
'              0 = Front view
'              1 = Back view
' Description:
'   Updates indicator panel colors to reflect the active heatmap view.
'   - Active view → Black
'   - Inactive view → Gray
'------------------------------
Private Sub ViewSessionHeatMapsTabStrip_PageSelected (Position As Int)
	If Position == 0 Then
		ViewSessionHeatMapsFrontIndicatorPanel.Color = Colors.Black
		ViewSessionHeatMapsBackIndicatorPanel.Color = Colors.Gray
	End If
	
	If Position == 1 Then
		ViewSessionHeatMapsFrontIndicatorPanel.Color = Colors.Gray
		ViewSessionHeatMapsBackIndicatorPanel.Color = Colors.Black
	End If
End Sub

Private Sub SetScoreScaleBackground
	Dim CurScoreScaleVariant As Int = AppVars.SettingsGetScoreScaleVariant
	Dim ScaleBitmapToUse As B4XBitmap = ScoreScaleVariantToBitmapMap.Get(CurScoreScaleVariant)
	If (ScaleBitmapToUse == Null Or (Not(ScaleBitmapToUse.IsInitialized))) Then
		Dim ScoreScaleFile As String = GetScoreScaleFileName(CurScoreScaleVariant)
		'ScaleBitmapToUse = xui.LoadBitmapResize(File.DirAssets, ScoreScaleFile, ViewSessionScoreScalePanel.Width, ViewSessionScoreScalePanel.Height, True)
		ScaleBitmapToUse = xui.LoadBitmapResize(ScoreVisHelper.GetScoreVisSubDir, ScoreScaleFile, ViewSessionScoreScalePanel.Width, ViewSessionScoreScalePanel.Height, True)
		ScoreScaleVariantToBitmapMap.Put(CurScoreScaleVariant, ScaleBitmapToUse)
	End If
	
	ViewSessionScoreScalePanel.SetBackgroundImage(ScaleBitmapToUse)
End Sub

Private Sub GetScoreScaleFileName(CurScoreScaleVariant As Int) As String
	Return CurScoreScaleVariant & "_" & AppConsts.SCORE_SCALE_BASE_FILE_NAME
End Sub

Private Sub SetShowAvatarMaxValues(NewVal As Boolean)
	ShowAvatarMaxValues = NewVal
	SetTapAndHoldLabel
End Sub

Private Sub SetTapAndHoldLabel
	If (Not(ShowAvatarMaxValues)) Then
		TapAndHoldLabel.Text = TO_HEAT_MAP_MAX_INSTRUCTIONS
	Else
		TapAndHoldLabel.Text = TO_HEAT_MAP_VIDEO_SYNC_INSTRUCTIONS
	End If
End Sub

Private Sub SetupItemsInStatusPanel
	
	' Setup heart image 
	Dim StatusHeight As Int = ViewSessionStatusPanel.Height
	Dim InsideStatusHeight As Int = StatusHeight - AppConsts.DEFAULT_CONTROL_SPACING * 2
	ViewSessionHeartB4XImageView.mBase.Height = InsideStatusHeight
	ViewSessionHeartB4XImageView.mBase.Width = ViewSessionHeartB4XImageView.mBase.Height
	ViewSessionHeartB4XImageView.mBase.Left = (ViewSessionStatusPanel.Width / 4) - (ViewSessionHeartB4XImageView.mBase.Width / 2)
	UiHelper.VertCenterViewInParent(ViewSessionHeartB4XImageView.mBase)
	ViewSessionHeartB4XImageView.Bitmap = xui.LoadBitmapResize(File.DirAssets, "heart_w_bolt.png", InsideStatusHeight, InsideStatusHeight, True)
	
	' Setup HeartRate label
	ViewSessionHeartRateLabel.Left = ViewSessionHeartB4XImageView.mBase.Left + ViewSessionHeartB4XImageView.mBase.Width + AppConsts.DEFAULT_CONTROL_SPACING
	ViewSessionHeartRateLabel.Height = InsideStatusHeight
	UiHelper.VertCenterViewInParent(ViewSessionHeartRateLabel)
	ViewSessionHeartRateLabel.Text = "75"
	

	' Setup Respitory Rate lung image
	ViewSessionLungB4XImageView.mBase.Height = InsideStatusHeight
	ViewSessionLungB4XImageView.mBase.Width = ViewSessionLungB4XImageView.mBase.Height
	ViewSessionLungB4XImageView.mBase.Left = ((ViewSessionStatusPanel.Width / 4)*3) - (ViewSessionLungB4XImageView.mBase.Width / 2)
	UiHelper.VertCenterViewInParent(ViewSessionLungB4XImageView.mBase)
	ViewSessionLungB4XImageView.Bitmap = xui.LoadBitmapResize(File.DirAssets, "lung.png", InsideStatusHeight, InsideStatusHeight, True)
	
	' Setup Respitory Rate Label
	ViewSessionRespitoryRateLabel.Left = ViewSessionLungB4XImageView.mBase.Left + ViewSessionLungB4XImageView.mBase.Width + AppConsts.DEFAULT_CONTROL_SPACING
	ViewSessionRespitoryRateLabel.Height = InsideStatusHeight
	UiHelper.VertCenterViewInParent(ViewSessionRespitoryRateLabel)
	ViewSessionRespitoryRateLabel.Text = "15"
	
End Sub

' Sets up the front facing avatar panel to correct size
Private Sub SetupFrontAvatarPanel
	Dim TotPanWidth As Int = ViewSessionAvatarPanel.Width / 2
	Dim TotPanHeight As Int = ViewSessionAvatarPanel.Height

	ViewSessionFrontAvatarPanel.Width = TotPanWidth
	ViewSessionFrontAvatarPanel.Height = TotPanHeight
End Sub


' Setup the back facing avatar panel to correct size
Private Sub SetupBackAvatarPanel
	ViewSessionBackAvatarPanel.Width = ViewSessionAvatarPanel.Width / 2
	ViewSessionBackAvatarPanel.Height = ViewSessionAvatarPanel.Height
	ViewSessionBackAvatarPanel.Left = ViewSessionFrontAvatarPanel.Width
End Sub

' menu item was clicked.  Most optiosn are handled in the MenuHelper but
' the developer items that only apply to this page are handled here.
Sub b4xpage_MenuClick(Tag As String)
	If (Not(MenuHelper.HandleClick(Tag))) Then
		If (Tag == VIEW_SESSION_MENU_RENAME_SESSION) Then
			DoRenameSession
			
		Else If (Tag == VIEW_SESSION_MENU_DELETE_SESSION) Then
			DoDeleteSession
			
		Else If (Tag == VIEW_SESSION_MENU_EXPORT_TOP_DATA) Then
			DoExportTop
			
		Else If (Tag == VIEW_SESSION_MENU_EXPORT_BOTTOM_DATA) Then
			DoExportBottom
		
		Else If (Tag == VIEW_SESSION_MENU_EXPORT_SESSION) Then
			DoExportSession
			
		Else If (Tag == VIEW_SESSION_MENU_TEST_AVATARS) Then
			Wait for (TestFrontAvatar) Complete(Unused As String)
			Wait for (TestBackAvatar) Complete(Unused As String)
			
		Else if (Tag == VIEW_SESSION_MENU_AVATARS_VERY_LOW) Then
			SessFrontAvatar.SetAllMuscleLevels(AppConsts.MUSCLE_LEVEL_VERY_LOW, True)
			SessBackAvatar.SetAllMuscleLevels(AppConsts.MUSCLE_LEVEL_VERY_LOW, True)
			
		Else if (Tag == VIEW_SESSION_MENU_AVATARS_LOW) Then
			SessFrontAvatar.SetAllMuscleLevels(AppConsts.MUSCLE_LEVEL_LOW, True)
			SessBackAvatar.SetAllMuscleLevels(AppConsts.MUSCLE_LEVEL_LOW, True)
			
		Else if (Tag == VIEW_SESSION_MENU_AVATARS_MED) Then
			SessFrontAvatar.SetAllMuscleLevels(AppConsts.MUSCLE_LEVEL_MED, True)
			SessBackAvatar.SetAllMuscleLevels(AppConsts.MUSCLE_LEVEL_MED, True)
			
		Else if (Tag == VIEW_SESSION_MENU_AVATARS_HIGH) Then
			SessFrontAvatar.SetAllMuscleLevels(AppConsts.MUSCLE_LEVEL_HIGH, True)
			SessBackAvatar.SetAllMuscleLevels(AppConsts.MUSCLE_LEVEL_HIGH, True)
			
		Else if (Tag == VIEW_SESSION_MENU_AVATARS_NONE) Then
			SessFrontAvatar.SetAllMuscleLevels(AppConsts.MUSCLE_LEVEL_NONE, True)
			SessBackAvatar.SetAllMuscleLevels(AppConsts.MUSCLE_LEVEL_NONE, True)
			
		Else If (Tag == VIEW_SESSION_MENU_SET_ALL_TRANS) Then
			AppVars.SettingsSetViewSessionOnlyStatusTransparent(False)
			SetMenuItems

			If (AppVars.SettingsGetViewSessionTransparent) Then
				GoBottomTrans(False)
			Else
				GoBottomOpaque
			End If
			
		Else If (Tag == VIEW_SESSION_MENU_SET_TRANS_STATUS_ONLY) Then
			AppVars.SettingsSetViewSessionOnlyStatusTransparent(True)
			SetMenuItems
			If (AppVars.SettingsGetViewSessionTransparent) Then
				GoBottomTrans(True)
			Else
				GoBottomOpaque
			End If

		Else If (Tag == VIEW_SESSION_MENU_TOGGLE_TRANS) Then
			Dim OldVal As Boolean = AppVars.SettingsGetViewSessionTransparent
			Dim NewVal As Boolean = Not(OldVal)
			AppVars.SettingsSetViewSessionTransparent(NewVal)
			If (NewVal) Then
				GoBottomTrans(AppVars.SettingsGetViewSessionOnlyStatusTransparent)
			Else
				GoBottomOpaque
			End If
			
		Else If (Tag == VIEW_SESSION_MENU_FORCE_HITTING) Then
			DoForceHitting
			
			
		Else If (Tag == VIEW_SESSION_MENU_FORCE_PITCHING) Then
			DoForcePitching
		End If
	End If
End Sub


Private Sub DoExportTop
	ImpLog.LogInfo("ViewSessionPage, Exporting top sensor data")
	
	Dim IncludeEnhancedSamples As Boolean = False
	
	Dim BaseFileName As String = GetBaseFileName
	SessionHelper.SessionExportTopSensorDataAsCsv(SessToView, FileHelper.GetTempDirPath, BaseFileName, IncludeEnhancedSamples)
	
	Dim FileName As String = SessionHelper.SessionExportGetTopSamplesFileName(BaseFileName)
	
	If (Not(File.Exists(FileHelper.GetTempDirPath, FileName))) Then
		ImpToast.ShowError(Root, "Could not export top sensor data.")
		ImpLog.LogError("ViewSessionPage, DoExportTop - No csv file created here: " & File.Combine(FileHelper.GetTempDirPath, FileName))
		Return
	End If
	
	Dim SessTopSaver As Saver
	SessTopSaver.Initialize
	
	' now we have a temp zip file of the db that we can copy to where the user wants it.
	Wait For (SessTopSaver.SaveAs(File.OpenInput(FileHelper.GetTempDirPath, FileName), "text/csv", FileName)) Complete (Success As Boolean)
	If (Not(Success)) Then
		ImpToast.ShowError(Root, "Could not export top sensor data")
		ImpLog.LogError("ViewSessionPage, SaveAs failed for: " & File.Combine(FileHelper.GetTempDirPath, FileName))
		Return
	End If
	File.Delete(FileHelper.GetTempDirPath, FileName)
	ImpToast.ShowSuccess(Root, "Export complete for top sensor " & FileName)
End Sub


Private Sub DoExportBottom
	ImpLog.LogInfo("ViewSessionPage, Exporting bottom sensor data")
	
	Dim IncludeEnhancedSamples As Boolean = False
	Dim BaseFileName As String = GetBaseFileName

	SessionHelper.SessionExportBottomSensorDataAsCsv(SessToView, FileHelper.GetTempDirPath, BaseFileName, IncludeEnhancedSamples)
	
	Dim FileName As String = SessionHelper.SessionExportGetBottomSamplesFileName(BaseFileName)
	
	If (Not(File.Exists(FileHelper.GetTempDirPath, FileName))) Then
		ImpToast.ShowError(Root, "Could not export bottom sensor data.")
		ImpLog.LogError("ViewSessionPage, DoExportBottom - No csv file created here: " & File.Combine(FileHelper.GetTempDirPath, FileName))
		Return
	End If
	
	Dim SessBotSaver As Saver
	SessBotSaver.Initialize
	
	' now we have a temp zip file of the db that we can copy to where the user wants it.
	Wait For (SessBotSaver.SaveAs(File.OpenInput(FileHelper.GetTempDirPath, FileName), "text/csv", FileName)) Complete (Success As Boolean)
	If (Not(Success)) Then
		ImpToast.ShowError(Root, "Could not export bottom sensor data")
		ImpLog.LogError("ViewSessionPage, SaveAs failed for: " & File.Combine(FileHelper.GetTempDirPath, FileName))
		Return
	End If
	File.Delete(FileHelper.GetTempDirPath, FileName)
	ImpToast.ShowSuccess(Root, "Export complete for bottom sensor " & FileName)

End Sub


Private Sub GetBaseFileName As String
	Dim Ath As Athlete
	Ath.Initialize
	Utilities.AthleteCurrentCopyTo(Ath)
	
	Dim AthName As String = Ath.GetDisplayText.Trim.Replace(" ", "_")
	Dim BaseFileName As String = AthName & "_" & SessToView.GetName.Trim.Replace(" ", "_").Replace(":", "_")
	Return BaseFileName
	
End Sub


' Export the Session to 2 .csv files for the top and bottom sensor
' The files will be placed in the Documents directory and will be named
' With the Athlete's display text, then underscore and then the session name
' and the _top.csv or _bottom.csv.  All spaces and colons in filename will be
' replaced with underscores.  If there is an existing file with the same 
' name it will be overwritten    
Private Sub DoExportSession 
	
	ImpLog.LogInfo("ViewSessionPage, Exporting session")
	
'	Dim Ath As Athlete
'	Ath.Initialize
'	Utilities.AthleteCurrentCopyTo(Ath)
'	
'	Dim AthName As String = Ath.GetDisplayText.Trim.Replace(" ", "_")
'	Dim BaseFileName As String = AthName & "_" & SessToView.GetName.Trim.Replace(" ", "_").Replace(":", "_")

	Dim BaseFileName As String = GetBaseFileName
	
	ImpLog.LogInfo("ViewSessionPage, Exporting session with base file name: " & BaseFileName)
	
	Dim ZipIt As Boolean = True ' AppVars.SettingsGetSessionExportAsZip
	Dim IncludeVid As Boolean = AppVars.SettingsGetSessionExportIncludeVideo
	
	'Create a zip file in temp dir
	SessionHelper.SessionExportAsText(SessToView, FileHelper.GetTempDirPath, BaseFileName, IncludeVid, ZipIt)
	Dim SessZipFileName As String = SessionHelper.SessionExportGetZipFileName(BaseFileName)
	
	If (Not(File.Exists(FileHelper.GetTempDirPath, SessZipFileName))) Then
		ImpToast.ShowError(Root, "Could not export session.")
		ImpLog.LogError("ViewSessionPage, DoExportSession - No zip file created here: " & File.Combine(FileHelper.GetTempDirPath, SessZipFileName))
		Return
	End If
	
	Dim SessExportSaver As Saver
	SessExportSaver.Initialize
	
	' now we have a temp zip file of the session that we can copy to where the user wants it.
	Wait For (SessExportSaver.SaveAs(File.OpenInput(FileHelper.GetTempDirPath, SessZipFileName), "application/zip", SessZipFileName)) Complete (Success As Boolean)
	If (Not(Success)) Then
		ImpToast.ShowError(Root, "Export session failed")
		ImpLog.LogError("ViewSessionPage, SaveAs failed for: " & File.Combine(FileHelper.GetTempDirPath, SessZipFileName))
		Return
	End If
	File.Delete(FileHelper.GetTempDirPath, SessZipFileName)
	ImpToast.ShowSuccess(Root, "Export complete for session")

End Sub

' Call like this: 
'    Wait For (ConfirmWithUser(Title, ConfirmMsg)) Complete (Result As Boolean)
' If Result is True then user confirmed
' If Result is False then user cancled
Private Sub ConfirmWithUser(ConfirmMsg As String, Title As String) As ResumableSub

	Dim ConfirmMsgBox As Object = xui.Msgbox2Async(ConfirmMsg, Title, "Yes", "", "No", Null)
	Wait For (ConfirmMsgBox) Msgbox_Result(Result As Int)
	If (Not(Result == xui.DialogResponse_POSITIVE)) Then
		Return False
	End If
	Return True

End Sub


' Handle the Delete Session menu item.
' Confirm with user and then delete the sssion from the current session list and also the database
Private Sub DoDeleteSession
	Dim ConfirmMsg As String = "Are you sure you want to permanently delete the session"
	Dim Title As String = "Confirm Deletion"
	Wait For (ConfirmWithUser(ConfirmMsg, Title)) Complete (Result As Boolean)

	If (Not(Result)) Then
		ImpToast.Show(Root, "Deletion canceled")
		ImpLog.LogInfo("ViewSessionPage, Session Deletion canceled")
		Return
	End If

	'Utilities.SessionListDeleteSession(SessToView)
	Utilities.SessionBriefListDeleteByIds(SessToView.GetSessionAthleteId, SessToView.GetSessionId)
	ImpToast.ShowSuccess(Root, "Session deleted")
	ImpLog.LogInfo("ViewSessionPage, deleted session " & SessToView.GetSessionId & " for Athlete: " & SessToView.GetSessionAthleteId)

	B4XPages.GetManager.ClosePage(Me)

End Sub

' Handle the Rename Session menu item.
' Rename the session we are viewing in the cur session list and also in the persistent storage.
Private Sub DoRenameSession 
	Dim OldSessName As String = SessToView.GetName
	
	Wait For (GetSessionName(OldSessName)) Complete (Result As String)
	Dim NewSessName As String = Result
	If (ImpStr.StrNullOrEmpty(NewSessName)) Then
		ImpLog.LogInfo("ViewSession, DoRenameSession: User canceled renaming session")
		Return
	End If

	ImpLog.LogInfo("ViewSession, DoRenameSession: New Session Name is: " & NewSessName)
	SessToView.SetName(NewSessName)
	If (Utilities.SessionBriefListUpdateSession(SessToView)) Then
		SetTitleForSessToView
		ImpToast.ShowSuccess(Root, "Session Renamed")
	Else
		ImpToast.ShowError(Root, "Error Renaming Session")
	End If
		
End Sub


' Handle the Force Pitching Session menu item.
' change the session type to pitching.  don't change the data.
Private Sub DoForcePitching 
	ImpLog.LogInfo("ViewSession- Froce to Pitching")
	SessToView.SetMotionPitching
	If (Utilities.SessionBriefListUpdateSession(SessToView)) Then
		ResetPage(True)
		ImpToast.ShowSuccess(Root, "Session Set to Pitching")
	Else
		ImpLog.LogError("ViewSession- force pitching- Could not set to Pitching")
		ImpToast.ShowError(Root, "Error forcing to pitching")
	End If
End Sub


' Handle the Force Pitching Session menu item.
' change the session type to pitching.  don't change the data.
Private Sub DoForceHitting 
	ImpLog.LogInfo("ViewSession- Froce to Hitting")
	SessToView.SetMotionHitting
	If (Utilities.SessionBriefListUpdateSession(SessToView)) Then
		ResetPage(True)
		ImpToast.ShowSuccess(Root, "Session set to hitting")
	Else
		ImpLog.LogError("ViewSession- force hitting- Could not set to Hitting")
		ImpToast.ShowError(Root, "Error forcing to hitting")
	End If
End Sub



Private Sub GetSessionName(DefaultSessionName As String) As ResumableSub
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
		
	' Setup a default session name with the date and time
	Dim SessNameToUse As String = DefaultSessionName   
	InputTemplate.Text = SessNameToUse
		
	Wait For (SaveNameDialog.ShowTemplate(InputTemplate, "OK", "", "Cancel")) Complete (Result As Int)
	SaveNameDialog.Close(Result)
	If (Result == xui.DialogResponse_Positive) Then
		InputTemplate.Text = InputTemplate.Text.Trim
		If (Not(ImpStr.StrNullOrEmpty(InputTemplate.Text.Trim))) Then
			SessNameToUse = InputTemplate.Text.Trim
		End If
		ImpLog.LogInfo("ViewSessionPage, New Session Name is: " & SessNameToUse)

	Else
		ImpLog.LogInfo("User canceled renaming session.")
		Return Null
	End If
	Return SessNameToUse
	
End Sub

' Tests all the muscle levels for all the muscles by cycling through them all
' it sleeps between changing muscles on avatar so it is resumeable and 
' the caller can wait for it to complete by doing wait for complete
' if the video is playing we'll stop it before the avatar test and
' restart it after the avatar test completes.
Sub TestFrontAvatar As ResumableSub
	ForceStopVideoPlayer
	
	Dim MuscleId As Int
	Dim MuscleLevel As Int
	For MuscleLevel = AppConsts.MUSCLE_LEVEL_FIRST To AppConsts.MUSCLE_LEVEL_LAST
		For MuscleId = FrontAvatarHelper.FT_FIRST To FrontAvatarHelper.FT_LAST
			SessFrontAvatar.SetMuscleLevel(MuscleId, MuscleLevel, True)
			Sleep(30)		
		Next
	Next
	
	For MuscleLevel = AppConsts.MUSCLE_LEVEL_FIRST To AppConsts.MUSCLE_LEVEL_LAST
		SessFrontAvatar.SetAllMuscleLevels(MuscleLevel, True)
		Sleep(300)
		SessFrontAvatar.SetAllMuscleLevels(AppConsts.MUSCLE_LEVEL_NONE, True)
		Sleep(300)
	Next
	
	RestartVideoPlayer
	Return ""
End Sub



' Tests all the muscle levels for all the muscles by cycling through them all
' it sleeps between changing muscles on avatar so it is resumeable and 
' the caller can wait for it to complete by doing wait for complete
' if the video is playing we'll stop it before the avatar test and
' restart it after the avatar test completes.
Sub TestBackAvatar As ResumableSub
	ForceStopVideoPlayer
	
	Dim MuscleId As Int
	Dim MuscleLevel As Int
	For MuscleLevel = AppConsts.MUSCLE_LEVEL_FIRST To AppConsts.MUSCLE_LEVEL_LAST
		For MuscleId = BackAvatarHelper.BK_FIRST To BackAvatarHelper.BK_LAST
			SessBackAvatar.SetMuscleLevel(MuscleId, MuscleLevel, True)
			Sleep(30)		
		Next
	Next
	
	For MuscleLevel = AppConsts.MUSCLE_LEVEL_FIRST To AppConsts.MUSCLE_LEVEL_LAST
		SessBackAvatar.SetAllMuscleLevels(MuscleLevel, True)
		Sleep(300)
		SessBackAvatar.SetAllMuscleLevels(AppConsts.MUSCLE_LEVEL_NONE, True)
		Sleep(300)
	Next
	
	RestartVideoPlayer
	Return ""
End Sub

' Sets the title of the page to include the session to view's name
' SessToView should have been set prior to calling this subroutine, but if its null 
' or not initialized then a generic title will be set.
Private Sub SetTitleForSessToView
	
	If ((SessToView == Null) Or (Not(SessToView.IsInitialized))) Then
		' no sess to view, so just set to generic title
		B4XPages.SetTitle(Me, PageConsts.VIEW_SESSION_PAGE_TITLE)
		Return
	End If
	
	Dim MAX_NAME_LEN_FOR_TITLE As Int = 20
	Dim SessName As String = SessToView.GetName.Trim
	SessName = SessName.SubString2(0, Min(SessName.Length, MAX_NAME_LEN_FOR_TITLE))
	If (SessName.Length >= MAX_NAME_LEN_FOR_TITLE) Then
		SessName = SessName & "..."
	End If
	
	B4XPages.SetTitle(Me, "Viewing: " & SessName)
	'B4XPages.SetTitle(Me, "Viewing: " & SessName & " SensorConfigVer: " & SessToView.GetSensorConfigVer)
	

End Sub


Private Sub SetMenuItems
	If (AppVars.SettingsGetDevMode) Then
		Dim MenuItemList As List
		MenuItemList.Initialize
		MenuItemList.Add(MenuHelper.MENU_BAR_HOME)
		MenuItemList.Add(VIEW_SESSION_MENU_EXPORT_SESSION)
		MenuItemList.Add(VIEW_SESSION_MENU_EXPORT_TOP_DATA)
		MenuItemList.Add(VIEW_SESSION_MENU_EXPORT_BOTTOM_DATA)
		MenuItemList.Add(VIEW_SESSION_MENU_RENAME_SESSION)
		MenuItemList.Add(VIEW_SESSION_MENU_DELETE_SESSION)
		MenuItemList.Add(MenuHelper.MENU_ABOUT)

		MenuItemList.Add(VIEW_SESSION_MENU_TOGGLE_TRANS)
		If (AppVars.SettingsGetViewSessionOnlyStatusTransparent) Then
			MenuItemList.Add(VIEW_SESSION_MENU_SET_ALL_TRANS)
		Else
			MenuItemList.Add(VIEW_SESSION_MENU_SET_TRANS_STATUS_ONLY)
		End If
		If (Not(SessToView.IsMotionHitting)) Then
			MenuItemList.Add(VIEW_SESSION_MENU_FORCE_HITTING)
		End If
		If (Not(SessToView.IsMotionPitching)) Then
			MenuItemList.Add(VIEW_SESSION_MENU_FORCE_PITCHING)
		End If
		
		MenuItemList.Add(VIEW_SESSION_MENU_TEST_AVATARS)
		MenuItemList.Add(VIEW_SESSION_MENU_AVATARS_VERY_LOW)
		MenuItemList.Add(VIEW_SESSION_MENU_AVATARS_LOW)
		MenuItemList.Add(VIEW_SESSION_MENU_AVATARS_MED)
		MenuItemList.Add(VIEW_SESSION_MENU_AVATARS_HIGH)
		MenuItemList.Add(VIEW_SESSION_MENU_AVATARS_NONE)
		
		MenuHelper.ChangeItemsFromList(Root, MenuItemList)

	Else
		MenuHelper.ChangeItems(Root, VIEW_SESIONS_REGULAR_MENU_OPTIONS)
	End If

End Sub

' Called whenever the page appears.  Will restart the video player from the beginning for
' the video in the session to view.  Also sets a developer menu up to test the avatar.
Private Sub B4XPage_Appear
	ImpLog.LogPageAppear(B4XPages.GetPageId(Me))
	DoPageStart
End Sub


Private Sub ResetPage(StopFirst As Boolean)
	If (StopFirst) Then
		DoPageStop
	End If
	DoPageStart
End Sub

Private Sub DoPageStop
	ForceStopVideoPlayer
End Sub

Private Sub DoPageStart
	'AppVars.SettingsSetViewSessionEnhancedSamples(False)

	If (AppVars.SettingsGetUseEnhancedSamples) Then
		' use the enhanced sample lists
		ImpLog.LogInfo("ViewSessionPage using enhanced samples")
		TopSampleList = SessToView.GetTopEnhancedSampleList
		BottomSampleList = SessToView.GetBottomEnhancedSampleList	
	Else
		' use the raw sample lists
		ImpLog.LogInfo("ViewSessionPage using raw samples")
		TopSampleList = SessToView.GetTopSensorSampleList
		BottomSampleList = SessToView.GetBottomSensorSampleList
	End If

	SetTitleForSessToView

	SetMenuItems
	
	If (SessToView.IsMotionHitting) Then
		SessionHelper.SetDefaultMapsToHitting
	Else
		SessionHelper.SetDefaultMapsToPitching
	End If
	
	If (AppVars.SettingsGetViewSessionTransparent) Then
		GoBottomTrans(AppVars.SettingsGetViewSessionOnlyStatusTransparent)
	Else
		GoBottomOpaque
	End If

	RestartVideoPlayer
	SetShowAvatarMaxValues(False)
	
	SessScore = SessionHelper.CalcSessionScore(SessToView)
	'Dim ScoreColor As Int = SessionHelper.MuscleLevelToARGB(SessionHelper.SensorValueToMuscleLevel(SessScore), AppConsts.MUSCLE_LEVEL_VERY_LOW)

	SetScoreUi
	ViewSessionSegmentedTab.SelectedIndex(0, 0)
	ViewSessionHeatMapsTabStrip.ScrollTo(0, False)
	ViewSessionHeatMapsSelectedMusclePanel.Visible = False
End Sub


' Sets the score portion of the ui based on SessScore and considering if we 
' should show the scale or just the score.
Private Sub SetScoreUi
	Dim ScoreOnTopOfScale As Boolean = AppVars.SettingsGetViewSessionScoreOnScale
	
	If (AppVars.SettingsGetViewSessionShowScoreScale) Then
		' showing the scale (left) and smaller score beside it on the right
		SetScoreScaleBackground
		ScorePanel.Width = 0.18 * ViewSessionFrontAvatarPanel.Width
		ScorePanel.Height = ScorePanel.Width
		If (ScoreOnTopOfScale) Then
			' score centered on top of scale
			UiHelper.HorizCenterInParent(ViewSessionScoreScalePanel)
			UiHelper.HorizCenterInParent(ScorePanel)
			ScoreIndicatorPanel.Visible = False
		Else
			' score to right of scale
			UiHelper.HorizCenterTwoInParent(ViewSessionScoreScalePanel, ScorePanel)
			'ViewSessionScoreScalePanel.Left = ViewSessionFrontAvatarPanel.Left + ViewSessionFrontAvatarPanel.Width - ViewSessionScoreScalePanel.Width
			'NewScorePanel.Left = ViewSessionScoreScalePanel.Left + ViewSessionScoreScalePanel.Width
			If (AppVars.SettingsGetViewSessionShowScaleIndicator) Then
				ScoreIndicatorPanel.Visible = True
			End If
			
		End If
		UiHelper.VertPositionViewInRange(ScorePanel, SessScore/100, ViewSessionScoreScalePanel.Top, ViewSessionScoreScalePanel.Top + ViewSessionScoreScalePanel.Height, True)
		UiHelper.VertPositionViewInRange(ScoreIndicatorPanel, SessScore/100, 0, ViewSessionScoreScalePanel.Height, True)
		ViewSessionScoreScalePanel.Visible = True
	Else
		' not showing the scale, just the score in the horiz center
		UiHelper.HorizCenterAndSetWidthInParent(ScorePanel, SCORE_BADAGE_DEFAULT_WIDTH * AppVars.GetWidthFactorPages)
		ScorePanel.Height = ScorePanel.Width
		UiHelper.VertPositionViewInRange(ScorePanel, 0.0, ViewSessionScoreScalePanel.Top, ViewSessionScoreScalePanel.Top + ViewSessionScoreScalePanel.Height, False)
		ViewSessionScoreScalePanel.Visible = False
	End If

	
	ScoreUi.SetScore(SessScore, AppVars.SettingsGetViewSessionShowScoreScale)
	ViewSessionHeatMapsImpactScoreValueLabel.Text = SessScore & "%"

End Sub

' When the page disappears this is called and it will force the 
' video player to stop playing a video if it is.  otherwise you still hear 
' it playing in the background and presumably its still taking resources to play
Private Sub B4XPage_Disappear
	ImpLog.LogPageDisappear(B4XPages.GetPageId(Me))
	DoPageStop
End Sub


Private Sub UpdateAvatarToTopSensor(UpdateSpot As Float)
	'Dim SampleList As List = SessToView.GetTopSensorSampleList
	
	Dim TopTotalSamples As Int = TopSampleList.Size
	Dim TopSampleWanted As Int = TopTotalSamples * UpdateSpot

	' if UpdateSpot were 1.0 then we'd try to access one sample beyond the last, so cap it
	' at SessToView.GetTopSensorSampleList.Size-1
	TopSampleWanted = Min(TopSampleWanted, 	TopSampleList.Size-1)
	
	If (TopSampleWanted >= 0) Then
		Dim TheTopSample As SensorSampleData = TopSampleList.Get(TopSampleWanted)
		SetAvatarsToTopSample(TheTopSample)
	End If	
End Sub

Private Sub UpdateAvatarToBottomSensor(UpdateSpot As Float)
	'Dim SampleList As List = SessToView.GetBottomEnhancedSampleList
	'Dim SampleList As List = SessToView.GetBottomSensorSampleList
	
	Dim BotTotalSamples As Int = BottomSampleList.Size
	Dim BotSampleWanted As Int = BotTotalSamples * UpdateSpot

	' if UpdateSpot were 1.0 then we'd try to access one sample beyond the last, so cap it
	' at SessToView.GetBottomSensorSampleList.Size-1
	BotSampleWanted = Min(BotSampleWanted, 	BottomSampleList.Size-1)
	
	If (BotSampleWanted >= 0) Then
		Dim TheBotSample As SensorSampleData = BottomSampleList.Get(BotSampleWanted)
		SetAvatarsToBottomSample(TheBotSample)
	End If
End Sub


Private Sub UpdateStatusPanel(UpdateSpot As Float)
	'Dim SampleList As List = SessToView.GetTopEnhancedSampleList
	Dim TopTotalSamples As Int = TopSampleList.Size
	Dim TopSampleWanted As Int = TopTotalSamples * UpdateSpot

	' if UpdateSpot were 1.0 then we'd try to access one sample beyond the last, so cap it
	' at SessToView.GetTopSensorSampleList.Size-1
	TopSampleWanted = Min(TopSampleWanted, 	TopSampleList.Size-1)
	If (TopSampleWanted >= 0) Then
		' NPS TODO: we could try to use the bottom core samples here
		Dim TheTopSample As SensorSampleData = TopSampleList.Get(TopSampleWanted)
		ViewSessionHeartRateLabel.Text = TheTopSample.HeartRate
		ViewSessionRespitoryRateLabel.Text = TheTopSample.RespitoryRate
		ViewSessionHeatMapsHeartRateValueLabel.Text = TheTopSample.HeartRate & " BPM"
		ViewSessionHeatMapsBreathingRateValueLabel.Text = TheTopSample.RespitoryRate & " BPM"
	End If
End Sub



Private Sub SetAvatarsToBottomSample(TheSample As SensorSampleData)
	Dim SensorValIndex As Int = 0
	
	For Each SensorVal As Int In TheSample.SensorValList
		Dim FrontAvatarMuscleId As Int
		Dim BackAvatarMuscleId As Int
		Dim Level As Int = SessionHelper.SensorValueToMuscleLevel(SensorVal)
		
		FrontAvatarMuscleId = SessionHelper.MapDefaultBottomSensorIdToFrontAvatarMuscleId(SensorValIndex)
		BackAvatarMuscleId = SessionHelper.MapDefaultBottomSensorIdToBackAvatarMuscleId(SensorValIndex)
	
		SensorValIndex = SensorValIndex + 1
		
		' we are counting on the SetMuscleLevel Sub to ignore invalid muscleIds
		SessBackAvatar.SetMuscleLevel(BackAvatarMuscleId, Level, False)
		SessFrontAvatar.SetMuscleLevel(FrontAvatarMuscleId, Level, False)
	Next
End Sub


Private Sub SetAvatarsToTopSample(TheSample As SensorSampleData)
	Dim SensorValIndex As Int = 0
	For Each Val As Int In TheSample.SensorValList
		Dim FrontAvatarMuscleId As Int
		Dim BackAvatarMuscleId As Int

		FrontAvatarMuscleId = SessionHelper.MapDefaultTopSensorIdToFrontAvatarMuscleId(SensorValIndex)
		BackAvatarMuscleId = SessionHelper.MapDefaultTopSensorIdToBackAvatarMuscleId(SensorValIndex)

		SensorValIndex = SensorValIndex + 1
		Dim Level As Int = SessionHelper.SensorValueToMuscleLevel(Val)

		SessFrontAvatar.SetMuscleLevel(FrontAvatarMuscleId, Level, False)
		SessBackAvatar.SetMuscleLevel(BackAvatarMuscleId, Level, False)

	Next
End Sub


Private Sub SetAvatarAndStatusToMaxSensorValues
	Dim TopMaxSample As SensorSampleData
	Dim BotMaxSample As SensorSampleData
	
	If (AppVars.SettingsGetUseEnhancedSamples) Then
		TopMaxSample = SessToView.GetCopyOfTopEnhancedMaxSensorSampleData
		BotMaxSample = SessToView.GetCopyOfBottomEnhancedMaxSensorSampleData
	Else
		TopMaxSample = SessToView.GetCopyOfTopMaxSensorSampleData
		BotMaxSample = SessToView.GetCopyOfBottomMaxSensorSampleData
	End If
	SetAvatarsToTopSample(TopMaxSample)

	SessFrontAvatar.InvalidateAvatar
	ViewSessionRespitoryRateLabel.Text = TopMaxSample.RespitoryRate
	ViewSessionHeartRateLabel.Text = TopMaxSample.HeartRate
	ViewSessionHeatMapsHeartRateValueLabel.Text = TopMaxSample.HeartRate & " BPM"
	ViewSessionHeatMapsBreathingRateValueLabel.Text = TopMaxSample.RespitoryRate & " BPM"
	SetAvatarsToBottomSample(BotMaxSample)

End Sub

' updates the avatar to match muscle levels at UpdateSpot where
' UpdateSpot is a float from 0.0 to 1.0 indicating how far into the session
' the avatar should be updated to.
Private Sub UpdateAvatars(UpdateSpot As Float)
	UpdateAvatarToTopSensor(UpdateSpot)
	UpdateAvatarToBottomSensor(UpdateSpot)
	SessFrontAvatar.InvalidateAvatar
End Sub

' Timer to update the seek bar to match the time in the video 
' also used to update the avatar if needed.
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
		If (Not(ShowAvatarMaxValues)) Then
			UpdateAvatars(VidPlayer.Position / VidPlayer.Duration)
			UpdateStatusPanel(VidPlayer.Position / VidPlayer.Duration)
		End If

	End If
End Sub


' Stops and restarts the video player with the video for the session.
Private Sub ResetVideoPlayer
	ForceStopVideoPlayer
	RestartVideoPlayer
End Sub

' Force the video player to stop if it is playing a video
' also stops the UpdateSeekbar Timer
' After calling this the video may be restarted at the beginning by
' calling RestartVideoPlayer
Private Sub ForceStopVideoPlayer
	UpdateSeekbarTimer.Enabled = False
	VidPlayer.Pause
	VidPlayer.Release
	ViewSessionPlayPauseLabel.Text = "" 'Play
	ViewSessionVideoB4XSeekBar.Value = 0
	ViewSessionVideoB4XSeekBar.Update
End Sub


' Restarts the video player so that it can play the session video from the beginning
' This can be called after ForceStopVideoPlayer to play the video from the start
Private Sub RestartVideoPlayer
	VidPlayer.Initialize("Player")
	Dim VidFullPath As String = Utilities.SessionGetVideoDirFullPath(SessToView)
	VidPlayer.Prepare(VidPlayer.CreateFileSource(VidFullPath, SessToView.GetVideoFileName))
	ViewSessionSimpleExoPlayerView.Player = VidPlayer
	VidPlayer.Position = 0
	UpdateSeekbarTimer.Enabled = True
	ViewSessionPlayPauseLabel.Text = "" 'Play
	
	' Clear all muscles on the front avatar
	SessFrontAvatar.SetAllMuscleLevels(AppConsts.MUSCLE_LEVEL_NONE, True)
	SessBackAvatar.SetAllMuscleLevels(AppConsts.MUSCLE_LEVEL_NONE, True)
	ViewSessionHeartRateLabel.Text = ""
	ViewSessionRespitoryRateLabel.Text = ""
	
	
End Sub


' Gets called as a callback from the video player when its ready
' with a video to play.  For now we will just log a few things in here.
' In the future we could adjust the UI based on the video dimensions
Sub Player_Ready
	ImpLog.LogInfo("ViewSessionPage - In Player Ready")
	
	Dim VidFormatJavaObj As JavaObject
	Dim PlayerJavaObj As JavaObject = VidPlayer.As(JavaObject).GetFieldJO("player")
	Dim VidFormatJavaObj As JavaObject = PlayerJavaObj.RunMethod("getVideoFormat", Null)

	If (Not(VidFormatJavaObj.IsInitialized)) Then
		ImpLog.LogError("ViewSessionPage - VidFormatJavaObj is not initialized - returning")
		Return
	End If

	Dim VidWidthObj As Object = VidFormatJavaObj.GetField("width")
	Dim VidHeightObj As Object = VidFormatJavaObj.GetField("height")
	Dim VidWidth As Int = VidWidthObj.As(String)
	Dim VidHeight As Int = VidHeightObj.As(String)
	Dim LastTop As Int = AppVars.SettingsGetLastVideoPlayerTop
	ImpLog.LogInfo("Last top is: " & LastTop)
	
	Dim VidToCamPanWidthMult As Double =  ViewSessionCameraPanel.Width / VidWidth
	Dim VidToPlayerWidthMult As Double =  ViewSessionSimpleExoPlayerView.Width / VidWidth

	ImpLog.LogInfo("----")
	ImpLog.LogInfo("video width: " & VidWidth)
	ImpLog.LogInfo("video height: " & VidHeight)
	ImpLog.LogInfo("----")
	ImpLog.LogInfo("ViewSessionCameraPanel Width is: " & ViewSessionCameraPanel.Width)
	ImpLog.LogInfo("ViewSessionCameraPanel Height is: " & ViewSessionCameraPanel.Height)
	ImpLog.LogInfo("----")
	ImpLog.LogInfo("ViewSessionSimpleExoPlayerView Width is: " & ViewSessionSimpleExoPlayerView.Width)
	ImpLog.LogInfo("ViewSessionSimpleExoPlayerView Height is: " & ViewSessionSimpleExoPlayerView.Height)
	ImpLog.LogInfo("----")
	ImpLog.LogInfo("Video Width to Camera Panel Width Multiplier: " & VidToCamPanWidthMult)
	ImpLog.LogInfo("Video Width to Player Width Multiplier: " & VidToPlayerWidthMult)
End Sub


' Assign the SessionToView to a copy of the SrcSession passed in. 
' This is a deep copy that includes the sample data.
' This must becalled before the page appears.
Public Sub SessionToViewAssignFrom(SrcSess As Session)
	If (SessToView.IsInitialized == False) Then
		SessToView.Initialize
	End If
	SessToView.AssignFrom(SrcSess)
End Sub


' Called when the seekbar is moved by the user
' It will figureout the new position for the video based on 
' where the user moved the bar and set the video player to 
' that new possition.
Private Sub ViewSessionVideoB4XSeekBar_ValueChanged (Value As Int)
	SetPlaybackPosition(Value / ViewSessionVideoB4XSeekBar.MaxValue, False)
End Sub


' Set the playback position for the entire session to some percentage factor.
' All aspects of the session will be updated including both avatars, the video, and 
' the seekbar (if SetSeekBar is true)
' SessCompleteFactor is a double between 0 and 1 that specifies how far through the 
'   session the new playback factor should be. to set session to middle of the session
'   pass 0.5 for this parameter.
' SetSeekBar specifies if the seekbar postion should be updated to match.
Private Sub SetPlaybackPosition(SessCompleteFactor As Double, SetSeekBar As Boolean)
	Dim NewVidPos As Long = (SessCompleteFactor) * VidPlayer.Duration
	If ((NewVidPos < 0) Or (NewVidPos > VidPlayer.Duration)) Then
		Return
	End If
	VidPlayer.Position = NewVidPos
	UpdateAvatars(VidPlayer.Position / VidPlayer.Duration)
	UpdateStatusPanel(VidPlayer.Position / VidPlayer.Duration)
	If (SetSeekBar) Then
		ViewSessionVideoB4XSeekBar.Value = SessCompleteFactor * ViewSessionVideoB4XSeekBar.MaxValue
	End If
End Sub


'Turns the bottom of the screen transparent
Private Sub GoBottomTrans (StatusOnly As Boolean)
	Dim StatusDraw As ColorDrawable
	Dim SemiTrans As Int = Colors.ARGB(160, 204, 220, 72)
	StatusDraw.Initialize(SemiTrans, AppConsts.DEFAULT_BUTTON_RADIUS)
	ViewSessionStatusPanel.Background = StatusDraw
		
	Dim NewBottom As Int
	If (StatusOnly) Then
		NewBottom = ViewSessionStatusPanel.Top + ViewSessionStatusPanel.Height + (AppConsts.DEFAULT_CONTROL_SPACING/2)

		Dim BothAvatarDraw As ColorDrawable
		BothAvatarDraw.Initialize(Colors.White, AppConsts.DEFAULT_BUTTON_RADIUS)
		ViewSessionAvatarPanel.Background = BothAvatarDraw

	Else
		' not only bottom, the whole screen
		NewBottom = 100%y

		Dim BothAvatarDraw As ColorDrawable
		BothAvatarDraw.Initialize(Colors.ARGB(160, 225, 225, 225), AppConsts.DEFAULT_BUTTON_RADIUS)
		ViewSessionAvatarPanel.Background = BothAvatarDraw
	End If
		
	ViewSessionCameraPanel.Height = NewBottom - ViewSessionCameraPanel.Top 
	CameraPanel2.Height = ViewSessionCameraPanel.Height - ViewSessionVideoControlsPanel.Height
	
	HeatMapLabel.TextColor = Colors.Black
	TapAndHoldLabel.TextColor = Colors.Black
	
	CameraPanel2.BringToFront
	ViewSessionStatusPanel.BringToFront
	ViewSessionAvatarPanel.BringToFront
	HeatMapLabel.BringToFront
	TapAndHoldLabel.BringToFront

	
End Sub

Private Sub GoBottomOpaque
	Dim StatusDraw As ColorDrawable
	StatusDraw.Initialize(AppConsts.CORE_IMPACT_GREEN_ARGB, AppConsts.DEFAULT_BUTTON_RADIUS)
	ViewSessionStatusPanel.Background = StatusDraw
	
	Dim NewBottom As Int = ViewSessionStatusPanel.Top - AppConsts.DEFAULT_CONTROL_SPACING
	ViewSessionCameraPanel.Height = NewBottom - ViewSessionCameraPanel.Top 
	CameraPanel2.Height = ViewSessionCameraPanel.Height - ViewSessionVideoControlsPanel.Height
		
	Dim BothAvatarDraw As ColorDrawable
	BothAvatarDraw.Initialize(Colors.White, AppConsts.DEFAULT_BUTTON_RADIUS)
	ViewSessionAvatarPanel.Background = BothAvatarDraw
	
	HeatMapLabel.TextColor = Colors.DarkGray
	TapAndHoldLabel.TextColor = Colors.DarkGray
	
End Sub


' Called when the Play/Pause button (label) is tapped
' It will toggle the video player from playing to paused or paused
' to playing, the opposite state of what its in.
Private Sub ViewSessionPlayPauseLabel_Click
	If (VidPlayer.IsPlaying) Then
		' already playing so we'll pause and show the play icon
		VidPlayer.Pause
		ViewSessionPlayPauseLabel.Text = "" 'Play Icon from FontAwesome
	Else
		' Not playing so we'll play and show the pause icon 
		If (VidPlayer.Position >= VidPlayer.Duration) Then
			' Already at the end so reset to beginning before playing
			ResetVideoPlayer
		End If
		SetShowAvatarMaxValues(False)
		VidPlayer.Play
		ViewSessionPlayPauseLabel.Text = "" 'Pause Icon from FontAwesome
	End If
	ViewSessionSimpleExoPlayerView.BringToFront
	CameraPanel2.BringToFront
	ViewSessionVideoControlsPanel.BringToFront

	
'	ViewSessionStatusPanel.BringToFront
'	ViewSessionAvatarPanel.BringToFront
'	HeatMapLabel.BringToFront
'	TapAndHoldLabel.BringToFront
	
End Sub


Private Sub ViewSessionVideoB4XSeekBar_TouchStateChanged (Pressed As Boolean)
End Sub

Private Sub ViewSessionAvitarPanel_Click
	
End Sub

Private Sub ViewSessionCameraPanel_Click
	'ImpLog.LogDebug("camera camera click")
End Sub


Private Sub ViewSessionFrontAvatarPanel_Click
	DoAvatarClick
End Sub

Private Sub ViewSessionFrontAvatarPanel_LongClick
	DoAvatarLongClick
End Sub

Private Sub ViewSessionBackAvatarPanel_Click
	DoAvatarClick
End Sub

Private Sub ViewSessionBackAvatarPanel_LongClick
	DoAvatarLongClick
End Sub

Private Sub DoAvatarClick
	If (ShowAvatarMaxValues) Then
		SessFrontAvatar.SetAllMuscleLevels(AppConsts.MUSCLE_LEVEL_NONE, True)
		SessBackAvatar.SetAllMuscleLevels(AppConsts.MUSCLE_LEVEL_NONE, True)
	End If
	SetShowAvatarMaxValues(False)
End Sub

Private Sub DoAvatarLongClick
	SetShowAvatarMaxValues(Not(ShowAvatarMaxValues))

	If (ShowAvatarMaxValues) Then
		ImpToast.Show(Root, "Showing heat map max values.  Tap again for video sync.")
		SetAvatarAndStatusToMaxSensorValues
	Else
		SessFrontAvatar.SetAllMuscleLevels(AppConsts.MUSCLE_LEVEL_NONE, True)
		SessBackAvatar.SetAllMuscleLevels(AppConsts.MUSCLE_LEVEL_NONE, True)
	End If
	
End Sub


' The camera panel touch event is used to let the user position the video within the 
' playback area by dragging up or down on the screen
Private Sub ViewSessionCameraPanel_Touch (Action As Int, X As Float, Y As Float)
'	ImpLog.LogDebug("camera panel touch called")
'	If (Action == ViewSessionCameraPanel.ACTION_DOWN) Then
'		ImpLog.LogDebug("camera panel touch DOWN at Y: " & Y)
'		CamViewLastY = Y
'
'	Else If (Action == ViewSessionCameraPanel.ACTION_UP) Then
'		ImpLog.LogDebug("camera panel touch UP")
'		CamViewLastY = 0
'		
'	Else If (Action == ViewSessionCameraPanel.ACTION_MOVE) Then
'		ImpLog.LogDebug("camera panel touch MOVE")
'		If (CamViewLastY == 0) Then
'			' We always set CamLastViewY in ACTION_DOWN so shouldn't get here, but just in case
'			CamViewLastY = Y
'			Return
'		End If
'		Dim DiffY As Int = CamViewLastY - Y
'		CamViewLastY = Y
'		ImpLog.LogDebug("camera panel touch MOVE- Y: " & Y & "  DiffY: " & DiffY)
'		Dim NewTop As Int =  ViewSessionSimpleExoPlayerView.Top - DiffY
'		If ((NewTop + ViewSessionSimpleExoPlayerView.Height) < ViewSessionStatusPanel.Top) Then
'			Return
'		End If
'		If (NewTop > AppConsts.DEFAULT_CONTROL_SPACING) Then
'			Return
'		End If
'		ViewSessionSimpleExoPlayerView.Top = NewTop
'	End If
End Sub


Private Sub ViewSessionSimpleExoPlayerView_Touch(Action As Int, X As Float, Y As Float)
	'ImpLog.LogDebug("exo tpicj")
End Sub


Private Sub ViewSessionSimpleExoPlayerView_Click
	'ImpLog.LogDebug("exo click")
End Sub

Private Sub ViewSessionSimpleExoPlayerView_LongClick
	'ImpLog.LogDebug("exo long click")
End Sub


Private Sub ViewSessionShortForwardLabel_Click
	Dim NewPositionFactor As Double = (VidPlayer.Position + STEP_TICKS) / VidPlayer.Duration
	SetPlaybackPosition(NewPositionFactor, True)
	'ImpLog.LogDebug("short forward")
End Sub

Private Sub ViewSessionShortBackLabel_Click
	Dim NewPositionFactor As Double = (VidPlayer.Position - STEP_TICKS) / VidPlayer.Duration
	SetPlaybackPosition(NewPositionFactor, True)
	'ImpLog.LogDebug("short back")
End Sub


' Handle a touch in the CameraPanel2 which is basically an invisible panel on top
' of the Exoplayer that can get touch events since neither the camera panel nor
' the ExoPlayer send touch events back to the page.
Private Sub CameraPanel2_Touch (Action As Int, X As Float, Y As Float)
	'ImpLog.LogDebug("CameraPanel2_touch called")
	
	' How Far does user need to hold down and move to trigger a swipe
	Dim SWIPE_MIN As Int = CameraPanel2.Width * 0.2  
	
	' How far should the window slide over during swipe to give feedback indicating a swipe is happening.
	Dim SWIPE_MOVE_X As Int = CameraPanel2.Width * 0.06
	
	If (Action == CameraPanel2.ACTION_DOWN) Then
		'ImpLog.LogDebug("camera panel2 touch DOWN at Y: " & Y)
		CamViewLastY = Y
		CamViewDownX = X
		ExoPlayerDownLeft = ViewSessionSimpleExoPlayerView.Left

	Else If (Action == CameraPanel2.ACTION_UP) Then
		'ImpLog.LogDebug("camera panel2 touch UP")
		CamViewLastY = 0
		ViewSessionSimpleExoPlayerView.Left = ExoPlayerDownLeft
		
		Dim FinalDiffX As Int = CamViewDownX - X
		If (FinalDiffX > SWIPE_MIN) Then
			' Swiping next (swipe left)
			If (Not(NextSession)) Then
				ImpToast.ShowWarning(Root, "Reached last session")
			End If
			
		End If
		If (FinalDiffX < -SWIPE_MIN) Then
			' Swiping previous (swipe right)
			If (Not(PreviousSession)) Then
				ImpToast.ShowWarning(Root, "Reached first session")
			End If
		End If
		
		AppVars.SettingsSetLastVideoPlayerTop(ViewSessionSimpleExoPlayerView.Top)
		
	Else If (Action == CameraPanel2.ACTION_MOVE) Then
		'ImpLog.LogDebug("camera panel2 touch MOVE")
		Dim DiffX As Int = CamViewDownX - X

		If (CamViewLastY == 0) Then
			' We always set CamLastViewY in ACTION_DOWN so shouldn't get here, but just in case
			CamViewLastY = Y
			Return
		End If
		Dim DiffY As Int = CamViewLastY - Y
		CamViewLastY = Y
		'ImpLog.LogDebug("camera panel2 touch MOVE- Y: " & Y & "  DiffY: " & DiffY)
		Dim NewTop As Int =  ViewSessionSimpleExoPlayerView.Top - DiffY
		If (Not((NewTop + ViewSessionSimpleExoPlayerView.Height) < ViewSessionStatusPanel.Top)) And (Not(NewTop > AppConsts.DEFAULT_CONTROL_SPACING)) Then
			' new top isn't to far to up or too far down so reposition the exoplayer
			ViewSessionSimpleExoPlayerView.Top = NewTop
		End If
		
		If (DiffX > SWIPE_MIN) Then
			' In rehlm of swipe next (Swiping left)
			'ImpToast.Show(Root, "swipe to next")
			ViewSessionSimpleExoPlayerView.Left = ExoPlayerDownLeft - SWIPE_MOVE_X

		Else If (DiffX < -SWIPE_MIN) Then
			' in rehlm fo swipe previous (swiping right)
			'ImpToast.Show(Root, "Swipe to Previous")
			ViewSessionSimpleExoPlayerView.Left = ExoPlayerDownLeft + SWIPE_MOVE_X
		Else
			ViewSessionSimpleExoPlayerView.Left = ExoPlayerDownLeft
		End If
	End If
End Sub


' Switch the session we are viewing to the previous session from the db
' Return true if changed session or false if didn't because already at first session
Private Sub PreviousSession As Boolean
	Dim RetVal As Boolean = False
	
	Dim SortedSessBriefs As List = Utilities.SessionBriefListGetSortedSessionBriefs(0, Utilities.GetEndOfToday)
	
	Dim Index As Int = 0
	For Index = 0 To SortedSessBriefs.Size - 1
		Dim OneSessBrief As SessionBriefData = SortedSessBriefs.Get(Index)
		If (OneSessBrief.SessionId == SessToView.GetSessionId) Then
			' found this session now get the next one
			If (Index < (SortedSessBriefs.Size-1)) Then
				Dim NewSessBrief As SessionBriefData = SortedSessBriefs.Get(Index + 1)
				Dim NewSess As Session = Utilities.SessionGetFromDbForSessionBrief(NewSessBrief)
				SessionToViewAssignFrom(NewSess)
				ResetPage(True)
				RetVal = True
				Exit
			End If
		End If
	Next
	Return RetVal
End Sub


' Switch the session we are viewing to the next session from the db
' Return true if changed session or false if didn't because already at last session
Private Sub NextSession As Boolean
	Dim RetVal As Boolean = False
	Dim SortedSessBriefs As List = Utilities.SessionBriefListGetSortedSessionBriefs(0, Utilities.GetEndOfToday)
	
	Dim Index As Int = 0
	For Index = 0 To SortedSessBriefs.Size - 1
		Dim OneSessBrief As SessionBriefData = SortedSessBriefs.Get(Index)
		If (OneSessBrief.SessionId == SessToView.GetSessionId) Then
			' found this session now get the next one
			If (Index > 0) Then
				Dim NewSessBrief As SessionBriefData = SortedSessBriefs.Get(Index - 1)
				Dim NewSess As Session = Utilities.SessionGetFromDbForSessionBrief(NewSessBrief)
				SessionToViewAssignFrom(NewSess)
				ResetPage(True)
				RetVal = True
				Exit
			End If
		End If
	Next
	Return RetVal
End Sub

' Handle a short click on the score panel.  Note that 
' since ScorePanel_Touch is implemented this isn't called by the system but
' is called from the ScorePanel_Touch subroutine
' This will change the score panel to show to the next score visualization variant
Private Sub ScorePanel_Click
	Dim CurScoreVisVariant As Int = AppVars.SettingsGetScoreVisualVariant
	CurScoreVisVariant = CurScoreVisVariant + 1
	If (CurScoreVisVariant > AppConsts.SCOREVIS_VARIANT_LAST) Then
		CurScoreVisVariant = AppConsts.SCOREVIS_VARIANT_FIRST
	End If
	AppVars.SettingsSetScoreVisualVariant(CurScoreVisVariant)
	ScoreVisHelper.SetVisualVariant(CurScoreVisVariant)
	ScoreUi.SetScore(SessScore, AppVars.SettingsGetViewSessionShowScoreScale)
	ViewSessionHeatMapsImpactScoreValueLabel.Text = SessScore
End Sub


' Handle a long click on the score panel.  Note that 
' since ScorePanel_Touch is implemented this isn't called by the system but
' is called from the ScorePanel_Touch subroutine
' This will toggle between showing the score scale and not showing it.
Private Sub ScorePanel_LongClick
	Dim OldVal As Boolean = AppVars.SettingsGetViewSessionShowScoreScale
	AppVars.SettingsSetViewSessionShowScoreScale(Not(OldVal))
	
	SetScoreUi
	'ResetPage(False)
	
End Sub


' Handles a short click/touch on the score scale panel
' the score scale variant will change to the next one after this returns.
Private Sub ViewSessionScoreScalePanel_Click
	Dim CurScoreScaleVariant As Int = AppVars.SettingsGetScoreScaleVariant
	CurScoreScaleVariant = CurScoreScaleVariant + 1
	If (CurScoreScaleVariant > AppConsts.SCORE_SCALE_VARIANT_LAST) Then
		CurScoreScaleVariant = AppConsts.SCORE_SCALE_VARIANT_FIRST
	End If
	AppVars.SettingsSetScoreScaleVariant(CurScoreScaleVariant)
	
	SetScoreUi
End Sub


' Handle a touch of the score panel.  The following things are handled
' Short touch(click) toggle between different variant of score visualizations
' Long touch: Toggle between showing score scale and not showing the scale
' Drag Left: snap score to scale center
' Drag right: snap score to right side of scal
Private Sub ScorePanel_Touch (Action As Int, X As Float, Y As Float)
	' A click needs to be within this many pixels either way to be counted as a click or long click
	Dim MOVE_RADIUS_FOR_CLICK As Int = 2
	
	' A long click happens when the user holds for this many seconds 
	' Also the location must be within +/- MOVE_RADIUS_FOR_CLICK
	Dim LONG_CLICK_SECS As Double = 0.5
	
	If (Action == ScorePanel.ACTION_DOWN) Then
		'ImpLog.LogDebug("camera panel2 touch DOWN at Y: " & Y)
		ScoreBadgeLastX = X
		ScoreBadgeDownX = X
		ScoreBadgeDownTick = DateTime.Now
		ScoreBadgeMovementDone = False

	Else If (Action == ScorePanel.ACTION_UP) Then
		'ImpLog.LogDebug("camera panel2 touch UP")
		ScoreBadgeLastX = 0
		If (ScoreBadgeMovementDone) Then
			Return
		End If
		Dim ScoreBadgeUpX As Int = X
		Dim ScoreBadgeDiffX As Int = ScoreBadgeUpX - ScoreBadgeDownX
		Dim MAX_DIFF_SCORE_X As Int = 10dip
		If (ScoreBadgeDiffX > MAX_DIFF_SCORE_X) Then
			AppVars.SettingsSetViewSessionScoreOnScale(False)
			SetScoreUi
		End If
		
		If (ScoreBadgeDiffX < -MAX_DIFF_SCORE_X) Then
			AppVars.SettingsSetViewSessionScoreOnScale(True)
			SetScoreUi
		End If
		
		If (ScoreBadgeDiffX < MOVE_RADIUS_FOR_CLICK And ScoreBadgeDiffX > -MOVE_RADIUS_FOR_CLICK) Then
			' it wasn't dragged far so either a click or long click
			Dim ScoreBadgeUpTick As Long = DateTime.Now
			Dim TicksDown As Long = ScoreBadgeUpTick - ScoreBadgeDownTick
			If ((TicksDown / DateTime.TicksPerSecond) < LONG_CLICK_SECS) Then
				' We will call this a click, it wasn't too long
				ScorePanel_Click
			End If
		End If
		
	Else If (Action == ScorePanel.ACTION_MOVE) Then
		'ImpLog.LogDebug("camera panel2 touch MOVE")
		If (ScoreBadgeMovementDone) Then
			' already had a long click so don't bother processing this move any more
			Return
		End If
		
		If (ScoreBadgeLastX == 0) Then
			' We always set CamLastViewY in ACTION_DOWN so shouldn't get here, but just in case
			ScoreBadgeLastX = X
			Return
		End If
		
		' number of pixels in X direction since the last movement
		Dim DiffXFromLast As Int = ScoreBadgeLastX - X
		
		' Number of pixels in X direction from the original down action
		Dim DiffFromDownX As Int = X - ScoreBadgeDownX
		
		' Update the last X location to the one from this action
		ScoreBadgeLastX = X
		
		' the new left location for the panel
		Dim NewLeft As Int = ScorePanel.Left - DiffXFromLast
		ScorePanel.Left = NewLeft
		
		Dim ScoreBadgeCurTick As Long = DateTime.Now
		Dim TicksDown As Long = ScoreBadgeCurTick - ScoreBadgeDownTick
		If (((TicksDown / DateTime.TicksPerSecond) > LONG_CLICK_SECS)  And (DiffFromDownX < MOVE_RADIUS_FOR_CLICK And DiffFromDownX > -MOVE_RADIUS_FOR_CLICK)) Then
			' we will call this a long click and stop tracking movements until down again.
			ScorePanel_LongClick
			ScoreBadgeMovementDone = True
		End If
	
	End If

End Sub