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
	Public Const COACH_SINGLE_ID As String = "C-1"
	
	' NPS TODO use Single Coach as "persistent" storage until writing to file is implemented
	Private SingleCoach As Coach
	Public EmptyCoach As Coach	
	
	Private Const AppBaseDirFullPath As String = File.DirInternal
	Private Const DmDirName As String = "DataMgr"
	Private Const DmBaseDirFullPath As String = AppBaseDirFullPath & "/" & DmDirName
	
End Sub

'Initializes the object. You can add parameters to this method if needed.
Public Sub Initialize
	Utilities.LogInfo("DataManager.Initialized called ")
	
	Utilities.LogInfo("Data manager directory is: " & DmBaseDirFullPath)
	
	' make sure the DataMgr directory exists and is writable
	If (VerifyDataManagerDir == False) Then
		File.MakeDir(AppBaseDirFullPath, DmDirName)
		If (VerifyDataManagerDir == False) Then
			Utilities.LogError("Data manager directory does not exist and couldn't be created")
			ExitApplication
		End If
	End If
	
	EmptyCoach.Initialize(COACH_SINGLE_ID, "", "", "", "", "", "")
	
End Sub


' Returns true if the datamanager directory exists and is a directory
Private Sub VerifyDataManagerDir As Boolean
	Dim RetValue As Boolean = True
	If (File.Exists(AppBaseDirFullPath, DmDirName)) Then
		Utilities.LogInfo("Data Manager Dir exists")
		If (File.IsDirectory(AppBaseDirFullPath, DmDirName)) Then
			Utilities.LogInfo("Data Manager Dir is in fact a directory")
		Else
			Utilities.LogError("Data Manager Dir is NOT a directory")
			RetValue = False
		End If
	Else
		Utilities.LogInfo("Data Manager Dir does not exist")
		RetValue = False
	End If
	
	Return RetValue
End Sub


' gets a directory name for a coach.  returns null if coach hasn't been
' initialized or has no CoachId
Private Sub GetCoachDirName(SrcCoach As Coach) As String
	If (Not(SrcCoach.IsInitialized)) Then
		Return Null
	End If
	
	Dim RetStr As String = SrcCoach.GetCoachId
	
	If (Utilities.StrNullOrEmpty(RetStr)) Then
		Return Null
	End If
	
	Return RetStr
End Sub

'Private Sub GetCoachDirFullPath(SrcCoach As Coach) As String
'	Dim RetStr As String = GetCoachDirName(SrcCoach)
'	
'	If (Utilities.StrNullOrEmpty(RetStr)) Then
'		Return Null
'	End If
'	Return RetStr
'	
'End Sub


Private Sub CoachDirExists(SrcCoach As Coach) As Boolean
	Dim RetVal As Boolean = True
	Dim DirName As String = GetCoachDirName(SrcCoach)
	If (Utilities.StrNullOrEmpty(DirName)) Then
		RetVal = False
	Else If (Not (File.Exists(DmBaseDirFullPath, DirName))) Then
		RetVal = False
	Else If (Not(File.IsDirectory(DmBaseDirFullPath, DirName))) Then 
		RetVal = False
	End If
	Return RetVal
End Sub


' Creates new coach to the persistent storage using the CoachId in the object as its ID
' if this coach already exists (based on CoachId in CoachToStore) then 
'    If overwrite is true it will try to delete the existing coach and create a new one.
'    If overwrite is false then return true, 
' Overwrite is true or return false if Overwrite is false
' If any other error occurs it will return False
' if it stores successfully then it will return True
Public Sub CreateCoach(CoachToStore As Coach, Overwrite As Boolean, CreateNewId As Boolean) As Boolean
	If (CoachToStore == Null) Then
		Utilities.LogError("Utilities,CreateCoach Passed a Null Coach")
		Return False
	End If
	If (Not(CoachToStore.GetCoachId() == COACH_SINGLE_ID)) Then
		Utilities.LogError("Utilities,CreateCoach attempt to create coach with wrong ID")
		Return False
	End If
	
	If (CreateNewId) Then
		' we only have one id for coaches so just use it.
		CoachToStore.SetCoachId(COACH_SINGLE_ID)
	End If

	Dim ThisCoachDir As String = GetCoachDirName(CoachToStore)
	
	If (Utilities.StrNullOrEmpty(ThisCoachDir)) Then
		' bad coach dir
		Return False
	End If
		
	If (CoachDirExists(CoachToStore)) Then
		' Coach dir exists if overwrite flag set then delete it and create new one
		If (Not (Overwrite)) Then
			' Not overwriting, the coach exists already.
			' NPS TODO: make sure the actual coach's profile file exists too
			Return True
		End If
		
		' dir exists but we need to over write it so try to delete it
		If Not((File.Delete(DmBaseDirFullPath,  ThisCoachDir))) Then
			' Error deleting old coach
			Utilities.LogError("Could Not overwrite existing coach directory: " & GetCoachDirName(CoachToStore))
			Return False
		End If
	End If
	
	' If we made it here then there is no coach dir for this coach
	' Create the directory
	
	File.MakeDir(DmBaseDirFullPath, ThisCoachDir)
	If (Not(File.Exists(DmBaseDirFullPath, ThisCoachDir))) Then
		Utilities.LogError("Could not create dir: " & ThisCoachDir)
		Return False
	End If
	If (Not(File.IsDirectory(DmBaseDirFullPath, ThisCoachDir))) Then
		Utilities.LogError("Did not properly create directory: " & ThisCoachDir)
		Return False
	End If
	
	' now there is an empty coach diretory just put the coach file in there.
	SingleCoach.CopyFrom(CoachToStore)
	
	Return True
End Sub


Public Sub CoachExists(CoachId As String) As Boolean
	Dim EmptyCoach As Coach
	EmptyCoach.Initialize(CoachId, "", "", "", "", "", "")
	If (Not(CoachDirExists(EmptyCoach))) Then
		Return False
	End If
	
	' NPS TODO: make sure coach file exists in the coach dir
	
	Return True
End Sub

' update coach in persistent storage based on the CoachId in object
' if no such id exists in persistent storage then return false
Public Sub UpdateCoach(CoachToUpdate As Coach) As Boolean
	If Not((CoachToUpdate.GetCoachId == COACH_SINGLE_ID)) Then
		Return False
	End If
	' NPS TODO, write to persistent storage here instead of updating single coach
	SingleCoach.CopyFrom(CoachToUpdate)
	Return True
End Sub

' Get an instance of Coach with specified ID from persistent storage
' if no coach with passed Id exists then return Null
Public Sub GetCoach(CoachId As String) As Coach
	If Not((CoachId == COACH_SINGLE_ID)) Then
		Return Null
	End If
	
	If (Not(SingleCoach.IsInitialized)) Then
		Return Null
		' NPS TODO here is where we can fetch a coach from the DB or filesystem by ID 
		' instead of just initializing single coach and copying those values 
	End If
 
 	Return SingleCoach
End Sub