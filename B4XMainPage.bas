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
	
	' Each Page has a menu helper to setup the menu
	Private MenuHelper As PageMenuHelper
	
	' Create just one of these for all pages managed by the second activity
	' All the page instances are held in here
	Public PageMgr As PageHelper
	
	Private CheckFirstSetupTimer As Timer
	Private HavePresentedCoachEdit As Boolean = False
	Private HavePromptedLicenseInTimer As Boolean = False
	Private FinsishedLicenseChecksInTimer As Boolean = False
	Private HaveCheckedPermissionsInTimer As Boolean = False
	Private FinishedCheckingPermissionsInTimer As Boolean = False
	Private HaveWarnedLicenseExpireSoonInTimer As Boolean = False
	Private FinishedWarningLicenseExpireSoonInTimer As Boolean = False
	
	Private MyRuntimePerm As RuntimePermissions
	Private permPassed As Boolean = False
	
	Private DashboardMetricsPanel As Panel 'ignore
	Private MetricsB4XImageView As B4XImageView 'ignore
	Private MetricsLabel As Label 'ignore
	
	Private DashboardViewSessionsPanel As Panel 'ignore
	Private ViewSessionsB4XImageView As B4XImageView 'ignore
	Private ViewSessionsLabel As Label 'ignore
	
	Private DashboardRecordSessionPanel As Panel 'ignore
	Private RecordSessionB4XImageView As B4XImageView 'ignore
	Private RecordSessionLabel As Label 'ignore
End Sub

Public Sub Initialize
	'B4XPages.GetManager.LogEvents = True
	
'	DateTime.DateFormat = "EEE MMMM dd, yyyy"
'	DateTime.TimeFormat = "hh:mm a"
'	
'	' Initialize app logging
'	ImpLog.InitImpLog
'	
'	AppVars.InitAppVars
'	ImpLog.LogMsg("Logging initialized", ImpLog.LOG_LEVEL_HIGHEST, ImpLog.LOG_CAT_GENERAL)
'	ImpLog.LogMsg("", ImpLog.LOG_LEVEL_HIGHEST, ImpLog.LOG_CAT_GENERAL)
'
'	ImpLog.SetLogLevel(AppVars.SettingsGetLogLevel)
'
'	AppVars.SettingsLog
'
'	'Initialize the string module
'	ImpStr.InitImpStr
'	
'	FileHelper.InitFileHelper
'	
'	' Initialize data manager.
'	DataFactory.InitDataFactory
'	
'	' initialize utilities
'	Utilities.InitUtilities
'	
'	' Session helper
'	SessionHelper.InitSessionHelper
'	
'	TrainingHelper.InitTrainingHelper
End Sub

'This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
	ImpLog.LogInfo("In B4XPage_Created")
	
	AppVars.InitAppVarsPages
	Dim CurPhone As Phone
	ImpLog.LogInfo("Screen designed for width: " & AppConsts.APP_DESIGNED_WIDTH)
	ImpLog.LogInfo("Screen designed for height: " & AppConsts.APP_DESIGNED_HEIGHT)
	ImpLog.LogInfo("current screen Width: " & 100%x)
	ImpLog.LogInfo("current screen Height: " & 100%y)
	ImpLog.LogInfo("current screen Width factor: " & AppVars.GetWidthFactorPages)
	ImpLog.LogInfo("current screen Height factor: " & AppVars.GetHeightFactorPages)
	ImpLog.LogInfo("SDK version: " & CurPhone.SdkVersion)
	
	Root = Root1
	Root.LoadLayout(PageConsts.DASHBOARD_PAGE_LAYOUT_NAME)
	MainDashboardVersionLabel.Text = AppConsts.APP_VER_DISPLAY_STR
	If (Not(AppConsts.APP_BUILD_TYPE == AppConsts.APP_BUILD_TYPE_DEVELOPMENT)) Then
		MainDashboardVersionLabel.Visible = False
	End If
	

	' Set the page background color
	Root.Color = AppConsts.DEFAULT_PAGE_BG_RGB
	
	' resize the profile image to these dimensions
	Dim imgViewWidth As Int = MainDashboardProfileB4XImageView.mBase.Width
	Dim imgViewHeight As Int = MainDashboardProfileB4XImageView.mBase.Height
	MainDashboardProfileB4XImageView.Bitmap = xui.LoadBitmapResize(File.DirAssets, AppConsts.ASSETS_DEFAULT_PROFILE_GENERAL_FILENAME, imgViewWidth, imgViewHeight, True)
	
	' setup the Record Last session Button, its a "spotlight" button
	Dim LastSessDraw As ColorDrawable
	LastSessDraw.Initialize(AppConsts.SPOTLIGHT_BUTTON_BG_ARGB, AppConsts.DEFAULT_BUTTON_RADIUS)
	LastRecordedSessionButton.Background = LastSessDraw
	LastRecordedSessionButton.TextColor = AppConsts.SPOTLIGHT_BUTTON_TEXT_ARGB
	
	' Setup the rest of the buttons
	Dim OtherDraw As ColorDrawable
	OtherDraw.Initialize(AppConsts.DEFAULT_BUTTON_BG_ARGB, AppConsts.DEFAULT_BUTTON_RADIUS)
	DashboardRecordSessionPanel.Background = OtherDraw
	DashboardViewSessionsPanel.Background = OtherDraw
	DashboardMetricsPanel.Background = OtherDraw

	' Initialize the page manager and prepare the pages which is where the page instances get initialized	
	PageMgr.Initialize
	PageMgr.PreparePages

	' Initialize the menu for this page
	MenuHelper.Initialize(Me)
	MenuHelper.SetItems(MenuHelper.MENU_ALL_ITEMS_EXCEPT_HOME_ARR)
	
	CheckFirstSetupTimer.Initialize("CheckFirstSetup", 1000)
	CheckFirstSetupTimer.Enabled = True
	
	CI_CoreInterface.devInit


	MetricsB4XImageView.Load(File.DirAssets, AppConsts.ASSETS_DASH_METRICS_FILENAME)
	UiHelper.HorizCenterInParentWithOffsetAbsolute(MetricsB4XImageView.mBase, 0 - MetricsB4XImageView.mBase.Width)
	UiHelper.HorizCenterInParentWithOffsetAbsolute(MetricsLabel, MetricsB4XImageView.mBase.Width)
	
	ViewSessionsB4XImageView.Load(File.DirAssets, AppConsts.ASSETS_DASH_VIEW_SESSIONS_FILENAME)
	UiHelper.HorizCenterInParentWithOffsetAbsolute(ViewSessionsB4XImageView.mBase, 0 - ViewSessionsB4XImageView.mBase.Width)
	UiHelper.HorizCenterInParentWithOffsetAbsolute(ViewSessionsLabel, ViewSessionsB4XImageView.mBase.Width)
	
	RecordSessionB4XImageView.Load(File.DirAssets, AppConsts.ASSETS_DASH_RECORD_SESSION_FILENAME)
	UiHelper.HorizCenterInParentWithOffsetAbsolute(RecordSessionB4XImageView.mBase, 0 - RecordSessionB4XImageView.mBase.Width)
	UiHelper.HorizCenterInParentWithOffsetAbsolute(RecordSessionLabel, RecordSessionB4XImageView.mBase.Width)
	
	
