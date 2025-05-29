B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=12.8
@EndOfDesignText@
Sub Class_Globals
	Private Root As B4XView 'ignore
	Private xui As XUI 'ignore
	
	Private MenuHelper As PageMenuHelper
	
	Private LogoB4XImageView As B4XImageView 'ignore
	Private AboutAppNameB4XImageView As B4XImageView 'ignore

	Private AboutVersionLabel As Label 'ignore
	Private AboutAppVerNum As Label 'ignore
	
	Private Const DEV_MODE_CLICKS As Int = 5
	Private DevModeCounter As Int = 0

	Private AboutUrlLabel As Label 'ignore
	
	Public ImportContentChooser As ContentChooser

	'Private AboutDeviceIdLabel As Label 'ignore
	Private AboutImpactIdLabel As Label 'ignore
	Private WorkingB4XLoadingIndicator As B4XLoadingIndicator 'ignore
	Private CurrentlyWorking As Boolean = False
	Private WorkDescription As String = ""
	Private ExportNumFiles As Int = 0
	Private WorkingLabel As Label 'ignore
	
	Private TEMP_IMPORT_FILENAME As String
	Private TEMP_IMPORT_DIR As String

	
End Sub

'You can add more parameters here.
Public Sub Initialize As Object
	ImportContentChooser.Initialize("ImportContentChooser")
	Private TEMP_IMPORT_FILENAME As String = "TempImportDb.Zip"
	Private TEMP_IMPORT_DIR As String = FileHelper.GetTempDirPath
	
	Return Me
End Sub

'This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	'load the layout to Root
	Root.LoadLayout(PageConsts.ABOUT_PAGE_LAYOUT_NAME)
	
	' Setup menu helper for this page
	MenuHelper.Initialize(Me)
	MenuHelper.SetItems(MenuHelper.MENU_HOME_ONLY_ARR)
	
	B4XPages.SetTitle(Me, PageConsts.ABOUT_PAGE_TITLE)
	
	' Set the page background color
	Root.Color = AppConsts.CORE_IMPACT_GREEN_ARGB
	
	' the company logo (smaller image at bottom of page)
	UiHelper.HorizCenterAndSetWidthInParent(LogoB4XImageView.mBase, 100%x * 0.33)
	Dim imgViewWidth As Int = LogoB4XImageView.mBase.Width
	Dim imgViewHeight As Int = LogoB4XImageView.mBase.Height
	LogoB4XImageView.Bitmap = xui.LoadBitmapResize(File.DirAssets, AppConsts.ASSETS_COMPANY_NAME_LOGO_BLACK_FILENAME, imgViewWidth, imgViewHeight, True)

	' The app logo (the big image in the middle of the page)
	AboutAppNameB4XImageView.Bitmap = xui.LoadBitmapResize(File.DirAssets, AppConsts.ASSETS_APP_LOGO_BLACK_FILENAME, AboutAppNameB4XImageView.mBase.Width, AboutAppNameB4XImageView.mBase.Height, True)
	AboutAppVerNum.Top = AboutAppNameB4XImageView.mBase.Top + AboutAppNameB4XImageView.mBase.Height
	
	UiHelper.HorizCenterInParent(AboutAppNameB4XImageView.mBase)
	UiHelper.HorizCenterInParent(AboutAppVerNum)


	'UiHelper.HorizCenterAndSetWidthInParent(WorkingB4XLoadingIndicator.mBase, 25%x)
	WorkingB4XLoadingIndicator.mBase.Width = 25%X
	WorkingB4XLoadingIndicator.mBase.Height = WorkingB4XLoadingIndicator.mBase.Width
	WorkingB4XLoadingIndicator.mBase.Top = AboutVersionLabel.Top + AboutVersionLabel.Height + AppConsts.DEFAULT_CONTROL_SPACING
	WorkingLabel.Height = WorkingB4XLoadingIndicator.mBase.Height
	WorkingLabel.Width = 40%X
	UiHelper.VertPositionViewInRange(WorkingLabel, 0.5, WorkingB4XLoadingIndicator.mBase.Top, WorkingB4XLoadingIndicator.mBase.Top + WorkingB4XLoadingIndicator.mBase.Height, False)
	UiHelper.HorizCenterTwoInParent(WorkingLabel, WorkingB4XLoadingIndicator.mBase)
	
	StopWorking

	SetVersion
	SetAppVerNum
	SetUrl
	SetDeviceId
	
