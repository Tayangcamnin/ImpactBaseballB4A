B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=12.8
@EndOfDesignText@
' A class to manage data for the app.  

' Don't create a class instance of this, use the GetDataManager in the DataFactory code module
' This class doesn't "really" care that only a single Coach is supported.  The caller to this class
' should really make sure that only one coach is used.  its just for safety that this class 
' verifies that only COACH_SINGLE_ID is used.  In the future these checks should be able to be removed
' and multiple coaches should work.

Sub Class_Globals

	Private APP_BASE_DIR_FULL_PATH As String
	Private Const DmDirName As String = "DataMgr"
	Private  DM_BASE_DIR_FULL_PATH As String
	Private Const DmTempDirName As String = "temp"
	Private Const CoachFileNamePrefix As String = "CoachData"  & "."
	Private COACH_FILENAME_POSTFIX As String
	Private Const COACH_ID_PREFIX As String = "C-"

	Private Const AthleteFileNamePrefix As String = "AthleteData"  & "."
	Private ATHLETE_FILENAME_POSTFIX As String
	Private AthleteLastIdNumSaved As Int = 0
	Private Const ATHLETE_ID_PREFIX As  String = "A-"
	
	Private Const SessionFileNamePrefix As String = "SessionData"  & "."
	Private SESSION_FILENAME_POSTFIX As String
	Private Const SESSION_ID_PREFIX As  String = "S-"
	
	' Set a somewhat arbitrary limit to the number of athletes allowed
	Dim Const MAX_ATHLETES As Int = 200
	
	Dim Const SESSION_BRIEF_FILE_NAME As String = "SessionBriefs.txt"
	
	' filename for extended data
	Dim Const SESSION_EXT_DATA_MAP_FILE_NAME As String = "SessionExtendedData.txt"
	
	' All Sessions will use this filename.
	Dim Const SESSION_VIDEO_FILE_NAME As String = "SessionVideo.mp4"
	
	Dim Const ATHLETE_APP_CALIB_MAP_FILE_NAME As String = "AthAppCalibMap.txt"
	
	Private ExportDoneCallbackObj As Object = Null
	Private ImportDoneCallbackObj As Object = Null
	
	' Athlete profile image name
	Private Const ATHLETE_PROFILE_IMAGE_NAME As String = "athlete_profile_image.jpg"
	' Maximum width or height for athlete images
	Private Const MAX_PROFILE_PIC_DIM As Int = 1024
End Sub

'''' Subroutines for the DataManager in general


'Initializes the object. You can add parameters to this method if needed.
Public Sub Initialize
	LogInfoDataMgr("DataManager starting initialization")
    APP_BASE_DIR_FULL_PATH = File.DirInternal
	DM_BASE_DIR_FULL_PATH = APP_BASE_DIR_FULL_PATH & "/" & DmDirName
	
	COACH_FILENAME_POSTFIX = ".v" & AppConsts.COACH_DATA_VERSION & ".ibcd"  ' Impact Baseball Coach Data file
	ATHLETE_FILENAME_POSTFIX  = ".v" & AppConsts.ATHLETE_DATA_VERSION & ".ibad"  ' Impact Baseball Athlete Data file
	SESSION_FILENAME_POSTFIX = ".v" & AppConsts.SESSION_DATA_VER_ORIG & ".ibsd"  ' Impact Baseball Session Data file

	
	LogInfoDataMgr("Data manager directory is: " & DM_BASE_DIR_FULL_PATH)
	
	' make sure the DataMgr directory exists and is writable
	If (VerifyDataManagerDir == False) Then
		File.MakeDir(APP_BASE_DIR_FULL_PATH, DmDirName)
		If (VerifyDataManagerDir == False) Then
			LogFatalDataMgr("Data manager directory does not exist and couldn't be created")
			ExitApplication
		End If
	End If
	
	File.MakeDir(DM_BASE_DIR_FULL_PATH, DmTempDirName)
	
	If (Not(AthleteIdIsWellFormed(AppConsts.ATHLETE_INVALID_ID))) Then
		LogFatalDataMgr("The Invalid Athlete ID was malformed")
		ExitApplication
	End If

	If (Not(CoachIdIsWellFormed(AppConsts.COACH_INVALID_ID))) Then
		LogFatalDataMgr("The Invalid Coach ID was malformed")
		ExitApplication
	End If
	
	LogInfoDataMgr("DataManager Class Initialized")
	
End Sub


' Returns true if the datamanager directory exists and is a directory
Private Sub VerifyDataManagerDir As Boolean
	Dim RetValue As Boolean = True
	If (File.Exists(APP_BASE_DIR_FULL_PATH, DmDirName)) Then
		LogInfoDataMgr("Data Manager Dir exists")
		If (File.IsDirectory(APP_BASE_DIR_FULL_PATH, DmDirName)) Then
			LogInfoDataMgr("Data Manager Dir is in fact a directory")
		Else
			LogErrorDataMgr("Data Manager Dir is NOT a directory")
			RetValue = False
		End If
	Else
		LogInfoDataMgr("Data Manager Dir does not exist")
		RetValue = False
	End If
	
	Return RetValue
End Sub


' Clears the entire database including all data types (Athletes/Coaches/Sessions etc)
Public Sub ClearDataStore() As Boolean

	If (File.Exists(APP_BASE_DIR_FULL_PATH, DmDirName)) Then
		LogInfoDataMgr("ClearDataStore- DataManager directory does exist.  Deleting it.")
		FileHelper.DeleteDir(File.Combine(APP_BASE_DIR_FULL_PATH, DmDirName))
	End If
	
	' datamanager base directory does not exist at this point.  create it.
	LogInfoDataMgr("ClearDataStore- Creating new DataManager directory.")
	File.MakeDir(APP_BASE_DIR_FULL_PATH, DmDirName)
	
	If (VerifyDataManagerDir == False) Then
		LogFatalDataMgr("ClearDataStore- new DataManager directory could not be created")
		ExitApplication
	End If
	
	' Create the temp data dir
	File.MakeDir(DM_BASE_DIR_FULL_PATH, DmTempDirName)
	
	Return True
End Sub

' Will make a copy of datastore and give it the passed name
' Note if there is an existing snapshot with the same name it will
' be completely overwriten.
' Returns true if worked or false if did not.
' The data store itself will be unchanged.
Public Sub MakeDataStoreSnapshot(SnapShotName As String) As Boolean
	If ImpStr.StrNullOrEmpty(SnapShotName) Then
		Return False
	End If
	
	Dim RetVal As Boolean
	RetVal = FileHelper.CopyDir(DM_BASE_DIR_FULL_PATH, File.Combine(APP_BASE_DIR_FULL_PATH, SnapShotName), True)
	Return RetVal
End Sub


' Deletes the current data store and replaces it with the Snapshot
' that was previously created with MakeDataStoreSnapshot
' Returns True if works or false if does not work.
' If False is returned then DataStore is in an unknown state.
Public Sub RestoreDataStoreFromSnapshot(SnapshotName As String) As Boolean
	If ImpStr.StrNullOrEmpty(SnapshotName) Then
		Return False
	End If
	
	Dim RetVal As Boolean
	If (Not(File.Exists(APP_BASE_DIR_FULL_PATH, SnapshotName))) Then
		RetVal = False
	Else
		RetVal = FileHelper.CopyDir(File.Combine(APP_BASE_DIR_FULL_PATH, SnapshotName), DM_BASE_DIR_FULL_PATH, True)
	End If
	
	Return RetVal
End Sub


' Create an exportable copy of the datastore in the form of a single file
' ExportDir is the full path of the directory into which the export file will go
' ExportFileName is the file name for the exported database.  this will be a zip file
' Returns the number of files in the exported zip file
Public Sub ExportDataStore(ExportDir As String, ExportFileName As String) As Int
	Dim NumFiles As Int = 0
	Try
		Dim Arc As Archiver
		NumFiles = Arc.ZipFolder(DM_BASE_DIR_FULL_PATH, ExportDir, ExportFileName, "Export")
	Catch
		LogErrorDataMgr("ExportDataStore encountered exception: " & LastException.Message)
		If (File.Exists(ExportDir, ExportFileName)) Then
			File.Delete(ExportDir, ExportFileName)
		End If
		Return 0
	End Try
	Return NumFiles
End Sub


' Create an exportable copy of the datastore in the form of a single file
' ExportDir is the full path of the directory into which the export file will go
' ExportFileName is the file name for the exported database.  this will be a zip file
' CallBackObj is an object that must have a method with the following signature:
'     Public Sub DM_ExportDone(Success As Boolean, NumFiles As Int)
' Success will be true if worked or false if not and NumFiles will be the 
' number of files in the exported zip file.	
' After the export (zip file creation) is done the DM_ExportDone method will be called on 
' the CallBackObj.
' This is not reentrant, It should not be called again until the DM_ExportDone call back 
' has been called.
Public Sub ExportDataStoreAsync(ExportDir As String, ExportFileName As String, CallBackObj As Object)
	Try
		Dim Arc As Archiver
		ExportDoneCallbackObj = CallBackObj
		Arc.AsyncZipFolder(DM_BASE_DIR_FULL_PATH, ExportDir, ExportFileName, "Export")
	Catch
		LogErrorDataMgr("ExportDataStore encountered exception: " & LastException.Message)
		If (File.Exists(ExportDir, ExportFileName)) Then
			File.Delete(ExportDir, ExportFileName)
		End If
	End Try

End Sub


' Replace the current datastore with a previously exported data store
' ImportDir is the directory in which the file exists
' ImportFileName is the file name of the file to import.  This file must
'   be in the format that ExportDataStore creates (a zip file with the DataMgr directory 
'   the only thing in the top level.
' Return number of files restored if works
' Returns -1 if fails
Public Sub ImportDataStore(ImportDir As String, ImportFileName As String) As Int
	Dim NumFiles As Int = 0
	Try
		Dim Arc As Archiver
		
		' Check validity of the zip file by making sure every entry is under DmDirName directory
		Dim ZipEnteries As Map = Arc.ListZipEntries(ImportDir, ImportFileName)
		For Each Key As String In ZipEnteries.Keys
			If (Key.StartsWith(DmDirName) == False) Then
				' This entry doesn't start with the name of the data store directory.  Every entry should start with this
				LogErrorDataMgr("DataManager, ImportDataStore failed, invalid zip file, Invalid Entry:  " & Key)
				Return -1
			End If
		Next
		
		FileHelper.DeleteDir(DM_BASE_DIR_FULL_PATH)
		NumFiles = Arc.UnZip(ImportDir, ImportFileName, APP_BASE_DIR_FULL_PATH, "Import")
		If(VerifyDataManagerDir == False) Then 
			LogErrorDataMgr("ImportDataStore - Missing data manager directory after attempted import")
			NumFiles = -1
		End If
		
	Catch
		LogErrorDataMgr("ImportDataStore- exception encountered during import: " & LastException.Message)
	End Try
	Return NumFiles
End Sub


' Replace the current datastore with a previously exported data store
' ImportDir is the directory in which the file exists
' ImportFileName is the file name of the file to import.  This file must
'   be in the format that ExportDataStore creates (a zip file with the DataMgr directory 
'   the only thing in the top level.
' Return true if worked or false if didn't work
Public Sub ImportDataStoreAsync(ImportDir As String, ImportFileName As String, CallBackObj As Object) As Boolean
	Try
		Dim Arc As Archiver
		
		' Check validity of the zip file by making sure every entry is under DmDirName directory
		Dim ZipEnteries As Map = Arc.ListZipEntries(ImportDir, ImportFileName)
		For Each Key As String In ZipEnteries.Keys
			If (Key.StartsWith(DmDirName) == False) Then
				' This entry doesn't start with the name of the data store directory.  Every entry should start with this
				LogErrorDataMgr("DataManagerAsync, ImportDataStore failed, invalid zip file, Invalid Entry:  " & Key)
				Return False
			End If
		Next
		ImportDoneCallbackObj = CallBackObj
		FileHelper.DeleteDir(DM_BASE_DIR_FULL_PATH)
		Arc.AsyncUnZip(ImportDir, ImportFileName, APP_BASE_DIR_FULL_PATH, "Import")
'		If(VerifyDataManagerDir == False) Then 
'			LogErrorDataMgr("ImportDataStoreAsync - Missing data manager directory after attempted import")
'			Return False
'		End If
		
	Catch
		LogErrorDataMgr("ImportDataStoreAsync- exception encountered during import: " & LastException.Message)
	End Try
	Return True
End Sub


' Called automatically from archiver as files are added to the export zip file
Sub Export_ZipProgression(Count As Int, Filename As String)
	LogVerboseDataMgr("In ZipProgression, Count: " & Count & " File: " & Filename)
End Sub


' Called automatically from the archiver after the creation of an export zipfile via
' the ExportDataStoreAsync is done.
' This will in turn call back to the object specified in the call to ExportDataStoreAsync
' to let the caller know that the export zip file has been created.
Sub Export_ZipDone(Success As Boolean, NumFiles As Int)
	ImpLog.LogInfo("DataManager, export zip done success: " & Success & "  Num Files: " & NumFiles)
	CallSub3(ExportDoneCallbackObj, "DM_ExportDone", Success, NumFiles)
	ExportDoneCallbackObj = Null
End Sub


' Called automatically from archiver as files are added to the export zip file
Sub Import_UnZipProgression(Count As Int, Filename As String)
	LogVerboseDataMgr("In UnZipProgression, Count: " & Count & " File: " & Filename)
End Sub

' Called from the archiver when import is done.
Sub Import_UnZipDone(Success As Boolean, NumFiles As Int)
	Dim RetVal As Boolean = Success
	ImpLog.LogInfo("DataManager import zip done, success: " & Success & " Num Files: " & NumFiles)
	If(VerifyDataManagerDir == False) Then
		LogErrorDataMgr("ImportDataStoreAsync - Missing data manager directory after attempted import")
		RetVal = False
	End If
	CallSub3(ImportDoneCallbackObj, "DM_ImportDone", RetVal, NumFiles)
	ImportDoneCallbackObj = Null
End Sub

'''''' Subroutines that are not data type (Coach/Athlete/etc) specific


' Determine if any ID is well formed.  The passed ID should be of the 
' general form [prefix][positive Int]
' return true if it is or false if its not
Private Sub IsIdWelFormed(IdToCheck As String, IdPrefix As String) As Boolean
	
	If (ImpStr.StrNullOrEmpty(IdToCheck)) Then
		Return False
	End If
	
	Dim PrefixLen As Int = IdPrefix.Length
	If (IdToCheck.Length < (PrefixLen + 1)) Then
		Return False
	End If
	
	If (Not(IdToCheck.StartsWith(IdPrefix))) Then
		Return False
	End If
	
	If (Not(IsNumber(IdToCheck.SubString(PrefixLen)))) Then
		Return False
	End If
	
	Return True
	
End Sub


''''' Coach Subroutines start here