End Sub


'You can see the list of page related events in the B4XPagesManager object. The event name is B4XPage.
' Call like this: 
'    Wait For (ConfirmWithUser(Title, ConfirmMsg)) Complete (Result As Boolean)
' If Result is True then user confirmed
' If Result is False then user cancled
Private Sub ConfirmWithUser(Title As String, ConfirmMsg As String) As ResumableSub

	Dim ConfirmMsgBox As Object = xui.Msgbox2Async(ConfirmMsg, Title, "Yes", "", "No", Null)
	Wait For (ConfirmMsgBox) Msgbox_Result(Result As Int)
	If (Not(Result == xui.DialogResponse_POSITIVE)) Then
		Return False
	End If
	Return True

End Sub



' Call like this: 
'    Wait For (MessageToUser(Title, ConfirmMsg)) Complete (Result As Boolean)
' Result will always be true
' If Result is False then user cancled
Private Sub MessageToUser(Title As String, ConfirmMsg As String) As ResumableSub

	Dim UserMsgBox As Object = xui.Msgbox2Async(ConfirmMsg, Title, "OK", "", "", Null)
	Wait For (UserMsgBox) Msgbox_Result(Result As Int)
	Return True

End Sub



Private Sub TimerCheckPermissions As ResumableSub
	Log("Timer - Checking permissions")
	If (Not(HaveCheckedPermissionsInTimer)) Then
		' Havent started a permission check yet so start one.
		HaveCheckedPermissionsInTimer = True
		Wait For (CheckPermissions) Complete (PermResult As Boolean)
		If (PermResult == False) Then
			Log("No Permissions")
			ImpLog.LogInfo("No Permissions")
		Else
			Log("Have Permissions")
			ImpLog.LogInfo("Have Permissions")
		End If
		FinishedCheckingPermissionsInTimer = True
		Log("Timer - Checking permissions - Returning 1")
		'CheckFirstSetupTimer.Enabled = True
		Return 1 ' means the check has been started
	Else 
		' have already started checking permissions
		If (Not(FinishedCheckingPermissionsInTimer)) Then
			' Have not finished checking permisssions
			Log("Timer - Checking permissions - Returning 2")
			'CheckFirstSetupTimer.Enabled = True
			Return 2 ' means check still in progress
		Else
			' have finished checking permissions
			Log("Timer - Checking permissions - Returning 3")
			Return 3  ' means the check is complete
		End If
	End If
End Sub


Private Sub TimerCheckLicense As ResumableSub
	Log("Timer - Checking License Key ")
	
	'Dim NeedPrompt As Boolean = False
	Dim TheImpKey As ImpKey = AppVars.SettingsGetLicenseKey
	If (Not ((TheImpKey == Null) Or (TheImpKey.HasExpired)) ) Then
		' no prompt needed
		Return 3 ' no prompt needed license is good
	End If
	
	' If we get here then we need a prompt
	If (Not(HavePromptedLicenseInTimer)) Then
		' haven't prompted for new license yet
		HavePromptedLicenseInTimer = True
		Dim PromptTitle As String = ""
		Dim PromptMessage As String = "Go to settings to enter a key now?"
		If (TheImpKey == Null) Then
			' no license key
			PromptTitle = "No License Key"
		Else
			PromptTitle = "No License Key"
		End If
		
		Wait For (ConfirmWithUser(PromptTitle, PromptMessage)) Complete (LicKeyResult As Boolean)
		If (LicKeyResult) Then
			ImpLog.LogInfo("Opening to settings to enter license key")
			B4XPages.ShowPage(PageConsts.SETTINGS_PAGE_ID)
		Else
			ImpLog.LogInfo("User canceled, does not want to open seetings for license key entry")
		End If
		FinsishedLicenseChecksInTimer = True
		Return 1
	Else
		' Have already prompted the user once
		If (Not(FinsishedLicenseChecksInTimer)) Then
			Return 2
		Else
			Return 3
		End If
	End If
End Sub
	

