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
End Sub

'You can add more parameters here.
Public Sub Initialize As Object
	Return Me
End Sub

'This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	
	'load the layout to Root
	Root.LoadLayout(Main.ATHLETE_SELECTION_LAYOUT_NAME)

	' Set the page background color
	Root.Color = Main.DEFAULT_PAGE_BG_RGB
	
	' Set title for page
	B4XPages.SetTitle(Me, Main.ATHLETE_SELECTION_PAGE_TITLE)
	
	
	' put some items in the list of athletes
	' NPS TODO: pull athletes from DB or filesystem
	Dim NamesArr() As String = Array As String("Bruce Stimson", "Chad Gates", "Clint Reno", "Danny Fisher", "Jess Wade", "Lucky Jackson", "Neal Smith", "Robert Cooksey", "Ross Carpenter", "Sam Taylor", "Scott Hayward", "Tulsa McLean", "Vince Everett", "Walter Gulick")
	For index = 0 To (NamesArr.Length - 1)
		AthleteSelectionCustomListView.AddTextItem(NamesArr(index), NamesArr(index))
	Next
	
	
End Sub

'You can see the list of page related events in the B4XPagesManager object. The event name is B4XPage.

Private Sub AthleteSelectionCustomListView_ItemClick (Index As Int, Value As Object)
	
End Sub