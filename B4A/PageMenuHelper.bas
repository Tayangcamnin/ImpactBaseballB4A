B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=12.8
@EndOfDesignText@
Sub Class_Globals
	Private B4XPageObj As Object
	Private xui As XUI
	Private DevMode As Boolean = False
	
	' Menu text and tags  These string will appear in the menu for any page that specifies them in SetItems
	' These are sent as a Tag to the menu click event handler
	' When SetItems is called build an array of these values or use one of the prebuild arrays below
	
	Public MENU_EDIT_COACH_PROFILE As String = "Edit Coach's Profile"
	Public MENU_ATHLETE_NEW As String        = "New Athlete"
	Public MENU_ATHLETE_EDIT As String       = "Edit Athlete"
	Public MENU_ATHLETE_SELECT As String     = "Select Athlete"
	Public MENU_SETTINGS As String           = "Settings"
	Public MENU_ABOUT As String              = "About"
	Public MENU_EXIT As String				 = "Exit"
	Public MENU_BAR_HOME As String           = "Home"  ' special one, it results in an icon in the title bar instead of text menu item.
	Public MENU_BAR_DEV_MODE_SETTINGS As String = "Developer Settings"   'also special one that adds an icon to title bar
	Public MENU_BAR_SETTINGS As String       = "App Settings"            ' yet another special menu item with an icon

	
	' Developer menu options.  Only Available in Dev Mode
	Public Const MENU_DEV_LOAD_DEMO_DB As String         = "Load Demo DB"
	Public Const MENU_DEV_SAVE_DB As String              = "Save Current DB"
	Public Const MENU_DEV_RESTORE_DB As String           = "Restore From Saved DB"
	Public Const MENU_DEV_CLEAR_DB As String	         = "Clear DB"
	Public Const MENU_DEV_EXPORT_DB As String 			 = "Export DB"
	Public Const MENU_DEV_IMPORT_DB As String 			 = "Import DB"
	Public Const MENU_DEV_IMPORT_SESSION As String       = "Import Session"
	Public Const MENU_DEV_DELETE_ALL_ATHLETES As String  = "Delete All Athletes"
'	Public Const MENU_DEV_LOG_MORE As String = "Log More"
'	Public Const MENU_DEV_LOG_LESS As String = "Log Less"
	Public Const MENU_DEV_SETTINGS_TO_DEFAULT As String = "Restore Default Settings"
	Public Const MENU_DEV_BROWSE_APP_FILES As String = "Browse Files"
	
	' Some preset arrays to use when calling SetItems
	'Public Const MENU_ALL_ITEMS_EXCEPT_EXIT_ARR() As String = Array As String(MENU_BAR_HOME, MENU_EDIT_COACH_PROFILE, MENU_ATHLETE_NEW, MENU_ATHLETE_EDIT, MENU_ATHLETE_SELECT, MENU_SETTINGS, MENU_ABOUT)
	Public Const MENU_ALL_ITEMS_EXCEPT_HOME_ARR() As String = Array As String(MENU_BAR_SETTINGS, MENU_EDIT_COACH_PROFILE, MENU_ATHLETE_NEW, MENU_ATHLETE_EDIT, MENU_ATHLETE_SELECT, MENU_SETTINGS, MENU_ABOUT, MENU_EXIT)
	Public Const MENU_HOME_ONLY_ARR() As String = Array As String(MENU_BAR_HOME)
	Public Const MENU_HOME_AND_ABOUT_ARR() As String = Array As String(MENU_BAR_HOME, MENU_ABOUT)

	' The file to use for the home icon in the bar.
	Private Const MENU_BAR_HOME_IMAGE_FILE As String = "home.png"

	Private Const MENU_BAR_DEV_MODE_SETTINGS_IMAGE_FILE As String = "dev_settings_gear.png"
	Private Const MENU_BAR_SETTINGS_IMAGE_FILE As String = "settings_gear.png"

	Public Const MENU_DEV_ALL_ARR() As String = Array As String(MENU_DEV_LOAD_DEMO_DB, MENU_DEV_SAVE_DB, MENU_DEV_RESTORE_DB, MENU_DEV_CLEAR_DB, MENU_DEV_EXPORT_DB, MENU_DEV_IMPORT_DB, MENU_DEV_DELETE_ALL_ATHLETES, _
	                                                            MENU_DEV_SETTINGS_TO_DEFAULT, MENU_DEV_BROWSE_APP_FILES)
	
End Sub

