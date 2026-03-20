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
	
	

	Public Const PAGE_MODE_SELECT As Int = 1
	Public Const PAGE_MODE_SELECT_FOR_EDIT As Int = 2
	Private Const PAGE_MODE_FIRST As Int = PAGE_MODE_SELECT
	Private Const PAGE_MODE_LAST As Int = PAGE_MODE_SELECT_FOR_EDIT
	Private Const PAGE_MODE_NOT_SET As Int = PAGE_MODE_FIRST - 1
	
	
	Private CurPageMode As Int = PAGE_MODE_NOT_SET
	
	Private AthleteRowImagePanel As Panel
	Private AthleteRowImageView As B4XImageView
	Private AthleteRowFullNameLabel As Label
	Private AthleteRowNickNameLabel As Label

End Sub


' Set the page ID for the page to show after an athlete has been selected.
Private Sub SetNextPageId(NewValueForNextPageId As String) 
	NextPageId = NewValueForNextPageId
End Sub

' Next Page ID not needed, just selecting.
Private Sub ClearNextPageId()
	NextPageId = InvalidPageId
End Sub

' Get the currently set next page ID for the page to show after an athlete has been selected.
Private Sub GetNextPageId() As String
	Return NextPageId
End Sub


' Sets the page mode for the page.  This should always 
' Returns true if works or false if an invalid page mode was passed
Public Sub SetPageMode(NewPageMode As Int) As Boolean
	If ((NewPageMode < PAGE_MODE_FIRST) Or (NewPageMode > PAGE_MODE_LAST)) Then
		ImpLog.LogError("AthleteSelectionPage, SetPageMode received invalid page mode: " & NewPageMode)
		Return False
	End If
	CurPageMode = NewPageMode
	
	If (CurPageMode == PAGE_MODE_SELECT) Then
		' just selecting the current athlete
		ClearNextPageId
		
	Else If (CurPageMode == PAGE_MODE_SELECT_FOR_EDIT) Then
		' Selecting the athlete to edit.	
		SetNextPageId(PageConsts.ATHLETE_EDIT_PAGE_ID)
		
	End If
	
	Return True	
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
	Root.Color = AppConsts.DEFAULT_PAGE_BG_RGB
	
	' Set title for page
	B4XPages.SetTitle(Me, PageConsts.ATHLETE_SELECTION_PAGE_TITLE)
	
	' Setup menu helper for this page
	MenuHelper.Initialize(Me)
	MenuHelper.SetItems(MenuHelper.MENU_HOME_AND_ABOUT_ARR)

	
End Sub


Private Sub AthleteSelectionCustomListView_ItemClick (Index As Int, Value As Object)
	
	Dim SelectedPanel As Panel = AthleteSelectionCustomListView.GetPanel(Index)

	' give some Feedback while this method works
	SelectedPanel.Color = AppConsts.List_ITEM_SELECTED_ARGB
	SelectedPanel.Invalidate
	Sleep(0)
	
	Utilities.AthleteCurrentAssignFromListIndex(Index)

	' If the next page id is null then just close out this page
	If (GetNextPageId == InvalidPageId) Then
		SelectedPanel.Color = AppConsts.List_ITEM_UNSELECTED_ARGB
		ImpLog.LogInfo("Select Athlete page Item click, Next Page ID was Null")
		B4XPages.ClosePage(Me)
		Return
	End If
	
	If (Not(B4XPages.GetPage(GetNextPageId) == Null)) Then
		' The next page id seems to be valid so show it.
		If (GetNextPageId == PageConsts.ATHLETE_EDIT_PAGE_ID) Then
			Dim AthEdit As AthleteEditPage = B4XPages.GetPage(PageConsts.ATHLETE_EDIT_PAGE_ID)
			Dim TempAth As Athlete
			TempAth.Initialize
			Utilities.AthleteCurrentCopyTo(TempAth)
			AthEdit.SetAthleteToEdit(TempAth)
			AthEdit.SetPageMode(AthEdit.PAGE_MODE_EDIT)
		End If
		
		B4XPages.ShowPage(GetNextPageId)
	Else
		ImpLog.LogError("Next Page ID (" & GetNextPageId & ") is not found in AthleteSelectionCustomListView_ItemClick")
	End If
	
	SelectedPanel.Color = AppConsts.List_ITEM_UNSELECTED_ARGB
	
