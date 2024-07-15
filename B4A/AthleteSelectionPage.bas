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
	
	' Setup menu helper for this page
	MenuHelper.Initialize(Me)
	MenuHelper.SetItems(MenuHelper.MENU_HOME_AND_ABOUT_ARR)
	
End Sub

'You can see the list of page related events in the B4XPagesManager object. The event name is B4XPage.

Private Sub AthleteSelectionCustomListView_ItemClick (Index As Int, Value As Object)
	
	'Dim SelectedAth As Athlete = Value

	Utilities.AthleteSetCurrentToIndex(Index)

	'Save the currently selected athlete in the current athlete
	'Utilities.GetCurrentAthlete.CopyFrom(SelectedAth)

	' If the next page id is null then just close out this page
	If (NextPageId == InvalidPageId) Then
		ImpLog.LogInfo("Select Athlete page Item click, Next Page ID was Null")
		B4XPages.ClosePage(Me)
		Return
	End If
	
	If (Not(B4XPages.GetPage(NextPageId) == Null)) Then
		' The next page id seems to be valid so show it.
		If (NextPageId == PageConsts.ATHLETE_EDIT_PAGE_ID) Then
			Dim AthEdit As AthleteEditPage = B4XPages.GetPage(PageConsts.ATHLETE_EDIT_PAGE_ID)
			Dim TempAth As Athlete
			TempAth.Initialize
			Utilities.AthleteCurrentCopyTo(TempAth)
			AthEdit.SetAthleteToEdit(TempAth)
		End If
		
		B4XPages.ShowPage(NextPageId)
	Else
		ImpLog.LogError("Next Page ID (" & NextPageId & ") is not found in AthleteSelectionCustomListView_ItemClick")
	End If
End Sub


Sub b4xpage_MenuClick(Tag As String)
	MenuHelper.HandleClick(Tag)
End Sub


Private Sub B4XPage_Appear
	ImpLog.LogInfo("AthleteSelectionPage B4XPage_Appear")

	AthleteSelectionCustomListView.Clear

	Dim AthList As List = Utilities.AthleteListGet()
	For Each Ath As Athlete In AthList
		Dim csb As CSBuilder
		csb = csb.Initialize.Typeface(Typeface.DEFAULT_BOLD).Color(Colors.Black).Size(40).Append(Ath.GetLastName & ", " & Ath.GetFirstName). _
		                              Size(30).Color(Colors.DarkGray).TypeFace(Typeface.CreateNew(Typeface.SANS_SERIF, Typeface.STYLE_ITALIC)).Append(CRLF & Ath.GetNickName).PopAll
									  'Typeface(Typeface.FONTAWESOME).Append("fa-solid fa-baseball-bat-ball").PopAll
		AthleteSelectionCustomListView.AddTextItem(csb, Ath)
	Next
	
End Sub

Private Sub B4XPage_Disappear
	ImpLog.LogInfo("AthleteSelectionPage B4XPage_Disappear")
	
End Sub
