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
	Private AboutVersionLabel As Label 'ignore
	Private AboutAppNameLabel As Label 'ignore
	
	Private Const DEV_MODE_CLICKS As Int = 5
	Private DevModeCounter As Int = 0

	Private AboutUrlLabel As Label 'ignore
	
	Public ImportContentChooser As ContentChooser

End Sub

'You can add more parameters here.
Public Sub Initialize As Object
	ImportContentChooser.Initialize("ImportContentChooser")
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
	'MenuHelper.SetItems(MenuHelper.MENU_HOME_AND_ABOUT_ARR)
	
	B4XPages.SetTitle(Me, PageConsts.ABOUT_PAGE_TITLE)
	
	' Set the page background color
	Root.Color = AppConsts.CORE_IMPACT_GREEN_ARGB
	
	Dim imgViewWidth As Int = LogoB4XImageView.mBase.Width
	Dim imgViewHeight As Int = LogoB4XImageView.mBase.Height
	LogoB4XImageView.Bitmap = xui.LoadBitmapResize(File.DirAssets, AppConsts.ASSETS_ABOUT_LOGO_FILENAME, imgViewWidth, imgViewHeight, True)

	SetVersion
	SetAppName
	SetUrl
	
End Sub

Public Sub B4XPage_Appear
	If (AppVars.SettingsGetDevMode) Then
		MenuHelper.SetDevMode(True)
		MenuHelper.ChangeItems(Root, MenuHelper.MENU_HOME_ONLY_ARR)
	End If
End Sub



Private Sub SetUrl()
	Dim csb As CSBuilder
	csb.Initialize
	csb = csb.TypeFace(Typeface.CreateNew(Typeface.SANS_SERIF, Typeface.STYLE_NORMAL)).Color(Colors.Black).RelativeSize(1.5).Append(AppConsts.CORE_IMPACT_URL).PopAll
	AboutUrlLabel.Text = csb
	
End Sub

Private Sub SetAppName()
	Dim csb As CSBuilder
	csb.Initialize
	csb = csb.TypeFace(Typeface.CreateNew(Typeface.SANS_SERIF, Typeface.STYLE_ITALIC)).Color(Colors.Black).RelativeSize(2.0).Append(AppConsts.APP_NAME & CRLF) _
	                   .RelativeSize(0.5).Typeface(Typeface.DEFAULT).Color(Colors.DarkGray).Append(AppConsts.APP_VERSION).PopAll
	AboutAppNameLabel.Text = csb
End Sub

Private Sub SetVersion()
	Dim csb As CSBuilder
	csb.Initialize
	csb = csb.Typeface(Typeface.DEFAULT_BOLD).Size(20).Color(Colors.Gray).Append(AppConsts.APP_VER_DISPLAY_STR).PopAll
	AboutVersionLabel.Text = csb
	

End Sub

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

	If (Utilities.LoadDemoDb) Then
		ToastMessageShow("Demo Database loaded.", False)
	Else
		ImpLog.LogError("About Page, Database could not be loaded.")
		ToastMessageShow("Database could not be loaded.", False)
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

	If (Utilities.SaveCopyOfDb) Then
		ToastMessageShow("Database saved.", False)
	Else
		ImpLog.LogError("About Page, Database could not be saved.")
		ToastMessageShow("Database could not be saved.", False)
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

	If (Utilities.RestoreFromCopyOfDb) Then
		ToastMessageShow("Database restored.", False)
	Else
		ImpLog.LogError("About Page, Could not restore the database.  Database is in unknown state.")
		ToastMessageShow("Database could not be restored.", False)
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

	If (Utilities.WipeDb) Then
		ToastMessageShow("Database cleared.", False)
	Else
		ImpLog.LogError("About Page, Could not clear database.")
		ToastMessageShow("Could not clear database", False)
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
		ToastMessageShow("All athletes deleted.", False)
	Else
		ImpLog.LogError("About Page, Could not delete all athletes.")
		ToastMessageShow("Could not delete all athletes.", False)
	End If
End Sub

' Export the data base to a predetermined filename in the documents directory.
' This works ok but no longer allowed to use this if you want to be in the Play Store
'Private Sub DoExportDb
'	ToastMessageShow("Exporting DB to Documents folder", False)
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
'	ToastMessageShow("Finished Exporting " & NumFiles & " files to: " & DbExportFileName, False)
'End Sub


' Bring up a save as type of screen which the user can select a directory and
' also a file name.  If the picked file name already exists then the new file
' will be created with (x) at the end where x is increased for every file saved
' with that name.
Private Sub DoExportDbWithSaveAs As ResumableSub
	ImpLog.LogInfo("DoExportDbWithSaveAs, starting export")
	ToastMessageShow("Preparing DB for export", False)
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
	Dim NumFiles As Int = DataFactory.GetDataManager.ExportDataStore(DbExportDir, DbExportFileName)
	ImpLog.LogInfo("DoExportDbWithSaveAs, zipped " & NumFiles & " files for export")
	If (NumFiles < 1) Then
		Return False
	End If
	
	Dim ExportSaver As Saver
	ExportSaver.Initialize
	
	' now we have a temp zip file of the db that we can copy to where the user wants it.
	Wait For (ExportSaver.SaveAs(File.OpenInput(DbExportDir, DbExportFileName), "application/octet-stream", DbExportFileName)) Complete (Success As Boolean)
	If (Not(Success)) Then
		ToastMessageShow("Export failed", False)
	    Return False	
	End If
	File.Delete(DbExportDir, DbExportFileName)
	ToastMessageShow("Export Completed Successfully", False)
	Return True
	
