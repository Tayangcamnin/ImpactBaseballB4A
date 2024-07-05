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
	
	' NPS TODO: Is there a better place for this page?
	Private viewSessPage As ViewSessionPage 
	Private metsPage As MetricsPage
	
	Private MultiSelectionMode As Boolean
	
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
	Root.LoadLayout(Main.SESSION_SELECTION_LAYOUT_NAME)
	
	' Set the page background color
	Root.Color = Main.DEFAULT_PAGE_BG_RGB
	B4XPages.SetTitle(Me, Main.SESSION_SELECTION_PAGE_TITLE)
	
	' put some items in the list of sessions
	' NPS TODO: pull sessions from DB or filesystem
	For index = 0 To 25
		SessionSelectionCustomListView.AddTextItem("Session 2024-07-" & index, "Obj")
	Next
	
	' NPS TODO: create custom view for list items not just text.
	'SessionSelectionCustomListView.Add(b4x_view, obj)
	
	' Prepare the view session page
	viewSessPage.Initialize
	B4XPages.AddPage(Main.VIEW_SESSION_PAGE_ID, viewSessPage)
	
	metsPage.Initialize
	B4XPages.AddPage(Main.METRICS_PAGE_ID, metsPage)

	
End Sub

'You can see the list of page related events in the B4XPagesManager object. The event name is B4XPage.

' a particular item in the session list was selected.  
' Show the view session page for that item.
Private Sub SessionSelectionCustomListView_ItemClick (Index As Int, Value As Object)
	If (MultiSelectionMode) Then
		' Show the Metrics page
		B4XPages.ShowPage(Main.METRICS_PAGE_ID)
	Else
		' Show the view session page
		B4XPages.ShowPage(Main.VIEW_SESSION_PAGE_ID)
	End If
End Sub