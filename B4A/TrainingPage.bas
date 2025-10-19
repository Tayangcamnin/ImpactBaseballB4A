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
	Private MuscleNameIdList As List
	
	' Map of the dynamically created muscle panels to the muscle name id that it represents
	Private MusclePanelToMuscleNameIdMap As Map

	' Panel to pop up and display a list of exercises
	Private PopUpPanel As Panel 'ignore
	Private PopUpDoneButton As Button 'ignore
	Private PopUpListView As ListView 'ignore
	Private PopUpTitleLabel As Label
	Private ExerDescBBCodeView As BBCodeView 'ignore
	
	Private BigPanelTouchDownTicks As Long = -1
	Private BigPanelTouchDownX As Float
	Private BigPanelTouchDownY As Float
	
	' max movement between touch down and touch up for it to be considered a click
	Private Const CLICK_X_MAX_DELTA As Int = 5dip
	Private Const CLICK_Y_MAX_DELTA As Int = 5dip
	
	' list of muscle names IDs with average max values that indicate training is needed.
	Private MuscleNameIdsThatNeedTraining As List
	
	Private TrainingScrollView As B4XView 'ignore
	Private TrainingBigPanel As Panel 'ignore
	Private TrainingTopLabel As Label 'ignore
	
	Private ExerPanelCurMuscleNameId As String = ""
	Private TrainingDarkPanel As Panel 'ignore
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

	MuscleNameIdsThatNeedTraining.Initialize
	MusclePanelToMuscleNameIdMap.Initialize
	
	TrainingDarkPanel.Width = 100%x
	TrainingDarkPanel.Height = 100%y
	TrainingDarkPanel.Left = 0
	TrainingDarkPanel.Top = 0
	
	MenuHelper.Initialize(Me)
	MenuHelper.SetItems(MenuHelper.MENU_HOME_AND_ABOUT_ARR)
	
	PopUpPanel.Initialize("ExerListPanel")
	PopUpPanel.LoadLayout("ExerListLayout")
	ExerDescBBCodeView.TextEngine.Initialize(Root)
	ClosePopUp
	
	Dim ExerPanelDraw As ColorDrawable
	ExerPanelDraw.Initialize2(Colors.ARGB(255, 246, 246, 246), AppConsts.DEFAULT_BUTTON_RADIUS, 2, Colors.LightGray)
	PopUpPanel.Background = ExerPanelDraw

	PopUpPanel.RemoveView
	Dim PopUpPanelWidth As Int =  100%x * 0.9
	Dim PopUpPanelHeight As Int = 100%y * 0.75
	Dim PopUpPanelLeft As Int = (100%x - PopUpPanelWidth) / 2.0
	Dim PopUpPanelTop As Int = (100%y - PopUpPanelHeight) / 2.0
	Root.AddView(PopUpPanel, PopUpPanelLeft, PopUpPanelTop, PopUpPanelWidth, PopUpPanelHeight)

	Dim DoneButDraw As ColorDrawable
	DoneButDraw.Initialize2(AppConsts.DEFAULT_BUTTON_BG_ARGB, AppConsts.DEFAULT_BUTTON_RADIUS, 0, Colors.Black)
	PopUpDoneButton.Background = DoneButDraw
	PopUpDoneButton.Top = PopUpPanel.Height - PopUpDoneButton.Height - (2*AppConsts.DEFAULT_CONTROL_SPACING)
	UiHelper.HorizCenterAndSetWidthInParent(PopUpDoneButton, PopUpPanel.Width * 0.65)

	UiHelper.HorizCenterAndSetWidthInParent(PopUpListView, PopUpPanel.Width * 0.8)
	Dim ExerListDraw As ColorDrawable
	ExerListDraw.Initialize2(Colors.White, 0, 0, Colors.Black)
	PopUpListView.Background = ExerListDraw
	'ExerListView.Height = Min(ExerListPanel.Height - (ExerListView.Top - (ExerListPanel.Height - ExerListDoneButton.Top)), ExerListView.Height)
	Dim TempHeight As Int = PopUpDoneButton.Top - (PopUpListView.Top) - (AppConsts.DEFAULT_CONTROL_SPACING * 2)
	'PopUpListView.Height = Min(PopUpDoneButton.Top - PopUpListView.Top - AppConsts.DEFAULT_CONTROL_SPACING, PopUpListView.Height)
	PopUpListView.Height = TempHeight
	
	ExerDescBBCodeView.mBase.Height = PopUpListView.Height
	ExerDescBBCodeView.mBase.Width = PopUpListView.Width
	ExerDescBBCodeView.mBase.Left = PopUpListView.Left
	ExerDescBBCodeView.mBase.Top = PopUpListView.Top
	Dim PadRect As B4XRect
	PadRect.Initialize(5Dip, 5Dip, 5Dip, 5Dip)
	ExerDescBBCodeView.Padding = PadRect
	ExerDescBBCodeView.Base_Resize(PopUpListView.Width, PopUpListView.Height)
	ExerDescBBCodeView.Text = "Exercise description"
	
	UiHelper.HorizCenterAndSetWidthInParent(PopUpTitleLabel, PopUpPanel.Width)
