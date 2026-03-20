B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=12.8
@EndOfDesignText@
Sub Class_Globals
	
	Private Root As B4XView 'ignore
	Private xui As XUI 'ignore
	Private MetricsScrollView As B4XView 'ignore
	Private MuscleActiviationPanel As Panel 'ignore
	Private MetricsHeartRatePanel As Panel 'ignore
	Private MetricsRespitoryRatePanel As Panel 'ignore
	Private MetricsBigPanel As Panel 'ignore
	Private MuscleActivationPanelPlus As Panel 'ignore

	Private ViewTrendsButton As Button 'ignore
	Private TrainingButton As Button 'ignore
	
	' Panel to show which muscle is selected.
	Private MetricsBackAvatarPanel As Panel 'ignore
	Private MetricsFrontAvatarPanel As Panel 'ignore
	
	Private MenuHelper As PageMenuHelper
	
	Private MetricsMusclesB4XComboBox As B4XComboBox 'ignore
	
	' pointer to passed in list.
	Private SessionList As List 
	Private MetricsForHitting As Boolean

	Private HeartRateChart As SessionMetricStackedAreaChart
	Private RespitoryRateChart As SessionMetricStackedAreaChart
	Private MuscleChart As SessionMetricStackedAreaChart
	Private ScoreChart As SessionMetricStackedAreaChart


	Private MetricsMuscleActivationLabel As Label 'ignore
	Private MetricsHeartRateLabel As Label 'ignore
	Private MetricsRespitoryRateLabel As Label 'ignore

	Private UniversalMuscleIdsForChartList As List
	
	Private MetricsFrontAvatar As FrontAvatar
	Private MetricsBackAvatar As BackAvatar
	Private AvatarsAreExpanded As Boolean = False
	Private AvatarPanelSmallWidth As Int
	Private AvatarPanelSmallHeight As Int
	Private AvatarPanelSmallLeft As Int

	Private AvatarExpandFactor As Float = 2.75

	Private METRICS_REGULAR_MENU_OPTIONS_ARR() As String
	Private Const METRICS_MENU_TRENDS As String = "Trends"


	Private MetricsScorePanel As Panel 'ignore
	Private MetricsScoreLabel As Label 'ignore
	
	Private MetricsScorePanelPlus As Panel 'ignore
	Private MuscleActivationMetricChart As xChart
	Private RespitoryRateMetricChart As xChart
	Private HeartRateMetricChart As xChart
	Private ScoreMetricChart As xChart
	
	Private MuscleActivationBottomSpacing As Float = 100.0
	
End Sub

'You can add more parameters here.
Public Sub Initialize As Object
	Return Me
End Sub

'This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1

	'load the layout to Root
	Root.LoadLayout(PageConsts.METRICS_LAYOUT_NAME)
	
	' Set the page background color
	Root.Color = AppConsts.DEFAULT_PAGE_BG_RGB
	B4XPages.SetTitle(Me, PageConsts.METRICS_PAGE_TITLE)
	
	Dim TempScrollView As ScrollView = MetricsScrollView
	Dim TempHeight As Int = MuscleActivationPanelPlus.Height + MetricsScorePanelPlus.Height + MetricsHeartRatePanel.Height + MetricsRespitoryRatePanel.Height + (8 * AppConsts.DEFAULT_CONTROL_SPACING)
	
	MetricsBigPanel.RemoveView
	TempScrollView.Panel.AddView(MetricsBigPanel, 0, 0, MetricsScrollView.Width-(2*AppConsts.DEFAULT_CONTROL_SPACING), MetricsBigPanel.Height)
	MetricsScrollView.Height = 100%y
	MetricsScrollView.ScrollViewContentHeight = TempHeight
	
	' Shrinking the size of the inner panels is to prevent the very 
	' right hand side from getting cut off by the scrollview.
	' there should be Main.DEFAULT_CONTROL_SPACING dip units on
	' the left and right side of the panel hence multiply by two below
	MuscleActivationPanelPlus.Width = MetricsBigPanel.Width - (AppConsts.DEFAULT_CONTROL_SPACING * 2)
	MuscleActiviationPanel.Width = MetricsBigPanel.Width - (AppConsts.DEFAULT_CONTROL_SPACING * 2)
	MetricsHeartRatePanel.Width = MuscleActiviationPanel.Width
	MetricsRespitoryRatePanel.Width = MuscleActiviationPanel.Width
	'MetricsScorePanel.Width = MuscleActiviationPanel.Width

	' set up the combobox for muscles
	If (MetricsForHitting) Then
		MetricsMusclesB4XComboBox.SetItems(SessionHelper.CreateMuscleDisplayNameHittingList)
	Else
		MetricsMusclesB4XComboBox.SetItems(SessionHelper.CreateMuscleDisplayNamePitchingList)
	End If
	
	MetricsScorePanelPlus.Width = MuscleActivationPanelPlus.Width
	MetricsScorePanel.Width = MetricsBigPanel.Width - (AppConsts.DEFAULT_CONTROL_SPACING * 2)
	
	' setup muscle combo box
