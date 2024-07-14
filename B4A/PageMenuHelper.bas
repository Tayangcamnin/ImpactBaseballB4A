B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=12.8
@EndOfDesignText@
Sub Class_Globals
	Private B4XPage As Object
	Private xui As XUI
	
	' Menu text and tags  These string will appear in the menu for any page that specifies them in SetItems
	' These are sent as a Tag to the menu click event handler
	' When SetItems is called build an array of these values or use one of the prebuild arrays below
	' 
	Public MENU_EDIT_COACH_PROFILE As String = "Edit Coach's Profile"
	Public MENU_ATHLETE_NEW As String        = "New Athlete"
	Public MENU_ATHLETE_EDIT As String       = "Edit Athlete"
	Public MENU_ATHLETE_SELECT As String     = "Select Athlete"
	Public MENU_ABOUT As String              = "About"
	Public MENU_BAR_HOME As String           = "Home"  ' special one, it results in an icon in the title bar instead of text menu item.

	' Some preset arrays to use when calling SetItems
	Public MENU_ALL_ITEMS_ARR() As String = Array As String(MENU_BAR_HOME, MENU_EDIT_COACH_PROFILE, MENU_ATHLETE_NEW, MENU_ATHLETE_EDIT, MENU_ATHLETE_SELECT, MENU_ABOUT)
	Public MENU_ALL_ITEMS_EXCEPT_HOME_ARR() As String = Array As String(MENU_EDIT_COACH_PROFILE, MENU_ATHLETE_NEW, MENU_ATHLETE_EDIT, MENU_ATHLETE_SELECT, MENU_ABOUT)
	Public MENU_HOME_ONLY_ARR() As String = Array As String(MENU_BAR_HOME)
	Public MENU_HOME_AND_ABOUT_ARR() As String = Array As String(MENU_BAR_HOME, MENU_ABOUT)
	
	' The file to use for the home icon in the bar.
	Private MENU_BAR_HOME_IMAGE_FILE As String = "home.png"
	
End Sub

' This should be called on an instance of this class before any other methods or variables are accessed.  
' Note that the name of Initialize is special in B4A and somehow other intialization is done within the 
' B4X framwork.  
Public Sub Initialize(B4XPageToHelp As Object)
	B4XPage = B4XPageToHelp
End Sub	


' Set all the items to see in the menu for this page.  Call this from B4XPage_Created after Initialize is called.
' Items is an array of strings.  The elements of the array should be from this class such as MENU_ABOUT etc.
Public Sub SetItems(Items() As String)
	For index = 0 To Items.Length-1
		If (Items(index) == MENU_BAR_HOME) Then
			Dim HomeMenuItem As B4AMenuItem = B4XPages.AddMenuItem(B4XPage, MENU_BAR_HOME)
			HomeMenuItem.AddToBar = True
			HomeMenuItem.Bitmap = xui.LoadBitmapResize(File.DirAssets, MENU_BAR_HOME_IMAGE_FILE, 64dip, 64dip, True)
		Else
			B4XPages.AddMenuItem(B4XPage, Items(index))
		End If
	Next

End Sub


' Will handle a menu click if possible.  If the menu item Tag wasn't known
' or if there is no way to handle the Tag from here then False will be 
' returned, If it was handled here then True is returned.
' Any page that uses PageMenuHelper should call this from the b4xpage_MenuClick method.
' The page should do any clean up needed before or after calling this method.
Sub HandleClick(Tag As String) As Boolean
	Dim RetVal As Boolean = True
	
	If (Tag == MENU_BAR_HOME) Then
		B4XPages.ShowPageAndRemovePreviousPages(PageConsts.DASHBOARD_PAGE_ID)

	 Else If (Tag == MENU_EDIT_COACH_PROFILE) Then
		' Edit the coach's profile
		B4XPages.ShowPage(PageConsts.COACH_PROFILE_PAGE_ID)
	
	Else if (Tag == MENU_ATHLETE_NEW) Then
		' Show the new athlete page
		Dim AthEditPage As AthleteEditPage = B4XPages.GetPage(PageConsts.ATHLETE_EDIT_PAGE_ID)
		Dim EmptyAth As Athlete
		EmptyAth.Initialize
		AthEditPage.SetAthleteToEdit(EmptyAth)
		B4XPages.ShowPage(PageConsts.ATHLETE_EDIT_PAGE_ID)
	
	 Else If (Tag == MENU_ATHLETE_EDIT) Then
		' Select and edit an athlete
		Dim AthSelPage As AthleteSelectionPage = B4XPages.GetPage(PageConsts.ATHLETE_SELECTION_PAGE_ID)
		AthSelPage.SetNextPageId(PageConsts.ATHLETE_EDIT_PAGE_ID)
		B4XPages.ShowPage(PageConsts.ATHLETE_SELECTION_PAGE_ID)

	Else if (Tag == MENU_ATHLETE_SELECT) Then
		' Select a new current athlete
		Dim AthSelPage As AthleteSelectionPage = B4XPages.GetPage(PageConsts.ATHLETE_SELECTION_PAGE_ID)
		AthSelPage.ClearNextPageId()
		B4XPages.ShowPage(PageConsts.ATHLETE_SELECTION_PAGE_ID)

	Else if (Tag == MENU_ABOUT) Then
		' Show about this app info
		xui.MsgboxAsync(AppConsts.APP_NAME_AND_VER, "About " & AppConsts.APP_NAME)
	Else
		RetVal = False
	End If
	
	Return RetVal
End Sub




