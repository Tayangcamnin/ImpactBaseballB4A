B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=9.85
@EndOfDesignText@
' Main Page is the Dashboard


#Region Shared Files
#CustomBuildAction: folders ready,%WINDIR%\System32\cmd.exe, /c "..\..\check_key.bat"
#CustomBuildAction: folders ready,%WINDIR%\System32\cmd.exe, /c "..\..\make_exer_pack.bat" > build_exer_pack_out.txt
#CustomBuildAction: folders ready,%WINDIR%\System32\cmd.exe, /c "..\..\make_scorevis_pack.bat" > build_scorevis_pack_out.txt
#CustomBuildAction: folders ready,%WINDIR%\System32\cmd.exe, /c "..\..\make_frontavatar_pack.bat" > build_frontavatar_pack_out.txt
#CustomBuildAction: folders ready,%WINDIR%\System32\cmd.exe, /c "..\..\make_backavatar_pack.bat" > build_backavatar_pack_out.txt

#CustomBuildAction: folders ready, %WINDIR%\System32\Robocopy.exe,"..\..\Shared Files" "..\Files"

'Ctrl + click to sync files: ide://run?file=%WINDIR%\System32\Robocopy.exe&args=..\..\Shared+Files&args=..\Files&FilesSync=True
#End Region

'Ctrl + click to export as zip: ide://run?File=%B4X%\Zipper.jar&Args=Project.zip