End Sub


' Sets up our muscle name list based on the default motion
' Since SetSessionList is called 
Private Sub SetupMuscleNameList
	If (Not(MuscleNameIdList.IsInitialized)) Then
		' Its Not already been initialized
		MuscleNameIdList.Initialize
	End If

	MuscleNameIdList.Clear
	MuscleNameIdList = SessionHelper.CreateMuscleNameIdDefaultList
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
	
	Return SessionHelper.SessionFindAvgMax(TrainingSessionList, AvgOfMaxTop, AvgOfMaxBottom, AppVars.SettingsGetUseEnhancedSamples)
End Sub


' Determines if a particular muscle needs training based on it
' average top value.  If its at MUSCLE_LEVEL_HIGH or above
' then it does not need training else it does.
'Private Sub MuscleNeedsTraining(MuscleName As String) As Boolean
'	
'	Dim UniversalMuscleId As Int = SessionHelper.UniversalMuscleGetIdForNameDefault(MuscleName)
'	Dim AvgMuscleMax As Int = -1
'	AvgMuscleMax = SessionHelper.UniversalMuscleIdValue(UniversalMuscleId, AvgOfMaxTop, AvgOfMaxBottom)
'
'	Dim RetVal As Boolean = False
'	If (SessionHelper.SensorValueToMuscleLevel(AvgMuscleMax) <> AppConsts.MUSCLE_LEVEL_HIGH) Then
'		' level is not high, so we need for training
'		RetVal = True
'	End If
'	
'	Return RetVal
'End Sub


' Find and return the average muscle level for a muscle name
' MuscleName is the name of the muscle for which a level will be found
' Returns a muscle level from AppConsts.MUSCLE_LEVEL_XXX
Private Sub MuscleAvgMaxLevel(MuscleName As String) As Int 'ignore
	Dim UniversalMuscleId As Int = SessionHelper.UniversalMuscleGetIdForNameDefault(MuscleName)
	Dim AvgMuscleMax As Int = -1
	AvgMuscleMax = SessionHelper.UniversalMuscleIdValue(UniversalMuscleId, AvgOfMaxTop, AvgOfMaxBottom)

	Dim RetMuscleLevel As Int = SessionHelper.SensorValueToMuscleLevel(AvgMuscleMax)
	Return RetMuscleLevel
End Sub


