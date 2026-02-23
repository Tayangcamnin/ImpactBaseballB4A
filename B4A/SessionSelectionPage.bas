B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=12.8
@EndOfDesignText@
Sub Class_Globals
	Private Root As B4XView 'ignore
	Private xui As XUI 'ignore
	Private SessionSelectionCustomListView As CustomListView 'ignore
	Private MultiSelectionMode As Boolean
	
	Private MenuHelper As PageMenuHelper
	
	' List of SessionBriefData representing the SessionBriefData instances
	Private SelectedSessionBriefList As List
	
	Private SessionSelectionSubmitButton As Button 'ignore
	
	Private HittingBitmap As B4XBitmap
	Private PitchingBitmap As B4XBitmap
	Private ListItemMotionBitmapWidth As Int  = 0		' width to size list item bitmap to
	Private ListItemMotionBitmapHeight As Int = 0		' height to size list item bitmap to
	
	Private Const ITEM_PANEL_HEIGHT As Int = 80dip

	Private SessionClvItemNameLabel As Label
	Private SessionClvItemMotionB4XImageView As B4XImageView
	Private SessionClvItemDateTimeLabel As Label
	Private SessionClvItemScorePanel As Panel
	Private SessionClvItemDurationLabel As Label
	
	Dim TemplateScoreVis As ScoreVis = Null
	
	Dim CurSessBriefList As List

	' Date picker templates and dialog
	Private StartDateTemplate As B4XDateTemplate
	Private EndDateTemplate As B4XDateTemplate
	Private Dialog As B4XDialog	
	Private btnStartDate As Button 'ignore
	Private btnEndDate As Button 'ignore
	Private StartDateTicks As Long
	Private EndDateTicks As Long

End Sub

'You can add more parameters here.
Public Sub Initialize As Object
	MultiSelectionMode = False
	SelectedSessionBriefList.Initialize
	CurSessBriefList.Initialize
	Return Me
End Sub

Public Sub SetMultiSelect(MultiOn As Boolean) As Boolean
	'xui.MsgboxAsync("Setting Multi-Select", "Impact Baseball")
	MultiSelectionMode = MultiOn
	If (SessionSelectionSubmitButton.IsInitialized) Then
		SessionSelectionSubmitButton.Visible = MultiSelectionMode
		
		'Set to default date once set multi selet
		SetDefaultDate
	End If
	Return MultiSelectionMode
End Sub


'This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	'load the layout to Root
	Root.LoadLayout(PageConsts.SESSION_SELECTION_LAYOUT_NAME)
	
	' Set the page background color
	Root.Color = AppConsts.DEFAULT_PAGE_BG_RGB	
	
	Dim ButDraw As ColorDrawable
	ButDraw.Initialize(AppConsts.DEFAULT_BUTTON_BG_ARGB, AppConsts.DEFAULT_BUTTON_RADIUS)
	
	SessionSelectionSubmitButton.Height = AppConsts.DEFAULT_BUTTON_HEIGHT
	
	' date picker
	StartDateTemplate.Initialize
	EndDateTemplate.Initialize
	btnStartDate.Width = 40%x
	btnStartDate.TextSize = UiHelper.ScaleText(14)
	btnEndDate.Width = 40%x
	btnEndDate.TextSize = UiHelper.ScaleText(14)
	btnStartDate.Color = AppConsts.DEFAULT_BUTTON_BG_ARGB
	btnEndDate.Color = AppConsts.DEFAULT_BUTTON_BG_ARGB
	btnEndDate.Left = 100%x - btnStartDate.Left - btnEndDate.Width
	' Default date selection
	Dialog.Initialize(Root)
	Dim cs As CSBuilder
	Dialog.Title = cs.Initialize.Size(24).Append("Select Date").PopAll
	SetDefaultDate
	SetDatePickerLightTheme
	
	SessionSelectionCustomListView.GetBase.Height = 100%y - SessionSelectionSubmitButton.Height - btnEndDate.Height - (AppConsts.DEFAULT_CONTROL_SPACING * 5)
	SessionSelectionSubmitButton.Top = 100%y - SessionSelectionSubmitButton.Height - AppConsts.DEFAULT_CONTROL_SPACING
	' setup save button
	SessionSelectionSubmitButton.Background = ButDraw
	UiHelper.HorizCenterInParent(SessionSelectionSubmitButton)
	
	
	' Setup menu helper for this page
	MenuHelper.Initialize(Me)
	MenuHelper.SetItems(MenuHelper.MENU_HOME_AND_ABOUT_ARR)
	
	
End Sub

