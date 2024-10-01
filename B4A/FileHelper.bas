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