' Determine if a coach ID is well formed
' Return true if it is or false if its not
Private Sub CoachIdIsWellFormed(IdToCheck As String) As Boolean
	Return IsIdWelFormed(IdToCheck, COACH_ID_PREFIX)
End Sub


' Creates a Coach ID string from a number
Private Sub CoachMakeId(Num As Int) As String 'ignore
	Return COACH_ID_PREFIX & Num.As(String)
End Sub


' gets a directory name for a coach.  returns null if coach hasn't been
' initialized or has no CoachId
Private Sub CoachGetDirName(SrcCoach As Coach) As String
	If (Not(SrcCoach.IsInitialized)) Then
		Return Null
	End If
	
	Dim RetStr As String = CoachGetDirNameForId(SrcCoach.GetCoachId)
	
	If (ImpStr.StrNullOrEmpty(RetStr)) Then
		Return Null
	End If
	
	Return RetStr
End Sub


' gets a directory name for a coach based on the coach ID.  
' returns null if coach ID is null or empty or otherwise bad
Private Sub CoachGetDirNameForId(InCoachId As String) As String
	Dim RetStr As String = InCoachId
	If (ImpStr.StrNullOrEmpty(RetStr)) Then
		LogErrorDataMgr("CoachGetDirNameForId- Bad input coach ID")
		Return Null
	End If
	
	Return RetStr
End Sub

' gets a file name for a coach based on the coach ID.  
' returns null if coach ID is null or empty or otherwise bad
Private Sub CoachGetFileNameForId(InCoachId As String) As String
	Dim RetStr As String = InCoachId
	If (ImpStr.StrNullOrEmpty(RetStr)) Then
		LogErrorDataMgr("CoachGetFileNameForId- Bad input coach ID")
		Return Null
	End If
	
	Return CoachFileNamePrefix & RetStr & COACH_FILENAME_POSTFIX
End Sub


' Get the full path for the directory for a specific coach's data
' Returns Null if couldn't get the directory full path or
' Returns the string with the directory full path in it if worked
Private Sub CoachGetDirFullPath(SrcCoach As Coach) As String
	If (SrcCoach == Null) Then
		' no coach, cant get the path
		LogErrorDataMgr("CoachGetDirFullPath- SrcCoach was Null")
		Return Null
	End If
	Return CoachGetDirFullPathForId(SrcCoach.GetCoachId)
End Sub


' Get the full path for the directory of a coach based on the ID.
' Return Null if error or the directory string if works.
Private Sub CoachGetDirFullPathForId (InId As String) As String
	Dim RetStr As String = CoachGetDirNameForId(InId)
	If (ImpStr.StrNullOrEmpty(RetStr)) Then
		LogErrorDataMgr("CoachGetDirFullPathForId- InId was bad")
		Return Null
	End If
	Return DM_BASE_DIR_FULL_PATH & "/" & RetStr
End Sub


' Determine if the directory for a coach based on ID exists
' Return True if it does or false if it does not or if couldn't 
' determine because of an error or bad ID
Private Sub CoachDirExistsForId(InCoachId As String) As Boolean
	Dim RetVal As Boolean = True
	Dim DirName As String = CoachGetDirNameForId(InCoachId)
	
	If (ImpStr.StrNullOrEmpty(DirName)) Then
		RetVal = False
	Else If (Not (File.Exists(DM_BASE_DIR_FULL_PATH, DirName))) Then
		RetVal = False
	Else If (Not(File.IsDirectory(DM_BASE_DIR_FULL_PATH, DirName))) Then
		RetVal = False
	End If
	LogInfoDataMgr("CoachDirExistsForId returning: " & RetVal)
	Return RetVal
	
End Sub


' Determine if the directory for passed coach exists.
' If passed coach is null return or dir doesn't exist then return false
' If works and coach dir does exist then return true
Private Sub CoachDirExists(SrcCoach As Coach) As Boolean
	If (SrcCoach == Null) Then
		Return False
	End If
	Return CoachDirExistsForId(SrcCoach.GetCoachId)
End Sub