Private Sub TimerCheckLicenseWarning As ResumableSub
	Log("Timer - Checking License for warning")
	
	Dim TheImpKey As ImpKey = AppVars.SettingsGetLicenseKey
	If ( (TheImpKey == Null) Or (TheImpKey.HasExpired) Or (TheImpKey.DaysToExpiration > 10) )  Then
		' no warning prompt needed either missing license, or expired or too far in future for a warning
		Return 3 ' no warning prompt needed the license has expired
	End If
	
	'If we get here then we need to warn one time
	
	If (Not(HaveWarnedLicenseExpireSoonInTimer)) Then
		' Havent warned yet so need to warn
		HaveWarnedLicenseExpireSoonInTimer = True
		
		Wait For (MessageToUser("License Expiring Soon", TheImpKey.TimeToExpirationForHumans)) Complete (Result As Boolean)
		FinishedWarningLicenseExpireSoonInTimer = True
		Return 1
	Else
		' have already presented the warning
		If (Not(FinishedWarningLicenseExpireSoonInTimer)) Then
			' the warning hasn't finished.
			Return 2
		Else 
			' the warning has completed
			Return 3
		End If
	End If
End Sub	

				
	


' when starting up check if there is a coach profile saved, if not then take user to 
' the edit coach profile page.
Sub CheckFirstSetup_Tick
	Log("*************** In CheckFirstSetup timer tick ****************")
	
	Wait For (TimerCheckPermissions) Complete (TimerCheckPermResult As Int)
	
	If (TimerCheckPermResult <> 3) Then
		Return
	End If
	
	' If we get here then permissions check is done.
	Log("Permision Check DONE")

	Wait For (TimerCheckLicense) Complete (TimerCheckLicResult As Int)
	If (TimerCheckLicResult <> 3) Then
		Return
	End If

	Log("License Check DONE")


	Wait For (TimerCheckLicenseWarning) Complete (TimerCheckWarningResult As Int)
	If (TimerCheckWarningResult <> 3) Then
		Return
	End If

	Log("License Warning Check DONE")


	Dim TheImpKey As ImpKey = AppVars.SettingsGetLicenseKey
	If ( (TheImpKey == Null) Or (TheImpKey.HasExpired) )  Then
		CheckFirstSetupTimer.Enabled = False
		Return
		
	End If

	
	If ((Not(Utilities.CoachCurrentCheckExistsInDb)) And (Not(HavePresentedCoachEdit))) Then
		HavePresentedCoachEdit = True
		xui.MsgboxAsync("Tap OK then update and save your coach profile", "Getting Started!")
		B4XPages.ShowPage(PageConsts.COACH_PROFILE_PAGE_ID)
		Return
	End If

	CheckFirstSetupTimer.Enabled = False



	
	
	
	
	
	
'	Log("Timer - Checking permissions 1")
'	If (Not(HaveCheckedPermissionsInTimer)) Then
'		HaveCheckedPermissionsInTimer = True
'		Wait For (CheckPermissions) Complete (PermResult As Boolean)
'		If (PermResult == False) Then
'			Log("No Permissions")
'			ImpLog.LogInfo("No Permissions")
'		Else
'			Log("Have Permissions")
'			ImpLog.LogInfo("Have Permissions")
'		End If
'		FinishedCheckingPermissionsInTimer = True
'		Log("Timer - Checking permissions - Returning with timer off - on this time")
'		CheckFirstSetupTimer.Enabled = True
'		Return
'	End If
'	
'	Log("Timer - Checking permissions 2")
'
'	If (Not(FinishedCheckingPermissionsInTimer)) Then
'		Log("Timer - Checking permissions - Returning with timer ON")
'		CheckFirstSetupTimer.Enabled = True
'		Return
'	End If
'		
'		
'	Log("Timer - Checking License Key ")
'		
'	Dim TheImpKey As ImpKey = AppVars.SettingsGetLicenseKey
'	If (TheImpKey == Null) Then
'		' No License Key Available
'		ImpLog.LogError("No valid license key found.")
'		If (Not(HavePromptedLicenseInTimer)) Then
'			HavePromptedLicenseInTimer = True
'			Wait For (ConfirmWithUser("No License Key", "Go to settings to enter a key now?")) Complete (NoLicKeyResult As Boolean)
'			If (NoLicKeyResult) Then
'				ImpLog.LogInfo("Opening to settings to enter license key")
'				B4XPages.ShowPage(PageConsts.SETTINGS_PAGE_ID)
'			Else
'				ImpLog.LogInfo("User canceled, does not want to open seetings for license key entry")
'			End If
'		End If
'		Log("Timer - Checking License - Returning with timer OFF 1")
'		'CheckFirstSetupTimer.Enabled = True
'		Return
'
'
'	Else If (TheImpKey.HasExpired) Then
'		' Expired License Key
'		ImpLog.LogError("Expired license Key.")
'		If (Not(HavePromptedLicenseInTimer)) Then
'			HavePromptedLicenseInTimer = True
'			Wait For (ConfirmWithUser("Expired License Key", "Go to settings to enter new key now?")) Complete (ExpireLicKeyResult As Boolean)
'			If (ExpireLicKeyResult) Then
'				ImpLog.LogInfo("Opening to settings to enter license key")
'				B4XPages.ShowPage(PageConsts.SETTINGS_PAGE_ID)
'			Else
'				ImpLog.LogInfo("User canceled, does not want to open seetings for license key entry")
'			End If
'			Log("Timer - Checking License - Returning with timer OFF 2")
'			'CheckFirstSetupTimer.Enabled = True
'			Return
'		End If
'
'	Else If ((TheImpKey.DaysToExpiration < 10) And (Not(HaveWarnedLicenseExpireSoonInTimer))) Then
'		' License Key Valid and has not expired but need warning.
'		ImpLog.LogInfo("License key valid but expires in " & TheImpKey.DaysToExpiration & " days.")
'
'		HaveWarnedLicenseExpireSoonInTimer = True
'		MessageToUser("License Expiring Soon", TheImpKey.TimeToExpirationForHumans)
'			
'		Log("Timer - Checking License - Returning with timer OFF 3")
'		'CheckFirstSetupTimer.Enabled = True
'		Return
'	Else
'		' License Key is valid and no warning needed
'		ImpLog.LogInfo("License key valid for " & TheImpKey.DaysToExpiration & " more days.")
'
'		If ((Not(Utilities.CoachCurrentCheckExistsInDb)) And (Not(HavePresentedCoachEdit))) Then
'			HavePresentedCoachEdit = True
'			xui.MsgboxAsync("Tap OK then update and save your coach profile", "Getting Started!")
'			B4XPages.ShowPage(PageConsts.COACH_PROFILE_PAGE_ID)
'			Return
'		End If
'
'	End If
'		
'		
'	
'	
''	Dim SaveDateFormat As String = DateTime.DateFormat
''	DateTime.DateFormat = "MM/dd/yyyy"
''	Dim ExpireTicks As Long = DateTime.DateParse(AppConsts.APP_EXPIRATION_DATE_STRING)
''	Dim NowTicks As Long = DateTime.Now
''	If (NowTicks > ExpireTicks) Then
''		ImpLog.LogFatal("App has expired.  Current date is: " & DateTime.Date(NowTicks) & "  Expiration date is: " & DateTime.Date(ExpireTicks))
''		ToastMessageShow("App has expired", False)
''		UiHelper.ExitThisApp
''	End If
''    ImpLog.LogInfo("App has not yet expired. Current date is: " & DateTime.Date(NowTicks) & "  Expiration date is: " & DateTime.Date(ExpireTicks))
''	DateTime.DateFormat = SaveDateFormat
'
'	
'	' try to load the current coach here, If it can't be loaded then prompt to create current and save.
End Sub