End Sub


Sub b4xpage_MenuClick(Tag As String)
	MenuHelper.HandleClick(Tag)
End Sub

'==============================================================
' Creates and returns a custom row view (panel) for an Athlete
' to be used inside AthleteSelectionCustomListView.
'
' This row displays:
'   - Athlete profile image (circular border)
'   - Full name (Last, First)
'   - Nickname
'
' If the athlete does not have a saved profile picture, a default
' asset image is loaded based on the athlete pitching/hitting mode.
'
' Parameters:
'   Ath (Athlete) - Athlete object to display in the row.
'
' Returns:
'   B4XView - Fully populated row panel ready to be added to the list.
'==============================================================
Private Sub CreateAthleteRow(Ath As Athlete) As B4XView
	
	'1) Create the container panel for the row item
	Dim AthleteItemPanel As B4XView = xui.CreatePanel("")
    
	'2) Set row size (IMPORTANT: must match your layout design height)
	Dim RowHeight As Int = 120dip
	AthleteItemPanel.SetLayoutAnimated(0, 0, 0, AthleteSelectionCustomListView.AsView.Width, RowHeight)

	'3) Load the custom row layout into this panel
	AthleteItemPanel.LoadLayout("AthleteRowLayout")
	
	'4) Apply row background color
	AthleteItemPanel.Color = Colors.White

	'5) Bind athlete name data to labels
	AthleteRowFullNameLabel.Text = Ath.GetLastName() & ", " & Ath.GetFirstName()
	AthleteRowFullNameLabel.TextColor = Colors.Black
	UiHelper.ScaleTextToFit(AthleteRowFullNameLabel, 10, 5dip)
	
	AthleteRowNickNameLabel.Text = Ath.GetNickName()
	AthleteRowNickNameLabel.TextColor = Colors.DarkGray
	UiHelper.ScaleTextToFit(AthleteRowNickNameLabel, 10, 5dip)
	
	'6) Configure circular border for athlete image panel
	Dim Radius As Float = AthleteRowImagePanel.Width / 2
	Dim AthleteRowImagePanelView As B4XView = AthleteRowImagePanel
	AthleteRowImagePanelView.SetColorAndBorder(xui.Color_Transparent, 3dip, xui.Color_Black, Radius)
	
	'7) Load athlete profile picture (use default if not found)
	Dim bmp As Bitmap
	If Utilities.AthleteProfilePicExists(Ath) Then
		'Use saved athlete profile picture
		bmp = Utilities.AthleteProfilePicBitmap(Ath)
	Else
		'Use default asset image based on athlete mode
		Dim AssetsImageFileName As String
		If Ath.IsMotionPitching Then
			AssetsImageFileName = AppConsts.ASSETS_DEFAULT_PROFILE_PITCHING_FILENAME
		Else
			AssetsImageFileName = AppConsts.ASSETS_DEFAULT_PROFILE_HITTING_FILENAME
		End If

		'Resize default image to fit row image view size
		bmp = LoadBitmapResize(File.DirAssets, AssetsImageFileName, _
			AthleteRowImageView.mBase.Width, AthleteRowImageView.mBase.Height, True)
	End If

	'8) Apply the bitmap to the row image view
	AthleteRowImageView.Bitmap = bmp

	'9) Return the completed row panel
	Return AthleteItemPanel
	
End Sub

Private Sub B4XPage_Appear
	ImpLog.LogPageAppear(B4XPages.GetPageId(Me))

	' Set title for page depending on mode of page
	If (CurPageMode == PAGE_MODE_SELECT) Then
		B4XPages.SetTitle(Me, "Select Athlete")
	Else if (CurPageMode == PAGE_MODE_SELECT_FOR_EDIT) Then
		B4XPages.SetTitle(Me, "Select Athlete to Edit")
	End If

	AthleteSelectionCustomListView.Clear

	Dim AthList As List = Utilities.AthleteListGetSortedAthletes()
	Dim AthList As List = Utilities.AthleteListGetSortedAthletes()
	
	For Each Ath As Athlete In AthList
		Dim RowView As B4XView = CreateAthleteRow(Ath)
		AthleteSelectionCustomListView.Add(RowView, Ath)
	Next
	
End Sub

Private Sub B4XPage_Disappear
	ImpLog.LogPageDisappear(B4XPages.GetPageId(Me))
End Sub