End Sub

Public Sub B4XPage_Appear
	ImpLog.LogPageAppear(B4XPages.GetPageId(Me))

	If (CurrentlyWorking) Then
		MenuHelper.ChangeItemsIgnoreDevMode(Root, MenuHelper.MENU_HOME_ONLY_ARR)
	Else
 		If (AppVars.SettingsGetDevMode) Then
			MenuHelper.SetDevMode(True)
			MenuHelper.ChangeItems(Root, MenuHelper.MENU_HOME_ONLY_ARR)
		End If
	End If
End Sub


Private Sub B4XPage_Disappear
	ImpLog.LogPageDisappear(B4XPages.GetPageId(Me))
End Sub



Private Sub SetUrl()
	Dim csb As CSBuilder
	csb.Initialize
	csb = csb.TypeFace(Typeface.CreateNew(Typeface.SANS_SERIF, Typeface.STYLE_NORMAL)).Color(Colors.Black).RelativeSize(1.5).Append(AppConsts.CORE_IMPACT_URL).PopAll
	AboutUrlLabel.Text = csb
	
End Sub

Private Sub SetAppVerNum()
	Dim csb As CSBuilder
	csb.Initialize
	csb = csb.TypeFace(Typeface.CreateNew(Typeface.SANS_SERIF, Typeface.STYLE_ITALIC)).Color(Colors.Black) _
	                   .RelativeSize(0.5).Typeface(Typeface.DEFAULT).Color(Colors.DarkGray).Append(AppConsts.APP_VERSION & " ").PopAll
	AboutAppVerNum.Text = csb

End Sub

Private Sub SetVersion()
	Dim csb As CSBuilder
	csb.Initialize
	csb = csb.Typeface(Typeface.DEFAULT_BOLD).Size(20).Color(Colors.Gray).Append(AppConsts.APP_VER_DISPLAY_STR).PopAll
	AboutVersionLabel.Text = csb
	

End Sub

Private Sub SetDeviceId()

	Dim DevIdStr As String = GetDeviceId

	Dim csb As CSBuilder
	csb.Initialize
	csb = csb.Typeface(Typeface.DEFAULT_BOLD).Size(20).Color(Colors.Gray).Append("Impact ID: " & DevIdStr ).PopAll
	AboutImpactIdLabel.Text = csb
End Sub


Private Sub GetDeviceId As String
	
	Return ImpKeyConUtil.GetLocalImpactId
	
'#if B4A
'	Dim Phone As Phone
'	Dim DevIdStr As String = Phone.GetSettings("android_id").ToUpperCase
'	If (DevIdStr.Length <> 16) Then
'		Return ""
'	End If
'	
'	'DevIdStr = DevIdStr.SubString2(0, 4) & "-" & DevIdStr.SubString2(4, 8) & "-" & DevIdStr.SubString2(8, 12) & "-" & DevIdStr.SubString2(12, 16)
'	DevIdStr = DevIdStr.SubString2(8, 12) & "-" & DevIdStr.SubString2(12, 16)
'	If (Not(ImpKeyUtil.IsValidImpactIdStr(DevIdStr))) Then
'		ImpLog.LogError("Impact ID from device is not valid: " & DevIdStr)
'	End If
'
'	Return DevIdStr
'#else
'	Return ""
'#End If
End Sub


'Private Sub GetAdvertisingId As ResumableSub
'	Dim jo As JavaObject = Me
'	jo.RunMethod("GetAdvertisingId", Null)
'	Wait For AdvertisingId_Ready (Success As Boolean, Id As String)
'	Return Id
'End Sub

'
'	Dim rp5 As RuntimePermissions
'	rp5.CheckAndRequest(rp5.PERMISSION_READ_PHONE_STATE)
'	wait for Activity_PermissionResult(Permission As String, Result As Boolean)
'	If Result=True Then
'		Dim ph As PhoneId
'		Log(ph.GetDeviceId)
'		Log(ph.GetSubscriberId)
'	Else
'		ImpLog.LogError("No Device ID")
'	End If


'You can see the list of page related events in the B4XPagesManager object. The event name is B4XPage.

