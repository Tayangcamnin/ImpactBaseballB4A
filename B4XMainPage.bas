B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=9.85
@EndOfDesignText@
' Main Page is the Dashboard


#Region Shared Files
#CustomBuildAction: folders ready, %WINDIR%\System32\Robocopy.exe,"..\..\Shared Files" "..\Files"
'Ctrl + click to sync files: ide://run?file=%WINDIR%\System32\Robocopy.exe&args=..\..\Shared+Files&args=..\Files&FilesSync=True
#End Region

'Ctrl + click to export as zip: ide://run?File=%B4X%\Zipper.jar&Args=Project.zip

Sub Class_Globals
	Private Root As B4XView
	Private xui As XUI

	Private MainDashboardVersionLabel As Label 'ignore
	Private MainDashboardGreetingLabel As Label 'ignore
	Private MainDashboardProfileB4XImageView As B4XImageView 'ignore
	
	Private LastRecordedSessionButton As Button 'ignore
	Private RecordSessionButton As Button 'ignore
	Private ViewSessionsButton As Button 'ignore
	Private MetricsButton As Button 'ignore
	
	' NPS TODO: Is there a better place for these pages?
	Private PairPage As PairingPage
	Private SessSelPage As SessionSelectionPage
	Private CoachProfPage As CoachProfilePage
	Private AthSelPage As AthleteSelectionPage
	Private AthEditPage As AthleteEditPage
	Private viewSessPage As ViewSessionPage
	Private metsPage As MetricsPage
	Private DevTestPage As DeviceTestPage
	Private RecSessPage As RecordSessionPage
	
	Private MenuHelper As PageMenuHelper
	
End Sub

Public Sub Initialize
'	B4XPages.GetManager.LogEvents = True
	'MainSplashVersionLabel.Text = Main.AppVerDisplayStr

End Sub

'This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Root.LoadLayout(Main.DASHBOARD_PAGE_LAYOUT_NAME)
	MainDashboardVersionLabel.Text = Main.AppVerDisplayStr
	B4XPages.SetTitle(Me, Main.DASHBOARD_PAGE_TITLE)
	
	' Set the page background color
	Root.Color = Main.DEFAULT_PAGE_BG_RGB
	
	' resize the profile image to these dimensions
	Dim imgViewWidth As Int = MainDashboardProfileB4XImageView.mBase.Width
	Dim imgViewHeight As Int = MainDashboardProfileB4XImageView.mBase.Height
	MainDashboardProfileB4XImageView.Bitmap = xui.LoadBitmapResize(File.DirAssets, "profiledefaultpic.png", imgViewWidth, imgViewHeight, True)
	
	' setup the Record Last session Button, its a "spotlight" button
	Dim LastSessDraw As ColorDrawable
	LastSessDraw.Initialize(Main.SPOTLIGHT_BUTTON_BG_ARGB, Main.DEFAULT_BUTTON_RADIUS)
	LastRecordedSessionButton.Background = LastSessDraw
	LastRecordedSessionButton.TextColor = Main.SPOTLIGHT_BUTTON_TEXT_ARGB
	
	' Setup the rest of the buttons
	Dim OtherDraw As ColorDrawable
	OtherDraw.Initialize(Main.DEFAULT_BUTTON_BG_ARGB, Main.DEFAULT_BUTTON_RADIUS)
	RecordSessionButton.Background = OtherDraw
	ViewSessionsButton.Background = OtherDraw
	MetricsButton.Background = OtherDraw
	
	' make sure Pairing page is ready. If user taps Record Session this is where we go.
	PairPage.Initialize
	B4XPages.AddPage(Main.PAIRING_PAGE_ID, PairPage)

	' make sure session selection page is ready. If user taps View Sessions button,  this is where we go.
	SessSelPage.Initialize
	B4XPages.AddPage(Main.SESSION_SELECTION_PAGE_ID, SessSelPage)

	' make sure coach profile page is ready. If user taps Edit Coach Profile menu item,  this is where we go.
	CoachProfPage.Initialize
	B4XPages.AddPage(Main.COACH_PROFILE_PAGE_ID, CoachProfPage)
	
	' setup athlete selection page
	AthSelPage.Initialize
	B4XPages.AddPage(Main.ATHLETE_SELECTION_PAGE_ID, AthSelPage)

	' setup athlete edit page
	AthEditPage.Initialize
	B4XPages.AddPage(Main.ATHLETE_EDIT_PAGE_ID, AthEditPage)

	' Prepare the view session page
	viewSessPage.Initialize
	B4XPages.AddPage(Main.VIEW_SESSION_PAGE_ID, viewSessPage)

	metsPage.Initialize
	B4XPages.AddPage(Main.METRICS_PAGE_ID, metsPage)
	
	' Prepare the device test page
	DevTestPage.Initialize
	B4XPages.AddPage(Main.DEVICE_TEST_PAGE_ID, DevTestPage)
	
	' Prepare the record session page
	RecSessPage.Initialize
	B4XPages.AddPage(Main.RECORD_SESSION_PAGE_ID, RecSessPage)

	' Create menu
	For Index = 0 To (Main.MENU_ITEM_ARR.Length-1)
		B4XPages.AddMenuItem(Me, Main.MENU_ITEM_ARR(Index))
	Next
	
	' Add a home icon to the menu bar to navigate home
	' NPS TODO: don't hardcode 64dip if there is a better way to figure out the size
	'Dim HomeMenuItem As B4AMenuItem = B4XPages.AddMenuItem(Me, Main.MENU_BAR_HOME)
	'HomeMenuItem.AddToBar = True
	'HomeMenuItem.Bitmap = xui.LoadBitmapResize(File.DirAssets, Main.MENU_BAR_HOME_IMAGE_FILE, 64dip, 64dip, True)
	MenuHelper.Setup(Me)
	
