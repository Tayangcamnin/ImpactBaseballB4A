B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=12.8
@EndOfDesignText@
Sub Class_Globals
	Private Root As B4XView 'ignore
	Private xui As XUI 'ignore
	
	Private MenuHelper As PageMenuHelper
	
	Private TrainingSessionList As List 'List of sessions to look at training
	Private AvgOfMaxBottom As SensorSampleData
	Private AvgOfMaxTop As SensorSampleData
	
	Private Const DYNAMIC_VIEW_TAG As String = "TrainingPageDynView"
	
	' list of strings that are muscle names 
	Private MuscleNameList As List
	
	' list of muscle names with average max values that indicate training is needed.
	Private MuscleNamesThatNeedTraining As List
	
	Private TrainingScrollView As B4XView 'ignore
	Private TrainingBigPanel As Panel 'ignore
	Private TrainingTopLabel As Label 'ignore
	
End Sub

'You can add more parameters here.
Public Sub Initialize As Object
	Return Me
End Sub

'This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	
	'load the layout to Root
	Root.LoadLayout(PageConsts.TRAINING_LAYOUT_NAME)
	
	' Set the page background color
	Root.Color = AppConsts.DEFAULT_PAGE_BG_RGB
	B4XPages.SetTitle(Me, PageConsts.TRAINING_PAGE_TITLE)
	
	' setup the scroll view
	Dim TempScrollView As ScrollView = TrainingScrollView
	TrainingBigPanel.RemoveView
	TempScrollView.Panel.AddView(TrainingBigPanel, 0, 0, TrainingScrollView.Width-(2*AppConsts.DEFAULT_CONTROL_SPACING), TrainingBigPanel.Height)
	TrainingScrollView.Height = 100%y
	TrainingScrollView.ScrollViewContentHeight = TrainingBigPanel.Height

	MuscleNamesThatNeedTraining.Initialize
	'MusclePanelList.Initialize
	
	MenuHelper.Initialize(Me)
	MenuHelper.SetItems(MenuHelper.MENU_HOME_AND_ABOUT_ARR)

End Sub


' Sets up our muscle name list based on the default motion
' Since SetSessionList is called 
Private Sub SetupMuscleNameList
	If (Not(MuscleNameList.IsInitialized)) Then
		' Its Not already been initialized
		MuscleNameList.Initialize
	End If

	MuscleNameList.Clear
	MuscleNameList = SessionHelper.CreateMuscleNameDefaultList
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
	TrainingSessionList = NewList
	Dim ForHitting As Boolean = TrainingSessionList.Get(0).As(Session).IsMotionHitting
	If (ForHitting) Then
		SessionHelper.SetDefaultMapsToHitting
	Else
		SessionHelper.SetDefaultMapsToPitching
	End If
	SetupMuscleNameList
	
	AvgOfMaxTop = SessionHelper.SensorSampleDataCreateAndInitialize
	AvgOfMaxBottom = SessionHelper.SensorSampleDataCreateAndInitialize
	
	Return SessionHelper.SessionFindAvgMax(TrainingSessionList, AvgOfMaxTop, AvgOfMaxBottom)
End Sub


' Determines if a particular muscle needs training based on it
' average top value.  If its at MUSCLE_LEVEL_HIGH or above
' then it does not need training else it does.
Private Sub MuscleNeedsTraining(MuscleName As String) As Boolean
	
	Dim UniversalMuscleId As Int = SessionHelper.UniversalMuscleGetIdForNameDefault(MuscleName)
	Dim AvgMuscleMax As Int = -1
	AvgMuscleMax = SessionHelper.UniversalMuscleIdValue(UniversalMuscleId, AvgOfMaxTop, AvgOfMaxBottom)

	Dim RetVal As Boolean = False
	If (SessionHelper.SensorValueToMuscleLevel(AvgMuscleMax) <> AppConsts.MUSCLE_LEVEL_HIGH) Then
		' level is not high, so we need for training
		RetVal = True
	End If
	
	Return RetVal
End Sub