' Find and return the average muscle sensor level for a muscle name
' MuscleName is the name of the muscle for which a level will be found
' Returns the average muscle sensor value from 0 to 100 
Private Sub MuscleAvgMaxSensorLevel(MuscleName As String) As Int
	Dim UniversalMuscleId As Int = SessionHelper.UniversalMuscleGetIdForNameDefault(MuscleName)
	Dim AvgMuscleMax As Int = -1
	AvgMuscleMax = SessionHelper.UniversalMuscleIdValue(UniversalMuscleId, AvgOfMaxTop, AvgOfMaxBottom)
	Return AvgMuscleMax
End Sub


' Create and return a panel and all the views inside it
' that has for training suggestions for a muscle.
' MuscleNameId is the muscle name id as defined in sessionhelper for the muscle
Private Sub CreateMusclePanel(MuscleNameId As String) As Panel

	Dim Const TITLE_LABEL_HEIGHT As Int = 45dip
	Dim Const SCORE_VIS_HEIGHT As Int = 90dip
	'Dim Const EXERCIZE_LABEL_HEIGHT As Int = 90dip
	'Dim Const MUSCLE_PANEL_HEIGHT As Int = TITLE_LABEL_HEIGHT + EXERCIZE_LABEL_HEIGHT + AppConsts.DEFAULT_CONTROL_SPACING
	Dim Const MUSCLE_PANEL_HEIGHT As Int = TITLE_LABEL_HEIGHT + SCORE_VIS_HEIGHT + AppConsts.DEFAULT_CONTROL_SPACING

	Dim OnePanel As Panel
	OnePanel.Initialize(MuscleNameId.Replace(" ", "") & "Panel")
	OnePanel.Width = TrainingBigPanel.Width
	OnePanel.Height = MUSCLE_PANEL_HEIGHT
	OnePanel.Color = Colors.Green
	OnePanel.Tag = DYNAMIC_VIEW_TAG
	
	' setup view trends button
	Dim PanDraw As ColorDrawable
	PanDraw.Initialize2(Colors.Transparent, 0, 0, Colors.Black)
	OnePanel.Background = PanDraw
	
	Dim MuscleDisplayName As String = SessionHelper.MapMuscleNameIdToMuscleDisplayName(MuscleNameId)
	
	' The muscle title Label
	Dim TitleLabel As Label
	Dim TitleLabelCsb As CSBuilder
	TitleLabelCsb.Initialize
	TitleLabelCsb.Bold.RelativeSize(1.2).Append(MuscleDisplayName).Append(": ").Underline.Append("Training").PopAll
	TitleLabel.Initialize(MuscleNameId.Replace(" ", "") & "MuscleNameLabel")
	TitleLabel.Text = TitleLabelCsb
	TitleLabel.TextSize = 20
	TitleLabel.TextColor = Colors.Black
	TitleLabel.Typeface = Typeface.DEFAULT_BOLD
	'OneLabel.Color = Colors.White
	TitleLabel.Tag = DYNAMIC_VIEW_TAG
	TitleLabel.Gravity= Bit.Or(Gravity.BOTTOM, Gravity.CENTER_HORIZONTAL)
	TitleLabel.Height = TITLE_LABEL_HEIGHT
	
	OnePanel.AddView(TitleLabel, 0, 0, OnePanel.Width, TitleLabel.Height)

	'Dim MuscleLevel As Int = MuscleAvgMaxLevel(MuscleNameId)
	Dim MuscleSensorVal As Int = MuscleAvgMaxSensorLevel(MuscleNameId)
	
	' score visualization 
	Dim ScoreVisPanel As Panel
	ScoreVisPanel.Initialize(MuscleNameId.Replace(" ", "") & "_ScoreVis")
	ScoreVisPanel.Tag = DYNAMIC_VIEW_TAG
	ScoreVisPanel.Height = SCORE_VIS_HEIGHT
	ScoreVisPanel.Width = ScoreVisPanel.Height
	Dim ScoreVisPanelLeft As Int = (OnePanel.Width / 2.0) - (ScoreVisPanel.Width/2.0)

	Dim ScoreUi As ScoreVis
	ScoreUi.Initialize(ScoreVisPanel)
	ScoreUi.SetScore(MuscleSensorVal, False)

	OnePanel.AddView(ScoreVisPanel, ScoreVisPanelLeft, TITLE_LABEL_HEIGHT, ScoreVisPanel.Width, ScoreVisPanel.Height)

	Return OnePanel

	' The muscle training Exercize Label
