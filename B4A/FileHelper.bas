B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=12.8
@EndOfDesignText@
'Code module
'Subs in this code module will be accessible from all modules.
Sub Process_Globals
	'These global variables will be declared once when the application starts.
	'These variables can be accessed from all modules.
	Private TEMP_DIR_NAME As String = "Temp"
	Private TEMP_DIR_PARENT_PATH As String = "" 'File.DirInternal

End Sub


' Call once in application before calling any other subroutines
' in this module.
Public Sub InitFileHelper
	TEMP_DIR_PARENT_PATH = File.DirInternal
	
	If (File.Exists(TEMP_DIR_PARENT_PATH, TEMP_DIR_NAME)) Then
		ImpLog.LogInfo("FileHelper, Temp directory exists, deleting it")
		DeleteDir(File.Combine(TEMP_DIR_PARENT_PATH, TEMP_DIR_NAME))
		ImpLog.LogInfo("FileHelper, Temp directory deleted")
	End If
	File.MakeDir(TEMP_DIR_PARENT_PATH, TEMP_DIR_NAME)
	If (File.Exists(TEMP_DIR_PARENT_PATH, TEMP_DIR_NAME) == False) Then
		' Make dir must have failed
		ImpLog.LogFatal("Could not create temp directory")
		ExitApplication
	End If
End Sub


' Get the path to a temporary directory to use within the application.
' This directory will be cleared whenever InitFileHelper is called 
' which is presumably everytime the app starts
Public Sub GetTempDirPath As String
	Return File.Combine(TEMP_DIR_PARENT_PATH, TEMP_DIR_NAME)
End Sub


' Returns a unique file name within the TempDirPath directory
Public Sub GetUniqueTempFileName As String
	Return GetUniqueTempFileNameWithPrePost("TempFile_", "")
End Sub


' Returns a unique file name within the TempDirPath directory with a 
' given prefix and postfix
Public Sub GetUniqueTempFileNameWithPrePost(Prefix As String, Postfix As String) As String
	Return Prefix & DateTime.Now & Postfix
End Sub

' Returns a unique file name within the TempDirPath directory with a specified
' post fix such as ".mp4", or ".txt"
Public Sub GetUniqueTempFileNameWithPostfix(Postfix As String) As String
	Return GetUniqueTempFileNameWithPrePost("TempFile_", Postfix)
End Sub


' Recursively Deletes an entire directory and all sub files and sub directories.
' DirFullPathToDelete should NOT contain a trailing slash
' Return True if worked or false if could not delete
Public Sub DeleteDir(DirFullPathToDelete As String) As Boolean
	Dim AccumRetVal As Boolean = True
	If (ImpStr.StrNullOrEmpty(DirFullPathToDelete)) Then
		' null or empty dir path passed
		ImpLog.LogWarn("Null or empty directory path in DeleteDir")
		Return False
	End If
	
	Dim EntryList As List = File.ListFiles(DirFullPathToDelete)
	If (Not(EntryList.IsInitialized)) Then
		' Could not access the passed directory
		ImpLog.LogWarn("Unaccessible directory path in DeleteDir: " & DirFullPathToDelete)
		Return False
	End If
	
	For Each EntryName As String In EntryList
		Dim RecursiveRetVal As Boolean = True
		If File.IsDirectory(DirFullPathToDelete, EntryName) Then
			RecursiveRetVal = DeleteDir(File.Combine(DirFullPathToDelete, EntryName))
			AccumRetVal = AccumRetVal And RecursiveRetVal
		Else
			Dim NonRecursiveRetVal As Boolean
			NonRecursiveRetVal = File.Delete(DirFullPathToDelete, EntryName)
			AccumRetVal = AccumRetVal And NonRecursiveRetVal
		End If
	Next
	
	Dim TempRetVal As Boolean
	TempRetVal = File.Delete(DirFullPathToDelete, "")
	AccumRetVal = AccumRetVal And TempRetVal
	
	Return AccumRetVal

End Sub