' This should be called on an instance of this class before any other methods or variables are accessed.  
' Note that the name of Initialize is special in B4A and somehow other intialization is done within the 
' B4X framwork.  
Public Sub Initialize(B4XPageToHelp As Object)
	B4XPageObj = B4XPageToHelp
End Sub	


' Turn Developer mode on or off.
' When developer mode is on all developer menu options are turned on whenever SetItems is called.
Public Sub SetDevMode(newVal As Boolean) 
	DevMode = newVal
	AppVars.SettingsSetDevMode(newVal)
End Sub

Public Sub GetDevMode As Boolean
	Return AppVars.SettingsGetDevMode
End Sub


' Add a single menu item
Private Sub AddOneMenuItem(MenuItem As String)
	If (MenuItem == MENU_BAR_HOME) Then
		Dim HomeMenuItem As B4AMenuItem = B4XPages.AddMenuItem(B4XPageObj, MENU_BAR_HOME)
		HomeMenuItem.AddToBar = True
		HomeMenuItem.Bitmap = xui.LoadBitmapResize(File.DirAssets, MENU_BAR_HOME_IMAGE_FILE, 64dip, 64dip, True)
		
	Else If (MenuItem == MENU_BAR_DEV_MODE_SETTINGS) Then
		Dim DevSetMenuItem As B4AMenuItem = B4XPages.AddMenuItem(B4XPageObj, MENU_BAR_DEV_MODE_SETTINGS)
		DevSetMenuItem.AddToBar = True
		DevSetMenuItem.Bitmap = xui.LoadBitmapResize(File.DirAssets, MENU_BAR_DEV_MODE_SETTINGS_IMAGE_FILE, 64dip, 64dip, True)
		
	Else If (MenuItem == MENU_BAR_SETTINGS) Then
		Dim SetMenuItem As B4AMenuItem = B4XPages.AddMenuItem(B4XPageObj, MENU_BAR_SETTINGS)
		SetMenuItem.AddToBar = True
		SetMenuItem.Bitmap = xui.LoadBitmapResize(File.DirAssets, MENU_BAR_SETTINGS_IMAGE_FILE, 64dip, 64dip, True)
		
	Else
		B4XPages.AddMenuItem(B4XPageObj, MenuItem)
	End If
	
End Sub



' Set all the items to see in the menu for this page.  Call this from B4XPage_Created after Initialize is called.
' Items is an array of strings.  The elements of the array should be from this class such as MENU_ABOUT etc.
Public Sub SetItems(Items() As String)
	For index = 0 To Items.Length-1
		AddOneMenuItem(Items(index))
	Next
	
	If (DevMode == True) Then
		SetDevItems
	End If
End Sub


' Set all the items to see in the menu for this page.  Call this from B4XPage_Created after Initialize is called.
' Items is an array of strings.  The elements of the array should be from this class such as MENU_ABOUT etc.
Public Sub SetItemsIgnoreDevMode(Items() As String)
	For index = 0 To Items.Length-1
		AddOneMenuItem(Items(index))
	Next
End Sub

' Set all the items to see in the menu for this page.  Call this from B4XPage_Created after Initialize is called.
' ItemList is a list of strings.  
Private Sub SetItemsFromList(ItemList As List)
	For index = 0 To ItemList.Size-1
		AddOneMenuItem(ItemList.Get(index))
	Next
	
	If (DevMode == True) Then
		SetDevItems
	End If
End Sub


' Called by SetItems to add developer items to the menu
Private Sub SetDevItems()
	For index = 0 To MENU_DEV_ALL_ARR.Length-1
		AddOneMenuItem(MENU_DEV_ALL_ARR(index))
	Next
End Sub


' Call to change the current menu on the current page.
' Any existing menu items will be cleared and menu built from Items
' Root is the B4XView from the page globals
' Items is the array of menu item strings to change to
Public Sub ChangeItems(Root As B4XView, Items() As String)
	Dim MenuS As List = B4XPages.GetManager.GetPageInfoFromRoot(Root).Parent.MenuItems
	MenuS.Clear

	SetItems(Items)

	Dim ctxt As JavaObject
	ctxt.InitializeContext
	ctxt.RunMethod("invalidateOptionsMenu", Null)
End Sub


Public Sub ChangeItemsIgnoreDevMode(Root As B4XView, Items() As String)
	Dim MenuS As List = B4XPages.GetManager.GetPageInfoFromRoot(Root).Parent.MenuItems
	MenuS.Clear

	SetItemsIgnoreDevMode(Items)

	Dim ctxt As JavaObject
	ctxt.InitializeContext
	ctxt.RunMethod("invalidateOptionsMenu", Null)
End Sub