' Create and return a panel and all the views inside it
' that for training suggestions for a muscle
Private Sub CreateMusclePanel(MuscleName As String) As Panel

	Dim Const TITLE_LABEL_HEIGHT As Int = 45dip
	Dim Const EXERCIZE_LABEL_HEIGHT As Int = 90dip
	Dim Const MUSCLE_PANEL_HEIGHT As Int = TITLE_LABEL_HEIGHT + EXERCIZE_LABEL_HEIGHT + AppConsts.DEFAULT_CONTROL_SPACING



	Dim OnePanel As Panel
	OnePanel.Initialize(MuscleName.Replace(" ", "") & "Panel")
	OnePanel.Width = TrainingBigPanel.Width
	OnePanel.Height = MUSCLE_PANEL_HEIGHT
	OnePanel.Color = Colors.Green
	OnePanel.Tag = DYNAMIC_VIEW_TAG
	
	' setup view trends button
	Dim PanDraw As ColorDrawable
	PanDraw.Initialize2(Colors.Transparent, 0, 0, Colors.Black)
	OnePanel.Background = PanDraw
	
	' The muscle title Label
	Dim TitleLabel As Label
	Dim TitleLabelCsb As CSBuilder
	TitleLabelCsb.Initialize
	TitleLabelCsb.Bold.RelativeSize(1.2).Append(MuscleName).PopAll
	TitleLabel.Initialize(MuscleName.Replace(" ", "") & "MuscleNameLabel")
	TitleLabel.Text = TitleLabelCsb
	TitleLabel.TextSize = 20
	TitleLabel.TextColor = Colors.Black
	TitleLabel.Typeface = Typeface.DEFAULT_BOLD
	'OneLabel.Color = Colors.White
	TitleLabel.Tag = DYNAMIC_VIEW_TAG
	TitleLabel.Gravity= Bit.Or(Gravity.BOTTOM, Gravity.CENTER_HORIZONTAL)
	TitleLabel.Height = TITLE_LABEL_HEIGHT
	
	OnePanel.AddView(TitleLabel, 0, 0, OnePanel.Width, TitleLabel.Height)

	' The muscle training Exercize Label
	Dim ExerList As List = TrainingHelper.GetExerListForMuscleName(MuscleName)
	
	Dim ExerLabel As Label
	Dim ExerLabelCsb As CSBuilder
	ExerLabelCsb.Initialize
	ExerLabelCsb.RelativeSize(1.2)
	Dim ExerIndex As Int
	For ExerIndex = 0 To ExerList.Size-1
		Dim OneExer As String = ExerList.Get(ExerIndex)
		ExerLabelCsb.Append(OneExer)
		If (ExerIndex < ExerList.Size -1) Then
			ExerLabelCsb.Append(", ")
		End If
	Next
	ExerLabelCsb.PopAll
	
	ExerLabel.Initialize(MuscleName.Replace(" ", "") & "MuscleExerLabel")
	ExerLabel.Text = ExerLabelCsb
	ExerLabel.TextSize = 18
	ExerLabel.TextColor = Colors.DarkGray
	ExerLabel.Typeface = Typeface.DEFAULT
	'OneLabel.Color = Colors.White
	ExerLabel.Tag = DYNAMIC_VIEW_TAG
	ExerLabel.Gravity= Bit.Or(Gravity.TOP, Gravity.CENTER_HORIZONTAL)

	OnePanel.AddView(ExerLabel, 0, TITLE_LABEL_HEIGHT, OnePanel.Width, EXERCIZE_LABEL_HEIGHT)
	
	Return OnePanel
End Sub





' Return true if the muscle needs training
Private Sub AddMuscleForTrainingToListIfNeeded(MuscleName As String) As Boolean
	ImpLog.LogVerbose("TrainingPage, Checking on " & MuscleName)
	Dim RetVal As Boolean = False
	
	If (MuscleNeedsTraining(MuscleName)) Then
		RetVal = True
		MuscleNamesThatNeedTraining.Add(MuscleName)
		ImpLog.LogInfo("TrainingPage, Muscle needs training: " & MuscleName)
	End If
	
	Return RetVal
End Sub


'You can see the list of page related events in the B4XPagesManager object. The event name is B4XPage.
Sub B4XPage_Appear
	ImpLog.LogVerbose("TrainingPage, Appear")
	
	UiHelper.RemoveAllChildViewsWithTag(TrainingBigPanel, DYNAMIC_VIEW_TAG)
	
	MuscleNamesThatNeedTraining.Clear
	'MusclePanelList.Clear
	
	Dim Index As Int
	For Index = 0 To MuscleNameList.Size - 1
		If (AddMuscleForTrainingToListIfNeeded(MuscleNameList.Get(Index))) Then
			ImpLog.LogVerbose("TrainingPage, Muscle needs training: "  & MuscleNameList.Get(Index))
		End If
	Next

	MuscleNamesThatNeedTraining.Sort(True)
	
	Dim CurTop As Int = TrainingTopLabel.Top + TrainingTopLabel.Height + AppConsts.DEFAULT_CONTROL_SPACING
	For Each MuscleName As String In MuscleNamesThatNeedTraining
		Dim OnePanel As Panel = CreateMusclePanel(MuscleName)
		'MusclePanelList.Add(OnePanel)
		TrainingBigPanel.AddView(OnePanel, 0, CurTop, TrainingBigPanel.Width, OnePanel.Height)
		CurTop = CurTop + OnePanel.Height + AppConsts.DEFAULT_CONTROL_SPACING
	Next

	
'	For Each OnePanel As Panel In MusclePanelList
'		TrainingBigPanel.AddView(OnePanel, 0, CurTop, TrainingBigPanel.Width, OnePanel.Height)
'		CurTop = CurTop + OnePanel.Height + 4
'	Next
	
End Sub

Sub B4XPage_Disappear
	ImpLog.LogVerbose("TrainingPage, Disappear")
	
End Sub


Sub b4xpage_MenuClick(Tag As String)
	If (Not(MenuHelper.HandleClick(Tag))) Then
		ImpLog.LogError("TrainingPage, Menu item " & Tag & " not handled")
	End If
End Sub