' Creates new coach to the persistent storage using the CoachId in the object as its ID
' if this coach already exists (based on CoachId in CoachToStore) then 
'    If overwrite is true it will try to delete the existing coach and create a new one.
'    If overwrite is false then return true, 
' If CreateNewId is passed as true then the coach id will be set to a new coach ID
' If CreateNewId is passed as false then the coach id in CoachToStore will be used.  
'    In this case, if the CoachId in CoachToStore is Null or invalid then false will be returned
' If any other error occurs it will return False
' if it stores successfully then it will return True
Public Sub CoachCreate(CoachToStore As Coach, Overwrite As Boolean, CreateNewId As Boolean) As Boolean
	If ((CoachToStore == Null) Or (Not(CoachToStore.IsInitialized))) Then
		LogErrorDataMgr("CoachCreate was passed a Null or uninitialized Coach")
		Return False
	End If

	If (Not(CoachIdIsWellFormed(CoachToStore.GetCoachId))) Then
		LogErrorDataMgr("CoachCreate was passed coach with malformed CoachId")
		Return False
	End If
	
	' Do a check to make sure there isn't a rogue coach id set by caller.
	If ((Not(CoachToStore.GetCoachId() == AppConsts.COACH_SINGLE_ID)) And (Not(CreateNewId))) Then
		LogErrorDataMgr("CoachCreate attempt to create coach with wrong ID")
		Return False
	End If
	
	If (CreateNewId) Then
		' we only have one id for coaches so just use it.
		' If we wanted to allow multiple coaches then we'd need to find an available coach id here
		CoachToStore.SetCoachId(AppConsts.COACH_SINGLE_ID)
	End If

	Dim ThisCoachDir As String = CoachGetDirName(CoachToStore)
	
	If (ImpStr.StrNullOrEmpty(ThisCoachDir)) Then
		' bad coach dir
		LogErrorDataMgr("CoachCreate- Bad coach dir")
		Return False
	End If
		
	If (CoachDirExists(CoachToStore)) Then
		' Coach dir exists.  If overwrite flag set then delete it and create new one
		If (Not (Overwrite)) Then
			' Not overwriting, the coach directory exists already.
			' check if the Coach data file exists too
			Dim TheId As String = CoachToStore.GetCoachId
			Dim Path As String = CoachGetDirFullPathForId(TheId)
			Dim FileName As String = CoachGetFileNameForId(TheId)
			If (File.Exists(Path, FileName)) Then
				' Coach data file does exist, return true
				Return True
			End If
		End If
	Else
		' Directory doesn't exist so try to create it
		File.MakeDir(DM_BASE_DIR_FULL_PATH, ThisCoachDir)
		If (Not(File.Exists(DM_BASE_DIR_FULL_PATH, ThisCoachDir))) Then
			LogErrorDataMgr("CoachCreate could not create dir: " & ThisCoachDir)
			Return False
		End If
		If (Not(File.IsDirectory(DM_BASE_DIR_FULL_PATH, ThisCoachDir))) Then
			LogErrorDataMgr("CoachCreate did not properly create directory: " & ThisCoachDir)
			Return False
		End If
	End If
	
	' now there is a coach diretory it may or may not have a coach file in it.  If there
	' is a coach file in it then we know overwrite is true so just overwrite the file

	Dim FileName As String = CoachGetFileNameForId(CoachToStore.GetCoachId)
	If (ImpStr.StrNullOrEmpty(FileName)) Then
		LogErrorDataMgr("CoachCreate passed a coach with bad CoachId")
		Return False
	End If
	
	Dim Serializer As B4XSerializator
	Dim ByteArr() As Byte = Serializer.ConvertObjectToBytes(CoachToStore.GetCoachData)
	Dim OutStream As OutputStream = File.OpenOutput(CoachGetDirFullPath(CoachToStore), FileName, False)
	OutStream.WriteBytes(ByteArr, 0, ByteArr.Length)
	OutStream.Close

	Return True
End Sub

' Determine if Coach with passed ID Exists in Data Store
Public Sub CoachExistsForId(CoachId As String) As Boolean
	Dim RetVal As Boolean = False
	If (Not(CoachIdIsWellFormed(CoachId))) Then
		LogErrorDataMgr("CoachExistsForId was passed malformed CoachId")
		Return False
	End If

	' first make sure the base directory exists for the coach
	If (Not(CoachDirExistsForId(AppConsts.COACH_SINGLE_ID))) Then
		LogInfoDataMgr("CoachExistsForId- Coach dir does not exist")
		Return False
	End If
	
	' Now make sure a valid coach file exists in the coach dir
	Dim Path As String = CoachGetDirFullPathForId(CoachId)
	Dim FileName As String = CoachGetFileNameForId(CoachId)
	If (File.Exists(Path, FileName)) Then
		' Coach data file does exist, return true
		RetVal = True
	End If
	
	LogInfoDataMgr("CoachExistsForId- returning: " & RetVal)
	Return RetVal
End Sub

' update coach in persistent storage based on the CoachId in object
' if no such id exists in persistent storage then return false
Public Sub CoachUpdate(CoachToUpdate As Coach) As Boolean
	If (CoachToUpdate == Null Or (Not(CoachToUpdate.IsInitialized))) Then
		LogErrorDataMgr("CoachUpdate was passed Null or uninitialized Coach")
		Return False
	End If
	
	If Not((CoachToUpdate.GetCoachId == AppConsts.COACH_SINGLE_ID)) Then
		LogErrorDataMgr("CoachUpdate was passed Coach with wrong coach ID")
		Return False
	End If
	
	If (Not(CoachIdIsWellFormed(CoachToUpdate.GetCoachId))) Then
		LogErrorDataMgr("CoachUpdate was passed malformed CoachId")
		Return False
	End If
	
	Return CoachCreate(CoachToUpdate, True, False)
End Sub

' Create an instance of Coach with specified ID from persistent storage
' if no coach with passed Id exists then return Null
Public Sub CoachGetForId(CoachId As String) As Coach
	If (Not(CoachIdIsWellFormed(CoachId))) Then
		LogErrorDataMgr("CoachGetForId passed malformed ID")
		Return Null
	End If
	
	If Not((CoachId == AppConsts.COACH_SINGLE_ID)) Then
		LogErrorDataMgr("CoachGetForId passed wrong ID")
		Return Null
	End If
	
	If (Not(CoachDirExistsForId(CoachId))) Then
		' The coach directory doesn't exist so no coach file can exists in it.
		LogInfoDataMgr("CoachGetForId- Coach directory doesn't exist")
		Return Null
	End If
	
	
	If (Not(File.Exists(CoachGetDirFullPathForId(CoachId), CoachGetFileNameForId(CoachId)))) Then
		' no coach's file to read from in the coach directory for this coach.
		LogErrorDataMgr("CoachGetForId- Coach file doesn't exist")
		Return Null
	End If
	
	'At this point we know there is a coach dir and coach file to read from. 
	
	Dim Serializer As B4XSerializator
	Dim InStream As InputStream = File.OpenInput(CoachGetDirFullPathForId(CoachId), CoachGetFileNameForId(CoachId))
	Dim ByteArr() As Byte = Bit.InputStreamToBytes(InStream)
	Dim Data As CoachData = Serializer.ConvertBytesToObject(ByteArr)
	Dim TheCoach As Coach
	TheCoach.Initialize
	TheCoach.AssignCoachDataFrom(Data)
	Return TheCoach

End Sub




''''''' Athlete methods

' Determine whether an athlete Id is well formed
' return true if it is or false if its not
Private Sub AthleteIdIsWellFormed(IdToCheck As String) As Boolean
	Return IsIdWelFormed(IdToCheck, ATHLETE_ID_PREFIX)
End Sub


' Get the full path directory for the athlete based on passed ID
' Return Null if Id is Null or poorly formed
' Return The string to the full path of the directory without trailing slash if works
Public Sub AthleteGetDirFullPathForId(AthId As String) As String
	If (ImpStr.StrNullOrEmpty(AthId)) Then
		Return Null
	End If
	
	Dim DirNameOnly As String = AthleteGetDirNameForId(AthId)
	
	If (ImpStr.StrNullOrEmpty(DirNameOnly)) Then
		Return Null
	End If
	Return File.Combine(DM_BASE_DIR_FULL_PATH, DirNameOnly)
	
End Sub


' Get the directory name for an athlete's ID.  This is just the dir name
' with no leading or trailing slashes
' Return Null if bad ID or otherwise couldn't create a dir name for the ID
' Returns the dir name if works
Private Sub AthleteGetDirNameForId(AthId As String) As String
	Dim RetStr As String = AthId
	If (ImpStr.StrNullOrEmpty(RetStr)) Then
		Return Null
	End If
	
	Return RetStr
End Sub

' Determine if there is already a directory on the filesystem for the athlete 
' specified by the passed ID
' Return False if no dir exists for the ID or if the passed ID was Null or poorly formed.
Private Sub AthleteDirExistsForId(AthId As String) As Boolean

	If (Not(AthleteIdIsWellFormed(AthId))) Then
		Return False
	End If
	
	Dim RetVal As Boolean = True
	Dim DirName As String = AthleteGetDirNameForId(AthId)
	
	If (ImpStr.StrNullOrEmpty(DirName)) Then
		RetVal = False
	Else If (Not (File.Exists(DM_BASE_DIR_FULL_PATH, DirName))) Then
		RetVal = False
	Else If (Not(File.IsDirectory(DM_BASE_DIR_FULL_PATH, DirName))) Then
		RetVal = False
	End If
	Return RetVal
	
End Sub


' Determine if the athlete represented by the passed ID exists in the
' persistent storage.  Athlete is considered to exist if the directory 
' for the athlete exists and the data file for the athlete exists in 
' the directory.  The validity of the data file isn't checked.
' Return True if athlete exists
' Return False if doesn't exist or passed ID is Null or poorly formed
Public Sub AthleteExistsForId(AthId As String) As Boolean
	If (AthleteDirExistsForId(AthId) == False) Then
		Return False
	End If
	
	' Directory exists now check for data file.
	Dim DataFileName As String = AthleteGetFileNameForId(AthId)
	Dim FullPath As String = AthleteGetDirFullPathForId(AthId)
	If (Not(File.Exists(FullPath, DataFileName))) Then
		Return False
	End If
	
	Return True
End Sub