' Call to change the current menu on the current page.
' Any existing menu items will be cleared and menu built from the list
' Root is the B4XView from the page globals
' ItemList is the List of menu item strings to change to
Public Sub ChangeItemsFromList(Root As B4XView, ItemList As List)
	Dim MenuS As List = B4XPages.GetManager.GetPageInfoFromRoot(Root).Parent.MenuItems
	MenuS.Clear

	SetItemsFromList(ItemList)

	Dim ctxt As JavaObject
	ctxt.InitializeContext
	ctxt.RunMethod("invalidateOptionsMenu", Null)
End Sub


' Will handle a menu click if possible.  If the menu item Tag wasn't known
' or if there is no way to handle the Tag from here then False will be 
' returned, If it was handled here then True is returned.
' Any page that uses PageMenuHelper should call this from the b4xpage_MenuClick method.
' The page should do any clean up needed before or after calling this method.
Sub HandleClick(Tag As String) As Boolean
	Dim RetVal As Boolean = True
	
	If (Tag == MENU_BAR_HOME) Then
		'Reset the format to avoid get wrong data when back to home
		DateTime.DateFormat = "EEE MMMM dd, yyyy"
		DateTime.TimeFormat = "hh:mm a"
		B4XPages.ShowPageAndRemovePreviousPages(PageConsts.DASHBOARD_PAGE_ID)
		
	Else If (Tag == MENU_BAR_SETTINGS) Then
		B4XPages.ShowPage(PageConsts.SETTINGS_PAGE_ID)

	Else If (Tag == MENU_BAR_DEV_MODE_SETTINGS) Then
		B4XPages.ShowPage(PageConsts.DEV_MODE_SETTINGS_PAGE_ID)

	 Else If (Tag == MENU_EDIT_COACH_PROFILE) Then
		' Edit the coach's profile
		B4XPages.ShowPage(PageConsts.COACH_PROFILE_PAGE_ID)
	
	Else if (Tag == MENU_ATHLETE_NEW) Then
		' Show the new athlete page
		If (Utilities.AthleteListGetSize >= AppVars.SettingsGetMaxAthletes) Then
			ImpToast.ShowError(Null, "Max number of athletes (" & AppVars.SettingsGetMaxAthletes & ") reached.")
		Else
			Dim AthEditPage As AthleteEditPage = B4XPages.GetPage(PageConsts.ATHLETE_EDIT_PAGE_ID)
			Dim EmptyAth As Athlete
			EmptyAth.Initialize
			AthEditPage.SetAthleteToEdit(EmptyAth)
			AthEditPage.SetPageMode(AthEditPage.PAGE_MODE_NEW)
			B4XPages.ShowPage(PageConsts.ATHLETE_EDIT_PAGE_ID)
		End If
	
	 Else If (Tag == MENU_ATHLETE_EDIT) Then
		' Select and edit an athlete
		Dim AthSelPage As AthleteSelectionPage = B4XPages.GetPage(PageConsts.ATHLETE_SELECTION_PAGE_ID)
		AthSelPage.SetPageMode(AthSelPage.PAGE_MODE_SELECT_FOR_EDIT)
		B4XPages.ShowPage(PageConsts.ATHLETE_SELECTION_PAGE_ID)

	Else if (Tag == MENU_ATHLETE_SELECT) Then
		' Select a new current athlete
		Dim AthSelPage As AthleteSelectionPage = B4XPages.GetPage(PageConsts.ATHLETE_SELECTION_PAGE_ID)
		AthSelPage.SetPageMode(AthSelPage.PAGE_MODE_SELECT)
		B4XPages.ShowPage(PageConsts.ATHLETE_SELECTION_PAGE_ID)

	Else If (Tag == MENU_SETTINGS) Then
		B4XPages.ShowPage(PageConsts.SETTINGS_PAGE_ID)

	Else if (Tag == MENU_ABOUT) Then
		' Show about this app info
		B4XPages.ShowPage(PageConsts.ABOUT_PAGE_ID)

	Else if (Tag == MENU_DEV_SETTINGS_TO_DEFAULT) Then
		' This is a developer mode reset all values to defaults even EULA Acceptance and license key
		' The settings page has a separate menu items for users to set defaults which doesn't mess with
		' license key or EULA acceptance.
		AppVars.SettingsToDefaults
		ImpToast.ShowSuccess(Null, "Settings restored to default values")
		
	Else If (Tag == MENU_EXIT) Then
		ImpLog.LogInfo("PageMenuHelper, Exit menu item handled")
		UiHelper.ExitThisApp
		
	Else
		RetVal = False

	End If
	
	Return RetVal
End Sub