'	Dim ComboDraw As ColorDrawable
'	ComboDraw.Initialize(AppConsts.DEFAULT_COMBO_BG_ARGB, AppConsts.DEFAULT_COMBO_RADIUS) 'AppConsts.DEFAULT_BUTTON_RADIUS)
'	MetricsMusclesB4XComboBox.cmbBox.Background = ComboDraw

	UniversalMuscleIdsForChartList.Initialize
	Dim MuscleNameId As String = SessionHelper.MapMuscleDisplayNameToMuscleNameId(MetricsMusclesB4XComboBox.SelectedItem)
	Dim UniversalMuscleId As Int = SessionHelper.UniversalMuscleGetIdForName(MuscleNameId, MetricsForHitting)
	UniversalMuscleIdsForChartList.Add(UniversalMuscleId)
	
	' Heart Rate Chart
	HeartRateChart.Initialize(Root1, HeartRateMetricChart)
	HeartRateMetricChart.Width = MetricsHeartRatePanel.Width
	HeartRateMetricChart.Height = MetricsHeartRatePanel.Height - HeartRateMetricChart.Top - MuscleActivationBottomSpacing
	HeartRateChart.ConfigureForHeartRate
	
	
	' ScoreChart
	ScoreChart.Initialize(Root1, ScoreMetricChart)
	ScoreMetricChart.Width = MetricsScorePanel.Width
	ScoreMetricChart.Height = MetricsScorePanel.Height - ScoreMetricChart.Top - MuscleActivationBottomSpacing
	ScoreChart.ConfigureForScore
	
	
	
	' Respitory Rate Chart
	RespitoryRateChart.Initialize(Root1, RespitoryRateMetricChart)
	RespitoryRateMetricChart.Width = MetricsRespitoryRatePanel.Width
	RespitoryRateMetricChart.Height = MetricsRespitoryRatePanel.Height - RespitoryRateMetricChart.Top - MuscleActivationBottomSpacing
	RespitoryRateChart.ConfigureForRespitoryRate
	
	' Muscle Activation Chart
	' Replace with new UI
	MuscleChart.Initialize(Root1, MuscleActivationMetricChart)
	MuscleActivationMetricChart.Width = MuscleActiviationPanel.Width
	MuscleActivationMetricChart.Height = MuscleActiviationPanel.Height - MuscleActivationMetricChart.Top - MuscleActivationBottomSpacing
	MuscleChart.ConfigureForMuscleActivation(UniversalMuscleIdsForChartList)
	''MuscleActivationStackedBarChart.Bottom
	
	
	MetricsFrontAvatarPanel.Left = MetricsMusclesB4XComboBox.mBase.Left + MetricsMusclesB4XComboBox.mBase.Width + AppConsts.DEFAULT_CONTROL_SPACING
	AvatarPanelSmallWidth = MetricsFrontAvatarPanel.Width
	AvatarPanelSmallHeight = MetricsFrontAvatarPanel.Height
	AvatarPanelSmallLeft = MetricsFrontAvatarPanel.Left

	Dim PanelFrontDraw As ColorDrawable
	PanelFrontDraw.Initialize2(Colors.White, AppConsts.DEFAULT_BUTTON_RADIUS, 0, Colors.Black)
	MetricsFrontAvatarPanel.Background = PanelFrontDraw

	Dim PanelBackDraw As ColorDrawable
	PanelBackDraw.Initialize2(Colors.White, AppConsts.DEFAULT_BUTTON_RADIUS, 0, Colors.Black)
	MetricsBackAvatarPanel.Background = PanelBackDraw

	' setup view trends button
	Dim ButDraw As ColorDrawable
	ButDraw.Initialize(AppConsts.DEFAULT_BUTTON_BG_ARGB, AppConsts.DEFAULT_BUTTON_RADIUS)
	ViewTrendsButton.Background = ButDraw

	' Setup training button
	Dim TrainingButDraw As ColorDrawable
	TrainingButDraw.Initialize(AppConsts.DEFAULT_BUTTON_BG_ARGB, AppConsts.DEFAULT_BUTTON_RADIUS)
	TrainingButton.Background = TrainingButDraw
	
	' Position trends and training button
	UiHelper.HorizCenterAndSetWidthTwoInParent(ViewTrendsButton, TrainingButton, MetricsScorePanelPlus.Width * 0.3, AppConsts.DEFAULT_CONTROL_SPACING)

	ExpandAvatarPanels 'expand panels so the avatars are scaled larger and dont look pixelated when expanded
	MetricsFrontAvatar.Initialize(MetricsFrontAvatarPanel)
	MetricsFrontAvatar.LoadBitmapsAutoScale
	MetricsFrontAvatar.DrawWholeAvatar(True)
	
	MetricsBackAvatar.Initialize(MetricsBackAvatarPanel)
	MetricsBackAvatar.LoadBitmapsAutoScale
	MetricsBackAvatar.DrawWholeAvatar(True)
	ShrinkAvatarPanels ' Back to small size panels
	
	' Setup menu helper for this page
	MenuHelper.Initialize(Me)
	MenuHelper.SetItems(MenuHelper.MENU_HOME_AND_ABOUT_ARR)
	