' Get the next Athlete ID to use for a new Athlete.
' Athlete ID returned will be in the form "A-1", "A-2", "A-3"...
' the "A-" prefix for the IDs is based on ATHLETE_ID_PREFIX
' Returns Null if there is any error 
' Returns the Id string to use if works
Private Sub AthleteGetNextId() As String
	
	' IdNum will start out at the last id number we saved plus one
	' The first time this function is called will check every single 
	' ID for every athlete stored.  but future calls should only need to check
	' One Id for its avilability since the last Id found is saved.
	Dim IdNum As Int = AthleteLastIdNumSaved + 1
	Dim NextId As String = Null
	
	Do While (AthleteDirExistsForId(ATHLETE_ID_PREFIX & IdNum.As(String)) And (IdNum <= MAX_ATHLETES))
		IdNum = IdNum + 1
	Loop
	
	If (IdNum > MAX_ATHLETES) Then
		LogErrorDataMgr("AthleteGetNextId found too many athletes, can't add any more")
	Else
		NextId = ATHLETE_ID_PREFIX & IdNum.As(String)
		AthleteLastIdNumSaved = IdNum
	End If
	
	Return NextId
End Sub


' gets an athlete data file name for a ID.  
' returns null if ID is null or empty or otherwise bad
Private Sub AthleteGetFileNameForId(InAthId As String) As String
	Dim RetStr As String = InAthId
	If (ImpStr.StrNullOrEmpty(RetStr)) Then
		Return Null
	End If
	
	Return AthleteFileNamePrefix & RetStr & ATHLETE_FILENAME_POSTFIX
End Sub	
	

' Get an athlete's app calibration map from datastore
' AthId is the athlete ID for which the calibration will be created.
' ReturnEmptyInsteadOfNull specifies if an empty map should be returned 
'    if no calibration map exists for the athlete rather than a Null 
' Note that when a null is returned it could be Null or an uninitialized Map
'         so the caller should test appropriately
Public Sub AthleteGetAppCalibMapForId(AthId As String, ReturnEmptyInsteadOfNull As Boolean) As Map
	Dim RetAppCalibMap As Map
	RetAppCalibMap.Initialize

	If (Not(AthleteIdIsWellFormed(AthId))) Then
		'  bad athlete ID return null or empty map
		LogErrorDataMgr("DataManager - AthleteGetAppCalibMapForId - Bad Athlete ID")
		If (ReturnEmptyInsteadOfNull) Then
			' caller wants an empty map rather than a Null.
			Return RetAppCalibMap
		End If
		Return Null
	End If
	
	Dim AthDir As String = AthleteGetDirFullPathForId(AthId)
	Dim AthAppCalibMapFileName As String = ATHLETE_APP_CALIB_MAP_FILE_NAME
	Dim AthAppCalibMap As Map = CalibrationHelper.ReadAppCalibMap(AthDir, AthAppCalibMapFileName)
	
	If ((AthAppCalibMap == Null) Or (Not(AthAppCalibMap.IsInitialized))) Then
		'  Couldn't read the map
		LogInfoDataMgr("DataManager - AthleteGetAppCalibMapForId - No athlete app calibration map found for: " & AthId)
		If (ReturnEmptyInsteadOfNull) Then
			' user wants empty map instead of null when can't read it
			Return RetAppCalibMap
		Else
			' user is happy with a null
			Return Null
		End If
	Else	
		' Could read the map Athletes calib map
		RetAppCalibMap = AthAppCalibMap
	End If
	
	Return RetAppCalibMap
	
End Sub

' Save an application calibration sensor map for an athlete.  Any Existing
' app clibration map will be overwritten.  Note the Athlete must already exist
' in the database for this to work.
' AthId is the Athlete ID for which the map will be saved.
' AppCalibMap is the new calibration map for the athlete to save
' Returns True if worked or false if did not work.
Public Sub AthleteSaveAppCalibMapForId(AthId As String, AppCalibMap As Map) As Boolean
	If (Not(AthleteIdIsWellFormed(AthId))) Then
		'  bad athlete ID return false
		LogErrorDataMgr("DataManager - AthleteSaveAppCalibMapForId - Bad Athlete ID")
		Return False
	End If
	
	Dim AthDir As String = AthleteGetDirFullPathForId(AthId)
	Dim AthAppCalibMapFileName As String = ATHLETE_APP_CALIB_MAP_FILE_NAME
	
	Dim RetVal As Boolean 
	RetVal = CalibrationHelper.WriteAppCalibMap(AthDir, AthAppCalibMapFileName, AppCalibMap)
	Return RetVal
	
End Sub

' Loads an image, resizes it so the longest side is <= MAX_DIM,
' and saves it to internal storage as a JPEG.
' Returns True if successful, False if an error occurs.
Public Sub AthleteSaveProfilePic(AthId As String, SourceDir As String, SourceFile As String)
	Try
		' Load the original image
		Dim bmp As Bitmap = LoadBitmap(SourceDir, SourceFile)

		' Safety check: make sure bitmap loaded correctly
		If bmp.IsInitialized = False Then Return

		' Fix rotation issue
		bmp = Utilities.FixRotationWithoutExif(bmp)

		' Get original dimensions
		Dim bmpWidth As Int = bmp.Width
		Dim bmpHeight As Int = bmp.Height

		' Resize only if the image is larger than MAX_DIM
		If bmpWidth > MAX_PROFILE_PIC_DIM Or bmpHeight > MAX_PROFILE_PIC_DIM Then

			' Calculate scale factor while preserving aspect ratio
			Dim scale As Float
			If bmpWidth > bmpHeight Then
				scale = MAX_PROFILE_PIC_DIM / bmpWidth
			Else
				scale = MAX_PROFILE_PIC_DIM / bmpHeight
			End If

			' Calculate new dimensions
			Dim newWidth As Int = bmpWidth * scale
			Dim newHeight As Int = bmpHeight * scale

			' Create a new mutable bitmap for the resized image
			Dim resized As Bitmap
			resized.InitializeMutable(newWidth, newHeight)

			' Draw the original bitmap into the resized bitmap
			Dim cvs As Canvas
			cvs.Initialize2(resized)

			' Destination rectangle for drawing
			Dim r As Rect
			r.Initialize(0, 0, newWidth, newHeight)

			cvs.DrawBitmap(bmp, Null, r)

			' Replace original bitmap with resized version
			bmp = resized
		End If

		' Save the processed image to internal storage
		' JPEG quality 90 is a good balance between quality and file size
		Dim out As OutputStream = File.OpenOutput(DM_BASE_DIR_FULL_PATH & "/" & AthId, ATHLETE_PROFILE_IMAGE_NAME, False)
		bmp.WriteToStream(out, 90, "JPEG")
		out.Close
	Catch
		' Log any unexpected error
		Log(LastException)
	End Try
End Sub

'-----------------------------------------------------------------
' Deletes the specified athlete’s profile image from local storage
' if it exists.
'-----------------------------------------------------------------
Public Sub AthleteDeleteProfilePic(AthId As String)
	If AthleteProfilePicExists(AthId) Then
		File.Delete(DM_BASE_DIR_FULL_PATH & "/" & AthId, ATHLETE_PROFILE_IMAGE_NAME)
	End If
End Sub

'-----------------------------------------------------------------
' Checks whether a profile picture exists for the specified athlete.
' Returns True if the profile image file is found; otherwise False.
'-----------------------------------------------------------------
Public Sub AthleteProfilePicExists(AthId As String) As Boolean
	Return File.Exists(DM_BASE_DIR_FULL_PATH & "/" & AthId, ATHLETE_PROFILE_IMAGE_NAME)
End Sub

'-----------------------------------------------------------------
' Checks whether a temporary profile picture file exists
' (e.g. newly captured or selected image).
' Returns True if the temporary image file exists; otherwise False.
'-----------------------------------------------------------------
Public Sub AthleteTempProfilePicExists(TempProfilePic As MediaChooserResult) As Boolean
	Return File.Exists(TempProfilePic.MediaDir, TempProfilePic.MediaFile)
End Sub

'-----------------------------------------------------------------
' Loads and returns the saved profile picture bitmap for the
' specified athlete.
' Returns Null if no profile picture exists.
'-----------------------------------------------------------------
Public Sub AthleteProfilePicData(AthId As String) As Bitmap
	If AthleteProfilePicExists(AthId) Then
		Return LoadBitmap(DM_BASE_DIR_FULL_PATH & "/" & AthId, ATHLETE_PROFILE_IMAGE_NAME)
	Else
		Return Null
	End If
End Sub

'-----------------------------------------------------------------
' Loads and returns the temporary profile picture bitmap
' (e.g. from camera or gallery selection).
' Returns Null if the temporary image file does not exist.
'-----------------------------------------------------------------
Public Sub AthleteTempProfilePicData(TempProfilePic As MediaChooserResult) As Bitmap
	If AthleteTempProfilePicExists(TempProfilePic) Then
		Return LoadBitmap(TempProfilePic.MediaDir, TempProfilePic.MediaFile)
	Else
		Return Null
	End If
End Sub

'-----------------------------------------------------------------
' Deletes the app calibration map file for the specified athlete.
' Validates the athlete ID before attempting deletion.
' Returns True if the file was deleted successfully or did not
' exist; returns False on validation or deletion failure.
'-----------------------------------------------------------------
Public Sub AthleteDeleteAppCalibMapForId(AthId As String) As Boolean
	If (Not(AthleteIdIsWellFormed(AthId))) Then
		'  bad athlete ID return false
		LogErrorDataMgr("DataManager - AthleteDeleteAppCalibMapForId - Bad Athlete ID")
		Return False
	End If

	Dim AthDir As String = AthleteGetDirFullPathForId(AthId)
	Dim AthAppCalibMapFileName As String = ATHLETE_APP_CALIB_MAP_FILE_NAME

	If (File.Exists(AthDir, AthAppCalibMapFileName)) Then
		File.Delete(AthDir, AthAppCalibMapFileName)
	Else
		' No file exists with this name in this directory
		LogInfoDataMgr("DataManager - AthleteDeleteAppCalibMapForId - No athlete app calibration map file exists")
	End If

	If (File.Exists(AthDir, AthAppCalibMapFileName)) Then
		' for some reason the file still exists??
		LogErrorDataMgr("DataManager - AthleteDeleteAppCalibMapForId - Could not delete athlete app calibration map file")
		Return False
	End If

	Return True	