' Copy contents of one directory to another directory
' If the destination directory doesn't exist it will be created
' If the destination directory does exist the files and directories inside it will be
' left there unless DeleteDestIfExists is set to True in which case the destination
' directory will be deleted before the copy. 
Public Sub CopyDir(Src As String, Dest As String, DeleteDestIfExists As Boolean) As Boolean
	
	Dim AccumRetVal As Boolean = True
	If File.Exists(Dest, "") = False Then
		' Destination directory does not exist, create it
		File.MakeDir(Dest, "")
	Else
		' Destination directory does exist.  Delete it if DeleteDest True
		If (DeleteDestIfExists) Then
			Dim TempRet As Boolean
			TempRet = DeleteDir(Dest)
			If (Not(TempRet)) Then
				ImpLog.LogError("CopyDir, could not delete existing directory")
				Return False
			End If

			' Now make a new empty version of the destination directory
			File.MakeDir(Dest, "")
		End If
	End If
	
	' Dest is ready to recieve the new contents from the source dir.
	
	For Each Item As String In File.ListFiles(Src)
		If File.IsDirectory(Src, Item) Then
			Dim TempRet As Boolean
			TempRet = CopyDir(File.Combine(Src, Item), File.Combine(Dest, Item), False)
			AccumRetVal = AccumRetVal And TempRet
			Continue
		End If
		File.Copy(Src, Item, Dest, Item)
	Next
	
	Return AccumRetVal
End Sub


' Move aka rename a source file in a source directory to a destination directory with a destination filename
Sub MoveFile(SrcDirPath As String, SrcFileName As String, DestDirPath As String, DestFileName As String) As Boolean
	Dim SrcJavaFile, DestJavaFile As JavaObject
	SrcJavaFile.InitializeNewInstance("java.io.File", Array(SrcDirPath, SrcFileName))
	DestJavaFile.InitializeNewInstance("java.io.File", Array(DestDirPath, DestFileName))
	Return SrcJavaFile.RunMethod("renameTo", Array(DestJavaFile))
End Sub


' Cleanses a string so that it can be safely used as a filename
' FileNameToCleanse is the dirty file name that might have chars that are not filesystem friendly
' Returns a cleansed version of the FileNameToCleanse that has replaced 
' the dirty chars with a safe char
Public Sub CleanseFileName(FileNameToCleanse As String) As String
	Dim NameMatcher As Matcher
	Dim FixedFileName As StringBuilder
	FixedFileName.Initialize
	
	Dim StrIndex As Int
	For StrIndex = 0 To FileNameToCleanse.Length - 1
		Dim OneCharStr As String = FileNameToCleanse.SubString2(StrIndex, StrIndex+1)
		NameMatcher = Regex.Matcher("[\w\.\-]", OneCharStr)
		If (Not(NameMatcher.Find)) Then
			FixedFileName.Append("_")
		Else
			FixedFileName.Append(FileNameToCleanse.SubString2(StrIndex, StrIndex+1))
		End If
	Next
	Return FixedFileName.ToString
End Sub