Sub b4xpage_MenuClick(Tag As String)
	'Uncomment to see the tag's in a message box on every click
	'xui.MsgboxAsync("Got menu click: " & Tag, "Click Received")
	
	
	If (Tag == MenuHelper.MENU_EXIT) Then
		CI_CoreInterface.StopAllScanning(True)
	End If
	
	If ((Tag == MenuHelper.MENU_EDIT_COACH_PROFILE)  Or (Tag == MenuHelper.MENU_ATHLETE_NEW)) Then
		Wait For (CheckForValidLicenseOnClick) Complete (Result As Boolean)
		If (Not(Result)) Then
			Return
		End If
	End If
	
	' let menu helper handle it if it can.  
	Dim Handled As Boolean = MenuHelper.HandleClick(Tag)

	' NPS TODO: move this to MenuHelper and make it easy to turn off 
	If Not (Handled) Then
		ImpLog.LogError("B4XMainPage- Unexpected menu tag received: " & Tag)
	End If
	
End Sub


' Call like this: 
'    Wait For (ShowMaxSessionsMessage) Complete (Result As Int)
' If Result is True then user confirmed
' If Result is False then user cancled
Private Sub ShowMaxSessionsMessage As ResumableSub
	Dim ConfirmMsgBox As Object = xui.Msgbox2Async("Athlete has max number of sessions.   Delete older sessions? ", _
												   "Max Sessions", "Delete Oldest", "Cancel", "Delete 5 oldest", Null)
	Wait For (ConfirmMsgBox) Msgbox_Result(Result As Int)
	If (Result == xui.DialogResponse_Positive)Then
		Return 1
	Else if (Result == xui.DialogResponse_Negative) Then
		Return 5
	End If
	Return 0
End Sub


' Call like this: 
'    Wait For (SelectAthleteMessage) Complete (Result As Boolean)
' If Result is True then user confirmed.  Result is always true for now
' in future True may mean to go to the add an athlete page
Private Sub SelectAthleteMessage As ResumableSub
	Dim SelectAthMsgBox As Object = xui.Msgbox2Async("No Athlete is selected.  If you haven't added an athlete please do so now.", _
												   "No Athlete Selected", "OK", "", "", Null)
	Wait For (SelectAthMsgBox) Msgbox_Result(Result As Int)
	If (Result == xui.DialogResponse_Positive)Then
		Return True
	Else if (Result == xui.DialogResponse_Negative) Then
		Return False
	End If
		Return False
End Sub


Private Sub DashboardRecordSessionPanel_Click
	ImpLog.LogInfo("B4XMainPage, Record Session button clicked")
	
	Wait For (CheckForValidLicenseOnClick) Complete (LicResult As Boolean)
	If (Not(LicResult)) Then
		Return
	End If
	
	If (Not(Utilities.AthleteCurrentCheckExistsInDb)) Then
		Wait For (SelectAthleteMessage) Complete (SelectAthResult As Boolean)
		'ToastMessageShow("No Athlete Selected.", False)
		Return 		
	End If
	If (Utilities.AthleteCurrentGetSessionCount >= AppVars.SettingsGetMaxSessionsPerAthlete) Then
		Wait For (ShowMaxSessionsMessage) Complete (Result As Int)
		If (Result <= 0) Then
			Return
		Else 
			If (Utilities.SessionBriefListDeleteOldest(Result) == -1) Then
				Return
			End If
		End If
	End If
	
	If (Not(permPassed)) Then
		'ToastMessageShow("No permissions, please add permissions to this app", True)
		Wait For (MessageToUser("App Permissions Needed", "Add the following permissions in Android Settings/Apps: " & CRLF & _
		                                          "  - Location" & CRLF & "  - Nearby devices")) Complete (NoPermsResult As Boolean)
		Return
	End If
	
	B4XPages.ShowPage(PageConsts.PAIRING_PAGE_ID)