End Sub


' Creates new data object to the persistent storage using the Id in the object as its ID
' if this object already exists (based on ID in the object) then 
'    If overwrite is true it will try to overwrite the existing object
'    If overwrite is false then return true, 
' If CreateNewId is passed as true then the object's ID will be set to the next available value
' If CreateNewId is passed as false then the ID in object will be used.  
'    In this case, if the ID in the object is Null or invalid then false will be returned
' If any other error occurs it will return False
' if it stores successfully then it will return True
Public Sub AthleteCreate(AthleteToStore As Athlete, Overwrite As Boolean, CreateNewId As Boolean) As Boolean
	If ((AthleteToStore == Null) Or (Not(AthleteToStore.IsInitialized))) Then
		LogErrorDataMgr("AthleteCreate was passed a Null or uninitialized Object")
		Return False
	End If
	
	If (Not(AthleteIdIsWellFormed(AthleteToStore.GetAthleteId))) Then
		Return False
	End If
	
	' Do a check to make sure there isn't a rogue id set by caller.
	If ((AthleteToStore.GetAthleteId() == AppConsts.ATHLETE_INVALID_ID) And (Not(CreateNewId))) Then
		LogErrorDataMgr("AthleteCreate found uninitialized or bad ID")
		Return False
	End If
	
	If (CreateNewId) Then
		' Find the next available athlete ID and set it to the athlete to store
		AthleteToStore.SetAthleteId(AthleteGetNextId)
		If (ImpStr.StrNullOrEmpty(AthleteToStore.GetAthleteId)) Then
			LogErrorDataMgr("AthleteCreate could not get next athlete ID")
			Return False
		End If
	End If

	Dim DestDirName As String = AthleteGetDirNameForId(AthleteToStore.GetAthleteId)
	
	If (ImpStr.StrNullOrEmpty(DestDirName)) Then
		' bad dir
		Return False
	End If
		
	If (AthleteDirExistsForId(AthleteToStore.GetAthleteId)) Then
		' The dir exists.  If overwrite flag set then delete it and create new one
		If (Not (Overwrite)) Then
			' Not overwriting, the directory exists already.
			' check if the a data file exists too
			Dim TheId As String = AthleteToStore.GetAthleteId()
			Dim Path As String = AthleteGetDirFullPathForId(TheId)
			Dim FileName As String = AthleteGetFileNameForId(TheId)
			If (File.Exists(Path, FileName)) Then
				' Data file does exist, return true
				Return True
			End If
		End If
	Else
		' Directory doesn't exist so try to create it
		File.MakeDir(DM_BASE_DIR_FULL_PATH, DestDirName)
		If (Not(File.Exists(DM_BASE_DIR_FULL_PATH, DestDirName))) Then
			LogErrorDataMgr("Could not create dir: " & DestDirName)
			Return False
		End If
		If (Not(File.IsDirectory(DM_BASE_DIR_FULL_PATH, DestDirName))) Then
			LogErrorDataMgr("Did not properly create directory: " & DestDirName)
			Return False
		End If
	End If
	
	' now there is a diretory it may or may not have a data file in it.  If there
	' is a data file in it then we know overwrite is true so just overwrite the file

	Dim FileName As String = AthleteGetFileNameForId(AthleteToStore.GetAthleteId)
	If (ImpStr.StrNullOrEmpty(FileName)) Then
		LogErrorDataMgr("AthleteCreate was passed a an Athlete with bad ID")
		Return False
	End If
	
	Dim Serializer As B4XSerializator
	Dim ByteArr() As Byte = Serializer.ConvertObjectToBytes(AthleteToStore.GetAthleteData)
	Dim OutStream As OutputStream = File.OpenOutput(AthleteGetDirFullPathForId(AthleteToStore.GetAthleteId), FileName, False)
	OutStream.WriteBytes(ByteArr, 0, ByteArr.Length)
	OutStream.Close

	Return True
End Sub



' Create an instance of Athlete with specified ID from persistent storage
' if no Athlete with passed Id exists or Null or poorly formed ID then return Null
Public Sub AthleteGetForId(AthId As String) As Athlete
	
	If (Not(AthleteIdIsWellFormed(AthId))) Then
		Return Null
	End If
	
	If (AthId == AppConsts.ATHLETE_INVALID_ID) Then
		' If was passed the invalid athlete id then don't even try to find 
		' an althlete with that ID just return Null
		Return Null
	End If
	
	If (Not(AthleteDirExistsForId(AthId))) Then
		' The directory doesn't exist so no data file can exist in it.
		Return Null
	End If
	
	If (Not(File.Exists(AthleteGetDirFullPathForId(AthId), AthleteGetFileNameForId(AthId)))) Then
		' no data file to read from in the directory 
		Return Null
	End If
	
	'At this point we know there is a directory and data file to read from. 
	
	Dim Serializer As B4XSerializator
	Dim InStream As InputStream = File.OpenInput(AthleteGetDirFullPathForId(AthId), AthleteGetFileNameForId(AthId))
	Dim ByteArr() As Byte = Bit.InputStreamToBytes(InStream)
	Dim Data As AthleteData = Serializer.ConvertBytesToObject(ByteArr)
	Dim TheAthlete As Athlete
	TheAthlete.Initialize
	TheAthlete.AssignAthleteDataFrom(Data)
	Return TheAthlete

End Sub


' Get all Athletes in persistent storage add each one to the passed list to fill
' Return False if pass list is null or not initialized.
' Return True if all stored athletes are added to the list
Public Sub AthleteGetAll(ListToFill As List) As Boolean
	If ((ListToFill == Null) Or (Not(ListToFill.IsInitialized))) Then
		Return False
	End If
	
	Dim AllFilesList As List = File.ListFiles(DM_BASE_DIR_FULL_PATH)
	For Each Entry As String In AllFilesList
		If (Entry.StartsWith(ATHLETE_ID_PREFIX)) Then
			If (AthleteIdIsWellFormed(Entry)) Then
				If (AthleteExistsForId(Entry)) Then
					Dim NewAthlete As Athlete = AthleteGetForId(Entry)
					ListToFill.Add(NewAthlete)
				End If		
			End If
		End If
	Next
	
	Return True
End Sub


' Get all Athlete IDs in persistent storage add each athlete ID to the passed list to fill
' List to fill will contain a list of strings each one being an athlete ID.  The list will
' not be in any particular order.  Note, the list will be cleared prior to filling it.
' Return False if pass list is null or not initialized.
' Return True if all stored athletes are added to the list
Public Sub AthleteGetAllIds(ListToFill As List) As Boolean
	If ((ListToFill == Null) Or (Not(ListToFill.IsInitialized))) Then
		Return False
	End If
	
	ListToFill.Clear
	
	Dim AllFilesList As List = File.ListFiles(DM_BASE_DIR_FULL_PATH)
	For Each Entry As String In AllFilesList
		If (Entry.StartsWith(ATHLETE_ID_PREFIX)) Then
			If (AthleteIdIsWellFormed(Entry)) Then
				If (AthleteExistsForId(Entry)) Then
					' The directory name is the athlete ID, add it to our list to fill
					ListToFill.Add(Entry)
				End If		
			End If
		End If
	Next
	
	Return True
End Sub




' update Athlete in persistent storage based on the Id in object
' if no such id exists in persistent storage then return false
Public Sub AthleteUpdate(AthToUpdate As Athlete) As Boolean
	If ((AthToUpdate == Null) Or (Not(AthToUpdate.IsInitialized))) Then
		LogErrorDataMgr("AthleteUpdate invalid Athlete")
		Return False
	End If
	
	If (AthToUpdate.GetAthleteId == AppConsts.ATHLETE_INVALID_ID) Then
		LogErrorDataMgr("AthleteUpdate Invalid Athlete ID")
		Return False
	End If
	
	If (Not(AthleteIdIsWellFormed(AthToUpdate.GetAthleteId))) Then
		LogErrorDataMgr("AthleteUpdate encountered malformed ID")
		Return False
	End If
	
	Return AthleteCreate(AthToUpdate, True, False)
End Sub


' Creates a Coach ID string from a number
Private Sub AthleteMakeId(Num As Int) As String
	Return ATHLETE_ID_PREFIX & Num.As(String)
End Sub


' Delete the athlete for the given ID
' Return true if worked and athlete was deleted
' Return False if bad ID passed or an error while deleting occured
Public Sub AthleteDeleteForId(IdToDelete As String) As Boolean
	If (Not(AthleteIdIsWellFormed(IdToDelete))) Then
		Return False
	End If
	
	Dim AthleteDirFullPath As String = AthleteGetDirFullPathForId(IdToDelete)
	Dim RetVal As Boolean
	RetVal = FileHelper.DeleteDir(AthleteDirFullPath)
	Return RetVal
End Sub


' Delete All Athletes in the database
' Return True if worked and all athletes were deleted
' Return False if an error occured
Public Sub AthleteDeleteAll() As Boolean
	Dim IdStrToDelete As String = AppConsts.ATHLETE_INVALID_ID
	Dim IdNumToDelete As Int = 1
	Dim AccumRetVal As Boolean = True
	Dim TempRetVal As Boolean = True
	
	IdStrToDelete = AthleteMakeId(IdNumToDelete)
	Do While (IdNumToDelete <= MAX_ATHLETES)
		If (AthleteExistsForId(IdStrToDelete)) Then
			TempRetVal = AthleteDeleteForId(IdStrToDelete)
			AccumRetVal = AccumRetVal And TempRetVal
		End If
		IdNumToDelete = IdNumToDelete + 1
		IdStrToDelete = AthleteMakeId(IdNumToDelete)
	Loop

	Return AccumRetVal
