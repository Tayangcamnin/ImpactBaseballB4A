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
	
	
	' Setup menu helper for this page
	MenuHelper.Initialize(Me)
	MenuHelper.SetItems(MenuHelper.MENU_HOME_AND_ABOUT_ARR)
	
End Sub

'You can see the list of page related events in the B4XPagesManager object. The event name is B4XPage.

Sub b4xpage_MenuClick(Tag As String)
	MenuHelper.HandleClick(Tag)
End Sub