' unzip a zip file in the from the DirAssets directory into a directory in the DirInternal
' SrcZipFileName is a zip file that exists in the assets dir which has contents to populate DestSubDir
' DestSubDir is the name of a sub directory that will be overwritten.  This is a sub directory that 
'            is assumed to be under the DirInternal directory
' Returns true if worked or false if didn't work.
Public Sub PopulateSubDirWithOverwrite(SrcZipFileName As String, DestSubDir As String) As Boolean
	ImpLog.LogInfo("PopulateDirWithOverwrite - Src: " & SrcZipFileName & " Dest: " & DestSubDir)
	If (File.Exists(File.DirInternal, DestSubDir)) Then
		' There is an existing file or directory where the exercise pack files go.
		If (File.IsDirectory(File.DirInternal, DestSubDir)) Then
			' it is a directory, now delete it.
			ImpLog.LogInfo("PopulateDirWithOverwrite found existing subdirectory. Will delete it")
			If (Not(DeleteDir(File.Combine(File.DirInternal, DestSubDir)))) Then
				ImpLog.LogError("PopulateDirWithOverwrite - could not delete existing directory.")
				Return False
			End If
			ImpLog.LogInfo("PopulateDirWithOverwrite existing subdirectory was deleted.")
		Else
			' Should have been a directory not a file,
			ImpLog.LogError("PopulateDirWithOverwrite - Expected directory but was not.")
			Return False
		End If
	End If
	
	' At this point we expect the subdirectory to not exist
	
	' try to create an empty sub directory
	File.MakeDir(File.DirInternal, DestSubDir)
	
	' now check if succeeded.
	If (Not(File.Exists(File.DirInternal, DestSubDir))) Then
		ImpLog.LogError("PopulateDirWithOverwrite - Could not create destination subdirectory")
		Return False
	End If
	
	' there is a file or a directory there, make sure its a directory.
	If (Not(File.IsDirectory(File.DirInternal, DestSubDir))) Then
		ImpLog.LogError("PopulateDirWithOverwrite - Did not create destination subdirectory")
		Return False
	End If
	
	ImpLog.LogInfo("PopulateDirWithOverwrite new (empty) subdirectory was created.")
	' At this point there is an empty directory created, now just need to unzip our exercise pack to it.
	
	' copy the zip file out of the assets directory because unzip doesn't seem to work for files in there.
	Dim TempDir As String = GetTempDirPath
	Dim TempFileName As String = GetUniqueTempFileNameWithPostfix(".zip")
	File.Copy(File.DirAssets, SrcZipFileName, TempDir, TempFileName)
	
	Dim NumFiles As Int = 0
	Try
		Dim Arc As Archiver
		NumFiles = Arc.UnZip(TempDir, TempFileName, File.Combine(File.DirInternal, DestSubDir), "")
	Catch
		ImpLog.LogError("PopulateDirWithOverwrite could not populate exercise pack: " & LastException.Message)
	End Try

	' clean up the temp file
	File.Delete(TempDir, TempFileName)

	ImpLog.LogInfo("PopulateDirWithOverwrite - destination subdirectory with " & NumFiles & " files")
	
	Return True
End Sub


Public Sub PopulateSubDir(SrcZipFileName As String, DestSubDir As String, AlreadyInstalled As Boolean) As Boolean
	ImpLog.LogInfo("PopulateSubDir - Src: " & SrcZipFileName & " Dest: " & DestSubDir & " AlreadyInstalled: " & AlreadyInstalled)
	Dim RetVal As Boolean = True
	Dim AlreadyPopulated As Boolean = File.Exists(File.DirInternal, DestSubDir)

	If (Not(AlreadyPopulated)) Then
		' not populated yet
		ImpLog.LogInfo("PopulateSubDir - the subdir is not already populated - do it now")
		RetVal = PopulateSubDirWithOverwrite(SrcZipFileName, DestSubDir)
	Else
		' is populated, it may have been from a different apk file though, in which case we need to
		' overwrite / repopulate with this apk's exer pack
		ImpLog.LogInfo("PopulateSubDir - the sub dir is already populated, see if we need to overwrite")
		If (Not(AlreadyInstalled)) Then
			' hasn't been populated from this version of the app.
			ImpLog.LogInfo("PopulateSubDir - overwriting subdir from previous installation of the app")
			RetVal = PopulateSubDirWithOverwrite(SrcZipFileName, DestSubDir)
		Else
			' has already been populated from this version of the apk
			ImpLog.LogInfo("PopulateSubDir - the sub dir has already been populated from this installation.")
		End If
	End If

	Return RetVal
End Sub




' Populate a subdirectory with files from the File.DirAssets directory
' DestSubDirName is the name of a subdirectory to populate under the File.DirInternal directory
' FileNameList is a list of strings, each one is the name of a file in the File.DirAssets that 
'              will be copied to the File.DirInternal/DestSubDirName directory
' AlreadyInstalled specifies if the directory has already been installed for this version of the app.  
'                  If this is false and the DestSubDirName already esists, then it will be overwritten
' Returns True If success or false if failed.
Public Sub PopulateDirWithAssets(DestSubDirName As String, FileNameList As List, AlreadyInstalled As Boolean) As Boolean
	ImpLog.LogInfo("PopulateDirWithAssets - SubDir: " & DestSubDirName & " AlreadyInstalled: " & AlreadyInstalled)
	Dim RetVal As Boolean = True
	Dim AlreadyPopulated As Boolean = File.Exists(File.DirInternal, DestSubDirName)

	If (Not(AlreadyPopulated)) Then
		' not populated yet, so create dir and copy files there from Assets dir
		ImpLog.LogInfo("PopulateDirWithAssets - the subdir is not already populated - do it now")
		RetVal = PopulateDirWithAssetsOverwrite(DestSubDirName, FileNameList)
	Else
		' is populated, it may have been from a different apk file though, in which case we need to
		' overwrite / repopulate with this apk's files
		ImpLog.LogInfo("PopulateDirWithAssets - the sub dir is already populated, see if we need to overwrite")
		If (Not(AlreadyInstalled)) Then
			' hasn't been populated from this version of the app.
			ImpLog.LogInfo("PopulateDirWithAssets - overwriting subdir from previous installation of the app")
			RetVal = PopulateDirWithAssetsOverwrite(DestSubDirName, FileNameList)
		Else
			' has already been populated from this version of the apk, nothing to do but return true
			ImpLog.LogInfo("PopulateDirWithAssets - the sub dir has already been populated from this installation.")
		End If
	End If

	Return RetVal
