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
	
	Private MenuHelper As PageMenuHelper
	
	Private MetricsMusclesB4XComboBox As B4XComboBox 'ignore
	
	' pointer to passed in list.
	Private SessionList As List 
	Private MetricsForHitting As Boolean

	Private HeartRateChart As SessionMetricChart
	Private RespitoryRateChart As SessionMetricChart
	Private MuscleChart As SessionMetricChart


	Private MetricsMuscleActivationLabel As Label 'ignore
	Private MetricsHeartRateLabel As Label 'ignore
	Private MetricsRespitoryRateLabel As Label 'ignore

	Private UniversalMuscleIdsForChartList As List
	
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
	
	Dim TempHeight As Int = MuscleActiviationPanel.Height + MetricsHeartRatePanel.Height + MetricsRespitoryRatePanel.Height + (5 * AppConsts.DEFAULT_CONTROL_SPACING)
	MetricsBigPanel.RemoveView
	TempScrollView.Panel.AddView(MetricsBigPanel, 0, 0, MetricsScrollView.Width-(2*AppConsts.DEFAULT_CONTROL_SPACING), MetricsBigPanel.Height)
	MetricsScrollView.Height = 100%y
	MetricsScrollView.ScrollViewContentHeight = TempHeight
	
	' Shrinking the size of the inner panels is to prevent the very 
	' right hand side from getting cut off by the scrollview.
	' there should be Main.DEFAULT_CONTROL_SPACING dip units on
	' the left and right side of the panel hence multiply by two below
	MuscleActiviationPanel.Width = MetricsBigPanel.Width - (AppConsts.DEFAULT_CONTROL_SPACING * 2)
	MetricsHeartRatePanel.Width = MuscleActiviationPanel.Width
	MetricsRespitoryRatePanel.Width = MuscleActiviationPanel.Width

	' set up the combobox for muscles
	If (MetricsForHitting) Then
		MetricsMusclesB4XComboBox.SetItems(SessionHelper.CreateMuscleNameHittingList)
	Else
		MetricsMusclesB4XComboBox.SetItems(SessionHelper.CreateMuscleNamePitchingList)
	End If
	
	' setup save button
	Dim ComboDraw As ColorDrawable
	ComboDraw.Initialize(Colors.LightGray, AppConsts.DEFAULT_BUTTON_RADIUS)
	MetricsMusclesB4XComboBox.cmbBox.Background = ComboDraw

	UniversalMuscleIdsForChartList.Initialize
	Dim UniversalMuscleId As Int = SessionHelper.UniversalMuscleGetIdForName(MetricsMusclesB4XComboBox.SelectedItem, MetricsForHitting)
	UniversalMuscleIdsForChartList.Add(UniversalMuscleId)
	
	' Heart Rate Chart
	HeartRateChart.Initialize(MetricsHeartRatePanel)
	HeartRateChart.SetTopPad(MetricsHeartRateLabel.Top + MetricsHeartRateLabel.Height + AppConsts.DEFAULT_CONTROL_SPACING, False)
	HeartRateChart.SetBottomPad(AppConsts.DEFAULT_CONTROL_SPACING, False)
	HeartRateChart.SetRightPad(AppConsts.DEFAULT_CONTROL_SPACING, False)
	HeartRateChart.SetLeftPad(AppConsts.DEFAULT_CONTROL_SPACING, False)
	HeartRateChart.ConfigureForHeartRate
	
	' Respitory Rate Chart
	RespitoryRateChart.Initialize(MetricsRespitoryRatePanel)
	RespitoryRateChart.SetTopPad(MetricsRespitoryRateLabel.Top + MetricsRespitoryRateLabel.Height + AppConsts.DEFAULT_CONTROL_SPACING, False)
	RespitoryRateChart.SetBottomPad(AppConsts.DEFAULT_CONTROL_SPACING, False)
	RespitoryRateChart.SetRightPad(AppConsts.DEFAULT_CONTROL_SPACING, False)
	RespitoryRateChart.SetLeftPad(AppConsts.DEFAULT_CONTROL_SPACING, False)
	RespitoryRateChart.ConfigureForRespitoryRate
	
	' Muscle Activation Chart
	MuscleChart.Initialize(MuscleActiviationPanel)
	MuscleChart.SetTopPad(MetricsMusclesB4XComboBox.mBase.Top + MetricsMusclesB4XComboBox.mBase.Height + AppConsts.DEFAULT_CONTROL_SPACING, False)
	MuscleChart.SetBottomPad(AppConsts.DEFAULT_CONTROL_SPACING, False)
	MuscleChart.SetRightPad(AppConsts.DEFAULT_CONTROL_SPACING, False)
	MuscleChart.SetLeftPad(AppConsts.DEFAULT_CONTROL_SPACING, False)
	MuscleChart.ConfigureForMuscleActivation(UniversalMuscleIdsForChartList)
	
	
	
	' Setup menu helper for this page
	MenuHelper.Initialize(Me)
	MenuHelper.SetItems(MenuHelper.MENU_HOME_AND_ABOUT_ARR)
	
End Sub

'You can see the list of page related events in the B4XPagesManager object. The event name is B4XPage.

Sub b4xpage_MenuClick(Tag As String)
	MenuHelper.HandleClick(Tag)
End Sub

Sub B4XPage_Appear
	SetupMuscleCombo
	

	HeartRateChart.SetSessionList(SessionList)
	HeartRateChart.DrawChart(True)
	
	RespitoryRateChart.SetSessionList(SessionList)
	RespitoryRateChart.DrawChart(True)
	
	MuscleChart.SetSessionList(SessionList)
	MuscleChart.DrawChart(True)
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
			ComboList = SessionHelper.CreateMuscleNameHittingList
		Else
			ComboList = SessionHelper.CreateMuscleNamePitchingList
		End If
		'ComboList.InsertAt(0, "All")
		MetricsMusclesB4XComboBox.SetItems(ComboList)
	End If

End Sub

Private Sub MetricsMusclesB4XComboBox_SelectedIndexChanged (Index As Int)
	ImpLog.LogInfo("ComboBox changed****")
	UniversalMuscleIdsForChartList.Clear
	Dim UniversalMuscleId As Int = SessionHelper.UniversalMuscleGetIdForName(MetricsMusclesB4XComboBox.SelectedItem, MetricsForHitting)
	UniversalMuscleIdsForChartList.Add(UniversalMuscleId)
	
	MuscleChart.ConfigureForMuscleActivation(UniversalMuscleIdsForChartList)
	MuscleChart.DrawChart(True)
End Sub