End Sub

Private Sub DashboardViewSessionsPanel_Click
	ImpLog.LogInfo("B4XMainPage, View Session button clicked")

	Wait For (CheckForValidLicenseOnClick) Complete (Result As Boolean)
	If (Not(Result)) Then
		Return
	End If

	If (Utilities.SessionBriefListGetSize <= 0) Then
		ToastMessageShow("No Sessions recorded to view for current athlete", False)
	Else
		' make sure the session selection page is set to single selectiong mode
		Dim ssp As SessionSelectionPage = B4XPages.GetPage(PageConsts.SESSION_SELECTION_PAGE_ID)
		ssp.SetMultiSelect(False)
		B4XPages.ShowPage(PageConsts.SESSION_SELECTION_PAGE_ID)
	End If
End Sub


Private Sub DashboardMetricsPanel_Click
	ImpLog.LogInfo("B4XMainPage, Metrics button clicked")
	
	Wait For (CheckForValidLicenseOnClick) Complete (Result As Boolean)
	If (Not(Result)) Then
		Return
	End If
	
	If (Utilities.SessionBriefListGetSize <= 0) Then
		ToastMessageShow("No Sessions recorded for metrics for current athlete", False)
	Else
		' make sure the session selection page is set to single selectiong mode
		Dim ssp As SessionSelectionPage = B4XPages.GetPage(PageConsts.SESSION_SELECTION_PAGE_ID)
		ssp.SetMultiSelect(True)
		B4XPages.ShowPage(PageConsts.SESSION_SELECTION_PAGE_ID)
	End If
End Sub


Private Sub SetupSessions
	'Utilities.SessionListLoadForCurrentAthleteFromDb(True)
	ImpLog.LogInfo("B4XMainPage- SetupSessions calling SessionBriefListLoadForCurrentAthleteFromDb")
	Utilities.SessionBriefListLoadForCurrentAthleteFromDb(True)
	
	Dim LastSessBrief As SessionBriefData
	LastSessBrief = Utilities.SessionBriefListCloneMostRecent
	If (LastSessBrief == Null) Then
		LastRecordedSessionButton.Text = "Last Session"
	Else
		Dim DateOfLast As String = DateTime.Date(LastSessBrief.SessionDateTimeTicks)
		LastRecordedSessionButton.Text = "Last Session" & CRLF & DateOfLast
	End If

End Sub



'You can see the list of page related events in the B4XPagesManager object. The event name is B4XPage.
' Call like this: 
'    Wait For (ConfirmWithUser(Title, ConfirmMsg)) Complete (Result As Boolean)
' If Result is True then user confirmed
' If Result is False then user cancled
'Private Sub ConfirmWithUser(Title As String, ConfirmMsg As String) As ResumableSub
'
'	Dim ConfirmMsgBox As Object = xui.Msgbox2Async(ConfirmMsg, Title, "Yes", "", "No", Null)
'	Wait For (ConfirmMsgBox) Msgbox_Result(Result As Int)
'	If (Not(Result == xui.DialogResponse_POSITIVE)) Then
'		Return False
'	End If
'	Return True
'
'End Sub



Private Sub CheckForValidLicenseOnClick As ResumableSub
	Dim CurLicKey As ImpKey = AppVars.SettingsGetLicenseKey
	If ((CurLicKey == Null) Or (Not(CurLicKey.Validate)) Or CurLicKey.HasExpired) Then
		Wait For (ConfirmWithUser("Invalid or missing License Key", "Go to settings to enter a key now?")) Complete (Result As Boolean)
		If (Result) Then
			ImpLog.LogInfo("Opening to settings to enter license key")
			B4XPages.ShowPage(PageConsts.SETTINGS_PAGE_ID)
		Else
			ImpLog.LogInfo("User canceled, does not want to open seetings for license key entry")
		End If
		Return False
	End If
	Return True
End Sub



' Last Recorded session button clicked
Private Sub LastRecordedSessionButton_Click
	ImpLog.LogInfo("B4XMainPage, Last Session button clicked")
	
	Wait For (CheckForValidLicenseOnClick) Complete (Result As Boolean)
	If (Not(Result)) Then
		Return
	End If
	
	' Assume that the sessions for the current athlete have been
	'Utilities.SessionListLoadForCurrentAthleteFromDb(True)
	Dim LastSessBrief As SessionBriefData
	LastSessBrief = Utilities.SessionBriefListCloneMostRecent
	If (LastSessBrief == Null) Then
		ToastMessageShow("No Sessions recorded for current athlete", False)
	Else
		Dim viewSessPg As ViewSessionPage = B4XPages.GetPage(PageConsts.VIEW_SESSION_PAGE_ID)
		Dim LastSess As Session = Utilities.SessionGetFromDbForSessionBrief(LastSessBrief)
		viewSessPg.SessionToViewAssignFrom(LastSess)
		B4XPages.ShowPage(PageConsts.VIEW_SESSION_PAGE_ID)
	End If

End Sub