' Call like this: 
'    Wait For (ConfirmWithUser(Title, ConfirmMsg)) Complete (Result As Boolean)
' If Result is True then user confirmed
' If Result is False then user cancled
Private Sub ConfirmWithUser(ConfirmMsg As String, Title As String) As ResumableSub

	Dim ConfirmMsgBox As Object = xui.Msgbox2Async(ConfirmMsg, Title, "Yes", "", "No", Null)
	Wait For (ConfirmMsgBox) Msgbox_Result(Result As Int)
	If (Not(Result == xui.DialogResponse_POSITIVE)) Then
		Return False
	End If
	Return True

End Sub


' Load the Demo database.  Confirm with user first though.
Private Sub DoLoadDemoDb
	Dim ConfirmMsg As String = "Loading the demo DB will overwrite the current DB.  Continue? "
	Dim Title As String = "Confirm Overwriting DB"
	Wait For (ConfirmWithUser(ConfirmMsg, Title)) Complete (Result As Boolean)
	If (Not(Result)) Then
		ImpLog.LogInfo("About Page, Load Demo DB Canceled")
		Return
	End If

	If (Utilities.DbLoadDemo) Then
		Utilities.AthleteListReindexAll
		ImpToast.ShowSuccess(Root, "Demo Database loaded.")
	Else
		ImpLog.LogError("About Page, Database could not be loaded.")
		ImpToast.ShowError(Root, "Demo Database could not be loaded.")
	End If
End Sub

' Save a copy of the current DB that can be restored later
Private Sub DoSaveDb
	Dim ConfirmMsg As String = "If there was a DB previously saved it will be overwriten.  Continue?"
	Dim Title As String = "Confirm Saving DB"
	Wait For (ConfirmWithUser(ConfirmMsg, Title)) Complete (Result As Boolean)
	If (Not(Result)) Then
		ImpLog.LogInfo("About Page, Save DB Canceled")
		Return
	End If

	If (Utilities.DbSaveCopy) Then
		ImpToast.ShowSuccess(Root, "Database saved.")
	Else
		ImpLog.LogError("About Page, Database could not be saved.")
		ImpToast.ShowError(Root, "Database could not be saved.")
	End If
End Sub


' restore database to previously saved database.  Confirm with user first though.
Private Sub DoRestoreDb
	Dim ConfirmMsg As String = "Restoring the DB to the saved copy will overwrite the current DB.  Continue? "
	Dim Title As String = "Confirm Restoring DB"
	Wait For (ConfirmWithUser(ConfirmMsg, Title)) Complete (Result As Boolean)
	If (Not(Result)) Then
		ImpLog.LogInfo("About Page, Restore DB Canceled")
		Return
	End If

	If (Utilities.DbRestoreFromCopy) Then
		Utilities.AthleteListReindexAll
		ImpToast.ShowSuccess(Root, "Database restored.")
	Else
		ImpLog.LogError("About Page, Could not restore the database.  Database is in unknown state.")
		ImpToast.ShowError(Root, "Database could not be restored.")
	End If
End Sub

' clear/wipe the database.  Confirm with user first though.
Private Sub DoClearDb
	Dim ConfirmMsg As String = "Clearing the DB will delete all athletes and sessions in current DB.  Continue? "
	Dim Title As String = "Confirm Clearing DB"
	Wait For (ConfirmWithUser(ConfirmMsg, Title)) Complete (Result As Boolean)
	If (Not(Result)) Then
		ImpLog.LogInfo("About Page, Clear DB Canceled")
		Return
	End If

	If (Utilities.DbWipe) Then
		ImpToast.ShowSuccess(Root, "Database cleared.")
	Else
		ImpLog.LogError("About Page, Could not clear database.")
		ImpToast.ShowError(Root, "Could not clear database")
	End If
End Sub

' Load the Demo database.  Confirm with user first though.
Private Sub DoDeleteAllAthletes
	Dim ConfirmMsg As String = "Are you sure you want to delete all athletes? "
	Dim Title As String = "Confirm Delete All Athletes"
	Wait For (ConfirmWithUser(ConfirmMsg, Title)) Complete (Result As Boolean)
	If (Not(Result)) Then
		ImpLog.LogInfo("About Page, Delete All Athletes Canceled")
		Return
	End If

	If (Utilities.AthleteListDeleteAllFromDb()) Then
		ImpToast.ShowSuccess(Root, "All athletes deleted.")
	Else
		ImpLog.LogError("About Page, Could not delete all athletes.")
		ImpToast.ShowError(Root, "Could not delete all athletes.")
	End If
