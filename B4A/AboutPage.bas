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


' Bring up a save as type of screen which the user can select a directory and
' also a file name.  If the picked file name already exists then the new file
' will be created with (x) at the end where x is increased for every file saved
' with that name.
Private Sub DoExportDbWithSaveAs As ResumableSub
	ImpLog.LogInfo("DoExportDbWithSaveAs, starting")
	
	Dim ConfirmMsg As String = "Exporting the DB may take a few minutes and you will need to wait on this page.  Continue?"
	Dim Title As String = "Confirm Export DB"
	Wait For (ConfirmWithUser(ConfirmMsg, Title)) Complete (Result As Boolean)
	If (Not(Result)) Then
		ImpLog.LogInfo("About Page, Export DB Canceled")
		Return False
	End If

	' Start working, StopWorking will be called in the DM_ExportDone call back
	StartWorking("Preparing Export")
	
	ExportNumFiles = 0
	
	' Temp dir for a temp db zip file
	Dim DbExportDir As String = FileHelper.GetTempDirPath

	' Temp filename for the temp DB file	
	Dim NowTicks As Long = DateTime.Now
	Dim SaveDateFormat As String = DateTime.DateFormat
	Dim SaveTimeFormat As String = DateTime.TimeFormat
	DateTime.DateFormat = "yyyy-MM-dd"
	DateTime.TimeFormat = "HH-mm-ss"
	Dim DateTimeStr As String = DateTime.Date(NowTicks) & "_" &DateTime.Time(NowTicks)
	DateTime.DateFormat = SaveDateFormat
	DateTime.TimeFormat = SaveTimeFormat
	Dim DbExportFileName As String = "ImpactBaseballDb_" & DateTimeStr & ".zip"

	' Asynchronously zip up the DB and put it in the temp dir/file
	' when finished the DM_ExportDone callback will be called from the datamanager
	' the DM_ExportDone call back will call stopworking
	DataFactory.GetDataManager.ExportDataStoreAsync(DbExportDir, DbExportFileName, Me)
	
	ImpLog.LogInfo("DoExportDbWithSaveAs, async zip creation started.")
	
	' busy loop but give up processor while we wait for 
	' the zip file to be created.  CurrentlyWorking will be set to 
	' false when StopWorking is called from the DM_ExportDone call back
	Do While (CurrentlyWorking)
		Sleep(50)
	Loop
	
	' Note that there is a small window in which 
	' the we are not in the working state but that the user shouldn't 
	' be able to leave the page
	
	If (ExportNumFiles <= 0) Then
		' no files were zipped so no need to finish the export.
		ImpLog.LogError("AboutPage Export zip had no files")
		ImpToast.ShowError(Root, "Export failed.")
		Return False
	End If
	

	' Start working again, finishing the export is saving the zip file where the user specified
	StartWorking("Finishing Export")

	ImpLog.LogInfo("DoExportDbWithSaveAs, async zip creation done.  starting async saveas ")

	Dim ExportSaver As Saver
	ExportSaver.Initialize
	
	' now we have a temp zip file of the db that we can copy to where the user wants it.
	Wait For (ExportSaver.AsyncSaveAs(File.OpenInput(DbExportDir, DbExportFileName), "application/zip", DbExportFileName)) Complete (Success As Boolean)

	StopWorking
	
	ImpLog.LogInfo("DoExportDbWithSaveAs, async SaveAs has finished.  Success: " & Success)

	If (Not(Success)) Then
		ImpToast.Show(Root, "Export canceled")
	    Return False	
	End If
	
	' Clean up the temp files
	File.Delete(DbExportDir, DbExportFileName)
	ImpToast.ShowSuccess(Root, "Export Completed Successfully")
	Return True
	
End Sub


' Called from the DataManager after an export zip file has been created...
Public Sub DM_ExportDone(Success As Boolean, NumFiles As Int)
	ImpLog.LogInfo("AboutPage export is done.  success: " & Success & " Number of files: " & NumFiles)
	StopWorking
	ExportNumFiles = NumFiles
End Sub


' Import the database from a zip file that the user selects from the content chooser
Private Sub DoImportDb
	ImpLog.LogInfo("DoExportDbWithSaveAs, starting.")

	Dim ConfirmMsg As String = "Importing a new DB will delete the existing DB and may take a few minutes. You will need to wait on this page.  Continue?"
	Dim Title As String = "Confirm Import DB"
	Wait For (ConfirmWithUser(ConfirmMsg, Title)) Complete (Result As Boolean)
	If (Not(Result)) Then
		ImpLog.LogInfo("About Page, Import DB Canceled")
		Return
	End If

	' this will bring up the content chooser and when a file is selected the
	' ImportContentChooser_Result sub will be called
	ImportContentChooser.Show("application/zip", "Select Database Zip file")
	Return
End Sub