'You can see the list of page related events in the B4XPagesManager object. The event name is B4XPage.

' Set the default date filter is today (beginning to end of today)
Private Sub SetDefaultDate
	Dim OldestSession As SessionBriefData  = Utilities.GetSessionBriefListOldest
	Dim LatestSession As SessionBriefData  = Utilities.GetSessionBriefListLatest
	StartDateTicks = OldestSession.SessionDateTimeTicks
	EndDateTicks =  LatestSession.SessionDateTimeTicks
	StartDateTemplate.Date = StartDateTicks
	EndDateTemplate.Date =  EndDateTicks
End Sub

Private Sub B4XPage_Appear
	ImpLog.LogPageAppear(B4XPages.GetPageId(Me))
	
	'This will force the template background to update to the current setting for the
	'score visualization background.  If its not set to null here then the first time the 
	'page loads it will set the background but if the user changes score visualization
	'variant in the settings page it won't change on this page to match the new setting.
	TemplateScoreVis = Null

	Dim MinFact As Double = AppVars.GetMinFactorPages
	ListItemMotionBitmapHeight = ITEM_PANEL_HEIGHT * 0.65 * MinFact
	ListItemMotionBitmapWidth = ListItemMotionBitmapHeight
	
	PitchingBitmap = xui.LoadBitmapResize(File.DirAssets, AppConsts.ASSETS_DEFAULT_PROFILE_PITCHING_FILENAME, ListItemMotionBitmapWidth, ListItemMotionBitmapHeight, True)
	HittingBitmap = xui.LoadBitmapResize(File.DirAssets, AppConsts.ASSETS_DEFAULT_PROFILE_HITTING_FILENAME, ListItemMotionBitmapWidth, ListItemMotionBitmapHeight, True)

	Dim CurAth As Athlete 
	CurAth.Initialize
	Utilities.AthleteCurrentCopyTo(CurAth)
	
	If (MultiSelectionMode) Then 
		B4XPages.SetTitle(Me, PageConsts.SESSION_SELECTION_PAGE_TITLE & "s for " & CurAth.GetDisplayText)
	Else
		B4XPages.SetTitle(Me, PageConsts.SESSION_SELECTION_PAGE_TITLE & " for " & CurAth.GetDisplayText)
	End If

	RenderSessionList

	SessionSelectionSubmitButton.Visible = MultiSelectionMode
	
End Sub

Private Sub RenderSessionList
	' get all the session Briefs for the current athlete and then filter out
	' the sessions that have a different sensor config than the current sensor config
	'Dim StartOfDayTicks As Long = DateTime.DateParse(DateTime.Date(StartDateTicks))
	'Dim EndOfDayTicks As Long = DateTime.DateParse(DateTime.Date(EndDateTicks)) + DateTime.TicksPerDay - 1
	CurSessBriefList = Utilities.SessionBriefListGetSortedSessionBriefs(StartDateTicks, EndDateTicks)

	SessionSelectionCustomListView.Clear
	SelectedSessionBriefList.Clear

	' Fill up the list with empty place holder panels that will be exchanged
	' for the actual panels	with sessinon brief info in them in the
	' Visible_range_changed event.
	Dim TempBack As ColorDrawable
	TempBack.Initialize2(Colors.Transparent, 3dip, 0dip, Colors.Black)
	For ListIndex = 0 To CurSessBriefList.Size - 1
		Dim EmptyPanel As Panel
		EmptyPanel = xui.CreatePanel("")
		EmptyPanel.Color = Colors.White
		EmptyPanel.Height = ITEM_PANEL_HEIGHT
		EmptyPanel.Width = SessionSelectionCustomListView.AsView.Width
		EmptyPanel.Background = TempBack
		SessionSelectionCustomListView.Add(EmptyPanel, CurSessBriefList.Get(ListIndex))
	Next
	UpdateDateFilterLabel
End Sub