Sub Class_Globals
	Private Root As B4XView
	Private xui As XUI

	Private SCORE_TEXT_COLOR As Int = Colors.RGB(220, 220, 220)
	Private SCORE_NUM_COLOR As Int = Colors.White
	Private SCORE_TEXT_SIZE As Int = 20
	Private SCORE_NUM_SIZE As Int = 30
	Private IMPACT_SCORE_TITLE As String = "Impact" & CRLF & "Score" & CRLF
	Private PRECISION_SCORE_TITLE As String = "Precision" & CRLF & "Score" & CRLF
	Private BEST_SCORE_TITLE As String = "Best" & CRLF & "Session" & CRLF
	Private RANK_TEXT_SIZE As Int = 24
	Private RANK_HASH_TEXT_SIZE As Int = RANK_TEXT_SIZE * 0.8
	Private RANKING_BITMAP_BASE_FILENAME As String = "ranking_"
	Private RANKING_BITMAP_FILE_EXT As String = ".png"
	Private RANKING_SPECIAL_IMAGE_FIRST_INDEX As Int = 1	' the first ranking with special image of its own
	Private RANKING_SPECIAL_IMAGE_LAST_INDEX As Int = 3	' the last ranking with a special image of its own
	Private RANKING_GENERAL_IMAGE_INDEX As Int = RANKING_SPECIAL_IMAGE_FIRST_INDEX - 1 ' bitmap image for general rankings
	Private Athalyzer As AthleteAnalyzer
	
	' List of Bitmap objects such that the first item (at index 0)
	' is the bitmap for rankings greater than 3 and the bitmaps at
	' index 1, 2, and 3 are the bitmaps to use for rankings 1, 2, and 3
	Private RankingBitmapList As List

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
	
	' statuses to return from timer check resumable subs
	Private Const TIMER_CHECK_START As Int = 1
	Private Const TIMER_CHECK_IN_PROGRESS As Int = 2
	Private Const TIMER_CHECK_DONE As Int = 3
	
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
	Private DashboardPrecisionScoreLabel As Label 'ignore
	Private DashboardImpactScoreLabel As Label 'ignore
	Private DashboardBestScoreLabel As Label 'ignore
	
	Private DashboardRankPanel As Panel 'ignore
	Private DashboardSmallRankLabel As Label 'ignore
	Private DashboardRankB4XLoadingIndicator As B4XLoadingIndicator 'ignore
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
	
	CI_CoreInterface.CoreInterfaceInit


	MetricsB4XImageView.Load(File.DirAssets, AppConsts.ASSETS_DASH_METRICS_FILENAME)
	UiHelper.HorizCenterInParentWithOffsetAbsolute(MetricsB4XImageView.mBase, 0 - MetricsB4XImageView.mBase.Width)
	UiHelper.HorizCenterInParentWithOffsetAbsolute(MetricsLabel, MetricsB4XImageView.mBase.Width)
	
	ViewSessionsB4XImageView.Load(File.DirAssets, AppConsts.ASSETS_DASH_VIEW_SESSIONS_FILENAME)
	UiHelper.HorizCenterInParentWithOffsetAbsolute(ViewSessionsB4XImageView.mBase, 0 - ViewSessionsB4XImageView.mBase.Width)
	UiHelper.HorizCenterInParentWithOffsetAbsolute(ViewSessionsLabel, ViewSessionsB4XImageView.mBase.Width)
	
	RecordSessionB4XImageView.Load(File.DirAssets, AppConsts.ASSETS_DASH_RECORD_SESSION_FILENAME)
	UiHelper.HorizCenterInParentWithOffsetAbsolute(RecordSessionB4XImageView.mBase, 0 - RecordSessionB4XImageView.mBase.Width)
	UiHelper.HorizCenterInParentWithOffsetAbsolute(RecordSessionLabel, RecordSessionB4XImageView.mBase.Width)
	
	Dim CurBriefVer As Int = AppVars.SettingsGetSessionBriefVersion
	If (CurBriefVer < SessionBriefHelper.SESS_BRIEF_VER_CURRENT) Then
		' need to rebuild the session brief file for all athletes (reindex)
		ImpLog.LogInfo("B4XMainPage - reindexing all athlete sessions")
		Utilities.AthleteListReindexAll
	Else
		ImpLog.LogInfo("B4XMainPage - not reindexing all athlete sessions")
	End If
	
	RankingBitmapList.Initialize
	Dim RankIndex As Int
	For RankIndex = RANKING_GENERAL_IMAGE_INDEX To RANKING_SPECIAL_IMAGE_LAST_INDEX
		Dim OneFileName As String = RANKING_BITMAP_BASE_FILENAME & RankIndex & RANKING_BITMAP_FILE_EXT
		Dim OneRankBitmap As Bitmap
		OneRankBitmap = xui.LoadBitmapResize(File.DirAssets, OneFileName, DashboardRankPanel.Width, DashboardRankPanel.Height, True)
		RankingBitmapList.Add(OneRankBitmap)
	Next
	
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


' Analyze the scores and ranking while giving allowing 
' the UI to continue processing.  The AthleteAnalysisDone callback
' will be called as each piece of data is available.
Private Sub AnalyzeScoresAndRankingAsync(AthId As String)
	
	If (Not(Athalyzer == Null)) Then
		If (Athalyzer.IsInitialized) Then
			Athalyzer.CancelAnalysis
		End If
	End If
	
	Dim ShowIndicator As Boolean = False
	If (Utilities.AthleteListGetSize > 0) Then
		ShowIndicator = True
	End If
	
	ClearRankingBadge(ShowIndicator)
	
	Dim NewAthAnalyzer As AthleteAnalyzer
	NewAthAnalyzer.Initialize(AthId, Me)
	
	Athalyzer = NewAthAnalyzer
	If (Not(Athalyzer.AnalyzeNowAsync)) Then
		ImpLog.LogError("B4XMainPage athlete analyzer failed to start")
	End If
	
End Sub