' Called after user selects or cancels the file selection from ImportContentChooser
' Dir will be "ContentDir" and FileName will be the uri
Sub ImportContentChooser_Result (Success As Boolean, Dir As String, FileName As String)

	ImpLog.LogInfo("AboutPage, ImportContentChooser_Result entered")

	If (Success) Then

		' the stop working call will happen after the file has  been copied to the temp directory
		StartWorking("Preparing Import")

		ImpLog.LogInfo("AboutPage, ImportContentChooser_Result file selection was successful.")
		
		Dim Uri As String = FileName
		
		' just in case the temp file exists from a previous import, we'll delete it
		If (File.Exists(TEMP_IMPORT_DIR, TEMP_IMPORT_FILENAME)) Then
			File.Delete(TEMP_IMPORT_DIR, TEMP_IMPORT_FILENAME)
		End If
		
		' copy the uri to local directory so that we can unzip it.
		Wait For (File.CopyAsync("ContentDir", Uri, TEMP_IMPORT_DIR, TEMP_IMPORT_FILENAME)) Complete (Success As Boolean)

		' done working on the preparation of import (ie, the selected file has been copied to the temp file/dir
		StopWorking
		
		If (Not(File.Exists(TEMP_IMPORT_DIR, TEMP_IMPORT_FILENAME))) Then
			ImpLog.LogError("AboutPage, ImportContentChooser_Result - Import failed, could not copy to temp dir.")
			ImpToast.ShowError(Root, "Import failed, could not copy to temp dir.")
			Return
		End If
	
		'ImpToast.Show(Root, "Starting Import")
		ImpLog.LogInfo("AboutPage, Chooser Result - Dir: " & Dir & "  Filename: " & FileName)
		ImpLog.LogInfo("AboutPage, Temp Dir: " & TEMP_IMPORT_DIR & "  Temp Filename: " & TEMP_IMPORT_FILENAME)
		
		If ((Not(ImpStr.StrNullOrEmpty(TEMP_IMPORT_DIR))) And (Not(ImpStr.StrNullOrEmpty(TEMP_IMPORT_FILENAME)))) Then
			' Start the actual import (ie. unzip and replace the actual DB)
			' Note that StopWorking will be called from the DM_ImportDone callback as long as the 
			' async import started correctly
			StartWorking("Importing Database")
			Dim AsyncResult As Boolean = DataFactory.GetDataManager.ImportDataStoreAsync(TEMP_IMPORT_DIR, TEMP_IMPORT_FILENAME, Me)
			If (Not(AsyncResult)) Then
				' The async import could not be started so DM_ImportDone callback won't be called
				ImpLog.LogError("AboutPage, Import DB - Import failed. maybe invalid or corrupted file.")
				ImpToast.ShowError(Root, "Import failed, could be invalid or corrupted file.")
				StopWorking
			Else
				' Asynchronously importing. nothing to do here. all the clean up will happen in the
				' DM_ImportDone Callback after the import has completed
			End If
		Else
			ImpLog.LogInfo("AboutPage, Import DB - Invalid or no import file selected")
			ImpToast.ShowError(Root, "Invalid or no import file selected")
		End If
	Else
		ImpLog.LogInfo("AboutPage, ImportContentChooser_Result - no file was selected.")
		ImpToast.Show(Root, "No file selected")
	End If
		
End Sub

' Called from the DataManager after an export zip file has been created...
Public Sub DM_ImportDone(Success As Boolean, NumFiles As Int)
	ImpLog.LogInfo("AboutPage DM_ImportDone.  success: " & Success & " Number of files: " & NumFiles)
	
	If (Success) Then
		Utilities.ReInitUtilities
		Utilities.AthleteListReindexAll
		ImpLog.LogInfo("AboutPage, DM_ImportDone - Import Complete.")
		ImpToast.ShowSuccess(Root, "Import Complete.")
	Else
		ImpLog.LogError("AboutPage, DM_ImportDone there was an error.")
		ImpToast.ShowError(Root, "Could not Import DB")	
	End If

	' clean up the temp file
	File.Delete(TEMP_IMPORT_DIR, TEMP_IMPORT_FILENAME)

	StopWorking
End Sub


' Start an async work mode and provide user indication that work is happening
' During this time the user won't be able to leave the page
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


' end the async working mode and allow the user to leave the page again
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


' bring up a window to let the user browse the files in the app's director
Private Sub DoBrowse
	Dim PickFileDialog As FileDialog
	PickFileDialog.FilePath = File.DirInternal
	PickFileDialog.ChosenName = ""
	PickFileDialog.FileFilter = ""
	PickFileDialog.TextColor = Colors.Black
	PickFileDialog.ShowOnlyFolders = False
	PickFileDialog.Show("Browse Files", "", "Cancel", "", Null)
End Sub


' When menu item is selected this will be called from b4xpages framework
Sub b4xpage_MenuClick(Tag As String)

	' Check if currently working, if so then don't do any menu stuff
	If (CurrentlyWorking) Then
		ImpToast.ShowError(Root, "Waiting for operation: " & WorkDescription)
		Return
	End If

	' check if our menu helper will handle the item, if so then return
	If (MenuHelper.HandleClick(Tag)) Then
		If ((Tag == MenuHelper.MENU_DEV_SETTINGS_TO_DEFAULT)) Then
			' most of the work is done in the menuhelper.handleclick but we need 
			' to fix up the menu for this page here to match any change of dev mode
			If (AppVars.SettingsGetDevMode == True) Then
				MenuHelper.SetDevMode(True)
			Else
				MenuHelper.SetDevMode(False)
			End If
			MenuHelper.ChangeItems(Root, MenuHelper.MENU_HOME_ONLY_ARR)
		End If
		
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
			DevModeOff
		End If
		MenuHelper.ChangeItems(Root, MenuHelper.MENU_HOME_ONLY_ARR)
		DevModeCounter = 0
	
	End If
	
End Sub


' Called from the B4X framework when user tries to close the page.
' we won't let the page close when we are doing work
Sub B4XPage_CloseRequest As ResumableSub

	If (CurrentlyWorking) Then
		ImpToast.ShowError(Root, "Waiting for operation: " & WorkDescription)
		Return False
	End If
	
	Return True
End Sub


' Manager to organize functionality change on developer mode being disabled
Private Sub DevModeOff
	MenuHelper.SetDevMode(False)
	'MenuHelper.ChangeItems(Root, MenuHelper.MENU_HOME_ONLY_ARR)
	' Turns off Simulate Option in Record Session
	AppVars.SettingsSetSessionRecordSimulateEmg(False)
	ImpToast.ShowSuccess(Root, "Dev Mode OFF")
End Sub