Private Sub CreateItemPanel(SessBrief As SessionBriefData, SetScoreVisTemplate As Boolean) As Panel
	' Height for the whole list item
	Dim ItemHeight As Int = ITEM_PANEL_HEIGHT
	
	' Width for the whole list item
	Dim ItemWidth As Int = SessionSelectionCustomListView.AsView.Width
	
	Dim NewItemPanel As B4XView = xui.CreatePanel("")
	NewItemPanel.SetLayoutAnimated(20, 0, 0, ItemWidth, ItemHeight)
	NewItemPanel.LoadLayout("SessionClvItemLayout")

	' Set the height and width for the panel to hold the whole list item
	NewItemPanel.Height = ItemHeight
	NewItemPanel.Width = ItemWidth
	
	
	' The Name and date labels will be 75% of the whole width
	Dim MiddleWidth As Int = 0.70 * ItemWidth
	
	' The motion bitmap and duration stacked vertically on the left and the score on the right will each be 
	' each have a width of SideWidth and this will be calculated based on whats left after setting MiddleWidth
	Dim SideWidth As Int = (ItemWidth - MiddleWidth) / 2

	' The top row (session name and motion bitmap) will have this height
	Dim TopRowHeight As Int = ItemHeight * 0.65
	
	' The duration and date will have BottomRowHeight
	Dim BottomRowHeight As Int = ItemHeight - TopRowHeight
	

	' Session Name
	NewItemPanel.SetColorAndBorder(Colors.ARGB(255, 255, 255, 255), 1dip, Colors.ARGB(255, 0, 0, 0), 0dip)

	SessionClvItemNameLabel.Text = SessBrief.SessionName
	SessionClvItemNameLabel.Top = 0
	SessionClvItemNameLabel.Height = TopRowHeight
	UiHelper.HorizCenterAndSetWidthInParent(SessionClvItemNameLabel, MiddleWidth)
	
	' Date and Time
	Dim SessDateTime As String
	SessDateTime = DateTime.Date(SessBrief.SessionDateTimeTicks) & "  " & DateTime.Time(SessBrief.SessionDateTimeTicks)
	SessionClvItemDateTimeLabel.Text = SessDateTime
	SessionClvItemDateTimeLabel.Height = BottomRowHeight
	SessionClvItemDateTimeLabel.Top = ItemHeight - BottomRowHeight
	UiHelper.HorizCenterAndSetWidthInParent(SessionClvItemDateTimeLabel, MiddleWidth)
	
	' Motion (hitting or pitching) image
	Dim MotionBitmapToUse As B4XBitmap
	If (SessionBriefHelper.SessionBriefIsMotionPitching(SessBrief)) Then
		MotionBitmapToUse = PitchingBitmap
	Else
		MotionBitmapToUse = HittingBitmap
	End If
	
	SessionClvItemMotionB4XImageView.mBase.Height = TopRowHeight
	SessionClvItemMotionB4XImageView.mBase.Width = SideWidth
	UiHelper.VertPositionViewInRange(SessionClvItemMotionB4XImageView.mBase, 0.5, 0, TopRowHeight, False)
	UiHelper.HorizCenterViewInRange(SessionClvItemMotionB4XImageView.mBase, 0, SideWidth)
	SessionClvItemMotionB4XImageView.Bitmap = MotionBitmapToUse
	
	' session duration
	SessionClvItemDurationLabel.Width = SideWidth
	SessionClvItemDurationLabel.Height = BottomRowHeight
	UiHelper.HorizCenterViewInRange(SessionClvItemDurationLabel, 0, SideWidth)
	UiHelper.VertPositionViewInRange(SessionClvItemDurationLabel, 0.5, SessionClvItemDateTimeLabel.Top, SessionClvItemDateTimeLabel.Top + SessionClvItemDateTimeLabel.Height, False)
	SessionClvItemDurationLabel.Text = SessionBriefHelper.SessionBriefGetDurationDisplayText(SessBrief)
	
	' Score visualization
	Dim ScoreDimensionToUse As Int = SideWidth
	If (ScoreDimensionToUse > NewItemPanel.Height * 0.98) Then
		ScoreDimensionToUse = NewItemPanel.Height * 0.98
	End If
	SessionClvItemScorePanel.Width = ScoreDimensionToUse
	SessionClvItemScorePanel.Height = ScoreDimensionToUse
	UiHelper.HorizCenterViewInRange(SessionClvItemScorePanel, SideWidth + MiddleWidth, SideWidth)
	UiHelper.VertCenterViewInParent(SessionClvItemScorePanel)
	
	Dim ScoreToUse As Int
	If (AppVars.SettingsGetUseEnhancedSamples) Then
		ScoreToUse = SessBrief.SessionScoreEnh
	Else
		ScoreToUse = SessBrief.SessionScoreRaw
	End If

	If (SetScoreVisTemplate) Then
		Dim ScoreTemplate As ScoreVis
		TemplateScoreVis = ScoreTemplate
		TemplateScoreVis.Initialize(SessionClvItemScorePanel)
		TemplateScoreVis.SetupFastScore
	End If
	Dim BitmapToUse As B4XBitmap = TemplateScoreVis.GetFastScoreBitmapHolder.GetBackgroundBitmapForScore(ScoreToUse, False)
	Dim ScorePanelDraw As BitmapDrawable = SessionClvItemScorePanel.SetBackgroundImage(BitmapToUse)
	ScorePanelDraw.Gravity = Gravity.CENTER
	Dim ScoreLabel As Label
	ScoreLabel.Initialize("")
	ScoreLabel.Gravity = Gravity.CENTER
	ScoreLabel.Typeface = Typeface.DEFAULT_BOLD
	TemplateScoreVis.SetLabelToMatchFastScore(ScoreLabel)
	ScoreLabel.Text = ScoreToUse
	SessionClvItemScorePanel.AddView(ScoreLabel, ScoreLabel.Left, ScoreLabel.Top, ScoreLabel.Width, ScoreLabel.Height)
	
	Return NewItemPanel
