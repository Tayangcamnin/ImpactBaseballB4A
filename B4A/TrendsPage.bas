B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=12.8
@EndOfDesignText@
Sub Class_Globals
	Private Root As B4XView 'ignore
	Private xui As XUI 'ignore
	
	Private TrendsSessionList As List 'List of sessions to look at trends
	Private TrendsForHitting As Boolean
	
	
	Private MenuHelper As PageMenuHelper
	
	Private TrendsScrollView As B4XView 'ignore
	Private TrendsBigPanel As Panel ' ignore
	
	Private MiddleLabel As Label 'ignore
	Private TrendsBottomLabel As Label 'ignore
	
	Private AvgOfMaxBottom As SensorSampleData
	Private AvgOfMaxTop As SensorSampleData
	
	' list of strings that are muscle names minus the "left" or "right" part
	' only includes muscles that do have a left and a right
	Private LeftVsRightBaseNameList As List

	Private TrendsTopLabel As Label 'ignore
	
	Private Const LEFT_VS_RIGHT_DYNAMIC_TAG As String = "Left Vs Right"
	
End Sub

'You can add more parameters here.
Public Sub Initialize As Object
	Return Me
End Sub

'This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	
	'load the layout to Root
	Root.LoadLayout(PageConsts.TRENDS_LAYOUT_NAME)

	' Set the page background color
	Root.Color = AppConsts.DEFAULT_PAGE_BG_RGB
	B4XPages.SetTitle(Me, PageConsts.TRENDS_PAGE_TITLE)

	SetupBaseNameList 
	
	' setup the scroll view	
	Dim TempScrollView As ScrollView = TrendsScrollView
	TrendsBigPanel.RemoveView
	TempScrollView.Panel.AddView(TrendsBigPanel, 0, 0, TrendsScrollView.Width-(2*AppConsts.DEFAULT_CONTROL_SPACING), TrendsBigPanel.Height)
	TrendsScrollView.Height = 100%y
	TrendsScrollView.ScrollViewContentHeight = TrendsBigPanel.Height
	
	
	MenuHelper.Initialize(Me)
	MenuHelper.SetItems(MenuHelper.MENU_HOME_AND_ABOUT_ARR)
	
End Sub

Private Sub SetupBaseNameList
	If (LeftVsRightBaseNameList.IsInitialized) Then
		' Its already been setup
		Return
	End If

	LeftVsRightBaseNameList.Initialize
	Dim MuscleNameList As List
	MuscleNameList.Initialize
	MuscleNameList = SessionHelper.CreateMuscleNameDefaultList ' SessionHelper.CreateMuscleNameHittingList
	
	Dim MuscleNameMap As Map
	MuscleNameMap.Initialize
	Dim Index As Int
	For Index = 0 To MuscleNameList.Size - 1
		Dim MuscleName As String = MuscleNameList.Get(Index)
		MuscleNameMap.Put(MuscleName.Trim.ToLowerCase, Index)
	Next
	For Index = 0 To MuscleNameList.Size - 1
		MuscleName = MuscleNameList.Get(Index)
		If (MuscleName.Trim.ToLowerCase.StartsWith("left ")) Then
			Dim BaseName As String = MuscleName.Trim.SubString(5)
			If (MuscleNameMap.ContainsKey("right " & BaseName.Trim.ToLowerCase)) Then
				' we have a base name to save
				LeftVsRightBaseNameList.Add(BaseName)
			End If
		End If
	Next
	
	For Each OneBaseName In LeftVsRightBaseNameList
		 ImpLog.LogDebug(OneBaseName)	
	Next
	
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
	TrendsSessionList = NewList
	TrendsForHitting = TrendsSessionList.Get(0).As(Session).IsMotionHitting
	If (TrendsForHitting) Then
		SessionHelper.SetDefaultMapsToHitting
	Else
		SessionHelper.SetDefaultMapsToPitching
	End If
	
	AvgOfMaxTop = SessionHelper.SensorSampleDataCreateAndInitialize
	AvgOfMaxBottom = SessionHelper.SensorSampleDataCreateAndInitialize
	
	Dim TopSumArr(SessionHelper.SESSION_TOP_NUM_SENSORS) As Long
	Dim BotSumArr(SessionHelper.SESSION_BOTTOM_NUM_SENSORS) As Long
	For Index = 0 To SessionHelper.SESSION_TOP_NUM_SENSORS - 1
		TopSumArr(Index) = 0
	Next
	For Index = 0 To SessionHelper.SESSION_BOTTOM_NUM_SENSORS - 1
		BotSumArr(Index) = 0
	Next

	' Sum all the max values 
	For Each OneSess As Session In TrendsSessionList
		Dim OneTopMaxSensorSampleData As SensorSampleData = OneSess.GetCopyOfTopMaxSensorSampleData
		Dim OneBotMaxSensorSampleData As SensorSampleData = OneSess.GetCopyOfBottomMaxSensorSampleData
		
		Dim TopArrIndex As Int = 0
		For Each TopSensorVal As Int In OneTopMaxSensorSampleData.SensorValList
			TopSumArr(TopArrIndex) = TopSumArr(TopArrIndex) + TopSensorVal
			TopArrIndex = TopArrIndex + 1
		Next

		Dim BotArrIndex As Int = 0
		For Each BotSensorVal As Int In OneBotMaxSensorSampleData.SensorValList
			BotSumArr(BotArrIndex) = BotSumArr(BotArrIndex) + BotSensorVal
			BotArrIndex = BotArrIndex + 1
		Next
	Next
	
	For Each TopSum As Long In TopSumArr
		AvgOfMaxTop.SensorValList.Add(TopSum / TrendsSessionList.Size)
	Next
	For Each BotSum As Long In BotSumArr
		AvgOfMaxBottom.SensorValList.Add(BotSum / TrendsSessionList.Size)
	Next
	Return True