End Sub

'You can see the list of page related events in the B4XPagesManager object. The event name is B4XPage.

Sub b4xpage_MenuClick(Tag As String)
	If (Not(MenuHelper.HandleClick(Tag))) Then
		If (Tag == METRICS_MENU_TRENDS) Then
			DoShowTrendsPage
		End If
	End If
End Sub


Private Sub DoShowTrendsPage
	'ImpToast.Show(Root, "Hit trends")
	Dim TrndPage As TrendsPage = B4XPages.GetPage(PageConsts.TRENDS_PAGE_ID)
	TrndPage.SetSessionList(SessionList)
	B4XPages.ShowPage(PageConsts.TRENDS_PAGE_ID)
End Sub

Private Sub DoShowTrainingPage
	'ImpToast.Show(Root, "TBD Training")
	Dim TrainPage As TrainingPage = B4XPages.GetPage(PageConsts.TRAINING_PAGE_ID)
	TrainPage.SetSessionList(SessionList)
	B4XPages.ShowPage(PageConsts.TRAINING_PAGE_ID)
End Sub


Sub B4XPage_Appear
	ImpLog.LogPageAppear(B4XPages.GetPageId(Me))

	SetupMuscleCombo

	ScoreChart.SetSessionList(SessionList)
	ScoreChart.DrawChart(True)

	HeartRateChart.SetSessionList(SessionList)
	HeartRateChart.DrawChart(True)
	
	RespitoryRateChart.SetSessionList(SessionList)
	RespitoryRateChart.DrawChart(True)
	
	MuscleChart.SetSessionList(SessionList)
	MuscleChart.DrawChart(True)
	
	MetricsMusclesB4XComboBox_SelectedIndexChanged(MetricsMusclesB4XComboBox.SelectedIndex)
	ShrinkAvatarPanels
	
	METRICS_REGULAR_MENU_OPTIONS_ARR = Array As String(MenuHelper.MENU_BAR_HOME, METRICS_MENU_TRENDS, MenuHelper.MENU_ABOUT)
	MenuHelper.ChangeItems(Root, METRICS_REGULAR_MENU_OPTIONS_ARR)
	
End Sub


Sub B4XPage_Disappear
	ImpLog.LogPageDisappear(B4XPages.GetPageId(Me))
End Sub

' This should be called before the page is opened.
' NewList is a pointer to a list of sessions that the page will hold on to but won't modify other than
' possibly forcing Analyze on some of the sessions in the list.
' there is an assumption that all sessions in the list are of the same type
' either hitting or pitching but not both types of sessions in the list.
Public Sub SetSessionList(NewList As List) As Boolean
	If ( (NewList == Null) Or (Not(NewList.IsInitialized)) Or (NewList.Size < 1) ) Then
		Return False
	End If
	SessionList = NewList
	MetricsForHitting = SessionList.Get(0).As(Session).IsMotionHitting
	If (MetricsForHitting) Then
		SessionHelper.SetDefaultMapsToHitting
	Else 
		SessionHelper.SetDefaultMapsToPitching
	End If
	SetupMuscleCombo
	Return True
End Sub