End Sub


'''''' Session Methods

' Determine if passed session ID is well formed
Private Sub SessionIdIsWellFormed(SessId As String) As Boolean
	Return IsIdWelFormed(SessId, SESSION_ID_PREFIX)
End Sub

' Get the directory name for an athlete's ID.  This is just the dir name
' with no leading or trailing slashes
' Return Null if bad ID or otherwise couldn't create a dir name for the ID
' Returns the dir name if works
Public Sub SessionGetDirNameForId(SessId As String) As String
	Dim RetStr As String = SessId
	If (ImpStr.StrNullOrEmpty(RetStr)) Then
		Return Null
	End If
	
	Return RetStr
End Sub


' Creates Session dir for an athlete.  The athlete must already exist in the DB
' If the session driectory already exists it will remain unchanged and return true
' Return True if session dir exists upon return
' Return False if could not determine existence of or create the session dir or if
'              athlete directory doesn't exist.
'Private Sub SessionCreateDirIfNeeded(SessId As String, AthId As String) As Boolean
'	Dim AthDirFullPath As String = AthleteGetDirFullPathForId(AthId)
'	Dim SessDirName As String = SessionGetDirNameForId(SessId)
'	
'	If (Not(AthleteDirExistsForId(AthId))) Then
'		Return False
'	End If
'	
'	If (File.Exists(AthDirFullPath, SessDirName)) Then
'		' sess dir exists make sure its a directory 
'		If (Not(File.IsDirectory(AthDirFullPath, SessDirName))) Then
'			Return False
'		End If
'	Else
'		' Sess dir does not exist so try to create it
'		File.MakeDir(AthDirFullPath, SessDirName)
'	End If
'	
'	Return True
'End Sub

Private Sub SessionDirExistsForId(SessId As String, AthId As String) As Boolean
	Dim AthDirFullPath As String = AthleteGetDirFullPathForId(AthId)
	Dim SessDirName As String = SessionGetDirNameForId(SessId)
	
	If (Not(AthleteDirExistsForId(AthId))) Then
		Return False
	End If

	If (File.Exists(AthDirFullPath, SessDirName)) Then
		' sess dir exists make sure its a directory
		If (Not(File.IsDirectory(AthDirFullPath, SessDirName))) Then
			Return False
		End If
	Else
		Return False
	End If
	Return True
End Sub

'Note that the session athlete ID must be set in the session
'Public Sub SessionAddForAthleteId(NewSess As Session) As Boolean
'	If (Not(SessionIdIsWellFormed(NewSess.GetSessionId)) Or Not(AthleteIdIsWellFormed(NewSess.GetSessionAthleteId))) Then
'	 Return False
'	End If
'	
'	If (SessionCreateDirIfNeeded(NewSess.GetSessionId, NewSess.GetSessionAthleteId) == False) Then
'		Return False
'	End If
'	
'	Return True
'End Sub


' gets an athlete data file name for a ID.  
' returns null if ID is null or empty or otherwise bad
Private Sub SessionGetFileNameForId(InSessId As String) As String
	Dim RetStr As String = InSessId
	If (ImpStr.StrNullOrEmpty(RetStr)) Then
		Return Null
	End If
	
	Return SessionFileNamePrefix & RetStr & SESSION_FILENAME_POSTFIX
End Sub	


' Returns the full path for a session ID and athlete ID
' Return Null if error or bad parameters passed
Public Sub SessionGetDirFullPathForId(SessId As String, AthId As String) As String
	If (Not(SessionIdIsWellFormed(SessId)) Or Not(AthleteIdIsWellFormed(AthId))) Then
		Return Null
	End If
	
	Dim DirNameOnly As String = SessionGetDirNameForId(SessId)
	
	If (ImpStr.StrNullOrEmpty(DirNameOnly)) Then
		Return Null
	End If
	
	Return AthleteGetDirFullPathForId(AthId) & "/" & DirNameOnly
End Sub

' Creates new data object to the persistent storage using the Id in the object as its ID
' SessionToStore: is the session to store to the DB. Its SessionAthleteId must be set
' Overwrite: Specifies if we should overwrite an existing session if there is one for this
'            SessionId and SessionAthleteId.  In the case the session already exists and 
'            overwrite is false we just return true and write nothing
' CreateNewId: if true then a new session Id will be created and set in the session to store
'              When true, Overwrite won't matter because it will be garunteed to not exists
' If any other error occurs it will return False
' If it stores successfully then it will return True
Public Sub SessionCreate(SessionToStore As Session, Overwrite As Boolean, CreateNewId As Boolean) As Boolean
	If ((SessionToStore == Null) Or (Not(SessionToStore.IsInitialized))) Then
		LogErrorDataMgr("SessionCreate was passed a Null or uninitialized Object")
		Return False
	End If
	
	
	If (Not(AthleteIdIsWellFormed(SessionToStore.GetSessionAthleteId))) Then
		Return False
	End If
	
	Dim AthId As String = SessionToStore.GetSessionAthleteId
	
	' Do a check to make sure there isn't a rogue id set by caller.
	If ((SessionToStore.GetSessionId() == AppConsts.SESSION_INVALID_ID) And (Not(CreateNewId))) Then
		LogErrorDataMgr("SessionCreate found uninitialized or bad ID")
		Return False
	End If
	
	If (CreateNewId) Then
		' Find the next available Session ID and set it to the session to store
		Dim NextSessId As String = SessionGetNextIdForAthlete(AthId)
		If (NextSessId == Null) Then
			Return False
		End If
		SessionToStore.SetSessionId(NextSessId)
		If (ImpStr.StrNullOrEmpty(SessionToStore.GetSessionId)) Then
			LogErrorDataMgr("SessionCreate could not get next Session ID")
			Return False
		End If
	End If

	Dim DestDirName As String = SessionGetDirNameForId(SessionToStore.GetSessionId)
	
	If (ImpStr.StrNullOrEmpty(DestDirName)) Then
		' bad dir
		Return False
	End If
		
	If (SessionDirExistsForId(SessionToStore.GetSessionId, AthId)) Then
		' The dir exists.  If overwrite flag set then delete it and create new one
		If (Not (Overwrite)) Then
			' Not overwriting, the directory exists already.
			' check if the a data file exists too
			Dim TheId As String = SessionToStore.GetSessionId()
			Dim Path As String = SessionGetDirFullPathForId(SessionToStore.GetSessionId, AthId)
			Dim FileName As String = SessionGetFileNameForId(TheId)
			If (File.Exists(Path, FileName)) Then
				' Data file does exist, return true
				Return True
			End If
		End If
	Else
		' Directory doesn't exist so try to create it
		Dim TheId As String = SessionToStore.GetSessionId()
		Dim BasePath As String = AthleteGetDirFullPathForId(AthId)
		File.MakeDir(BasePath, DestDirName)
		If (Not(File.Exists(BasePath, DestDirName))) Then
			LogErrorDataMgr("Could not create dir: " & DestDirName)
			Return False
		End If
		If (Not(File.IsDirectory(BasePath, DestDirName))) Then
			LogErrorDataMgr("Did not properly create directory: " & DestDirName)
			Return False
		End If
	End If
	
	' now there is a diretory it may or may not have a data file in it.  If there
	' is a data file in it then we know overwrite is true so just overwrite the file

	Dim FileName As String = SessionGetFileNameForId(SessionToStore.GetSessionId)
	If (ImpStr.StrNullOrEmpty(FileName)) Then
		LogErrorDataMgr("SessionCreate was passed a an object with bad ID")
		Return False
	End If
	
	Dim Serializer As B4XSerializator
	Dim ByteArr() As Byte = Serializer.ConvertObjectToBytes(SessionToStore.GetSessionDataPtr)
	Dim SessDir As String = SessionGetDirFullPathForId(SessionToStore.GetSessionId, AthId)
	Dim OutStream As OutputStream = File.OpenOutput(SessDir, FileName, False)
	OutStream.WriteBytes(ByteArr, 0, ByteArr.Length)
	
	If (SessionToStore.GetSessionDataVersion >= AppConsts.SESSION_DATA_VER_EXT) Then
		' we are storing a session that includes the extended session data map
		' so write its Extended data map to the same directory
		File.WriteMap(SessDir, SESSION_EXT_DATA_MAP_FILE_NAME, SessionToStore.GetExtendedDataMap)
	End If
	
	OutStream.Close
	
	' Keep a paralell copy of the session as text files to allow for easy human readability.  The text files are never read back in to the app.
	SessionHelper.SessionExportAsText(SessionToStore, SessionGetDirFullPathForId(SessionToStore.GetSessionId, AthId), AthId & "_" & SessionToStore.GetSessionId, False, False)
	
	' Read the map of session briefs
	Dim BriefMapDirPath As String = AthleteGetDirFullPathForId(AthId)
	Dim BriefMap As Map
	If (File.Exists(BriefMapDirPath, SESSION_BRIEF_FILE_NAME)) Then
		BriefMap = File.ReadMap(BriefMapDirPath, SESSION_BRIEF_FILE_NAME)
	Else
		BriefMap.Initialize
	End If
	If (BriefMap.ContainsKey(SessionToStore.GetSessionId)) Then
		BriefMap.Remove(SessionToStore.GetSessionId)
	End If
	Dim SessBrief As SessionBriefData = SessionBriefHelper.CreateSessionBriefForSession(SessionToStore)
	Dim BriefStr As String = SessionBriefHelper.SessionBriefToString(SessBrief)
	BriefMap.Put(SessionToStore.GetSessionId, BriefStr)
	File.WriteMap(BriefMapDirPath, SESSION_BRIEF_FILE_NAME, BriefMap)
	
	
	' Write top sensor sample data to separate file