End Sub

'You can see the list of page related events in the B4XPagesManager object. The event name is B4XPage.

Sub b4xpage_MenuClick(Tag As String)
	'Uncomment to see the tag's in a message box on every click
	'xui.MsgboxAsync("Got menu click: " & Tag, "Click Received")
	
    If (Tag == Main.MENU_EDIT_COACH_PROFILE) Then
		' Edit the coach's profile
		B4XPages.ShowPage(Main.COACH_PROFILE_PAGE_ID)
		
	Else if (Tag == Main.MENU_ATHLETE_NEW) Then
		' Show the new athlete page
		B4XPages.ShowPage(Main.ATHLETE_EDIT_PAGE_ID)
			
	Else if (Tag == Main.MENU_ATHLETE_EDIT) Then
		' Select and edit an athlete
		AthSelPage.SetNextPageId(Main.ATHLETE_EDIT_PAGE_ID)
		B4XPages.ShowPage(Main.ATHLETE_SELECTION_PAGE_ID)
	
	Else if (Tag == Main.MENU_ATHLETE_SELECT) Then
		' Select a new current athlete
		AthSelPage.ClearNextPageId()
		B4XPages.ShowPage(Main.ATHLETE_SELECTION_PAGE_ID)
	
	Else if (Tag == Main.MENU_ABOUT) Then
		' Show about this app info
		xui.MsgboxAsync(Main.AppNameAndVer, "About " & Main.AppName)
	
	Else if MenuHelper.HandleClick(Tag) == False Then
		xui.MsgboxAsync("ERROR - Not Yet Implemented Tag: " & Tag, "Click Received")
		
	End If
	
End Sub


' Record Session button clicked, first step is to pair device, so show that page here
Private Sub RecordSessionButton_Click
	B4XPages.ShowPage(Main.PAIRING_PAGE_ID)
End Sub

' View Sessions button clicked, first step is to select a sesssion to view
Private Sub ViewSessionsButton_Click

	' make sure the session selection page is set to single selectiong mode
	Dim ssp As SessionSelectionPage = B4XPages.GetPage(Main.SESSION_SELECTION_PAGE_ID)
	ssp.SetMultiSelect(False)
	
	B4XPages.ShowPage(Main.SESSION_SELECTION_PAGE_ID)
End Sub

Private Sub MetricsButton_Click
	' make sure the session selection page is set to single selectiong mode
	Dim ssp As SessionSelectionPage = B4XPages.GetPage(Main.SESSION_SELECTION_PAGE_ID)
	ssp.SetMultiSelect(True)
	
	B4XPages.ShowPage(Main.SESSION_SELECTION_PAGE_ID)
	
End Sub

' Last Recorded session button clicked
Private Sub LastRecordedSessionButton_Click
	B4XPages.ShowPage(Main.VIEW_SESSION_PAGE_ID)
End Sub