'	Dim ExerLabel As Label
'	Dim ExerLabelCsb As CSBuilder
'	ExerLabelCsb.Initialize
'	Dim MuscleARGB As Int = SessionHelper.MuscleLevelToARGB(MuscleLevel, AppConsts.MUSCLE_LEVEL_VERY_LOW)
'	Dim ColorText As String = SessionHelper.MuscleLevelToColorText(MuscleLevel, AppConsts.MUSCLE_LEVEL_VERY_LOW)
'	ExerLabelCsb.RelativeSize(1.2).Append("Perfermed at level: ("  & MuscleSensorVal & ") ").Color(MuscleARGB).Underline.Bold.Append(ColorText).PopAll
'	
'	ExerLabel.Initialize(MuscleNameId.Replace(" ", "") & "MuscleExerLabel")
'	ExerLabel.Text = ExerLabelCsb
'	ExerLabel.TextSize = 18
'	ExerLabel.TextColor = Colors.DarkGray
'	ExerLabel.Typeface = Typeface.DEFAULT
'	'OneLabel.Color = Colors.White
'	ExerLabel.Tag = DYNAMIC_VIEW_TAG
'	ExerLabel.Gravity= Bit.Or(Gravity.TOP, Gravity.CENTER_HORIZONTAL)
'
'	OnePanel.AddView(ExerLabel, 0, TITLE_LABEL_HEIGHT, OnePanel.Width, EXERCIZE_LABEL_HEIGHT)
	
'	Return OnePanel
End Sub



' Add a muscle name ID to MuscleNameIdsThatNeedTraining List if its needed
' Return true if the muscle needs training false if not
Private Sub AddMuscleForTrainingToListIfNeeded(MuscleNameId As String) As Boolean
	ImpLog.LogVerbose("TrainingPage, Checking on " & MuscleNameId)
	Dim RetVal As Boolean = False
	
	'If (MuscleNeedsTraining(MuscleNameId)) Then
		RetVal = True
		MuscleNameIdsThatNeedTraining.Add(MuscleNameId)
		ImpLog.LogInfo("TrainingPage, Muscle needs training: " & MuscleNameId)
	'End If
	
	Return RetVal
End Sub


'You can see the list of page related events in the B4XPagesManager object. The event name is B4XPage.
Sub B4XPage_Appear
	ImpLog.LogPageAppear(B4XPages.GetPageId(Me))

	UiHelper.RemoveAllChildViewsWithTag(TrainingBigPanel, DYNAMIC_VIEW_TAG)
	
	MuscleNameIdsThatNeedTraining.Clear
	MusclePanelToMuscleNameIdMap.Clear
	
	Dim Index As Int
	For Index = 0 To MuscleNameIdList.Size - 1
		If (AddMuscleForTrainingToListIfNeeded(MuscleNameIdList.Get(Index))) Then
			ImpLog.LogVerbose("TrainingPage, Muscle needs training: "  & MuscleNameIdList.Get(Index))
		End If
	Next

	MuscleNameIdsThatNeedTraining.Sort(True)
	
	' CurTop is the top position for the next panel to add.  its updated as panels are added.
	Dim CurTop As Int = TrainingTopLabel.Top + TrainingTopLabel.Height + AppConsts.DEFAULT_CONTROL_SPACING
	For Each MuscleNameId As String In MuscleNameIdsThatNeedTraining
		Dim OnePanel As Panel = CreateMusclePanel(MuscleNameId)
		MusclePanelToMuscleNameIdMap.Put(OnePanel, MuscleNameId)
		TrainingBigPanel.AddView(OnePanel, 0, CurTop, TrainingBigPanel.Width, OnePanel.Height)
		
		' Update the current top to be ready for the next muscle panel if there is another.
		CurTop = CurTop + OnePanel.Height + AppConsts.DEFAULT_CONTROL_SPACING
		
		' make sure the big panel is big enough to hold the muscle panels
		TrainingBigPanel.Height = CurTop + AppConsts.DEFAULT_CONTROL_SPACING
		TrainingScrollView.ScrollViewContentHeight = TrainingBigPanel.Height
	Next