End Sub

' Export the data base to a predetermined filename in the documents directory.
' This works ok but no longer allowed to use this if you want to be in the Play Store
'Private Sub DoExportDb
'	ImpToast.Show(Root, "Exporting DB to Documents folder")
'	Dim DbExportDir As String = File.DirRootExternal & "/Documents/"
'	
'	Dim NowTicks As Long = DateTime.Now
'	Dim SaveDateFormat As String = DateTime.DateFormat
'	Dim SaveTimeFormat As String = DateTime.TimeFormat
'	DateTime.DateFormat = "yyyy-MM-dd"
'	DateTime.TimeFormat = "HH-mm-ss"
'	Dim DateTimeStr As String = DateTime.Date(NowTicks) & "_" &DateTime.Time(NowTicks)
'	DateTime.DateFormat = SaveDateFormat
'	DateTime.TimeFormat = SaveTimeFormat
'	
'	Dim DbExportFileName As String = "ImpactBaseballDb_" & DateTimeStr & ".zip"
'	Dim NumFiles As Int = DataFactory.GetDataManager.ExportDataStore(DbExportDir, DbExportFileName)
'	ImpToast.ShowSuccess(Root, "Finished Exporting " & NumFiles & " files to: " & DbExportFileName)
'End Sub


' Bring up a save as type of screen which the user can select a directory and
' also a file name.  If the picked file name already exists then the new file
' will be created with (x) at the end where x is increased for every file saved
' with that name.
Private Sub DoExportDbWithSaveAs As ResumableSub
	ImpLog.LogInfo("DoExportDbWithSaveAs, starting export")
	ImpToast.Show(Root, "Preparing DB for export")
	
	StartWorking("Preparing Export")
	
	ExportNumFiles = 0
	
	Dim DbExportDir As String = FileHelper.GetTempDirPath
	
	Dim NowTicks As Long = DateTime.Now
	Dim SaveDateFormat As String = DateTime.DateFormat
	Dim SaveTimeFormat As String = DateTime.TimeFormat
	DateTime.DateFormat = "yyyy-MM-dd"
	DateTime.TimeFormat = "HH-mm-ss"
	Dim DateTimeStr As String = DateTime.Date(NowTicks) & "_" &DateTime.Time(NowTicks)
	DateTime.DateFormat = SaveDateFormat
	DateTime.TimeFormat = SaveTimeFormat
	
	Dim DbExportFileName As String = "ImpactBaseballDb_" & DateTimeStr & ".zip"
	DataFactory.GetDataManager.ExportDataStoreAsync(DbExportDir, DbExportFileName, Me)
	ImpLog.LogInfo("DoExportDbWithSaveAs, zip started.")
	
	Do While (CurrentlyWorking)
		Sleep(1)
	Loop
	
	If (ExportNumFiles <= 0) Then
		ImpLog.LogError("AboutPage Export zip had no files")
		Return False
	End If
	
'	Dim TopPageId As String = B4XPages.GetManager.GetTopPage.Id.ToLowerCase
'	ImpLog.LogInfo("the top page ID is: " & TopPageId)
'	ImpLog.LogInfo("the about page id is:  " & PageConsts.ABOUT_PAGE_ID)
'	
'	If (TopPageId <> PageConsts.ABOUT_PAGE_ID.ToLowerCase) Then
'		ImpLog.LogWarn("AboutPage Export canceled, about page not on top when zip file ready.")
'		File.Delete(DbExportDir, DbExportFileName)
'		Return False
'	End If

	B4XPages.GetManager.IsForeground = True

	StartWorking("Finishing Export")
	
	Dim ExportSaver As Saver
	ExportSaver.Initialize
	
	' now we have a temp zip file of the db that we can copy to where the user wants it.
	Wait For (ExportSaver.AsyncSaveAs(File.OpenInput(DbExportDir, DbExportFileName), "application/zip", DbExportFileName)) Complete (Success As Boolean)
	'Wait For (AsyncSaveAs(File.OpenInput(DbExportDir, DbExportFileName), "application/zip", DbExportFileName)) Complete (Success As Boolean)

	StopWorking
	
	If (Not(Success)) Then
		ImpToast.Show(Root, "Export canceled")
	    Return False	
	End If
	File.Delete(DbExportDir, DbExportFileName)
	ImpToast.ShowSuccess(Root, "Export Completed Successfully")
	Return True
	
