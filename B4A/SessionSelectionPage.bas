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
	
	Private UseScoreVariantInSettings As Boolean
	Private ScoreBitmapHolder As ScoreVisBitmapHolder
	
	Dim TemplateScoreVis As ScoreVis

End Sub

'You can add more parameters here.
Public Sub Initialize As Object
	MultiSelectionMode = False
	SelectedSessionBriefList.Initialize
	UseScoreVariantInSettings = True
	Return Me
End Sub

Public Sub SetMultiSelect(MultiOn As Boolean) As Boolean
	'xui.MsgboxAsync("Setting Multi-Select", "Impact Baseball")
	MultiSelectionMode = MultiOn
	If (SessionSelectionSubmitButton.IsInitialized) Then
		SessionSelectionSubmitButton.Visible = MultiSelectionMode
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
	
	
	SessionSelectionSubmitButton.Height = AppConsts.DEFAULT_BUTTON_HEIGHT
	SessionSelectionSubmitButton.Top = 100%y - SessionSelectionSubmitButton.Height - AppConsts.DEFAULT_CONTROL_SPACING * 2
	SessionSelectionCustomListView.GetBase.Height = 100%y - SessionSelectionSubmitButton.Height - (AppConsts.DEFAULT_CONTROL_SPACING * 5)
	
	' setup save button
	Dim ButDraw As ColorDrawable
	ButDraw.Initialize(AppConsts.DEFAULT_BUTTON_BG_ARGB, AppConsts.DEFAULT_BUTTON_RADIUS)
	SessionSelectionSubmitButton.Background = ButDraw
	UiHelper.HorizCenterInParent(SessionSelectionSubmitButton)
	
	' Setup menu helper for this page
	MenuHelper.Initialize(Me)
	MenuHelper.SetItems(MenuHelper.MENU_HOME_AND_ABOUT_ARR)
	
End Sub

'You can see the list of page related events in the B4XPagesManager object. The event name is B4XPage.


Private Sub B4XPage_Appear
	ImpLog.LogPageAppear(B4XPages.GetPageId(Me))

	ScoreBitmapHolder.Initialize
	ScoreBitmapHolder.SetupForVariant(AppConsts.SCOREVIS_VARIANT_CIRCLE_ONLY, ITEM_PANEL_HEIGHT * 0.9, ITEM_PANEL_HEIGHT * 0.9)
	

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

	Dim SessBriefList As List = Utilities.SessionBriefListGetSortedSessionBriefs

	SessionSelectionCustomListView.Clear
	SelectedSessionBriefList.Clear

	If (SessBriefList.Size <= 0) Then
		ImpToast.ShowError(Root, "No Sessions recorded for currently selected athlete.")
	Else
		Dim FirstSess As Boolean = True
		For Each SessBrief As SessionBriefData In SessBriefList
			'Dim csb As CSBuilder = GetCSBuilderForSessBriefList(SessBrief)
			'SessionSelectionCustomListView.AddTextItem(csb, SessBrief)
			Dim ItemPanel As Panel = CreateItemPanel(SessBrief, FirstSess)
			FirstSess = False
			SessionSelectionCustomListView.Add(ItemPanel, SessBrief)
		Next
	End If

	SessionSelectionSubmitButton.Visible = MultiSelectionMode
	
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
	'SessionClvItemDurationLabel.Left = SessionClvItemMotionB4XImageView.mBase.Left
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

	If (UseScoreVariantInSettings) Then
		' else if using the visualization in setttings (can be slow to load if many sessions in the list.)
		If (SetScoreVisTemplate) Then
			TemplateScoreVis.Initialize(SessionClvItemScorePanel)
			TemplateScoreVis.SetupFastScore
			TemplateScoreVis.SetScoreFast(ScoreToUse)
		Else
			Dim TheScore As ScoreVis
			TheScore.Initialize(SessionClvItemScorePanel)
			TheScore.CopyFastScoreSetupFrom(TemplateScoreVis)
			TheScore.SetScoreFast(ScoreToUse)			
		End If
	Else
		' force to one hardcoded visualization (its faster to load)
		Dim BitmapToUse As B4XBitmap = ScoreBitmapHolder.GetBackgroundBitmapForScore(ScoreToUse, False)
		Dim ScorePanelDraw As BitmapDrawable = SessionClvItemScorePanel.SetBackgroundImage(BitmapToUse)
		ScorePanelDraw.Gravity = Gravity.CENTER
		Dim ScoreLabel As Label
		ScoreLabel.Initialize("")
		ScoreLabel.Text = ScoreToUse
		ScoreLabel.Gravity = Gravity.CENTER
		ScoreLabel.TextColor = Colors.Black
		ScoreLabel.TextSize = 24
		ScoreLabel.Typeface = Typeface.DEFAULT_BOLD
		SessionClvItemScorePanel.AddView(ScoreLabel, 0, 0, SessionClvItemScorePanel.Width, SessionClvItemScorePanel.Height)
	End If	
	
	Return NewItemPanel