End Sub

Sub B4XPage_Disappear
	ImpLog.LogPageDisappear(B4XPages.GetPageId(Me))
	ClosePopUp
End Sub


Sub b4xpage_MenuClick(Tag As String)
	If (Not(MenuHelper.HandleClick(Tag))) Then
		ImpLog.LogError("TrainingPage, Menu item " & Tag & " not handled")
	End If
End Sub


Private Sub FindMusclePanelByBigPanelXY(LocX As Int, LocY As Int) As Panel
	For Each OnePanel As Panel In MusclePanelToMuscleNameIdMap.Keys
		If ((LocY > OnePanel.Top) And (LocY < (OnePanel.Top + OnePanel.Height)) And _
			((LocX > OnePanel.Left) And (LocX < (OnePanel.Left + OnePanel.Width))))Then
			Return OnePanel
		End If
	Next
	Return Null
End Sub



Private Sub TrainingBigPanel_Touch (Action As Int, X As Float, Y As Float)
	
	Dim NowTicks As Long = DateTime.Now
	
	If (Action == TrainingBigPanel.ACTION_DOWN) Then
		BigPanelTouchDownTicks = DateTime.Now
		BigPanelTouchDownX = X
		BigPanelTouchDownY = Y
		Return
	End If
	
	If (Action == TrainingBigPanel.ACTION_UP) Then
		If (BigPanelTouchDownTicks = -1) Then
			ImpLog.LogError("TrainingPage, had a touch up event without a down first")
			Return
		End If
		
		Dim AllowedElapsedTicks As Long = (DateTime.TicksPerSecond / 4)
		If ( ((NowTicks - BigPanelTouchDownTicks) < AllowedElapsedTicks) Or _
			 ((Abs(BigPanelTouchDownX - X) < CLICK_X_MAX_DELTA) And (Abs(BigPanelTouchDownY-Y) < CLICK_Y_MAX_DELTA)) ) Then 
			ImpLog.LogVerbose("TrainingPage, had a touch down and up")

			If (IsPopUpOpen) Then
				If (  ((X>PopUpPanel.Left) And (X<(PopUpPanel.Left + PopUpPanel.Width))) And _
				      ((Y>PopUpPanel.Top) And (Y<(PopUpPanel.Top + PopUpPanel.Height)))  ) Then
					Return 
				End If
			End If

			Dim TouchedPanel As Panel = FindMusclePanelByBigPanelXY(X, Y)
			If (TouchedPanel == Null Or (Not(TouchedPanel.IsInitialized))) Then
				ImpLog.LogVerbose("TrainingPage, Touch not in muscle panel")
				Return
			End If

			If (Not(MusclePanelToMuscleNameIdMap.ContainsKey(TouchedPanel))) Then
				' Touched panel seems to be a muscle panel but its not in our map?  Punt.
				ImpLog.LogError("TrainingPage, TrainingBigPanel_Touch - Panel not mapped to a muscle Name")
				Return
			End If
	
			' if we get here then TouchedPanel is a muscle panel
			'Dim MuscleNameId As String = MusclePanelToMuscleNameIdMap.Get(TouchedPanel)
			ExerPanelCurMuscleNameId = MusclePanelToMuscleNameIdMap.Get(TouchedPanel)
			'TouchedPanel.Color = AppConsts.CORE_IMPACT_GREEN_ARGB
			ImpLog.LogVerbose("Muscle touched was: " & ExerPanelCurMuscleNameId)
			StartListMode(ExerPanelCurMuscleNameId)
			
			OpenPopUp
		End If
	End If
