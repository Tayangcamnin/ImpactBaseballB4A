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
	Private ListItemImgWidth As Int	= 0		' width to size list item bitmap to
	Private ListItemImgHeight As Int = 0		' height to size list item bitmap to
	
	' list of bitmaps with one for each level
	Private ScoreBitmapList As List

	Private SessionClvItemNameLabel As Label
	Private SessionClvItemMotionB4XImageView As B4XImageView
	Private SessionClvItemDateTimeLabel As Label
	Private SessionClvItemScorePanel As Panel
	
End Sub

'You can add more parameters here.
Public Sub Initialize As Object
	MultiSelectionMode = False
	SelectedSessionBriefList.Initialize
	
	ScoreBitmapList.Initialize
	Dim ScoreBitmap As B4XBitmap
	
	Dim MinFact As Double = AppVars.GetMinFactorPages
	ListItemImgWidth = 60dip * MinFact
	ListItemImgHeight = 60dip * MinFact
	
	Dim ScoreLevel As Int
	For ScoreLevel = AppConsts.MUSCLE_LEVEL_FIRST To AppConsts.MUSCLE_LEVEL_LAST
		ScoreBitmap = xui.LoadBitmapResize(File.DirAssets, "0_sess_list_score_" & ScoreLevel & ".png", ListItemImgWidth, ListItemImgHeight, True)
		ScoreBitmapList.Add(ScoreBitmap)
	Next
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
	

	PitchingBitmap = xui.LoadBitmapResize(File.DirAssets, AppConsts.ASSETS_DEFAULT_PROFILE_PITCHING_FILENAME, ListItemImgWidth, ListItemImgHeight, True)
	HittingBitmap = xui.LoadBitmapResize(File.DirAssets, AppConsts.ASSETS_DEFAULT_PROFILE_HITTING_FILENAME, ListItemImgWidth, ListItemImgHeight, True)

	

End Sub

'You can see the list of page related events in the B4XPagesManager object. The event name is B4XPage.


Private Sub B4XPage_Appear
	ImpLog.LogPageAppear(B4XPages.GetPageId(Me))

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
		For Each SessBrief As SessionBriefData In SessBriefList
			'Dim csb As CSBuilder = GetCSBuilderForSessBriefList(SessBrief)
			'SessionSelectionCustomListView.AddTextItem(csb, SessBrief)
			Dim ItemPanel As Panel = CreateItemPanel(SessBrief)
			SessionSelectionCustomListView.Add(ItemPanel, SessBrief)
		Next
	End If

	SessionSelectionSubmitButton.Visible = MultiSelectionMode
	
End Sub


Private Sub CreateItemPanel(SessBrief As SessionBriefData) As Panel
	Dim NewItemPanel As B4XView = xui.CreatePanel("")
	NewItemPanel.LoadLayout("SessionClvItemLayout")
	NewItemPanel.Height = 100dip
	NewItemPanel.Width = SessionSelectionCustomListView.AsView.Width


	' Session Name
	NewItemPanel.SetColorAndBorder(Colors.ARGB(255, 255, 255, 255), 1dip, Colors.ARGB(255, 0, 0, 0), 0dip)
	SessionClvItemNameLabel.Text = SessBrief.SessionName
	SessionClvItemNameLabel.Top = 2dip
	SessionClvItemNameLabel.Height = NewItemPanel.Height * 0.65
	UiHelper.HorizCenterAndSetWidthInParent(SessionClvItemNameLabel, 0.5 * NewItemPanel.Width)
	
	
	' Date and Time
	Dim SessDateTime As String
	SessDateTime = DateTime.Date(SessBrief.SessionDateTimeTicks) & "  " & DateTime.Time(SessBrief.SessionDateTimeTicks)
	SessionClvItemDateTimeLabel.Text = SessDateTime
	SessionClvItemDateTimeLabel.Height = NewItemPanel.Height * 0.30
	SessionClvItemDateTimeLabel.Top = NewItemPanel.Height - SessionClvItemDateTimeLabel.Height -2dip
	UiHelper.HorizCenterAndSetWidthInParent(SessionClvItemDateTimeLabel, 0.5 * NewItemPanel.Width)
	
	' Motion (hitting or pitching) image
	Dim MotionBitmapToUse As B4XBitmap
	If (SessionBriefHelper.SessionBriefIsMotionPitching(SessBrief)) Then
		MotionBitmapToUse = PitchingBitmap
	Else
		MotionBitmapToUse = HittingBitmap
	End If
	SessionClvItemMotionB4XImageView.Bitmap = MotionBitmapToUse
	UiHelper.VertCenterViewInParent(SessionClvItemMotionB4XImageView.mBase)
	
	' Score visualization
	SessionClvItemScorePanel.Color = Colors.ARGB(255, 0, 0, 255)
	SessionClvItemScorePanel.Height = NewItemPanel.Height * 0.98
	SessionClvItemScorePanel.Width = SessionClvItemScorePanel.Height
	SessionClvItemScorePanel.Left = NewItemPanel.Width - SessionClvItemScorePanel.Width - 10dip
	UiHelper.VertCenterViewInParent(SessionClvItemScorePanel)
	
	Dim TheScore As ScoreVis
	TheScore.Initialize(SessionClvItemScorePanel)
	Dim ScoreToUse As Int
	If (AppVars.SettingsGetUseEnhancedSamples) Then
		ScoreToUse = SessBrief.SessionScoreEnh
	Else
		ScoreToUse = SessBrief.SessionScoreRaw
	End If
	TheScore.SetScore(ScoreToUse, False)
	
	Return NewItemPanel