Private Sub B4XPage_Appear
	ImpLog.LogPageAppear(B4XPages.GetPageId(Me))

	Dim TempCoach As Coach
	TempCoach.Initialize
	Utilities.CoachCurrentCopyTo(TempCoach)
    Dim CoachDisplay As String = TempCoach.GetDisplayText()
	If (Not(ImpStr.StrNullOrEmpty(CoachDisplay))) Then
		B4XPages.SetTitle(Me, PageConsts.DASHBOARD_PAGE_TITLE & ": " & CoachDisplay)
	Else
		ImpLog.LogError("B4XMainPage, B4XPage_Appear: Current coach was Null")
		B4XPages.SetTitle(Me, PageConsts.DASHBOARD_PAGE_TITLE)
	End If

	
	Dim AthDisplay As String = ""
	Dim Ath As Athlete
	Ath.Initialize()
	If (Utilities.AthleteCurrentCopyTo(Ath) == False) Then
		ImpLog.LogError("B4XMainPage, B4XPage_Appear: Could not get current Athlete")
	Else
		AthDisplay = Ath.GetDisplayText()
		SetupSessions
		If (Ath.IsMotionPitching) Then
			' resize the profile image to these dimensions
			Dim imgViewWidth As Int = MainDashboardProfileB4XImageView.mBase.Width
			Dim imgViewHeight As Int = MainDashboardProfileB4XImageView.mBase.Height
			MainDashboardProfileB4XImageView.Bitmap = xui.LoadBitmapResize(File.DirAssets, AppConsts.ASSETS_DEFAULT_PROFILE_PITCHING_FILENAME, imgViewWidth, imgViewHeight, True)
		Else
			' resize the profile image to these dimensions
			Dim imgViewWidth As Int = MainDashboardProfileB4XImageView.mBase.Width
			Dim imgViewHeight As Int = MainDashboardProfileB4XImageView.mBase.Height
			MainDashboardProfileB4XImageView.Bitmap = xui.LoadBitmapResize(File.DirAssets, AppConsts.ASSETS_DEFAULT_PROFILE_HITTING_FILENAME, imgViewWidth, imgViewHeight, True)
		End If
		
	End If

	If (ImpStr.StrNullOrEmpty(AthDisplay)) Then
		If (Utilities.AthleteListGetSize > 0) Then
			AthDisplay = "Tap to select Athlete"
		Else
			' no athletes in list 
			AthDisplay = "Tap to add Athletes"
		End If
	End If

	MainDashboardGreetingLabel.Text = AthDisplay

	'CheckPermissions

	
	If (Not(Utilities.CoachCurrentCheckExistsInDb)) Then
		CheckFirstSetupTimer.Enabled = True
	End If

	CI_CoreInterface.StopAllScanning(False)
	
End Sub


Private Sub B4XPage_Disappear
	ImpLog.LogPageDisappear(B4XPages.GetPageId(Me))
End Sub

Sub B4XPage_Background
	ImpLog.FlushLogFile
	ImpLog.LogInfo("B4XMainpage, background event")
	AppVars.SettingsSave
End Sub


Sub B4XPage_Foreground
	ImpLog.LogInfo("B4XMainpage, foreground event")
End Sub


' Long click on athlete greeting means edit the athlete if he exists
Private Sub MainDashboardGreetingLabel_LongClick
	If (Utilities.AthleteCurrentCheckExistsInDb()) Then
		Dim AthEdit As AthleteEditPage = B4XPages.GetPage(PageConsts.ATHLETE_EDIT_PAGE_ID)
		Dim TempAth As Athlete
		TempAth.Initialize
		Utilities.AthleteCurrentCopyTo(TempAth)
		AthEdit.SetAthleteToEdit(TempAth)
		AthEdit.SetPageMode(AthEdit.PAGE_MODE_EDIT)
		B4XPages.ShowPage(PageConsts.ATHLETE_EDIT_PAGE_ID)
	End If
End Sub


' Regular click on athlete greeting means to select a new athlete
Private Sub MainDashboardGreetingLabel_Click
	
	Wait For (CheckForValidLicenseOnClick) Complete (Result As Boolean)
	If (Not(Result)) Then
		Return
	End If

	
	If (Utilities.AthleteListGetSize > 0) Then
		' we have athletes in the list so let user select a new current athlete
		Dim AthSelPage As AthleteSelectionPage = B4XPages.GetPage(PageConsts.ATHLETE_SELECTION_PAGE_ID)
		AthSelPage.SetPageMode(AthSelPage.PAGE_MODE_SELECT)
		B4XPages.ShowPage(PageConsts.ATHLETE_SELECTION_PAGE_ID)
	Else
		' No athletes in list, let user create one
		Dim AthEditPage As AthleteEditPage = B4XPages.GetPage(PageConsts.ATHLETE_EDIT_PAGE_ID)
		Dim EmptyAth As Athlete
		EmptyAth.Initialize
		AthEditPage.SetAthleteToEdit(EmptyAth)
		AthEditPage.SetPageMode(AthEditPage.PAGE_MODE_NEW)
		B4XPages.ShowPage(PageConsts.ATHLETE_EDIT_PAGE_ID)
	End If
	
End Sub

' Call like this?
' Wait For (CheckPermissions) Complete (Result As Boolean)
Public Sub CheckPermissions As ResumableSub

	'Return SecondActivity.activityPermPassed
	
	If (permPassed) Then Return True
	
	Dim PassedCount As Int = 0
	Dim Permissions As List
	Dim phone As Phone
	Permissions.Initialize
	If phone.SdkVersion >= 31 Then
		ImpLog.LogVerbose("B4XMainPage CheckPermissions for SDK ver >= 31")
		Permissions = Array("android.permission.BLUETOOTH_SCAN", "android.permission.BLUETOOTH_CONNECT", MyRuntimePerm.PERMISSION_ACCESS_FINE_LOCATION)
	Else
		ImpLog.LogVerbose("B4XMainPage CheckPermissions for SDK ver < 31")
		Permissions = Array(MyRuntimePerm.PERMISSION_ACCESS_FINE_LOCATION)
	End If

	For Each per As String In Permissions
		MyRuntimePerm.CheckAndRequest(per)
		Wait For B4XPage_PermissionResult(Permission As String, Result As Boolean)
		If (Result) Then
			PassedCount = PassedCount + 1
			Log("Permission granted: " & per)
		End If
	Next
	
	'Log("Passed Count is: " & PassedCount)
	'Log("Permissions length size: " & Permissions.Size)
	If (PassedCount == Permissions.Size) Then
		permPassed = True
	End If

	If (permPassed == True) Then
		ImpLog.LogInfo("B4XMainPage permissions check passed")
		'ToastMessageShow("Passed", False)
	Else
		ImpLog.LogError("B4XMainpage permissions check failed")
		'ToastMessageShow("Permissions Check Failed", False)
	End If

	Return permPassed