End Sub


Private Sub B4XPage_Disappear
	ImpLog.LogPageDisappear(B4XPages.GetPageId(Me))
End Sub


' a particular item in the session list was selected.  
' Show the view session page for that item.
Private Sub SessionSelectionCustomListView_ItemClick (Index As Int, Value As Object)
	Dim SelectedPanel As Panel = SessionSelectionCustomListView.GetPanel(Index)
	
	If (MultiSelectionMode) Then
		' keep track of items selected and update list UI to match
		Dim SelSessBrief As SessionBriefData = Value
		If (SelectedSessionBriefList.Size > 0) Then
			' Make sure selected session is of same type as those in the list
			Dim ListIsHitting As Boolean = SessionBriefHelper.SessionBriefIsMotionHitting(SelectedSessionBriefList.Get(0))
			Dim SelBriefIsHitting As Boolean = SessionBriefHelper.SessionBriefIsMotionHitting(SelSessBrief)
			If (ListIsHitting <> SelBriefIsHitting) Then
				' selected session doesn't match with the rest of the selected sessions
				ImpToast.Show(Root, "Select all hitting or all pitching sessions")
				Return
			End If
			
		End If
		
		Dim IndexOfSessionBrief As Int = SelectedSessionBriefList.IndexOf(Value)
		If (IndexOfSessionBrief == -1) Then
			' not in list yet, check if room for it and if so then put it in list and change panel color
			If (SelectedSessionBriefList.Size < AppConsts.MAX_METRICS_SESSIONS) Then
				SelectedPanel.Color = AppConsts.List_ITEM_SELECTED_ARGB
				SelectedPanel.Invalidate
				SelectedSessionBriefList.Add(Value)
			Else
				ImpToast.Show(Root, "Session limit reached.  Unselect a session to try again.")
			End If
		Else
			' in list already so remove it
			SelectedSessionBriefList.RemoveAt(IndexOfSessionBrief)
			SelectedPanel.Color = SessionSelectionCustomListView.DefaultTextBackgroundColor 'AppConsts.List_ITEM_SELECTED_ARGB
			SelectedPanel.Invalidate
		End If
	Else
		' give some Feedback while this method works
		SelectedPanel.Color = AppConsts.List_ITEM_SELECTED_ARGB
		SelectedPanel.Invalidate
		Sleep(0)
		
		' Show the view session page
		Dim ViewSessPage As ViewSessionPage = B4XPages.GetPage(PageConsts.VIEW_SESSION_PAGE_ID)
		Dim SessBrief As SessionBriefData = Value
		Dim TempSess As Session = Utilities.SessionGetFromDbForSessionBrief(SessBrief)
		If (Not(TempSess == Null)) Then
			ViewSessPage.SessionToViewAssignFrom(TempSess)
			B4XPages.ShowPage(PageConsts.VIEW_SESSION_PAGE_ID)
		Else
			ImpLog.LogError("SessionSelectionPage- could not read session from DB")
			ImpToast.ShowError(Root, "Error viewing session")
		End If
		
		SelectedPanel.Color = AppConsts.List_ITEM_UNSELECTED_ARGB
	End If
	
	
End Sub


Sub b4xpage_MenuClick(Tag As String)
	MenuHelper.HandleClick(Tag)
End Sub


Private Sub SessionSelectionSubmitButton_Click
	If (SelectedSessionBriefList.Size < 1) Then
		ImpToast.Show(Root, "Select at least one session")
	Else
		Dim MetPg As MetricsPage = B4XPages.GetPage(PageConsts.METRICS_PAGE_ID)
		Dim SessList As List
		SessList.Initialize
		For Each OneBrief As SessionBriefData In SelectedSessionBriefList
			Dim OneSess As Session = Utilities.SessionGetFromDbForSessionBrief(OneBrief)
			If (Not(OneSess == Null)) Then
				SessList.Add(OneSess)
			End If
		Next
		
		MetPg.SetSessionList(SessList)
		B4XPages.ShowPage(PageConsts.METRICS_PAGE_ID)
	End If