'	Dim Serializer2 As B4XSerializator
'	Dim ByteArr2() As Byte = Serializer2.ConvertObjectToBytes(SessionToStore.GetTopSensorSampleList)
'	Dim OutStream2 As OutputStream = File.OpenOutput(SessionGetDirFullPathForId(SessionToStore.GetSessionId, AthId), FileName&".top", False)
'	OutStream2.WriteBytes(ByteArr2, 0, ByteArr2.Length)
'	OutStream2.Close
	

	Return True
End Sub


' Get the next Session ID to use for a new session for a specified Athlete.
' Session ID returned will be in the form "S-1", "S-2", "S-3"...
' the "S-" prefix for the IDs is based on SESSION_ID_PREFIX
' Returns Null if there is any error 
' Returns the Id string to use if works
Public Sub SessionGetNextIdForAthlete(AthId As String) As String
	If (Not(AthleteExistsForId(AthId))) Then
		Return Null
	End If
	
	' NPS TODO: keep a map of AthleteId -> LastSessionIdSaved so we don't need to start
	' at 1 and go up every time we want a new session ID
	
	' IdNum will start at 1 and increase until we find an avilable session Id
	Dim IdNum As Int = 1
	Dim NextId As String = Null
	
	' somewhat arbitrary max sessions per athlete
	Dim MAX_SESSIONS_PER_ATHLETE As Int = AppVars.SettingsGetMaxSessionsPerAthlete
	
	Do While (SessionDirExistsForId(SESSION_ID_PREFIX & IdNum.As(String), AthId) And (IdNum <= MAX_SESSIONS_PER_ATHLETE))
		IdNum = IdNum + 1
	Loop
	
	If (IdNum > MAX_SESSIONS_PER_ATHLETE) Then
		LogErrorDataMgr("SessionGetNextIdForAthlete found too many sessions, can't add any more")
		Return Null
	Else
		NextId = SESSION_ID_PREFIX & IdNum.As(String)
	End If
	
	Return NextId
End Sub


' Copy the video file for the session to the specified directory and filename
Public Sub SessionCopyVideoFile(Sess As Session, DestDirPath As String, DestFileName As String) As Boolean
	Dim VidDbDir As String = SessionGetDirFullPathForId(Sess.GetSessionId, Sess.GetSessionAthleteId)
	If (ImpStr.StrNullOrEmpty(VidDbDir)) Then
		LogErrorDataMgr("DataManager, SessionCopyVideoFile could not get session full path")
		Return False
	End If
	Dim VidDbFileName As String = Sess.GetVideoFileName
	File.Copy(VidDbDir, VidDbFileName, DestDirPath, DestFileName)
	Return True
End Sub


Public Sub SessionStoreVideoFile(Sess As Session, SrcVidDirPath As String, SrcVidFileName As String, MoveFile As Boolean) As Boolean
	If (Sess == Null) Then
		Return False
	End If
	Dim RetVal As Boolean 
	RetVal = SessionStoreVideoForId(Sess.GetSessionId, Sess.GetSessionAthleteId, SrcVidDirPath, SrcVidFileName, MoveFile)
	If (RetVal) Then
		Sess.SetVideoFileName(SESSION_VIDEO_FILE_NAME)
	End If
	Return RetVal
End Sub


Private Sub SessionStoreVideoForId(SessId As String, AthId As String, SrcVidDirPath As String, SrcVidFileName As String, MoveFile As Boolean) As Boolean
	Try
		Dim DestDirPath As String
		DestDirPath = SessionGetDirFullPathForId(SessId, AthId)
		If (DestDirPath == Null) Then
			Return Null
		End If
		Dim DestFileName As String = SESSION_VIDEO_FILE_NAME
		
		If (MoveFile) Then
			' Move the video file instead of copying it
			FileHelper.MoveFile(SrcVidDirPath, SrcVidFileName, DestDirPath, DestFileName)
		Else
			' Copy the video file
			File.Copy(SrcVidDirPath, SrcVidFileName, DestDirPath, DestFileName)
		End If
		
	Catch
		LogErrorDataMgr("SessionStoreVideoForId encountered exception: " & LastException.Message)
		Return False
	End Try
	Return True
End Sub


' Get and return the number of sessions for an athlete
' if any error occurs return -1
Public Sub SessionGetCountForAthlete(Ath As Athlete) As Int
	Return SessionGetCountForAthleteId(Ath.GetAthleteId)
End Sub

' Get and return the number of sessions for an athlete's ID
' if any error occurs return -1
Public Sub SessionGetCountForAthleteId(AthId As String) As Int
	Dim SessCount As Int = 0
	
	If (AthId == AppConsts.ATHLETE_INVALID_ID) Then
		Return -1
	End If
	
	Dim AthDirFullPath As String = AthleteGetDirFullPathForId(AthId)
	
	Dim AllFilesList As List = File.ListFiles(AthDirFullPath)
	For Each Entry As String In AllFilesList
		If (Entry.StartsWith(SESSION_ID_PREFIX)) Then
			If (SessionIdIsWellFormed(Entry)) Then
				SessCount = SessCount + 1				
			End If
		End If
	Next
	
	Return SessCount
End Sub


' Get and return the number portion of the largest session Id for the athlete
' if any error occurs return the number portion for the invalid session Id
Public Sub AthleteGetLargestSessionId(AthId As String) As String
	Dim LargestSessIdNum As Int = AppConsts.SESSION_INVALID_ID.SubString(SESSION_ID_PREFIX.Length)
	
	If (AthId == AppConsts.ATHLETE_INVALID_ID) Then
		Return -1
	End If
	
	Dim AthDirFullPath As String = AthleteGetDirFullPathForId(AthId)
	
	Dim AllFilesList As List = File.ListFiles(AthDirFullPath)
	For Each Entry As String In AllFilesList
		If (Entry.StartsWith(SESSION_ID_PREFIX)) Then
			If (SessionIdIsWellFormed(Entry)) Then
				Dim IdNum As Int
				Try
					IdNum = Entry.SubString(SESSION_ID_PREFIX.Length)
					If (IdNum > LargestSessIdNum) Then
						LargestSessIdNum = IdNum
					End If
				Catch
					Continue
				End Try
			End If
		End If
	Next
	
	Return SESSION_ID_PREFIX & LargestSessIdNum
End Sub


' Return the number portion of a session ID string
' If the any error occurs return the number portion for the
' invalid session
Public Sub SessionGetSessionIdNumber(SessId As String) As Int
	If (Not(SessionIdIsWellFormed(SessId))) Then
		Return AppConsts.SESSION_INVALID_ID.SubString(SESSION_ID_PREFIX.Length)
	End If
	
	Dim IdNum As Int
	Try
		IdNum = SessId.SubString(SESSION_ID_PREFIX.Length)
	Catch
		IdNum = AppConsts.SESSION_INVALID_ID.SubString(SESSION_ID_PREFIX.Length)
	End Try
	Return IdNum
End Sub


' Fill a list with all the full sessions for an athlete
' Ath is the Athlete to get sessions for.
' ListToFile is the list which will have all the sessions added to it.  
'            the caller must initialize this list prior to calling this sub
' Returns True if works or False if bad parameters or any other error occurs
Public Sub SessionGetAllForAthlete(Ath As Athlete, ListToFill As List) As Boolean
	Return SessionGetAllForAthleteId(Ath.GetAthleteId, ListToFill)
End Sub


Private Sub SessionGetAllForAthleteId(AthId As String, ListToFill As List) As Boolean
	If ((ListToFill == Null) Or (Not(ListToFill.IsInitialized))) Then
		Return False
	End If
	
	If (AthId == AppConsts.ATHLETE_INVALID_ID) Then
		Return False
	End If
	
	Dim AthDirFullPath As String = AthleteGetDirFullPathForId(AthId)
	If (Not(File.Exists(AthDirFullPath, ""))) Then
		Return True
	End If
	Dim AllFilesList As List = File.ListFiles(AthDirFullPath)
	For Each Entry As String In AllFilesList
		If (Entry.StartsWith(SESSION_ID_PREFIX)) Then
			If (SessionIdIsWellFormed(Entry)) Then
				If (SessionExistsForId(Entry, AthId)) Then
					Dim NewSession As Session = SessionGetForAthleteAndSessionId(Entry, AthId)
					ListToFill.Add(NewSession)
				End If
			End If
		End If
	Next
	
	Return True
End Sub



' Create an instance of Session with specified ID from persistent storage for the specified athlete
' if no Athlete with passed Id exists or no session exists with passed athlete for that session ID
'  or Null or poorly formed IDs then return Null
Public Sub SessionGetForAthleteAndSessionId(SessId As String, AthId As String) As Session
	
	If ((Not(AthleteIdIsWellFormed(AthId))) Or (Not(SessionIdIsWellFormed(SessId)))) Then
		Return Null
	End If
	
	If ((AthId == AppConsts.ATHLETE_INVALID_ID) Or (SessId == AppConsts.SESSION_INVALID_ID)) Then
		' If was passed the invalid athlete id then don't even try to find 
		' an althlete with that ID just return Null
		Return Null
	End If
	
	If (Not(AthleteDirExistsForId(AthId))) Then
		' The directory doesn't exist so no data file can exist in it.
		Return Null
	End If
	
	If (Not(SessionExistsForId(SessId, AthId))) Then
		' session dir doesn't exist for this this athlete
		Return Null
	End If
	
	Dim SessFullPath As String = SessionGetDirFullPathForId(SessId, AthId)
	Dim SessFileName As String = SessionGetFileNameForId(SessId)
	
	If (Not(File.Exists(SessFullPath, SessFileName))) Then
		' no data file to read from in the directory 
		Return Null
	End If
	
	'At this point we know there is a directory and data file to read from. 
	
	Dim Serializer As B4XSerializator
	Dim InStream As InputStream = File.OpenInput(SessFullPath, SessFileName)
	Dim ByteArr() As Byte = Bit.InputStreamToBytes(InStream)
	Dim Data As SessionData = Serializer.ConvertBytesToObject(ByteArr)
	Dim TheSession As Session
	TheSession.Initialize
	TheSession.SetSessionDataPtr(Data)

	If (Data.SessionDataVer >= AppConsts.SESSION_DATA_VER_EXT) Then
		' need to read the extended data map now
		If (File.Exists(SessFullPath, SESSION_EXT_DATA_MAP_FILE_NAME)) Then
			Dim ExtDataMap As Map = File.ReadMap(SessFullPath, SESSION_EXT_DATA_MAP_FILE_NAME)
			TheSession.SetExtendedDataMap(ExtDataMap)
		End If
	End If
	

	' read Top sample data from separate file
