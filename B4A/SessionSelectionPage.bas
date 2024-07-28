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
	
End Sub

'You can add more parameters here.
Public Sub Initialize As Object
	MultiSelectionMode = False
	Return Me
End Sub

Public Sub SetMultiSelect(MultiOn As Boolean) As Boolean
	'xui.MsgboxAsync("Setting Multi-Select", "Impact Baseball")
	MultiSelectionMode = MultiOn
	Return MultiSelectionMode
End Sub

'This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	'load the layout to Root
	Root.LoadLayout(PageConsts.SESSION_SELECTION_LAYOUT_NAME)
	
	' Set the page background color
	Root.Color = AppConsts.DEFAULT_PAGE_BG_RGB
	
	' Setup menu helper for this page
	MenuHelper.Initialize(Me)
	MenuHelper.SetItems(MenuHelper.MENU_HOME_AND_ABOUT_ARR)

End Sub

'You can see the list of page related events in the B4XPagesManager object. The event name is B4XPage.


Private Sub B4XPage_Appear
	
	Dim CurAth As Athlete 
	CurAth.Initialize
	Utilities.AthleteCurrentCopyTo(CurAth)
	
	B4XPages.SetTitle(Me, PageConsts.SESSION_SELECTION_PAGE_TITLE & " for " & CurAth.GetDisplayText)


	Dim SessList As List = Utilities.SessionListGet
	SessionSelectionCustomListView.Clear


	If (SessList.Size <= 0) Then
		ToastMessageShow("No Sessions recorded for currently selected athlete", True)
	Else
		For Each Sess As Session In SessList
			'Dim Name As String = Sess.GetName
			'SessionSelectionCustomListView.AddTextItem(Name, Sess)
			Dim csb As CSBuilder
			Dim SessDateTime As String 
			SessDateTime = DateTime.Date(Sess.GetDateTimeTicks) & "  " & DateTime.Time(Sess.GetDateTimeTicks)
			csb = csb.Initialize
			'csb.Alignment("ALIGN_CENTER")
			Dim Width As Int = 60dip
			Dim Height As Int = 60dip
			Dim AssetsImageFileName As String
			If Sess.IsMotionPitching Then
				AssetsImageFileName = AppConsts.ASSETS_DEFAULT_PROFILE_PITCHING_FILENAME
			Else
				AssetsImageFileName = AppConsts.ASSETS_DEFAULT_PROFILE_HITTING_FILENAME
			End If
			csb.Image(xui.LoadBitmapResize(File.DirAssets, AssetsImageFileName, Width, Height, True), Width, Height, True)
			csb.Append("   ").VerticalAlign(-15dip).Alignment("ALIGN_CENTER")
			csb.Typeface(Typeface.DEFAULT_BOLD).Color(Colors.Black).Size(25dip).Append(Sess.GetName).Alignment("ALIGN_LEFT"). _
		                              Size(20dip).Color(Colors.DarkGray).TypeFace(Typeface.CreateNew(Typeface.SANS_SERIF, Typeface.STYLE_ITALIC)).Append(CRLF & SessDateTime). _
									  Append("   -   Duration: " & Sess.GetSessionDurationDisplayText).PopAll
									  
			SessionSelectionCustomListView.AddTextItem(csb, Sess)
			
			
		Next
	End If

End Sub


' a particular item in the session list was selected.  
' Show the view session page for that item.
Private Sub SessionSelectionCustomListView_ItemClick (Index As Int, Value As Object)
	Dim SelectedPanel As Panel = SessionSelectionCustomListView.GetPanel(Index)
	
	' give some Feedback while this method works
	SelectedPanel.Color = AppConsts.List_ITEM_SELECTED_ARGB
	SelectedPanel.Invalidate
	Sleep(0)
	
	If (MultiSelectionMode) Then
		' Show the Metrics page
		B4XPages.ShowPage(PageConsts.METRICS_PAGE_ID)
	Else
		' Show the view session page
		Dim ViewSess As ViewSessionPage = B4XPages.GetPage(PageConsts.VIEW_SESSION_PAGE_ID)
		ViewSess.SessionToViewAssignFrom(Value.As(Session))
		B4XPages.ShowPage(PageConsts.VIEW_SESSION_PAGE_ID)
	End If
	
	SelectedPanel.Color = AppConsts.List_ITEM_UNSELECTED_ARGB
End Sub


Sub b4xpage_MenuClick(Tag As String)
	MenuHelper.HandleClick(Tag)
End Sub