End Sub



' Called from the DataManager after an export zip file has been created...
Public Sub ExportDone(Success As Boolean, NumFiles As Int)	
	ImpLog.LogInfo("AboutPage export is done.  success: " & Success & " Number of files: " & NumFiles)
	StopWorking
	ExportNumFiles = NumFiles
End Sub

' Import the database from a zip file that the user selects from the content chooser
Private Sub DoImportDb

	' this will bring up the content chooser and when a file is selected the
	' ImportContentChooser_Result sub will be called
	ImportContentChooser.Show("application/zip", "Select Database Zip file")
	Return

End Sub

' Called after user selects or cancels the file selection from ImportContentChooser
' Dir will be "ContentDir" and FileName will be the uri
Sub ImportContentChooser_Result (Success As Boolean, Dir As String, FileName As String)

	If Success = True Then
		Dim Uri As String = FileName
		
		' just in case the temp file exists from previous import, we'll delete it
		If (File.Exists(TEMP_IMPORT_DIR, TEMP_IMPORT_FILENAME)) Then
			File.Delete(TEMP_IMPORT_DIR, TEMP_IMPORT_FILENAME)
		End If
		
		' copy the uri to local directory so that we can unzip it.
		StartWorking("Preparing Import")		
		Wait For (File.CopyAsync("ContentDir", Uri, TEMP_IMPORT_DIR, TEMP_IMPORT_FILENAME)) Complete (Success As Boolean)
		StopWorking
		'File.CopyAsync("ContentDir", Uri, TEMP_IMPORT_DIR, TEMP_IMPORT_FILENAME)
		
		If (Not(File.Exists(TEMP_IMPORT_DIR, TEMP_IMPORT_FILENAME))) Then
			ImpLog.LogError("AboutPage, Import DB - Import failed, could not copy to temp dir.")
			ImpToast.ShowError(Root, "Import failed, could not copy to temp dir.")
			Return
		End If
	
		ImpToast.Show(Root, "Starting Import")
		ImpLog.LogInfo("AboutPage, Chooser Result - Dir: " & Dir & "  Filename: " & FileName)
		ImpLog.LogInfo("AboutPage, Temp Dir: " & TEMP_IMPORT_DIR & "  Temp Filename: " & TEMP_IMPORT_FILENAME)
		
		If ((Not(ImpStr.StrNullOrEmpty(TEMP_IMPORT_DIR))) And (Not(ImpStr.StrNullOrEmpty(TEMP_IMPORT_FILENAME)))) Then
			StartWorking("Importing Database")
			Dim AsyncResult As Boolean = DataFactory.GetDataManager.ImportDataStoreAsync(TEMP_IMPORT_DIR, TEMP_IMPORT_FILENAME, Me)
			If (Not(AsyncResult)) Then
				ImpLog.LogError("AboutPage, Import DB - Import failed. maybe invalid or corrupted file.")
				ImpToast.ShowError(Root, "Import failed, could be invalid or corrupted file.")
				StopWorking
			Else
				' Asynchronously importing
'				Utilities.ReInitUtilities
'				Utilities.AthleteListReindexAll
'				ImpLog.LogInfo("AboutPage, Import DB - Import Complete.")
'				ImpToast.ShowSuccess(Root, "Import Complete.")
'				
'				' clean up the temp file
'				File.Delete(TEMP_IMPORT_DIR, TEMP_IMPORT_FILENAME)
			End If
		Else
			ImpLog.LogInfo("AboutPage, Import DB - Invalid or no import file selected")
			ImpToast.ShowError(Root, "Invalid or no import file selected")
		End If
	Else
		ImpToast.Show(Root, "No file selected")
	End If
		
End Sub

' Called from the DataManager after an export zip file has been created...
Public Sub ImportDone(Success As Boolean, NumFiles As Int)	
	ImpLog.LogInfo("AboutPage import is done.  success: " & Success & " Number of files: " & NumFiles)
	Utilities.ReInitUtilities
	Utilities.AthleteListReindexAll
	ImpLog.LogInfo("AboutPage, Import DB - Import Complete.")
	ImpToast.ShowSuccess(Root, "Import Complete.")

	' clean up the temp file
	File.Delete(TEMP_IMPORT_DIR, TEMP_IMPORT_FILENAME)

	StopWorking
End Sub