End Sub

Private Sub B4XPage_Disappear
	ImpLog.LogPageDisappear(B4XPages.GetPageId(Me))
End Sub


' Create and return a CSBuilder for a single session that can then be added to 
' a custom list view
Private Sub GetCSBuilderForSessBriefList(SessBrief As SessionBriefData) As CSBuilder

	Dim Const SessNameTextSize As Int = 30
	Dim Const OtherSessTextSize As Int = 28
	
	Dim csb As CSBuilder
	Dim SessDateTime As String
	SessDateTime = DateTime.Date(SessBrief.SessionDateTimeTicks) & "  " & DateTime.Time(SessBrief.SessionDateTimeTicks)
	csb = csb.Initialize

	Dim HeightFact As Double = AppVars.GetHeightFactorPages

	Dim BitmapToUse As B4XBitmap
	If (SessionBriefHelper.SessionBriefIsMotionPitching(SessBrief)) Then
		BitmapToUse = PitchingBitmap
	Else
		BitmapToUse = HittingBitmap
	End If
	
	Dim ScoreToUse As Int
	Dim ScoreStr As String = " - Score: " 
	If (AppVars.SettingsGetUseEnhancedSamples) Then
		ScoreToUse = SessBrief.SessionScoreEnh
	Else
		ScoreToUse = SessBrief.SessionScoreRaw
	End If
	ScoreStr = ScoreStr & ScoreToUse

	Dim ScoreLevel As Int = SessionHelper.SensorValueToMuscleLevel(ScoreToUse)
	Dim BitmapScoreToUse As B4XBitmap
	BitmapScoreToUse = ScoreBitmapList.Get(ScoreLevel)
	
	csb.Image(BitmapToUse, ListItemImgWidth, ListItemImgHeight, True).Append(" ").Image(BitmapScoreToUse, ListItemImgWidth, ListItemImgHeight, True)
	csb.Append("   ").VerticalAlign(-15dip * HeightFact).Alignment("ALIGN_CENTER")
	csb.Typeface(Typeface.DEFAULT_BOLD).Color(Colors.Black).Size(SessNameTextSize).Append(SessBrief.SessionName).Size(OtherSessTextSize).Append(ScoreStr).Alignment("ALIGN_LEFT"). _
		                              Color(Colors.DarkGray).TypeFace(Typeface.CreateNew(Typeface.SANS_SERIF, Typeface.STYLE_ITALIC)).Append(CRLF & SessDateTime). _
									  Append("   -   Duration: " & SessionBriefHelper.SessionBriefGetDurationDisplayText(SessBrief)).PopAll
	Return csb	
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