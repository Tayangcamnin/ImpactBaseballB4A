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
' Note we are assuming the default motion has been set in session helper already
Private Sub SetupBaseNameList
	If (Not(LeftVsRightBaseNameList.IsInitialized)) Then
		' Its not already been setup
		LeftVsRightBaseNameList.Initialize
	End If

	LeftVsRightBaseNameList.Clear
	Dim MuscleDisplayNameList As List
	MuscleDisplayNameList.Initialize
	MuscleDisplayNameList = SessionHelper.CreateMuscleDisplayNameDefaultList
	
	Dim MuscleNameMap As Map
	MuscleNameMap.Initialize
	Dim Index As Int
	For Index = 0 To MuscleDisplayNameList.Size - 1
		Dim MuscleNameId As String = MuscleDisplayNameList.Get(Index)
		MuscleNameMap.Put(MuscleNameId.Trim.ToLowerCase, Index)
	Next
	For Index = 0 To MuscleDisplayNameList.Size - 1
		MuscleNameId = MuscleDisplayNameList.Get(Index)
		If (MuscleNameId.Trim.ToLowerCase.StartsWith("left ")) Then
			Dim BaseName As String = MuscleNameId.Trim.SubString(5)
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
	
	SetupBaseNameList
	
	AvgOfMaxTop = SessionHelper.SensorSampleDataCreateAndInitialize
	AvgOfMaxBottom = SessionHelper.SensorSampleDataCreateAndInitialize
	
	Return SessionHelper.SessionFindAvgMax(TrendsSessionList, AvgOfMaxTop, AvgOfMaxBottom, AppVars.SettingsGetUseEnhancedSamples)
End Sub

' Adds left vs right comparison for muscle with a basename to the page.  Controls will be dynamically
' Added  to the page as needed.
' BaseName is the muscle display name for the muscle minus the "Left " or "Right " at the beginning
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


' Return the dominance of right over left for the passed base name
' The returned value is between 0 and 100 and is the number that represents
' how much more dominant the right is over the left for that muscle pair.
' if the left is more dominant then the number will be negative
' BaseName is the universal name of the muscle minus the leading "Left " or "Right "
Private Sub GetRightDomForBasename(BaseName As String) As Float
	Dim RightAvgMax As Int
	Dim LeftAvgMax As Int
	Dim RightMuscleDisplayName As String = "Right " & BaseName
	Dim LeftMuscleDisplayName As String = "Left " & BaseName
	
	Dim RightMuscleNameId As String = SessionHelper.MapMuscleDisplayNameToMuscleNameId(RightMuscleDisplayName)
	Dim LeftMuscleNameId As String = SessionHelper.MapMuscleDisplayNameToMuscleNameId(LeftMuscleDisplayName)
	
	Dim LeftUniversalMuscleId As Int = SessionHelper.UniversalMuscleGetIdForNameDefault(LeftMuscleNameId)
	Dim RightUniversalMuscleId As Int = SessionHelper.UniversalMuscleGetIdForNameDefault(RightMuscleNameId)

	LeftAvgMax = SessionHelper.UniversalMuscleIdValue(LeftUniversalMuscleId, AvgOfMaxTop, AvgOfMaxBottom)
	RightAvgMax = SessionHelper.UniversalMuscleIdValue(RightUniversalMuscleId, AvgOfMaxTop, AvgOfMaxBottom)
	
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
	ImpLog.LogPageAppear(B4XPages.GetPageId(Me))
	
	UiHelper.RemoveAllChildViewsWithTag(TrendsBigPanel, LEFT_VS_RIGHT_DYNAMIC_TAG)
	
	Dim Index As Int
	For Index = 0 To LeftVsRightBaseNameList.Size - 1
		AddLeftRightComparison(LeftVsRightBaseNameList.Get(Index), Index)
	Next
End Sub

Sub B4XPage_Disappear
	ImpLog.LogPageDisappear(B4XPages.GetPageId(Me))
End Sub


Sub b4xpage_MenuClick(Tag As String)
	If (Not(MenuHelper.HandleClick(Tag))) Then
		ImpLog.LogError("TrendsPage, Menu item " & Tag & " not handled")
	End If
End Sub