End Sub


Private Sub OpenPopUp
	PopUpPanel.Visible = True
	TrainingDarkPanel.Visible = True
End Sub

Private Sub ClosePopUp
	PopUpPanel.Visible = False
	TrainingDarkPanel.Visible = False
End Sub

Private Sub IsPopUpOpen As Boolean
	Return PopUpPanel.Visible
End Sub

Private Sub SetInnerTitleForExerList(MuscleNameId As String)
	Dim MuscleDisplayName As String = SessionHelper.MapMuscleNameIdToMuscleDisplayName(MuscleNameId)
	PopUpTitleLabel.Text = "Exercises for " & MuscleDisplayName
End Sub

Private Sub SetInnerTitleForExerDesc(ExersizeNameId As String)
	PopUpTitleLabel.Text = ExersizeNameId
End Sub


Private Sub PopUpDoneButton_Click
	If (PopUpListView.Visible) Then
		ClosePopUp
	Else 
		StartListMode(ExerPanelCurMuscleNameId)
	End If
End Sub


Private Sub PopUpListView_ItemClick (Position As Int, Value As Object)
	'LogColor("Clicked - " & Value, Colors.Red)
	Dim ValStr As String = Value
	If (ValStr.Length <=0 ) Then
		Return
	End If
	StartDescMode(Value)
End Sub


' display list of exersizes for a muscle
Private Sub StartListMode(MuscleNameId As String)
	PopUpListView.Visible = True
	ExerDescBBCodeView.mBase.Visible = False
	SetInnerTitleForExerList(MuscleNameId)
	PopUpDoneButton.Text = "Done"
	Dim ExerNameIdList As List = TrainingHelper.GetExerListForMuscleNameId(MuscleNameId)
	PopUpListView.Clear
	
	If (ExerNameIdList.Size <= 0) Then
		Dim csb As CSBuilder
		csb.Initialize
		csb.Color(Colors.Black).RelativeSize(AppVars.GetWidthFactorPages).Append("Check with trainer").PopAll
		PopUpListView.AddSingleLine2(csb, "")
		
	Else
		For Each ExerNameId As String In ExerNameIdList
			Dim csb As CSBuilder
			csb.Initialize
			Dim ExerDispName As String = TrainingHelper.GetExerDisplayNameForNameId(ExerNameId)
			csb.Color(Colors.Black).RelativeSize(AppVars.GetWidthFactorPages).Append(ExerDispName).PopAll
			PopUpListView.AddSingleLine2(csb, ExerNameId)
		Next
	End If
		
End Sub


' Display description of a single exersize
Private Sub StartDescMode(ExerNameId As String)
	PopUpListView.Visible = False
	ExerDescBBCodeView.mBase.Visible = True
	PopUpDoneButton.Text = "Back"
	SetInnerTitleForExerDesc(TrainingHelper.GetExerDisplayNameForNameId(ExerNameId))

	Try
		ExerDescBBCodeView.Text = TrainingHelper.GetExerciseDesc(ExerNameId, ExerDescBBCodeView.mBase.Width)
	Catch
		ExerDescBBCodeView.Text = "Could not get exercise description."
		ImpLog.LogError("Training Page: could not get exercise description for: " & ExerNameId)
	End Try
	
	ExerDescBBCodeView.Base_Resize(PopUpListView.Width, PopUpListView.Height)
	ExerDescBBCodeView.sv.ScrollViewOffsetY = 0
End Sub




Private Sub TrainingDarkPanel_Touch (Action As Int, X As Float, Y As Float)
	' do nothing here, just make sure that the touch is not passed on to anything under our dark panel
End Sub