Private Sub StartWorking(TextDescription As String)
	CurrentlyWorking = True
	WorkingB4XLoadingIndicator.Show
	WorkingLabel.Text = TextDescription
	WorkDescription = TextDescription
	WorkingLabel.Visible = True
	
	' disable all the menu items
	'MenuHelper.ChangeItemsFromList
	MenuHelper.ChangeItemsIgnoreDevMode(Root, MenuHelper.MENU_HOME_ONLY_ARR)
	
	
End Sub

Private Sub StopWorking
	WorkingB4XLoadingIndicator.Hide
	WorkingLabel.Text = ""
	WorkingLabel.Visible = False
	WorkDescription = ""
	
	If (AppVars.SettingsGetDevMode) Then
		MenuHelper.SetDevMode(True)
		MenuHelper.ChangeItems(Root, MenuHelper.MENU_HOME_ONLY_ARR)
	End If
	CurrentlyWorking = False

End Sub


Private Sub DoBrowse
	Dim PickFileDialog As FileDialog
	PickFileDialog.FilePath = File.DirInternal
	PickFileDialog.ChosenName = ""
	PickFileDialog.FileFilter = ""
	PickFileDialog.TextColor = Colors.Black
	PickFileDialog.ShowOnlyFolders = False
	PickFileDialog.Show("Browse Files", "", "Cancel", "", Null)
End Sub

Sub b4xpage_MenuClick(Tag As String)

	If (CurrentlyWorking) Then
		ImpToast.ShowError(Root, "Waiting for operation: " & WorkDescription)
		Return
	End If

	If (MenuHelper.HandleClick(Tag)) Then
		Return
	End If
	
	If (Tag == MenuHelper.MENU_DEV_LOAD_DEMO_DB) Then
		DoLoadDemoDb

	Else If (Tag == MenuHelper.MENU_DEV_SAVE_DB) Then
		DoSaveDb			

	Else If (Tag == MenuHelper.MENU_DEV_RESTORE_DB) Then
		DoRestoreDb
			
	Else If (Tag == MenuHelper.MENU_DEV_CLEAR_DB) Then
		DoClearDb

	Else If (Tag == MenuHelper.MENU_DEV_EXPORT_DB) Then
		' DoExportDb
		DoExportDbWithSaveAs

	Else If (Tag == MenuHelper.MENU_DEV_IMPORT_DB) Then
		DoImportDb
		
	Else If (Tag == MenuHelper.MENU_DEV_BROWSE_APP_FILES) Then
		DoBrowse
			
	Else If (Tag == MenuHelper.MENU_DEV_DELETE_ALL_ATHLETES) Then
		DoDeleteAllAthletes
	End If	
	
End Sub


' When this label is clicked DEV_MODE_CLICKS times we turn on "Developer Mode"
' Devoper Mode gives some extra menu items
Private Sub AboutVersionLabel_Click
	DevModeCounter = DevModeCounter + 1
	
	If (DevModeCounter == 2 And DevModeCounter < DEV_MODE_CLICKS) Then
		If (AppVars.SettingsGetDevMode == False) Then
			ImpToast.Show(Root, "Tap " & (DEV_MODE_CLICKS - DevModeCounter) & " more times for Dev Mode")
		Else
			ImpToast.Show(Root, "Tap " & (DEV_MODE_CLICKS - DevModeCounter) & " more times to leave Dev Mode")
		End If
	End If
	
	If (DevModeCounter = DEV_MODE_CLICKS) Then
		If (AppVars.SettingsGetDevMode == False) Then
			MenuHelper.SetDevMode(True)
			'MenuHelper.ChangeItems(Root, MenuHelper.MENU_HOME_ONLY_ARR)
			ImpToast.ShowSuccess(Root, "Dev Mode ON")
		Else
			MenuHelper.SetDevMode(False)
			'MenuHelper.ChangeItems(Root, MenuHelper.MENU_HOME_ONLY_ARR)
			ImpToast.ShowSuccess(Root, "Dev Mode OFF")
		End If
		MenuHelper.ChangeItems(Root, MenuHelper.MENU_HOME_ONLY_ARR)
		DevModeCounter = 0
	
	End If
	
End Sub



Sub B4XPage_CloseRequest As ResumableSub

	If (CurrentlyWorking) Then
		ImpToast.ShowError(Root, "Waiting for operation: " & WorkDescription)
		Return False
	End If
	
	Return True
End Sub

