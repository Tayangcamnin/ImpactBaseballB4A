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


' populates the LeftVsRightBaseNameList with BaseNames for all the muscles 
' that have a left and right version that can be compared.
' the BaseNames are the muscle names without the "Left " or "Right " at the beginning
' If the LeftVsRightBaseNameList has already been initialized then its
' assumed that its also been populated with all the basenames in which
' case this subroutine wont do anything.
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
		 ImpLog.LogInfo(OneBaseName)	
	Next
	
End Sub


' This should be called before the page is shown.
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
		Dim TopAvg As Int = Round(TopSum / TrendsSessionList.Size)
		AvgOfMaxTop.SensorValList.Add(TopAvg)
	Next
	For Each BotSum As Long In BotSumArr
		Dim BotAvg As Int = Round(BotSum / TrendsSessionList.Size)
		AvgOfMaxBottom.SensorValList.Add(BotAvg)
	Next
	Return True
End Sub

' Adds left vs right comparison for muscle with a basename to the page.  Controls will be dynamically
' Added  to the page as needed.
' BaseName is the universal name for the muscle minus the "Left " or "Right " at the beginning
' Index a zero based index that determins where the comparison will be placed on the page.  
'       if Index is zero then its the first comparison, if its 1 then its the second comparison
'       on the page and so on.
Private Sub AddLeftRightComparison(BaseName As String, Index As Int)
	Dim Const LABEL_TOP_EXTRA As Int = 30dip
	Dim Const LABEL_HEIGHT As Int = 50dip
	Dim Const LABEL_TOP_OFFSET As Int = TrendsTopLabel.Top + TrendsTopLabel.Height + AppConsts.DEFAULT_CONTROL_SPACING
	Dim OneLabel As Label
	Dim BaseMuscleCsb As CSBuilder
	BaseMuscleCsb.Initialize
	BaseMuscleCsb.Bold.RelativeSize(1.2).Append(BaseName & "s").PopAll
	OneLabel.Initialize(BaseName & "BaseNameLabel")
	OneLabel.Text = BaseMuscleCsb
	OneLabel.TextSize = 20
	OneLabel.TextColor = Colors.Black
	OneLabel.Typeface = Typeface.DEFAULT_BOLD
	'OneLabel.Color = Colors.White	
	OneLabel.Tag = LEFT_VS_RIGHT_DYNAMIC_TAG
	OneLabel.Gravity= Bit.Or(Gravity.BOTTOM, Gravity.CENTER_HORIZONTAL)
	Dim LabelTop As Int = LABEL_TOP_OFFSET + (Index * (AppConsts.DEFAULT_CONTROL_SPACING * 2)) + (Index * LABEL_HEIGHT) + (Index * LABEL_HEIGHT) + (LABEL_TOP_EXTRA * Index)
	
	TrendsBigPanel.AddView(OneLabel, AppConsts.DEFAULT_CONTROL_SPACING, LabelTop, TrendsBigPanel.Width-AppConsts.DEFAULT_CONTROL_SPACING, LABEL_HEIGHT)
	
	Dim TrendText As CSBuilder
	TrendText.Initialize
	
	Dim TwoLabel As Label
	TwoLabel.Initialize(BaseName & "SummaryLabel")
	TwoLabel.Tag = LEFT_VS_RIGHT_DYNAMIC_TAG
	TwoLabel.TextSize = 18
	TwoLabel.Typeface = Typeface.DEFAULT
	TwoLabel.TextColor = Colors.DarkGray
	TwoLabel.Gravity= Bit.Or(Gravity.TOP, Gravity.CENTER_HORIZONTAL)

	Dim LeftOrRight As String
	Dim RightDomFactor As Float = GetRightDomForBasename(BaseName)
	If (RightDomFactor == 0.0) Then
		LeftOrRight = "Neither"
	Else If (RightDomFactor > 0.0) Then
		LeftOrRight = "Right"
	Else
		LeftOrRight = "Left"
	End If
	
	Dim PercentDiff As Int = Abs(Round2(RightDomFactor * 100, 0))
	
	Dim DomLevel As String
	If (PercentDiff == 0) Then
		DomLevel = ""
	Else If (PercentDiff <= 2) Then
		DomLevel = "very slightly "
	Else If (PercentDiff <= 4) Then
		DomLevel = "slightly "
	Else If (PercentDiff <= 7) Then
		DomLevel = "moderately " 
	Else 
		DomLevel = "significantly "
	End If
	
	TrendText.Bold.Append(LeftOrRight).Pop.Append(" " & BaseName & " tends to be ").Bold.Append(DomLevel).Pop.Append("dominant (" & PercentDiff & "%)")
	TwoLabel.Text = TrendText
	
	Dim TwoLabelLeft As Int = OneLabel.Left
	Dim TwoLabelTop As Int = OneLabel.Top + LABEL_HEIGHT + AppConsts.DEFAULT_CONTROL_SPACING
	Dim TwoLabelWidth As Int = TrendsBigPanel.Width-AppConsts.DEFAULT_CONTROL_SPACING
	TrendsBigPanel.AddView(TwoLabel, TwoLabelLeft, TwoLabelTop, TwoLabelWidth, LABEL_HEIGHT)
	