End Sub

Private Sub B4XPage_Disappear
	ImpLog.LogPageDisappear(B4XPages.GetPageId(Me))
End Sub


'' Create and return a CSBuilder for a single session that can then be added to 
'' a custom list view
'Private Sub GetCSBuilderForSessBriefList(SessBrief As SessionBriefData) As CSBuilder
'
'	Dim Const SessNameTextSize As Int = 30
'	Dim Const OtherSessTextSize As Int = 28
'	
'	Dim csb As CSBuilder
'	Dim SessDateTime As String
'	SessDateTime = DateTime.Date(SessBrief.SessionDateTimeTicks) & "  " & DateTime.Time(SessBrief.SessionDateTimeTicks)
'	csb = csb.Initialize
'
'	Dim HeightFact As Double = AppVars.GetHeightFactorPages
'
'	Dim BitmapToUse As B4XBitmap
'	If (SessionBriefHelper.SessionBriefIsMotionPitching(SessBrief)) Then
'		BitmapToUse = PitchingBitmap
'	Else
'		BitmapToUse = HittingBitmap
'	End If
'	
'	Dim ScoreToUse As Int
'	Dim ScoreStr As String = " - Score: " 
'	If (AppVars.SettingsGetUseEnhancedSamples) Then
'		ScoreToUse = SessBrief.SessionScoreEnh
'	Else
'		ScoreToUse = SessBrief.SessionScoreRaw
'	End If
'	ScoreStr = ScoreStr & ScoreToUse
'
'	Dim ScoreLevel As Int = SessionHelper.SensorValueToMuscleLevel(ScoreToUse)
'	Dim BitmapScoreToUse As B4XBitmap
'	BitmapScoreToUse = ScoreBitmapList.Get(ScoreLevel)
'	
'	csb.Image(BitmapToUse, ListItemMotionBitmapWidth, ListItemMotionBitmapHeight, True).Append(" ").Image(BitmapScoreToUse, ListItemMotionBitmapWidth, ListItemMotionBitmapHeight, True)
'	csb.Append("   ").VerticalAlign(-15dip * HeightFact).Alignment("ALIGN_CENTER")
'	csb.Typeface(Typeface.DEFAULT_BOLD).Color(Colors.Black).Size(SessNameTextSize).Append(SessBrief.SessionName).Size(OtherSessTextSize).Append(ScoreStr).Alignment("ALIGN_LEFT"). _
'		                              Color(Colors.DarkGray).TypeFace(Typeface.CreateNew(Typeface.SANS_SERIF, Typeface.STYLE_ITALIC)).Append(CRLF & SessDateTime). _
'									  Append("   -   Duration: " & SessionBriefHelper.SessionBriefGetDurationDisplayText(SessBrief)).PopAll
'	Return csb	
'End Sub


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