'	Dim Serializer2 As B4XSerializator
'	Dim InStream2 As InputStream = File.OpenInput(SessFullPath, SessFileName & ".top")
'	Dim ByteArr2() As Byte = Bit.InputStreamToBytes(InStream2)
'	Dim Data2 As List = Serializer2.ConvertBytesToObject(ByteArr2)
'    TheSession.SetTopSensorSampleList(Data2)
	
	Return TheSession

End Sub


' Determine if the Session represented by the passed session ID exists in the
' persistent storage for the specified Athlete.  Session is considered to exist if the directory 
' for the directory exists and the data file for the session exists in 
' the directory.  The validity of the data file isn't checked.
' Return True if session exists
' Return False if doesn't exist or passed ID is Null or poorly formed
Public Sub SessionExistsForId(SessId As String, AthId As String) As Boolean
	If (SessionDirExistsForId(SessId, AthId) == False) Then
		Return False
	End If
	
	' Directory exists now check for data file.
	Dim DataFileName As String = SessionGetFileNameForId(SessId)
	Dim FullPath As String = SessionGetDirFullPathForId(SessId, AthId)
	If (Not(File.Exists(FullPath, DataFileName))) Then
		Return False
	End If
	
	Return True
End Sub


' Deletes the persistent Session with the SessId for the Athlete with AthId
' Returns true if the session was deleted, and/or if the session never existed
' Returns Falste if there was an error while trying to delete it
Public Sub SessionDeleteForId(SessId As String, AthId As String) As Boolean
	Dim RetVal As Boolean = False
	
	If (SessionDirExistsForId(SessId, AthId)) Then
		Dim SessFullPath As String = SessionGetDirFullPathForId(SessId, AthId)
		If (Not(ImpStr.StrNullOrEmpty(SessFullPath))) Then
			RetVal = FileHelper.DeleteDir(SessFullPath)
			
			' Read the map of session briefs and remove the session we are deleting
			' then write it back.
			Dim BriefMapDirPath As String = AthleteGetDirFullPathForId(AthId)
			Dim BriefMap As Map
			If (File.Exists(BriefMapDirPath, SESSION_BRIEF_FILE_NAME)) Then
				BriefMap = File.ReadMap(BriefMapDirPath, SESSION_BRIEF_FILE_NAME)
				If (BriefMap.ContainsKey(SessId)) Then
					BriefMap.Remove(SessId)
					File.WriteMap(BriefMapDirPath, SESSION_BRIEF_FILE_NAME, BriefMap)
				End If
			End If
		End If
	Else
		RetVal = True
	End If
	
	Return RetVal
End Sub



Public Sub AthleteVerifyIntegrity(AthId As String)
	If (Not(AthleteIdIsWellFormed(AthId))) Then
		Return
	End If
	
	BuildSessionBriefFileForAthleteId(AthId)
End Sub

' Builds the session Brief file for an athlete by reading every 
' session for that athlete and creating the brief file from scratch.
' This may be time consuming.  Its main use is to create session brief
' files when the app is upgraded and the previous version of the 
' data manager did not utilize session brief files.
Private Sub BuildSessionBriefFileForAthlete(Ath As Athlete) As Boolean 'ignore
	Return BuildSessionBriefFileForAthleteId(Ath.GetAthleteId)
End Sub


Private Sub BuildSessionBriefFileForAthleteId(AthId As String) As Boolean
	Try
		Dim SessList As List
		SessList.Initialize
		Dim RetVal As Boolean = SessionGetAllForAthleteId(AthId, SessList)
		
		If (Not(RetVal)) Then
			LogErrorDataMgr("DataManager- could not get all sessions for Athlete " & AthId)
			Return False
		End If
		
		Dim SessBriefMap As Map
		SessBriefMap.Initialize
		For Each OneSess As Session In SessList
			Dim SessBrief As SessionBriefData
			SessBrief = SessionBriefHelper.CreateSessionBriefForSession(OneSess)
			SessBriefMap.Put(SessBrief.SessionId, SessionBriefHelper.SessionBriefToString(SessBrief))
		Next
		
		File.WriteMap(AthleteGetDirFullPathForId(AthId), SESSION_BRIEF_FILE_NAME, SessBriefMap)
	Catch
		LogErrorDataMgr("DataManager- Exception creating Session Brief File for Athlete: " & AthId)
		If (File.Exists(AthleteGetDirFullPathForId(AthId), SESSION_BRIEF_FILE_NAME)) Then
			File.Delete(AthleteGetDirFullPathForId(AthId), SESSION_BRIEF_FILE_NAME)
		End If
	End Try
	Return RetVal
	
End Sub

' Get all Session Briefs for an athlete
' Ath is the athlete for which all session briefs will be retrieved 
' ListToFile is a list that will be filled with SessionBriefData instances
' Returns True if worked or false if encountered an error or invalid athlete ID passed.
' Note if the athlete doesn't exist in the data store then True will 
'      be returned and the list to fill will be unchanged.
Public Sub SessionBriefGetAllForAthlete(Ath As Athlete, ListToFill As List) As Boolean

	Dim AthId As String = Ath.GetAthleteId
	If (AthId == AppConsts.ATHLETE_INVALID_ID) Then
		Return False
	End If
	
	Return SessionBriefGetForAthleteIdAndSensorConfig(AthId, AppConsts.SENSOR_CONFIG_VER_INVALID, ListToFill)
	
End Sub


' Get all Session Briefs for an athlete based on the athlete ID
' AthID is the athlete ID for which all session briefs will be retrieved 
' SensorCfgVer is the sensor config version used for the session briefs
'              requested.  Pass AppConsts.SENSOR_CONFIG_VER_INVALID to get
'              session briefs for any and all sensor config versions
' ListToFile is a list that will be filled with SessionBriefData instances
' Returns True if worked or false if encountered an error or invalid athlete ID passed.
' Note if the athlete doesn't exist in the data store then True will 
'      be returned and the list to fill will be unchanged.
Public Sub SessionBriefGetForAthleteIdAndSensorConfig(AthID As String, SensorCfgVer As Int, ListToFill As List) As Boolean
	If ((ListToFill == Null) Or (Not(ListToFill.IsInitialized))) Then
		Return False
	End If
	
	If (Not(AthleteIdIsWellFormed(AthID))) Then
		LogErrorDataMgr("SessionBriefGetForAthleteIdAndSensorConfig - malformed Athlete ID")
		Return False
	End If
	
	If (AthID == AppConsts.ATHLETE_INVALID_ID) Then
		Return False
	End If
	
	Dim AthDirFullPath As String = AthleteGetDirFullPathForId(AthID)
	If (Not(File.Exists(AthDirFullPath, ""))) Then
		Return True
	End If
	
	If (Not(File.Exists(AthDirFullPath, SESSION_BRIEF_FILE_NAME))) Then
		BuildSessionBriefFileForAthleteId(AthID)
	End If
	
	Dim BriefMap As Map
	If (File.Exists(AthDirFullPath, SESSION_BRIEF_FILE_NAME)) Then
		Try
			BriefMap = File.ReadMap(AthDirFullPath, SESSION_BRIEF_FILE_NAME)
		Catch
			LogErrorDataMgr("DataManager- Could not read session brief map file for " & AthID)
			Dim NewMap As Map
			NewMap.Initialize
			BriefMap = NewMap
		End Try
	Else
		' Session Brief file still doesn't exist in this case
		' we'll just create an empty map
		LogErrorDataMgr("DataManager- No Session Brief File for " & AthID)
		BriefMap.Initialize
	End If
	
	For Each OneKey As String In BriefMap.Keys
		Dim BriefStr As String = BriefMap.Get(OneKey)
		Dim OneBrief As SessionBriefData = SessionBriefHelper.CreateSessionBriefFromString(BriefStr)
		If (SensorCfgVer == AppConsts.SENSOR_CONFIG_VER_INVALID) Or (OneBrief.SessionSensorConfigVer == SensorCfgVer) Then
			' this sess brief was using sensor config requested 
			ListToFill.Add(OneBrief)
		End If
	Next

	Return True
	
End Sub




Public Sub LogFatalDataMgr(Msg As String)
	ImpLog.LogCatFatal(Msg, ImpLog.LOG_CAT_DATA_MGR)
End Sub


Public Sub LogErrorDataMgr(Msg As String)
	ImpLog.LogCatError(Msg, ImpLog.LOG_CAT_DATA_MGR)
End Sub

Public Sub LogWarnDataMgr(Msg As String)
	ImpLog.LogCatWarn(Msg, ImpLog.LOG_CAT_DATA_MGR)
End Sub

Public Sub LogInfoDataMgr(Msg As String)
	ImpLog.LogCatInfo(Msg, ImpLog.LOG_CAT_DATA_MGR)
End Sub

Public Sub LogVerboseDataMgr(Msg As String)
	ImpLog.LogCatVerbose(Msg, ImpLog.LOG_CAT_DATA_MGR)
End Sub