End Sub


Private Sub AddLeftRightComparison(BaseName As String, Index As Int)
	Dim Const LABEL_TOP_EXTRA As Int = 50dip
	Dim Const LABEL_HEIGHT As Int = 50dip
	Dim Const SEEK_BAR_HEIGHT As Int = 40dip
	Dim Const LABEL_TOP_OFFSET As Int = TrendsTopLabel.Top + TrendsTopLabel.Height + AppConsts.DEFAULT_CONTROL_SPACING
	Dim OneLabel As Label
	OneLabel.Initialize(BaseName & "Label")
	OneLabel.Text = BaseName
	OneLabel.TextSize = 20
	OneLabel.Typeface = Typeface.DEFAULT_BOLD
	'OneLabel.Color = Colors.White	
	OneLabel.Tag = LEFT_VS_RIGHT_DYNAMIC_TAG
	OneLabel.Gravity= Bit.Or(Gravity.BOTTOM, Gravity.CENTER_HORIZONTAL)
	Dim LabelTop As Int = LABEL_TOP_OFFSET + (Index * (AppConsts.DEFAULT_CONTROL_SPACING * 2)) + (Index * LABEL_HEIGHT) + (Index * SEEK_BAR_HEIGHT) + (LABEL_TOP_EXTRA * Index)
	
	TrendsBigPanel.AddView(OneLabel, AppConsts.DEFAULT_CONTROL_SPACING, LabelTop, TrendsBigPanel.Width-AppConsts.DEFAULT_CONTROL_SPACING, LABEL_HEIGHT)
	
	Dim OneSeekBar As SeekBar
	OneSeekBar.Initialize(BaseName & "SeekBar")
	OneSeekBar.Tag = LEFT_VS_RIGHT_DYNAMIC_TAG
	OneSeekBar.Max = 100
	OneSeekBar.Value = 50
	OneSeekBar.Enabled = True
	Dim SeekBarLeft As Int = OneLabel.Left
	Dim SeekBarTop As Int = OneLabel.Top + LABEL_HEIGHT + AppConsts.DEFAULT_CONTROL_SPACING
	Dim SeekBarWidth As Int = TrendsBigPanel.Width-AppConsts.DEFAULT_CONTROL_SPACING
	TrendsBigPanel.AddView(OneSeekBar, SeekBarLeft, SeekBarTop, SeekBarWidth, SEEK_BAR_HEIGHT)
	
End Sub

'You can see the list of page related events in the B4XPagesManager object. The event name is B4XPage.

Sub B4XPage_Appear
	ImpLog.LogVerbose("TrendsPage, Appear")
	
	UiHelper.RemoveAllChildViewsWithTag(TrendsBigPanel, LEFT_VS_RIGHT_DYNAMIC_TAG)
	
	Dim Index As Int
	For Index = 0 To LeftVsRightBaseNameList.Size - 1
		AddLeftRightComparison(LeftVsRightBaseNameList.Get(Index), Index)
	Next
End Sub

Sub B4XPage_Disappear
	ImpLog.LogVerbose("TrendsPage, Disappear")
	
End Sub


Sub b4xpage_MenuClick(Tag As String)
	If (Not(MenuHelper.HandleClick(Tag))) Then
		ImpLog.LogError("TrendsPage, Menu item " & Tag & " not handled")
	End If
End Sub