End Sub



' Populate a subdirectory under File.DirInternal with files from assets directory.
' If the directory exists then it will be overwritten
' DestSubDirName is the name of a sub directory to be populated under the 
'                File.DirInternal directory.
' FileNameList is a list of filenames that must exist in the File.DirAssets directory 
'              which will be copied to the destination sub directory
' Returns True if worked or False if failed.  
'         Possible failures are: 
'           Couldn't delete existing directory
'           There was an existing file with the name of the destination directory
'           could not create the destination directory
Private Sub PopulateDirWithAssetsOverwrite(DestSubDirName As String, FileNameList As List) As Boolean
	If (File.Exists(File.DirInternal, DestSubDirName)) Then
		' There is an existing file or directory where the assets should go
		If (File.IsDirectory(File.DirInternal, DestSubDirName)) Then
			' it is a directory, now delete it.
			ImpLog.LogInfo("PopulateDirWithAssetsOverwrite found existing subdirectory. Will delete it")
			If (Not(DeleteDir(File.Combine(File.DirInternal, DestSubDirName)))) Then
				ImpLog.LogError("PopulateDirWithAssetsOverwrite - could not delete existing directory.")
				Return False
			End If
			ImpLog.LogInfo("PopulateDirWithAssetsOverwrite existing subdirectory was deleted.")
		Else
			' Should have been a directory not a file,
			ImpLog.LogError("PopulateDirWithAssetsOverwrite - Expected directory but was not.")
			Return False
		End If
	End If
	
	
	' At this point we expect the DestSubDirName to NOT exist
	
	' try to create an empty sub directory
	File.MakeDir(File.DirInternal, DestSubDirName)
	
	' now check if succeeded.
	If (Not(File.Exists(File.DirInternal, DestSubDirName))) Then
		ImpLog.LogError("PopulateDirWithAssetsOverwrite - Could not create destination subdirectory")
		Return False
	End If
	
	' there is a file or a directory there, make sure its a directory.
	If (Not(File.IsDirectory(File.DirInternal, DestSubDirName))) Then
		ImpLog.LogError("PopulateDirWithAssetsOverwrite - Did not create destination subdirectory")
		Return False
	End If
	
	ImpLog.LogInfo("PopulateDirWithAssetsOverwrite - new (empty) subdirectory was created.")
	' At this point there is an empty directory created, now just need to copy the assets to it
	
	Dim NumFiles As Int = 0
	Try
		For Each OneFileName As String In FileNameList
			File.Copy(File.DirAssets, OneFileName, File.Combine(File.DirInternal, DestSubDirName), OneFileName)
			If (Not(File.Exists(File.Combine(File.DirInternal, DestSubDirName), OneFileName))) Then
				ImpLog.LogError("PopulateDirWithAssetsOverwrite - Could not copy asset file " & OneFileName & " to " & DestSubDirName)
				Exit
			End If
			NumFiles = NumFiles + 1
		Next
	Catch
		ImpLog.LogError("PopulateDirWithAssetsOverwrite could not populate sub directory: " & LastException.Message)
	End Try


	ImpLog.LogInfo("PopulateDirWithAssetsOverwrite - destination subdirectory with " & NumFiles & " files done")
	
	Dim RetVal As Boolean = (NumFiles == FileNameList.Size)
	Return RetVal
	
End Sub