' calculate the athlete's imapact score, precision score and ranking
' then update the UI to match.
'Private Sub UpdateScoresAndRanking
'	Dim SessionScoreSum As Int = 0
'	Dim AthleteImpactScore As Double = 0.0
'	Dim AthletePrecisionScore As Double = 0.0
'	Dim AthleteBestSessionScore As Double = 0.0
'	Dim CurSessBriefList As List
'	CurSessBriefList = Utilities.SessionBriefListGetSortedSessionBriefs
'
'	If (CurSessBriefList.Size > 0) Then
'		' we have sessions so calculate the overall impact score for all sessions
'		If (AppVars.SettingsGetUseEnhancedSamples) Then
'			' using enhanced scores
'			For Each OneBrief As SessionBriefData In CurSessBriefList
'				SessionScoreSum = SessionScoreSum + OneBrief.SessionScoreEnh
'				If (OneBrief.SessionScoreEnh > AthleteBestSessionScore) Then
'					AthleteBestSessionScore = OneBrief.SessionScoreEnh
'				End If
'			Next
'		Else
'			' using raw scores
'			For Each OneBrief As SessionBriefData In CurSessBriefList
'				SessionScoreSum = SessionScoreSum + OneBrief.SessionScoreRaw
'				If (OneBrief.SessionScoreRaw > AthleteBestSessionScore) Then
'					AthleteBestSessionScore = OneBrief.SessionScoreRaw
'				End If
'			Next
'		End If
'		AthleteImpactScore = SessionScoreSum / CurSessBriefList.Size
'	End If
'
'	DashboardImpactScoreLabel.Text = CreateScoreCSB(IMPACT_SCORE_TITLE, AthleteImpactScore)
'
'	' For now use the athlete rank label to show the best score.
'	DashboardBestScoreLabel.Text = CreateScoreCSB(BEST_SCORE_TITLE, AthleteBestSessionScore)
'	Dim DevSqrSum As Double = 0.0
'	
'	If (AppVars.SettingsGetUseEnhancedSamples) Then
'		' using enhanced scores
'		For Each OneBrief As SessionBriefData In CurSessBriefList
'			Dim OneDeviation As Double = OneBrief.SessionScoreEnh - AthleteImpactScore
'			DevSqrSum = DevSqrSum + (OneDeviation * OneDeviation)
'		Next
'	Else
'		' using raw scores
'		For Each OneBrief As SessionBriefData In CurSessBriefList
'			For Each OneBrief As SessionBriefData In CurSessBriefList
'				Dim OneDeviation As Double = OneBrief.SessionScoreRaw - AthleteImpactScore
'				DevSqrSum = DevSqrSum + (OneDeviation * OneDeviation)
'			Next
'		Next
'	End If
'	
'	Dim Variance As Double = 0.0
'	If (CurSessBriefList.Size > 0) Then
'		If (CurSessBriefList.Size > 1) Then
'			Variance = DevSqrSum / (CurSessBriefList.Size - 1)
'		Else
'			Variance = DevSqrSum / CurSessBriefList.Size
'		End If
'		Dim StdDev As Double = Sqrt(Variance)  ' the standard deviation for all sessions
'		AthletePrecisionScore = 100.0 - StdDev
'	End If
'	DashboardPrecisionScoreLabel.Text = CreateScoreCSB(PRECISION_SCORE_TITLE, AthletePrecisionScore)
'	
'	UpdateRankingAsync
'End Sub


' Get the ranking of the current athlete as an int where 1 is the best ranking and
' the number of athletes there are in the DB is the last ranking
'Private Sub GetCurAthleteRanking As Int
'	Dim RankingToRet As Int = 0
'	
'	Dim Ath As Athlete
'	Ath.Initialize()
'	If (Utilities.AthleteCurrentCopyTo(Ath) == False) Then
'		ImpLog.LogError("B4XMainPage- GetCurAthleteRanking Could not get current Athlete")
'	Else
'		Dim RankedAthIdList As List = Utilities.GetAthleteRankingList
'		Dim AthCount As Int = 0
'		For Each AthId As String In RankedAthIdList
'			AthCount = AthCount + 1
'			If (AthId == Ath.GetAthleteId) Then
'				' found the ranking for current athlete
'				RankingToRet = AthCount
'				Exit
'			End If
'		Next
'	End If
'	Return RankingToRet
'End Sub


