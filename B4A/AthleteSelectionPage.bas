B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=12.8
@EndOfDesignText@
Sub Class_Globals
	Private Root As B4XView 'ignore
	Private xui As XUI 'ignore
	Private AthleteSelectionCustomListView As CustomListView 'ignore
	
	Private InvalidPageId As String = ""
	Private NextPageId As String = InvalidPageId
	
	Private MenuHelper As PageMenuHelper
	
End Sub


' Set the page ID for the page to show after an athlete has been selected.
Public Sub SetNextPageId(NewValueForNextPageId As String) 
	NextPageId = NewValueForNextPageId
End Sub

Public Sub ClearNextPageId()
	NextPageId = InvalidPageId
End Sub

' Get the currently set next page ID for the page to show after an athlete has been selected.
Public Sub GetNextPageId() As String
	Return NextPageId
End Sub



'You can add more parameters here.
Public Sub Initialize As Object
	Return Me
End Sub

'This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	
	'load the layout to Root
	Root.LoadLayout(PageConsts.ATHLETE_SELECTION_LAYOUT_NAME)

	' Set the page background color
	Root.Color = Main.DEFAULT_PAGE_BG_RGB
	
	' Set title for page
	B4XPages.SetTitle(Me, PageConsts.ATHLETE_SELECTION_PAGE_TITLE)
	
	
	' put some items in the list of athletes
	' NPS TODO: pull athletes from DB or filesystem
	Dim NamesArr() As String = Array As String("Bruce Stimson", "Chad Gates", "Clint Reno", "Danny Fisher", "Jess Wade", "Lucky Jackson", "Neal Smith", "Robert Cooksey", "Ross Carpenter", "Sam Taylor", "Scott Hayward", "Tulsa McLean", "Vince Everett", "Walter Gulick")
	For index = 0 To (NamesArr.Length - 1)
		AthleteSelectionCustomListView.AddTextItem(NamesArr(index), NamesArr(index))
	Next
	
	
	' Setup menu helper for this page
	MenuHelper.Initialize(Me)
	MenuHelper.SetItems(MenuHelper.MENU_HOME_AND_ABOUT_ARR)
	
End Sub

'You can see the list of page related events in the B4XPagesManager object. The event name is B4XPage.

Private Sub AthleteSelectionCustomListView_ItemClick (Index As Int, Value As Object)

	'NPS TODO: Save the currently selected athlete here

	' If the next page id is null then just close out this page
	If (NextPageId == InvalidPageId) Then
		B4XPages.ClosePage(Me)
		Return
	End If
	
	If (Not(B4XPages.GetPage(NextPageId) == Null)) Then
		' The next page id seems to be valid so show it.
		B4XPages.ShowPage(NextPageId)
	Else
		'NPS TODO make better error handling scheme to easily remove messages in final build.
		' a bad next page ID was set
		xui.MsgboxAsync("ERROR - Next Page ID (" & NextPageId & ") is not found in AthleteSelectionCustomListView_ItemClick", "Error Message")
	End If
End Sub


Sub b4xpage_MenuClick(Tag As String)
	MenuHelper.HandleClick(Tag)
End Sub