End Sub


' For a Universal MuscleId, gets the value for that muscle from a passed in SensorSampleData (top and bottom)
' UniversalMuscleId is the universal muscle Id for which we want the value from the sample
' TopSensSampData is the SensorSampleData that holds the samples for all muscles from top sensor
' BotSensSampData is the SensorSampleData that holds the samples for all muscles from bottom sensor
Private Sub UniversalMuscleIdValue(UniversalMuscleId As Int, TopSensSampData As SensorSampleData, BotSensSampData As SensorSampleData) As Int
	Dim RetVal As Int = 0
	If (SessionHelper.UniversalMuscleIdIsTop(UniversalMuscleId)) Then
		' Is top muscle
		Dim TopMuscleId As Int = SessionHelper.UniversalMuscleIdToTopMuscleId(UniversalMuscleId)
		RetVal = TopSensSampData.SensorValList.Get(TopMuscleId)
	Else
		' must be bottom
		Dim BotMuscleId As Int = SessionHelper.UniversalMuscleIdToBottomMuscleId(UniversalMuscleId)
		RetVal = BotSensSampData.SensorValList.Get(BotMuscleId)
	End If
	Return RetVal
End Sub


' Return the dominance of right over left for the passed base name
' The returned value is between 0 and 100 and is the number that represents
' how much more dominant the right is over the left for that muscle pair.
' if the left is more dominant then the number will be negative
' BaseName is the universal name of the muscle minus the leading "Left " or "Right "
Private Sub GetRightDomForBasename(BaseName As String) As Float
	Dim RightAvgMax As Int
	Dim LeftAvgMax As Int
	Dim RightMuscleName As String = "Right " & BaseName
	Dim LeftMuscleName As String = "Left " & BaseName
	
	Dim LeftUniversalMuscleId As Int = SessionHelper.UniversalMuscleGetIdForNameDefault(LeftMuscleName)
	Dim RightUniversalMuscleId As Int = SessionHelper.UniversalMuscleGetIdForNameDefault(RightMuscleName)

	LeftAvgMax = UniversalMuscleIdValue(LeftUniversalMuscleId, AvgOfMaxTop, AvgOfMaxBottom)
	RightAvgMax = UniversalMuscleIdValue(RightUniversalMuscleId, AvgOfMaxTop, AvgOfMaxBottom)
	
	If (LeftAvgMax == 0) Then
		If (RightAvgMax == 0) Then
			' they are both zero tso the dominance is zero
			Return 0.0
		Else
			' just return 100% rather than do a divide by zero below
			Return 1.0
		End If
	End If
	
	Return (RightAvgMax - LeftAvgMax) / LeftAvgMax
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