' Get the ranking of the current athlete as an int where 1 is the best ranking and
' the number of athletes there are in the DB is the last ranking
'Private Sub UpdateRankingAsync
'	ClearRankingBadge(True)
'	Utilities.GetAthleteRankingListAsync(Me)
'End Sub

' Callback for the Utilities.GetAthleteRankingListAsync call
' RankingList is a list of all athlete IDs in ranked order such
'     that the first list entry is the number 1 ranking and the second
'     list entry is the number 2 ranked athlete etc.
'Public Sub AthleteRankListDone(RankingList As List)
'	Dim CurAthRank As Int
'	Dim Ath As Athlete
'	Ath.Initialize()
'	If (Utilities.AthleteCurrentCopyTo(Ath) == False) Then
'		ImpLog.LogError("B4XMainPage- GetCurAthleteRanking Could not get current Athlete")
'	Else
'		Dim AthCount As Int = 0
'		For Each AthId As String In RankingList
'			AthCount = AthCount + 1
'			If (AthId == Ath.GetAthleteId) Then
'				' found the ranking for current athlete
'				CurAthRank = AthCount
'				Exit
'			End If
'		Next
'	End If
'
'	SetRankingBadge(CurAthRank)
'End Sub

' Clear the ranking badge in the UI so that the badge is visible but no 
' ranking is in it.  this is useful if ranking is unknown (waiting to calculate it)
' ShowWaitingIndicator specifies if the waiting/loading indicator animation should be
'     shown in the ranking badge.  If passed value is true it will be shown in which
'     case call SetRankingBadge to turn off the waiting indicator.
Private Sub ClearRankingBadge(ShowWaitingIndicator As Boolean)
	If (ShowWaitingIndicator) Then
		DashboardRankB4XLoadingIndicator.Show
	Else
		DashboardRankB4XLoadingIndicator.Hide
	End If
	DashboardRankPanel.SetBackgroundImage(RankingBitmapList.Get(RANKING_GENERAL_IMAGE_INDEX))
	DashboardSmallRankLabel.Text = ""
End Sub

' Set the UI to display the passed passed new ranking value
Private Sub SetRankingBadge(NewRanking As Int)
	Dim csb As CSBuilder
	csb.Initialize
	csb.Color(Colors.Black).Size(RANK_HASH_TEXT_SIZE).VerticalAlign(-12).Append("#").PopAll
	csb.Color(Colors.Black).Size(RANK_TEXT_SIZE).Bold.Append(NewRanking).PopAll
	DashboardSmallRankLabel.Text = csb
	
	' just in case the loading indicator was visible, hide it here
	DashboardRankB4XLoadingIndicator.Hide
	
	Dim BitmapIndex As Int = RANKING_GENERAL_IMAGE_INDEX
	If (NewRanking >= RANKING_SPECIAL_IMAGE_FIRST_INDEX And NewRanking <=RANKING_SPECIAL_IMAGE_LAST_INDEX) Then
		' this ranking has its own special background image and the general 
		' ranking text can be hidden
		BitmapIndex = NewRanking
		DashboardSmallRankLabel.Visible = False
	Else
		' This ranking gets a general bitmap background
		' and the text label will be shown with the rank number in it
		DashboardSmallRankLabel.Visible = True
	End If
	
	' set the background image to either the general background image or
	' the special background image for high ranks
	DashboardRankPanel.SetBackgroundImage(RankingBitmapList.Get(BitmapIndex))

End Sub


' create and return a CSBuilder object that when set to text of a label will 
' display a text part and a numeric part with appropriate formating for the 
' circles above the main buttons.
Private Sub CreateScoreCSB(TextPart As String, ScorePart As Double) As CSBuilder
	Dim csb As CSBuilder
	csb.Initialize
	csb.Color(SCORE_TEXT_COLOR).Size(SCORE_TEXT_SIZE).Append(TextPart).PopAll
	csb.Color(SCORE_NUM_COLOR).Size(SCORE_NUM_SIZE).Bold.Append(NumberFormat(ScorePart, 1, 1))
	Return csb.PopAll