' Initializes the Muscles combobox if it has been initialized already.
' if it hasn't been initialized then does nothing
Private Sub SetupMuscleCombo
	If ( (SessionList == Null) Or (Not(SessionList.IsInitialized)) Or (SessionList.Size <1)) Then
		Return
	End If
	
	If (MetricsMusclesB4XComboBox.IsInitialized) Then
		
		Dim ComboList As List 
		If (MetricsForHitting) Then
			ComboList = SessionHelper.CreateMuscleDisplayNameHittingList
		Else
			ComboList = SessionHelper.CreateMuscleDisplayNamePitchingList
		End If
		'ComboList.InsertAt(0, "All")
		Dim SortedComboList As List
		SortedComboList.Initialize
		For Each MuscleDisplayName As String In ComboList
			'Dim MuscleNameStr As String = MuscleName
			SortedComboList.Add(MuscleDisplayName)
			SortedComboList.SortCaseInsensitive(True)
		Next
		MetricsMusclesB4XComboBox.SetItems(SortedComboList)
	End If

End Sub

Private Sub SetAvatarPanelsForFront
	MetricsFrontAvatarPanel.Visible = True
	MetricsFrontAvatarPanel.BringToFront
	MetricsBackAvatarPanel.Visible = False
	If (Not(AvatarsAreExpanded)) Then
		MetricsFrontAvatarPanel.Left = MetricsMusclesB4XComboBox.mBase.Left + MetricsMusclesB4XComboBox.mBase.Width + AppConsts.DEFAULT_CONTROL_SPACING
	End If
End Sub

Private Sub SetAvatarPanelsForBack
	MetricsBackAvatarPanel.Visible = True
	MetricsBackAvatarPanel.BringToFront
	MetricsFrontAvatarPanel.Visible = False
	If (Not(AvatarsAreExpanded)) Then
		MetricsBackAvatarPanel.Left = MetricsMusclesB4XComboBox.mBase.Left + MetricsMusclesB4XComboBox.mBase.Width + AppConsts.DEFAULT_CONTROL_SPACING
	End If
End Sub


Private Sub SetAvatarsForUniversalMuscleId(UniversalMuscleId As Int)
	MetricsFrontAvatar.SetAllDefaultMuscleLevels(AppConsts.MUSCLE_LEVEL_NONE, True, False)
	MetricsBackAvatar.SetAllDefaultMuscleLevels(AppConsts.MUSCLE_LEVEL_NONE, True, False)
	
	Dim FrontAvatarMuscleId As Int = FrontAvatarHelper.FT_INVALID
	Dim BackAvatarMuscleId As Int = BackAvatarHelper.BK_INVALID
	If (SessionHelper.UniversalMuscleIdIsBottom(UniversalMuscleId)) Then
		Dim BottomSensorId As Int = SessionHelper.UniversalMuscleIdToBottomMuscleId(UniversalMuscleId)
		FrontAvatarMuscleId = SessionHelper.MapDefaultBottomSensorIdToFrontAvatarMuscleId(BottomSensorId)
		If (Not(FrontAvatarMuscleId == FrontAvatarHelper.FT_INVALID)) Then
			' seem to have a front avatar id so set it
			MetricsFrontAvatar.SetMuscleLevel(FrontAvatarMuscleId, AppConsts.MUSCLE_LEVEL_HIGH, True)
			SetAvatarPanelsForFront
		Else
			' wasn't a front avatar muscle id so assume its a back avatar muscle Id
			BackAvatarMuscleId = SessionHelper.MapDefaultBottomSensorIdToBackAvatarMuscleId(BottomSensorId)
			MetricsBackAvatar.SetMuscleLevel(BackAvatarMuscleId, AppConsts.MUSCLE_LEVEL_HIGH, True)
			SetAvatarPanelsForBack
		End If
		
	Else If (SessionHelper.UniversalMuscleIdIsTop(UniversalMuscleId)) Then
		Dim TopSensorId As Int = SessionHelper.UniversalMuscleIdToTopMuscleId(UniversalMuscleId)
		FrontAvatarMuscleId = SessionHelper.MapDefaultTopSensorIdToFrontAvatarMuscleId(TopSensorId)
		If (Not(FrontAvatarMuscleId == FrontAvatarHelper.FT_INVALID)) Then
			' seem to have a front avatar id so set it
			MetricsFrontAvatar.SetMuscleLevel(FrontAvatarMuscleId, AppConsts.MUSCLE_LEVEL_HIGH, True)
			SetAvatarPanelsForFront
		Else
			' wasn't a front avatar muscle id so assume its a back avatar muscle Id
			BackAvatarMuscleId = SessionHelper.MapDefaultTopSensorIdToBackAvatarMuscleId(TopSensorId)
			MetricsBackAvatar.SetMuscleLevel(BackAvatarMuscleId, AppConsts.MUSCLE_LEVEL_HIGH, True)
			SetAvatarPanelsForBack
		End If
	End If
End Sub