End Sub


' called when the visible range in the list changes
Private Sub SessionSelectionCustomListView_VisibleRangeChanged (FirstIndex As Int, LastIndex As Int)
	
	For ListIndex = FirstIndex To LastIndex
		Dim CurPanel As Panel = SessionSelectionCustomListView.GetPanel(ListIndex)
		If (CurPanel.NumberOfViews == 0) Then
			' If the current panel has 0 views then it is just an empty placeholder view
			If ((ListIndex <= (CurSessBriefList.Size - 1)) And (CurSessBriefList.Size <> 0)) Then
				Dim SessBrief As SessionBriefData = CurSessBriefList.Get(ListIndex)
				Dim ItemPanel As Panel = CreateItemPanel(SessBrief, (TemplateScoreVis == Null))
				SessionSelectionCustomListView.RemoveAt(ListIndex)
				SessionSelectionCustomListView.InsertAt(ListIndex, ItemPanel, SessBrief)
			End If
		' Else it already has a proper view in it
		End If
	Next
	
End Sub

' Prompt user to select start date and perform the validation
Sub btnStartDate_Click
	Wait For (Dialog.ShowTemplate(StartDateTemplate, "", "", "CANCEL")) Complete (Result As Int)
	' Validate the startDate is not after endDate
	If (StartDateTemplate.Date > EndDateTicks) Then
		' show the error dialog
		xui.MsgboxAsync("Start date cannot be after end date.  Please reselect the dates.", "Invalid Date Selection")
		' reset to previous date
		StartDateTemplate.Date = StartDateTicks
		Return
	End If
	StartDateTicks = DateTime.DateParse(DateTime.Date(StartDateTemplate.Date))
	RenderSessionList
End Sub

' Prompt user to select end date and perform the validation
Sub btnEndDate_Click
	Wait For (Dialog.ShowTemplate(EndDateTemplate, "", "", "CANCEL")) Complete (Result As Int)
	' Validate the endDate is not before startDate
	If (EndDateTemplate.Date < StartDateTemplate.Date) Then
		' show the error dialog
		xui.MsgboxAsync("End date cannot be before start date.  Please reselect the dates.", "Invalid Date Selection")
		' reset to previous date
		EndDateTemplate.Date = EndDateTicks
		Return
	End If
	EndDateTicks = DateTime.DateParse(DateTime.Date(EndDateTemplate.Date)) + DateTime.TicksPerDay - 1
	RenderSessionList
End Sub


' Display the date text in the UI, default format follow yyy-MM-dd
Sub UpdateDateFilterLabel
	DateTime.DateFormat = "yyyy-MM-dd"
	btnStartDate.Text = $"Start: $Date{StartDateTemplate.Date}"$
	btnEndDate.Text = $"End: $Date{EndDateTemplate.Date}"$
End Sub

' Set the light theme of datepicker dialog
Sub SetDatePickerLightTheme
	Dialog.TitleBarColor = AppConsts.DEFAULT_BUTTON_BG_ARGB
	Dialog.TitleBarHeight = 40dip
	Dialog.TitleBarTextColor = xui.Color_Black
	Dialog.ButtonsColor = xui.Color_Black
	Dim TextColor As Int = AppConsts.DEFAULT_BUTTON_TEXT_ARGB
	Dialog.BackgroundColor = xui.Color_White
	Dialog.ButtonsTextColor = xui.Color_Black
	Dialog.ButtonsColor = 	AppConsts.DEFAULT_BUTTON_BG_ARGB
	Dialog.BorderColor = xui.Color_Transparent
	SetDateTemplateTheme(StartDateTemplate, TextColor)
	SetDateTemplateTheme(EndDateTemplate, TextColor)
	End Sub

' Theming the date template for light theme
Private Sub SetDateTemplateTheme(Template As B4XDateTemplate, TextColor As Int)
	Template.DaysInWeekColor = xui.Color_Black
	Template.HighlightedColor = 0xFF00CEFF
	Template.DaysInMonthColor = TextColor
	Template.lblMonth.TextColor = TextColor
	Template.lblYear.TextColor = TextColor
	Template.SelectedColor = AppConsts.DEFAULT_BUTTON_BG_ARGB
	For Each x As B4XView In Array(Template.btnMonthLeft, Template.btnMonthRight, Template.btnYearLeft, Template.btnYearRight)
		x.Color = xui.Color_Transparent
	Next	
End Sub