End Sub


' Callback for AthleteAnalyzer
Public Sub AthleteAnalysisDone(AthAnalyzer As AthleteAnalyzer, DataId As Int)
	'LogColor("AthleteAnalysisDone, DataID is: " & DataId, Colors.Blue)
	If (DataId = AthAnalyzer.DATA_ID_BEST_SESS_SCORE) Then
		DashboardBestScoreLabel.Text = CreateScoreCSB(BEST_SCORE_TITLE, AthAnalyzer.GetBestScore)
		ImpLog.LogInfo("B4XMainPage - AthleteAnalysisDone Best Score: " & AthAnalyzer.GetBestScore)
		
	Else If (DataId == AthAnalyzer.DATA_ID_IMPACT_SCORE) Then
		DashboardImpactScoreLabel.Text = CreateScoreCSB(IMPACT_SCORE_TITLE, AthAnalyzer.GetImpactScore)
		ImpLog.LogInfo("B4XMainPage - AthleteAnalysisDone Impact Score: " & AthAnalyzer.GetImpactScore)
	
	Else If (DataId == AthAnalyzer.DATA_ID_PRECISION_SCORE) Then
		DashboardPrecisionScoreLabel.Text = CreateScoreCSB(PRECISION_SCORE_TITLE, AthAnalyzer.GetPrecisionScore)
		ImpLog.LogInfo("B4XMainPage - AthleteAnalysisDone Precision Score: " & AthAnalyzer.GetPrecisionScore)
	
	Else If (DataId == AthAnalyzer.DATA_ID_RANKING) Then
		SetRankingBadge(AthAnalyzer.GetRanking)
		ImpLog.LogInfo("B4XMainPage - AthleteAnalysisDone Ranking: " & AthAnalyzer.GetRanking)
	
	Else 
		ImpLog.LogWarn("B4XMainPage - AthleteAnalysisDone got unexpected DataId")
	End If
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


' Check if the user has the permissions needed to run the app.  If possible the user will be prompted
' for those permissions.  Note some permissions are not continually prompted for and once answered they
' will stick with the app.
' This is intended to be called multiple times from the check first setup timer.
' It will return one of:
'   TIMER_CHECK_START, TIMER_CHECK_IN_PROGRESS, or TIMER_CHECK_DONE
'   to indicate the status of the check.  The caller knows the check and
'   the UI associated with it is finished when TIMER_CHECK_DONE is returned
Private Sub TimerCheckPermissions As ResumableSub
	ImpLog.LogInfo("Timer - Checking permissions")
	If (Not(HaveCheckedPermissionsInTimer)) Then
		' Havent started a permission check yet so start one.
		HaveCheckedPermissionsInTimer = True
		Wait For (CheckPermissions) Complete (PermResult As Boolean)
		If (PermResult == False) Then
			'Log("No Permissions")
			ImpLog.LogInfo("No Permissions")
		Else
			'Log("Have Permissions")
			ImpLog.LogInfo("Have Permissions")
		End If
		FinishedCheckingPermissionsInTimer = True
		Return TIMER_CHECK_START ' means the check has been started
	Else 
		' have already started checking permissions
		If (Not(FinishedCheckingPermissionsInTimer)) Then
			' Have not finished checking permisssions
			Return TIMER_CHECK_IN_PROGRESS ' means check still in progress
		Else
			Return TIMER_CHECK_DONE  ' means the check is complete
		End If
	End If
End Sub