End Sub

Private Sub LogBleMainInfo(Msg As String)
	ImpLog.LogCatInfo(Msg, ImpLog.LOG_CAT_BLE_B4XMAIN)
End Sub

Private Sub LogBleMainVerbose(Msg As String)
	ImpLog.LogCatVerbose(Msg, ImpLog.LOG_CAT_BLE_B4XMAIN)
End Sub

Private Sub LogBleMainError(Msg As String)
	ImpLog.LogCatError(Msg, ImpLog.LOG_CAT_BLE_B4XMAIN)
End Sub

Private Sub LogBleMainWarn(Msg As String)
	ImpLog.LogCatWarn(Msg, ImpLog.LOG_CAT_BLE_B4XMAIN)
End Sub


Sub Manager1_DeviceFound (Name As String, Id As String, AdvertisingData As Map, RSSI As Double)
	LogBleMainVerbose("B4XMainPage Manager1 Device Found")
	Dim PageInfo As B4XPageInfo = B4XPages.GetManager.GetTopPage()
	If (PageInfo.Id.ToLowerCase == PageConsts.PAIRING_PAGE_ID.ToLowerCase) Then
		Dim PairPg As PairingPage = B4XPages.GetManager.GetPage(PageConsts.PAIRING_PAGE_ID)
		PairPg.Manager1_DeviceFound(Name, Id, AdvertisingData, RSSI)
	Else
		LogBleMainWarn("B4XMainPage Manager1_DeviceFound was called while PairingPage not on top")
		CI_CoreInterface.Manager1_DeviceFound(Name, Id, AdvertisingData, RSSI)
	End If
End Sub


Sub Manager2_DeviceFound (Name As String, Id As String, AdvertisingData As Map, RSSI As Double)
	LogBleMainVerbose("B4XMainPage Manager2 Device Found")
	Dim PageInfo As B4XPageInfo = B4XPages.GetManager.GetTopPage()
	If (PageInfo.Id.ToLowerCase == PageConsts.PAIRING_PAGE_ID.ToLowerCase) Then
		Dim PairPg As PairingPage = B4XPages.GetManager.GetPage(PageConsts.PAIRING_PAGE_ID)
		PairPg.Manager2_DeviceFound(Name, Id, AdvertisingData, RSSI)
	Else
		LogBleMainWarn("B4XMainPage Manager2_DeviceFound was called while PairingPage not on top")
		CI_CoreInterface.Manager2_DeviceFound(Name, Id, AdvertisingData, RSSI)
	End If
End Sub

Sub Manager1_Connected (services As List)
	LogBleMainInfo("B4XMainPage Manager 1 - connected")
	Dim PageInfo As B4XPageInfo = B4XPages.GetManager.GetTopPage()
	If (PageInfo.Id.ToLowerCase == PageConsts.PAIRING_PAGE_ID.ToLowerCase) Then
		Dim PairPg As PairingPage = B4XPages.GetManager.GetPage(PageConsts.PAIRING_PAGE_ID)
		PairPg.Manager1_Connected(services)
	Else
		LogBleMainError("B4XMainPage Manager1_Connected Called while PairingPage not on top")
		CI_CoreInterface.Manager1_Connected(services)
		CI_CoreInterface.devPair2
	End If
End Sub

Sub Manager2_Connected (services As List)
	LogBleMainInfo("B4XMainPage Manager 2 - connected")
	Dim PageInfo As B4XPageInfo = B4XPages.GetManager.GetTopPage()
	If (PageInfo.Id.ToLowerCase == PageConsts.PAIRING_PAGE_ID.ToLowerCase) Then
		Dim PairPg As PairingPage = B4XPages.GetManager.GetPage(PageConsts.PAIRING_PAGE_ID)
		PairPg.Manager2_Connected(services)
	Else
		LogBleMainError("B4XMainPage Manager2_Connected Called while PairingPage not on top")
		CI_CoreInterface.Manager2_Connected(services)
	End If
End Sub


Sub Manager1_Disconnected
	LogBleMainInfo("B4XMainPage Manager 1 - disconnected")
	Dim PageInfo As B4XPageInfo = B4XPages.GetManager.GetTopPage()
	If (PageInfo.Id.ToLowerCase == PageConsts.PAIRING_PAGE_ID.ToLowerCase) Then
		'Pairing page on top
		Dim PairPg As PairingPage = B4XPages.GetManager.GetPage(PageConsts.PAIRING_PAGE_ID)
		PairPg.Manager1_Disconnected
	Else If (PageInfo.Id.ToLowerCase == PageConsts.DEVICE_TEST_PAGE_ID.ToLowerCase) Then
		' Device test page on top
		Dim DevTestPage As DeviceTestPage = B4XPages.GetManager.GetPage(PageConsts.DEVICE_TEST_PAGE_ID)
		DevTestPage.Manager1_Disconnected
	Else If (PageInfo.Id.ToLowerCase == PageConsts.RECORD_SESSION_PAGE_ID.ToLowerCase) Then
		' Record Session page on top
		Dim RecPage As RecordSessionPage = B4XPages.GetManager.GetPage(PageConsts.RECORD_SESSION_PAGE_ID)
		RecPage.Manager1_Disconnected
	Else
		CI_CoreInterface.Manager1_Disconnected
	End If