Private Sub MetricsMusclesB4XComboBox_SelectedIndexChanged (Index As Int)
	ImpLog.LogInfo("Metrics Page, ComboBox changed")
	UniversalMuscleIdsForChartList.Clear
	Dim MuscleNameId As String = SessionHelper.MapMuscleDisplayNameToMuscleNameId(MetricsMusclesB4XComboBox.SelectedItem)
	Dim UniversalMuscleId As Int = SessionHelper.UniversalMuscleGetIdForName(MuscleNameId, MetricsForHitting)
	UniversalMuscleIdsForChartList.Add(UniversalMuscleId)
	
	MuscleChart.ConfigureForMuscleActivation(UniversalMuscleIdsForChartList)
	MuscleChart.DrawChart(True)
	
	SetAvatarsForUniversalMuscleId(UniversalMuscleId)

End Sub


' Expand the size of the avatar panels to be large enough to see clearly which
' muscles are highlighted.  In this state the panels may overlap and obscure
' other things on the page but it provides the user with a close up view temporarily.
Private Sub ExpandAvatarPanels
	AvatarsAreExpanded = True
	MetricsFrontAvatarPanel.Width = AvatarPanelSmallWidth * AvatarExpandFactor
	MetricsFrontAvatarPanel.Height = AvatarPanelSmallHeight * AvatarExpandFactor
	If (MetricsFrontAvatarPanel.Left + MetricsFrontAvatarPanel.Width > MuscleActiviationPanel.Width) Then
		' The avatar is exceding the right side of the screen so move it to the left enough to fit
		MetricsFrontAvatarPanel.Left = MuscleActiviationPanel.Width - MetricsFrontAvatarPanel.Width
	End If

	MetricsBackAvatarPanel.Width = AvatarPanelSmallWidth * AvatarExpandFactor
	MetricsBackAvatarPanel.Height = AvatarPanelSmallHeight * AvatarExpandFactor
	If (MetricsBackAvatarPanel.Left + MetricsBackAvatarPanel.Width > MuscleActiviationPanel.Width) Then
		' The avatar is exceding the right side of the screen so move it to the left enough to fit
		MetricsBackAvatarPanel.Left = MuscleActiviationPanel.Width - MetricsFrontAvatarPanel.Width
	End If
End Sub


' Shrink the size of the avatar panels down to a size where muscles highlighted may be visible
' but may also be too small depending on the screen size.  In this state the avatar panels must 
' not interfere/overlap any other items on the page
Private Sub ShrinkAvatarPanels
	AvatarsAreExpanded = False
	MetricsFrontAvatarPanel.Width = AvatarPanelSmallWidth 
	MetricsFrontAvatarPanel.Height = AvatarPanelSmallHeight
	MetricsFrontAvatarPanel.Left = AvatarPanelSmallLeft 
	
	MetricsBackAvatarPanel.Width = AvatarPanelSmallWidth
	MetricsBackAvatarPanel.Height = AvatarPanelSmallHeight
	MetricsBackAvatarPanel.Left = AvatarPanelSmallLeft
End Sub


' Switch the size of the Avatar panels from small to big or big to small
Private Sub ToggleAvatarPanelSize
	If (AvatarsAreExpanded) Then
		ShrinkAvatarPanels
	Else
		ExpandAvatarPanels
	End If
End Sub

' Called when the front avatar panel was clicked by user
' For this we just toggle the size of the avatar panels
Private Sub MetricsFrontAvatarPanel_Click
	ToggleAvatarPanelSize
End Sub

' Called when the back avatar panel was clicked by user
' For this we just toggle the size of the avatar panels
Private Sub MetricsBackAvatarPanel_Click
	ToggleAvatarPanelSize
End Sub

Private Sub ViewTrendsButton_Click
	DoShowTrendsPage
End Sub

Private Sub TrainingButton_Click
	DoShowTrainingPage
End Sub


Private Sub MuscleActivationMetricChart_CursorTouch (Action As Int, CursorPointIndex As Int)
	MuscleChart.CursorTouch(Action, CursorPointIndex)
End Sub

Private Sub RespitoryRateMetricChart_CursorTouch (Action As Int, CursorPointIndex As Int)
	RespitoryRateChart.CursorTouch(Action, CursorPointIndex)
End Sub

Private Sub HeartRateMetricChart_CursorTouch (Action As Int, CursorPointIndex As Int)
	HeartRateChart.CursorTouch(Action, CursorPointIndex)
End Sub

Private Sub ScoreMetricChart_CursorTouch (Action As Int, CursorPointIndex As Int)
	ScoreChart.CursorTouch(Action, CursorPointIndex)
End Sub