End Sub


'' Bring up a save as type screen where the user can select the location and name of the 
'' file to create.
'' SrcStream is an open input stream for the bytes to save
'' MimeType is the MIME type of the file to create
'' Title is the default name of the file to create.  the user may change this name but we'll never know if they do
'Sub SaveAs (SrcStream As InputStream, MimeType As String, Title As String) As ResumableSub
'	Dim CreateDocIntent As Intent
'	CreateDocIntent.Initialize("android.intent.action.CREATE_DOCUMENT", "")
'	CreateDocIntent.AddCategory("android.intent.category.OPENABLE")
'	CreateDocIntent.PutExtra("android.intent.extra.TITLE", Title)
'	CreateDocIntent.SetType(MimeType)
'	StartActivityForResult(CreateDocIntent)
'	Wait For ion_Event (MethodName As String, Args() As Object)
'	If -1 = Args(0) Then 'resultCode = RESULT_OK
'		Dim result As Intent = Args(1)
'		Dim jo As JavaObject = result
'		Dim ctxt As JavaObject
'		Dim ContentResolver As JavaObject = ctxt.InitializeContext.RunMethodJO("getContentResolver", Null)
'		Dim out As OutputStream = ContentResolver.RunMethod("openOutputStream", Array(jo.RunMethod("getData", Null), "wt")) 'wt = Write+Trim
'		File.Copy2(SrcStream, out)
'		out.Close
'		Return True
'	End If
'	Return False
'End Sub
'
'
'' Start activity for passed Intent
'Sub StartActivityForResult(TheIntent As Intent)
'	Dim JavaObj As JavaObject = GetBA
'	Dim ion As Object = JavaObj.CreateEvent("anywheresoftware.b4a.IOnActivityResult", "ion", Null)
'	JavaObj.RunMethod("startActivityForResult", Array(ion, TheIntent))
'End Sub
'
'' Returns the BasicAndroid object from this class instance
'Sub GetBA As Object
'	Dim jo As JavaObject = Me
'	Return jo.RunMethod("getBA", Null)
'End Sub
'
'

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
		Dim TempFileName As String = "TempImportDb.Zip" 
		Dim TempDir As String = FileHelper.GetTempDirPath
		
		' just in case the temp file exists from previous import, we'll delete it
		If (File.Exists(TempDir, TempFileName)) Then
			File.Delete(TempDir, TempFileName)
		End If
		
		' copy the uri to local directory so that we can unzip it.
		File.Copy("ContentDir", Uri, TempDir, TempFileName)
		
		If (Not(File.Exists(TempDir, TempFileName))) Then
			ImpLog.LogError("AboutPage, Import DB - Import failed, could not copy to temp dir.")
			ToastMessageShow("Import failed, could not copy to temp dir.", False)
			Return
		End If
	
		ToastMessageShow("Starting Import", False)
		ImpLog.LogInfo("AboutPage, Chooser Result - Dir: " & Dir & "  Filename: " & FileName)
		ImpLog.LogInfo("AboutPage, Temp Dir: " & TempDir & "  Temp Filename: " & TempFileName)
		
		If ((Not(ImpStr.StrNullOrEmpty(TempDir))) And (Not(ImpStr.StrNullOrEmpty(TempFileName)))) Then
			Dim NumFiles As Int = DataFactory.GetDataManager.ImportDataStore(TempDir, TempFileName)
			If (NumFiles == -1) Then
				ImpLog.LogError("AboutPage, Import DB - Import failed. maybe invalid or corrupted file.")
				ToastMessageShow("Import failed, could be invalid or corrupted file.", False)
			Else
				Utilities.ReInitUtilities
				ImpLog.LogInfo("AboutPage, Import DB - Import Complete.")
				ToastMessageShow("Import Complete.", False)
				
				' clean up the temp file
				File.Delete(TempDir, TempFileName)
			End If
		Else
			ImpLog.LogInfo("AboutPage, Import DB - Invalid or no import file selected")
			ToastMessageShow("Invalid or no import file selected", False)
		End If
	Else
		ToastMessageShow("No file selected",True)
	End If
		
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
			ToastMessageShow("Tap " & (DEV_MODE_CLICKS - DevModeCounter) & " more times for Dev Mode", False)
		Else
			ToastMessageShow("Tap " & (DEV_MODE_CLICKS - DevModeCounter) & " more times to leave Dev Mode", False)
		End If
	End If
	
	If (DevModeCounter = DEV_MODE_CLICKS) Then
		If (AppVars.SettingsGetDevMode == False) Then
			MenuHelper.SetDevMode(True)
			'MenuHelper.ChangeItems(Root, MenuHelper.MENU_HOME_ONLY_ARR)
			ToastMessageShow("Dev Mode ON", False)
		Else
			MenuHelper.SetDevMode(False)
			'MenuHelper.ChangeItems(Root, MenuHelper.MENU_HOME_ONLY_ARR)
			ToastMessageShow("Dev Mode OFF", False)
		End If
		MenuHelper.ChangeItems(Root, MenuHelper.MENU_HOME_ONLY_ARR)
		DevModeCounter = 0
	
	End If
	
	
End Sub