' Check if the user needs a valid license.  If they do then they will be prompted to 
' see if they wann to go enter the license now.
' This is intended to be called multiple times from the check first setup timer.
' It will return one of:
'   TIMER_CHECK_START, TIMER_CHECK_IN_PROGRESS, or TIMER_CHECK_DONE
'   to indicate the status of the check.  The caller knows the check and
'   the UI associated with it is finished when TIMER_CHECK_DONE is returned
Private Sub TimerCheckLicenseValid As ResumableSub
	ImpLog.LogInfo("Timer - Checking License Key ")
	
	Dim TheImpKey As ImpKey = AppVars.SettingsGetLicenseKey
	If (Not ((TheImpKey == Null) Or (TheImpKey.HasExpired)) ) Then
		' no prompt needed
		Return TIMER_CHECK_DONE ' no prompt needed license is good
	End If
	
	' If we get here then we need a prompt
	If (Not(HavePromptedLicenseInTimer)) Then
		' haven't prompted for new license yet
		HavePromptedLicenseInTimer = True
		Dim PromptTitle As String = ""
		Dim PromptMessage As String = "Enter a license key now?"
		If (TheImpKey == Null) Then
			' no license key
			PromptTitle = "No License Key"
		Else
			PromptTitle = "No License Key"
		End If
		
		Wait For (ConfirmWithUser(PromptTitle, PromptMessage)) Complete (LicKeyResult As Boolean)
		If (LicKeyResult) Then
			ImpLog.LogInfo("Opening to settings to enter license key")
			B4XPages.ShowPage(PageConsts.LICENSE_PAGE_ID)
		Else
			ImpLog.LogInfo("User canceled, does not want to open seetings for license key entry")
		End If
		FinsishedLicenseChecksInTimer = True
		Return TIMER_CHECK_START
	Else
		' Have already prompted the user once
		If (Not(FinsishedLicenseChecksInTimer)) Then
			Return TIMER_CHECK_IN_PROGRESS
		Else
			Return TIMER_CHECK_DONE
		End If
	End If
End Sub
	

' Check if the user needs a warning that there license will expire soon.
' if a warning is needed then present it to the user.
' This is intended to be called multiple times from the check first setup timer.
' It will return one of:
'   TIMER_CHECK_START, TIMER_CHECK_IN_PROGRESS, or TIMER_CHECK_DONE
'   to indicate the status of the check.  The caller knows the check and
'   the UI associated with it is finished when TIMER_CHECK_DONE is returned
Private Sub TimerCheckLicenseWarning As ResumableSub
	ImpLog.LogInfo("Timer - Checking License for warning")
	
	' The number of days before expiring when a warning should be given to the user
	Dim Const START_WARNING_DAYS As Long = 10
	
	' The minimum number of ticks that should elapse between each warning 
	' persistent even when app closes
	Dim Const MIN_TICKS_BETWEEN_WARNING As Long = DateTime.TicksPerDay        ' only one warning per 24 hours
	
	Dim TheImpKey As ImpKey = AppVars.SettingsGetLicenseKey
	If ( (TheImpKey == Null) Or (TheImpKey.HasExpired) Or (TheImpKey.DaysToExpiration > START_WARNING_DAYS) )  Then
		' no warning prompt needed either missing license, or expired or too far in future for a warning
		Return TIMER_CHECK_DONE ' no warning prompt needed the license has expired
	End If
	
	Dim NowTicks As Long = DateTime.Now
	Dim TicksSinceLast As Long = NowTicks - AppVars.SettingsGetLastLicenseExpireWarn
	If (TicksSinceLast < MIN_TICKS_BETWEEN_WARNING) Then
		' we've already warned the user recently so don't warn again
		'ImpLog.LogInfo("Need license expiration warning but already gave one recently")
		'ImpLog.LogInfo("TicksSinceLast:    " & TicksSinceLast)
		'ImpLog.LogInfo("MIN TICKS_BETWEEN: " & MIN_TICKS_BETWEEN_WARNING)
		If ((HaveWarnedLicenseExpireSoonInTimer) And (Not(FinishedWarningLicenseExpireSoonInTimer))) Then
			' the warning hasn't finished.
			Return TIMER_CHECK_IN_PROGRESS
		Else
			' the warning has completed
			Return TIMER_CHECK_DONE
		End If
	End If
	

	'If we get here then we need to warn one time
	
	If (Not(HaveWarnedLicenseExpireSoonInTimer)) Then
		' Havent warned yet so need to warn
		HaveWarnedLicenseExpireSoonInTimer = True
		AppVars.SettingsSetLastLicenseExpireWarn(NowTicks)
		Wait For (MessageToUser("License Expiring Soon", TheImpKey.TimeToExpirationForHumans)) Complete (Result As Boolean)
		FinishedWarningLicenseExpireSoonInTimer = True
		Return TIMER_CHECK_START
	Else
		' have already presented the warning
		If (Not(FinishedWarningLicenseExpireSoonInTimer)) Then
			' the warning hasn't finished.
			Return TIMER_CHECK_IN_PROGRESS
		Else 
			' the warning has completed
			Return TIMER_CHECK_DONE
		End If
	End If