End Sub

Sub Manager2_Disconnected
	LogBleMainInfo("B4XMainPage Manager 2 - disconnected")

	Dim PageInfo As B4XPageInfo = B4XPages.GetManager.GetTopPage()
	If (PageInfo.Id.ToLowerCase == PageConsts.PAIRING_PAGE_ID.ToLowerCase) Then
		' Pairing page on top
		Dim PairPg As PairingPage = B4XPages.GetManager.GetPage(PageConsts.PAIRING_PAGE_ID)
		PairPg.Manager2_Disconnected
	Else If (PageInfo.Id.ToLowerCase == PageConsts.DEVICE_TEST_PAGE_ID.ToLowerCase) Then
		' Device test page on top
		Dim DevTestPage As DeviceTestPage = B4XPages.GetManager.GetPage(PageConsts.DEVICE_TEST_PAGE_ID)
		DevTestPage.Manager2_Disconnected
	Else If (PageInfo.Id.ToLowerCase == PageConsts.RECORD_SESSION_PAGE_ID.ToLowerCase) Then
		' RecordSession page on top
		Dim RecPage As RecordSessionPage = B4XPages.GetManager.GetPage(PageConsts.RECORD_SESSION_PAGE_ID)
		RecPage.Manager2_Disconnected
	Else
		CI_CoreInterface.Manager2_Disconnected
	End If
End Sub


Sub Manager1_DataAvailable (ServiceId As String, Characteristics As Map)
	LogBleMainVerbose("B4XMainPage Manager 1 - data available")
	Try
		Dim PageInfo As B4XPageInfo = B4XPages.GetManager.GetTopPage()
		If (PageInfo.Id.ToLowerCase == PageConsts.DEVICE_TEST_PAGE_ID.ToLowerCase) Then
			Dim DevTestPage As DeviceTestPage = B4XPages.GetManager.GetPage(PageConsts.DEVICE_TEST_PAGE_ID)
			DevTestPage.Manager1_DataAvailable(ServiceId, Characteristics)
		Else If (PageInfo.Id.ToLowerCase == PageConsts.RECORD_SESSION_PAGE_ID.ToLowerCase) Then
			Dim RecPage As RecordSessionPage = B4XPages.GetManager.GetPage(PageConsts.RECORD_SESSION_PAGE_ID)
			RecPage.Manager1_DataAvailable(ServiceId, Characteristics)
		Else If (PageInfo.Id.ToLowerCase == PageConsts.PAIRING_PAGE_ID.ToLowerCase) Then
			Dim PairPage As PairingPage = B4XPages.GetManager.GetPage(PageConsts.PAIRING_PAGE_ID)
			PairPage.Manager1_DataAvailable(ServiceId, Characteristics)
		Else
			CI_CoreInterface.Manager1_DataAvailable(ServiceId, Characteristics)
		End If
	Catch
		LogBleMainError("B4XMainPage, Manager1_DataAvailable Exception caught" & LastException.Message)
	End Try		
End Sub


Sub Manager2_DataAvailable (ServiceId As String, Characteristics As Map)
	LogBleMainVerbose("B4XMainPage Manager 2 - data available")
	Try
		Dim PageInfo As B4XPageInfo = B4XPages.GetManager.GetTopPage()
		If (PageInfo.Id.ToLowerCase == PageConsts.DEVICE_TEST_PAGE_ID.ToLowerCase) Then
			Dim DevTestPage As DeviceTestPage = B4XPages.GetManager.GetPage(PageConsts.DEVICE_TEST_PAGE_ID)
			DevTestPage.Manager2_DataAvailable(ServiceId, Characteristics)
		Else If (PageInfo.Id.ToLowerCase == PageConsts.RECORD_SESSION_PAGE_ID.ToLowerCase) Then
			Dim RecPage As RecordSessionPage = B4XPages.GetManager.GetPage(PageConsts.RECORD_SESSION_PAGE_ID)
			RecPage.Manager2_DataAvailable(ServiceId, Characteristics)
		Else If (PageInfo.Id.ToLowerCase == PageConsts.PAIRING_PAGE_ID.ToLowerCase) Then
			Dim PairPage As PairingPage = B4XPages.GetManager.GetPage(PageConsts.PAIRING_PAGE_ID)
			PairPage.Manager2_DataAvailable(ServiceId, Characteristics)
		Else
			CI_CoreInterface.Manager2_DataAvailable(ServiceId, Characteristics)
		End If
	Catch
		LogBleMainError("B4XMainPage, Manager2_DataAvailable Exception caught" & LastException.Message)
	End Try	
End Sub


Public Sub logBodyData
	For i = 0 To 14
		If  CI_CoreInterface.muscleData1(i) > 0 Then LogBleMainVerbose("muscleData1-" & i & " = " & CI_CoreInterface.muscleData1(i))
	Next
	For i = 0 To 14
		If  CI_CoreInterface.muscleData2(i) > 0 Then LogBleMainVerbose("muscleData2-" & i & " = " & CI_CoreInterface.muscleData2(i))
	Next
	LogBleMainVerbose("HR1 = " & CI_CoreInterface.hr1)
	LogBleMainVerbose("BR1 = " & CI_CoreInterface.br1)
	LogBleMainVerbose("HR2 = " & CI_CoreInterface.hr2)
	LogBleMainVerbose("BR2 = " & CI_CoreInterface.br2)
End Sub

