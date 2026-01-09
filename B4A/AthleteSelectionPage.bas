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


' Call to ad a tabstop to a CSBuilder
' Dont call from within Activity_Create unless you add a 
' Sleep(0) before callsub3
Sub SetTabStopForAthListCSBuilder(cs As CSBuilder, StopPos As Int)
	CallSub3(Me, "ASP_AddOneTabStop", cs, StopPos) 
End Sub


' This should only be called via CallSub3 like this:
'	CallSub3(Me, "ASP_AddOneTabStop", cs, StopPos) 
Sub ASP_AddOneTabStop(cs As Object, TheStop As Int)
	Dim span As JavaObject
	span.InitializeNewInstance("android.text.style.TabStopSpan.Standard", Array(TheStop))
	Dim jo As JavaObject = cs
	jo.RunMethod("open", Array(span))
End Sub


' Create and return a CSBuilder for a athlete that can then be added to 
' a custom list view
Private Sub GetCSBuilderForAthList(Ath As Athlete) As CSBuilder
	
	Dim Const AthDispNameTextSize As Int = 30
	Dim Const OtherTextSize As Int = 28

	
	Dim MinFactor As Double = AppVars.GetMinFactorPages
	Dim HeightFactor As Double = AppVars.GetHeightFactorPages
	'Dim WidthFact As Double = AppVars.GetWidthFactorPages

	Dim ImgWidth As Int = Max(120dip * MinFactor, 45dip)
	Dim ImgHeight As Int = Max(120dip * MinFactor, 45dip)
	
	Dim bmp As Bitmap
	If File.Exists(File.DirInternal, Ath.GetAvatarFileName) Then
		bmp = LoadBitmapResize(File.DirInternal, Ath.GetAvatarFileName, ImgWidth, ImgHeight, True)
	Else
		Dim AssetsImageFileName As String
		If Ath.IsMotionPitching Then
			AssetsImageFileName = AppConsts.ASSETS_DEFAULT_PROFILE_PITCHING_FILENAME
		Else
			AssetsImageFileName = AppConsts.ASSETS_DEFAULT_PROFILE_HITTING_FILENAME
		End If
		
		bmp = LoadBitmapResize(File.DirAssets, AssetsImageFileName, ImgWidth, ImgHeight, True)
	End If
	
	Dim csb As CSBuilder
	csb.Initialize

	csb.Image(bmp, ImgWidth, ImgHeight, True)
	SetTabStopForAthListCSBuilder(csb, ImgWidth + 4dip)
	csb.VerticalAlign(-15dip * HeightFactor). _
			Typeface(Typeface.DEFAULT_BOLD).Color(Colors.Black).Size(AthDispNameTextSize).Append(TAB & Ath.GetLastName & ", " & Ath.GetFirstName). _
		                              Size(OtherTextSize).Color(Colors.DarkGray).TypeFace(Typeface.CreateNew(Typeface.SANS_SERIF, Typeface.STYLE_ITALIC)).Append(CRLF & TAB & Ath.GetNickName).PopAll
	Return csb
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
	
	For Each Ath As Athlete In AthList
		Dim csb As CSBuilder 
		csb = GetCSBuilderForAthList(Ath)
		AthleteSelectionCustomListView.AddTextItem(csb, Ath)
	Next
	
End Sub

Private Sub B4XPage_Disappear
	ImpLog.LogPageDisappear(B4XPages.GetPageId(Me))
End Sub