End Sub	


' when starting up check if there is a coach profile saved, if not then take user to 
' the edit coach profile page.
Sub CheckFirstSetup_Tick
	ImpLog.LogInfo("*************** In CheckFirstSetup timer tick ****************")
	
	' Check for permissions
	Wait For (TimerCheckPermissions) Complete (TimerCheckPermResult As Int)
	If (TimerCheckPermResult <> TIMER_CHECK_DONE) Then
		' the permission check is not done so leave timer on
		' and just retrun
		Return
	End If
	ImpLog.LogInfo("Permision Check DONE")

	' check for valid license
	Wait For (TimerCheckLicenseValid) Complete (TimerCheckLicResult As Int)
	If (TimerCheckLicResult <> TIMER_CHECK_DONE) Then
		' the License check is not done so leave timer on
		' and just retrun
		Return
	End If
	ImpLog.LogInfo("License Valid Check DONE")

	
	' Check if we need license expiring soon warning
	Wait For (TimerCheckLicenseWarning) Complete (TimerCheckWarningResult As Int)
	If (TimerCheckWarningResult <> TIMER_CHECK_DONE) Then
		Return
	End If
	ImpLog.LogInfo("License Warning Check DONE")


	' Check to see if we have a valid license since user may have
	' dismissed the notice above rather than provided a real valid license
	' If there is no valid license then we can disable the timer
	Dim TheImpKey As ImpKey = AppVars.SettingsGetLicenseKey
	If ( (TheImpKey == Null) Or (TheImpKey.HasExpired) )  Then
		CheckFirstSetupTimer.Enabled = False
		Return
	End If

	
	' We know there is a valid license, so check if we have a coach entered, if not then
	' take the user to edit the coach info.
	If ((Not(Utilities.CoachCurrentCheckExistsInDb)) And (Not(HavePresentedCoachEdit))) Then
		HavePresentedCoachEdit = True
		xui.MsgboxAsync("Tap OK then update and save your coach profile", "Getting Started!")
		B4XPages.ShowPage(PageConsts.COACH_PROFILE_PAGE_ID)
		Return
	End If

	' At this point there is nothing left to check so turn off the timer
	CheckFirstSetupTimer.Enabled = False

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
		'ImpToast.Show(Root, "No Athlete Selected.")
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
		'ImpToast.ShowError(Root, "No permissions, please add permissions to this app")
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
		ImpToast.Show(Root, "No Sessions recorded to view for current athlete")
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
		ImpToast.Show(Root, "No Sessions recorded for metrics for current athlete")
	Else
		' make sure the session selection page is set to single selectiong mode
		Dim ssp As SessionSelectionPage = B4XPages.GetPage(PageConsts.SESSION_SELECTION_PAGE_ID)
		ssp.SetMultiSelect(True)
		B4XPages.ShowPage(PageConsts.SESSION_SELECTION_PAGE_ID)
	End If
End Sub


Private Sub SetupSessions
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
	
