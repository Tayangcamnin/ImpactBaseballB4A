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
	Root.Color = Main.DEFAULT_PAGE_BG_RGB
	B4XPages.SetTitle(Me, PageConsts.SESSION_SELECTION_PAGE_TITLE)
	
	'Dim SessListSize As Int = Utilities.SessionListGetSize
	
	' put some items in the list of sessions
	' NPS TODO: pull sessions from DB or filesystem
'	For index = 0 To SessListSize
'		SessionSelectionCustomListView.AddTextItem("Session 2024-07-" & index, "Obj")
'	Next
	
	' NPS TODO: create custom view for list items not just text.
	'SessionSelectionCustomListView.Add(b4x_view, obj)

	' Setup menu helper for this page
	MenuHelper.Initialize(Me)
	MenuHelper.SetItems(MenuHelper.MENU_HOME_AND_ABOUT_ARR)

End Sub

'You can see the list of page related events in the B4XPagesManager object. The event name is B4XPage.


Private Sub B4XPage_Appear
	Dim SessList As List = Utilities.SessionListGet
	SessionSelectionCustomListView.Clear
	If (SessList.Size <= 0) Then
		ToastMessageShow("No Sessions recorded for currently selected athlete", True)
	Else
		For Each Sess As Session In SessList
			Dim Name As String = Sess.GetName
			SessionSelectionCustomListView.AddTextItem(Name, Sess)
		Next
	End If

End Sub


' a particular item in the session list was selected.  
' Show the view session page for that item.
Private Sub SessionSelectionCustomListView_ItemClick (Index As Int, Value As Object)
	If (MultiSelectionMode) Then
		' Show the Metrics page
		B4XPages.ShowPage(PageConsts.METRICS_PAGE_ID)
	Else
		' Show the view session page
		B4XPages.ShowPage(PageConsts.VIEW_SESSION_PAGE_ID)
	End If
End Sub


Sub b4xpage_MenuClick(Tag As String)
	MenuHelper.HandleClick(Tag)
End Sub

