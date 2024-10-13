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
	Private SelectedSessionList As List
	
	Private SessionSelectionSubmitButton As Button 'ignore
End Sub

'You can add more parameters here.
Public Sub Initialize As Object
	MultiSelectionMode = False
	SelectedSessionList.Initialize
	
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

	Dim CurAth As Athlete 
	CurAth.Initialize
	Utilities.AthleteCurrentCopyTo(CurAth)
	
	If (MultiSelectionMode) Then 
		B4XPages.SetTitle(Me, PageConsts.SESSION_SELECTION_PAGE_TITLE & "s for " & CurAth.GetDisplayText)
	Else
		B4XPages.SetTitle(Me, PageConsts.SESSION_SELECTION_PAGE_TITLE & " for " & CurAth.GetDisplayText)
	End If

	Dim SessList As List = Utilities.SessionListGetSortedSessions
	SessionSelectionCustomListView.Clear

	SelectedSessionList.Clear


	If (SessList.Size <= 0) Then
		ToastMessageShow("No Sessions recorded for currently selected athlete.", True)
	Else
		For Each Sess As Session In SessList
			Dim csb As CSBuilder = GetCSBuilderForSessList(Sess)
			SessionSelectionCustomListView.AddTextItem(csb, Sess)
		Next
		
	End If
	SessionSelectionSubmitButton.Visible = MultiSelectionMode
End Sub


Private Sub B4XPage_Disappear
	ImpLog.LogPageDisappear(B4XPages.GetPageId(Me))
End Sub


' Create and return a CSBuilder for a single session that can then be added to 
' a custom list view
Private Sub GetCSBuilderForSessList(Sess As Session) As CSBuilder

	Dim Const SessNameTextSize As Int = 30
	Dim Const OtherSessTextSize As Int = 28
	
	Dim csb As CSBuilder
	Dim SessDateTime As String
	SessDateTime = DateTime.Date(Sess.GetDateTimeTicks) & "  " & DateTime.Time(Sess.GetDateTimeTicks)
	csb = csb.Initialize

	Dim MinFact As Double = AppVars.GetMinFactorPages
	Dim HeightFact As Double = AppVars.GetHeightFactorPages
	'Dim WidthFact As Double = AppVars.GetWidthFactorPages

	Dim ImgWidth As Int = 60dip * MinFact
	Dim ImgHeight As Int = 60dip * MinFact
	
	Dim AssetsImageFileName As String
	If Sess.IsMotionPitching Then
		AssetsImageFileName = AppConsts.ASSETS_DEFAULT_PROFILE_PITCHING_FILENAME
	Else
		AssetsImageFileName = AppConsts.ASSETS_DEFAULT_PROFILE_HITTING_FILENAME
	End If
	csb.Image(xui.LoadBitmapResize(File.DirAssets, AssetsImageFileName, ImgWidth, ImgHeight, True), ImgWidth, ImgHeight, True)
	csb.Append("   ").VerticalAlign(-15dip * HeightFact).Alignment("ALIGN_CENTER")
	csb.Typeface(Typeface.DEFAULT_BOLD).Color(Colors.Black).Size(SessNameTextSize).Append(Sess.GetName).Alignment("ALIGN_LEFT"). _
		                              Size(OtherSessTextSize).Color(Colors.DarkGray).TypeFace(Typeface.CreateNew(Typeface.SANS_SERIF, Typeface.STYLE_ITALIC)).Append(CRLF & SessDateTime). _
									  Append("   -   Duration: " & Sess.GetSessionDurationDisplayText).PopAll
	Return csb	
End Sub


' a particular item in the session list was selected.  
' Show the view session page for that item.
Private Sub SessionSelectionCustomListView_ItemClick (Index As Int, Value As Object)
	Dim SelectedPanel As Panel = SessionSelectionCustomListView.GetPanel(Index)
	
	If (MultiSelectionMode) Then
		' keep track of items selected and update list UI to match
		Dim SelSess As Session = Value
		If (SelectedSessionList.Size > 0) Then
			' Make sure selected session is of same type as those in the list
			Dim ListIsHitting As Boolean
			ListIsHitting = SelectedSessionList.Get(0).As(Session).IsMotionHitting
			If (ListIsHitting <> SelSess.IsMotionHitting) Then
				' selected session doesn't match with the rest of the selected sessions
				ToastMessageShow("Select all hitting or all pitching sessions", False)
				Return
			End If
			
		End If
		
		Dim IndexOfSession As Int = SelectedSessionList.IndexOf(Value)
		If (IndexOfSession == -1) Then
			' not in list yet, check if room for it and if so then put it in list and change panel color
			If (SelectedSessionList.Size < AppConsts.MAX_METRICS_SESSIONS) Then
				SelectedPanel.Color = AppConsts.List_ITEM_SELECTED_ARGB
				SelectedPanel.Invalidate
				SelectedSessionList.Add(Value)
			Else
				ToastMessageShow("Session limit reached.  Unselect a session to try again.", False)				
			End If
		Else
			' in list already so remove it
			SelectedSessionList.RemoveAt(IndexOfSession)
			SelectedPanel.Color = SessionSelectionCustomListView.DefaultTextBackgroundColor 'AppConsts.List_ITEM_SELECTED_ARGB
			SelectedPanel.Invalidate
		End If
	Else
		' give some Feedback while this method works
		SelectedPanel.Color = AppConsts.List_ITEM_SELECTED_ARGB
		SelectedPanel.Invalidate
		Sleep(0)
		
		' Show the view session page
		Dim ViewSess As ViewSessionPage = B4XPages.GetPage(PageConsts.VIEW_SESSION_PAGE_ID)
		ViewSess.SessionToViewAssignFrom(Value.As(Session))
		B4XPages.ShowPage(PageConsts.VIEW_SESSION_PAGE_ID)
		
		SelectedPanel.Color = AppConsts.List_ITEM_UNSELECTED_ARGB
	End If
	
	
End Sub


Sub b4xpage_MenuClick(Tag As String)
	MenuHelper.HandleClick(Tag)
End Sub


Private Sub SessionSelectionSubmitButton_Click
	If (SelectedSessionList.Size < 1) Then
		ToastMessageShow("Select at least one session", False)
	Else
		Dim MetPg As MetricsPage = B4XPages.GetPage(PageConsts.METRICS_PAGE_ID)
		MetPg.SetSessionList(SelectedSessionList)
		B4XPages.ShowPage(PageConsts.METRICS_PAGE_ID)
	End If
End Sub