'	'ImpToast.Show(Root, $"With BBCodeView, text is the king. The text layout engine builds the layout based on the text. This is similar to html code. However, unlike html where you need to run a monstrous engine inside your app, here there is no additional engine. BBCodeView is made of a ScrollView with an ImageView and additional views that you can add."$)
'	ImpToast.Show(Root, $"With BBCodeView, text is the king. The engine builds the ${CRLF}layout based on the text. This is similar to html code. ${CRLF}However, unlike html where you need to run a "$)
'
'	Return
	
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
		ImpToast.Show(Root, "No Sessions recorded for current athlete")
	Else
		Dim viewSessPg As ViewSessionPage = B4XPages.GetPage(PageConsts.VIEW_SESSION_PAGE_ID)
		Dim LastSess As Session = Utilities.SessionGetFromDbForSessionBrief(LastSessBrief)
		viewSessPg.SessionToViewAssignFrom(LastSess)
		B4XPages.ShowPage(PageConsts.VIEW_SESSION_PAGE_ID)
	End If

End Sub

Private Sub B4XPage_Appear
	ImpLog.LogPageAppear(B4XPages.GetPageId(Me))
'	If (Not(AppVars.GetLoggedIn)) Then
'		B4XPages.ShowPage(PageConsts.LOGIN_PAGE_ID)
'		Return
'	End If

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

	If (Not(Utilities.CoachCurrentCheckExistsInDb)) Then
		CheckFirstSetupTimer.Enabled = True
	End If

	'UpdateScoresAndRanking
	AnalyzeScoresAndRankingAsync(Ath.GetAthleteId)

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
			ImpLog.LogInfo("Permission granted: " & per)
		Else
			ImpLog.LogWarn("Permission NOT granted: " & per)
		End If
	Next
	
	'Log("Passed Count is: " & PassedCount)
	'Log("Permissions length size: " & Permissions.Size)
	If (PassedCount == Permissions.Size) Then
		permPassed = True
	End If

	If (permPassed == True) Then
		ImpLog.LogInfo("B4XMainPage permissions check passed")
		'ImpToast.ShowSuccess(Root, "Passed")
	Else
		ImpLog.LogError("B4XMainpage permissions check failed")
		'ImpToast.ShowError(Root, "Permissions Check Failed")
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
		CI_CoreInterface.Manager1_Connected(services, Null)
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
		CI_CoreInterface.Manager2_Connected(services, Null)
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
	Else If (PageInfo.Id.ToLowerCase == PageConsts.CALIBRATE_PAGE_ID.ToLowerCase) Then
		' Calibrate page on top
		Dim CalibPage As CalibratePage = B4XPages.GetManager.GetPage(PageConsts.CALIBRATE_PAGE_ID)
		CalibPage.Manager1_Disconnected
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
	Else If (PageInfo.Id.ToLowerCase == PageConsts.CALIBRATE_PAGE_ID.ToLowerCase) Then
		' Calibrate page on top
		Dim CalibPage As CalibratePage = B4XPages.GetManager.GetPage(PageConsts.CALIBRATE_PAGE_ID)
		CalibPage.Manager2_Disconnected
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
		Else If (PageInfo.Id.ToLowerCase == PageConsts.CALIBRATE_PAGE_ID.ToLowerCase) Then
			' Calibrate page on top
			Dim CalibPage As CalibratePage = B4XPages.GetManager.GetPage(PageConsts.CALIBRATE_PAGE_ID)
			CalibPage.Manager1_DataAvailable(ServiceId, Characteristics)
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
		Else If (PageInfo.Id.ToLowerCase == PageConsts.CALIBRATE_PAGE_ID.ToLowerCase) Then
			' Calibrate page on top
			Dim CalibPage As CalibratePage = B4XPages.GetManager.GetPage(PageConsts.CALIBRATE_PAGE_ID)
			CalibPage.Manager2_DataAvailable(ServiceId, Characteristics)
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

