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

	Private Const AppBaseDirFullPath As String = File.DirInternal
	Private Const DmDirName As String = "DataMgr"
	Private Const DmBaseDirFullPath As String = AppBaseDirFullPath & "/" & DmDirName
	Private Const CoachFileNamePrefix As String = "CoachData"  & "."
	Private Const CoachFileNamePostfix As String = ".v" & AppConsts.COACH_DATA_VERSION & ".ibc"  ' Impact Baseball Coach file
	
	
End Sub

'Initializes the object. You can add parameters to this method if needed.
Public Sub Initialize
	ImpLog.LogInfo("DataManager starting initialization")
	
	ImpLog.LogInfo("Data manager directory is: " & DmBaseDirFullPath)
	
	' make sure the DataMgr directory exists and is writable
	If (VerifyDataManagerDir == False) Then
		File.MakeDir(AppBaseDirFullPath, DmDirName)
		If (VerifyDataManagerDir == False) Then
			ImpLog.LogFatal("Data manager directory does not exist and couldn't be created")
			ExitApplication
		End If
	End If
	
	ImpLog.LogInfo("DataManager Class Initialized")
End Sub


' Returns true if the datamanager directory exists and is a directory
Private Sub VerifyDataManagerDir As Boolean
	Dim RetValue As Boolean = True
	If (File.Exists(AppBaseDirFullPath, DmDirName)) Then
		ImpLog.LogInfo("Data Manager Dir exists")
		If (File.IsDirectory(AppBaseDirFullPath, DmDirName)) Then
			ImpLog.LogInfo("Data Manager Dir is in fact a directory")
		Else
			ImpLog.LogError("Data Manager Dir is NOT a directory")
			RetValue = False
		End If
	Else
		ImpLog.LogInfo("Data Manager Dir does not exist")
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
	
	Dim RetStr As String = GetCoachDirNameForId(SrcCoach.GetCoachId)
	
	If (ImpStr.StrNullOrEmpty(RetStr)) Then
		Return Null
	End If
	
	Return RetStr
End Sub


' gets a directory name for a coach based on the coach ID.  
' returns null if coach ID is null or empty or otherwise bad
Private Sub GetCoachDirNameForId(InCoachId As String) As String
	Dim RetStr As String = InCoachId
	If (ImpStr.StrNullOrEmpty(RetStr)) Then
		Return Null
	End If
	
	Return RetStr
End Sub

' gets a file name for a coach based on the coach ID.  
' returns null if coach ID is null or empty or otherwise bad
Private Sub GetCoachFileNameForId(InCoachId As String) As String
	Dim RetStr As String = InCoachId
	If (ImpStr.StrNullOrEmpty(RetStr)) Then
		Return Null
	End If
	
	Return CoachFileNamePrefix & RetStr & CoachFileNamePostfix
End Sub


' Get the full path for the directory for a specific coach's data
' Returns Null if couldn't get the directory full path or
' Returns the string with the directory full path in it if worked
Private Sub GetCoachDirFullPath(SrcCoach As Coach) As String
	If (SrcCoach == Null) Then
		' no coach, cant get the path
		Return Null
	End If
	Return GetCoachDirFullPathForId(SrcCoach.GetCoachId)
End Sub

Private Sub GetCoachDirFullPathForId (InId As String) As String
	Dim RetStr As String = GetCoachDirNameForId(InId)
	
	If (ImpStr.StrNullOrEmpty(RetStr)) Then
		Return Null
	End If
	Return DmBaseDirFullPath & "/" & RetStr
End Sub


Private Sub CoachDirExistsForId(InCoachId As String) As Boolean
	Dim RetVal As Boolean = True
	Dim DirName As String = GetCoachDirNameForId(InCoachId)
	
	If (ImpStr.StrNullOrEmpty(DirName)) Then
		RetVal = False
	Else If (Not (File.Exists(DmBaseDirFullPath, DirName))) Then
		RetVal = False
	Else If (Not(File.IsDirectory(DmBaseDirFullPath, DirName))) Then
		RetVal = False
	End If
	Return RetVal
	
End Sub


' Determine if the directory for passed coach exists.
' If passed coach is null return false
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
		ImpLog.LogError("CreateCoach was passed a Null or uninitialized Coach")
		Return False
	End If
	
	' Do a check to make sure there isn't a rogue coach id set by caller.
	If ((Not(CoachToStore.GetCoachId() == AppConsts.COACH_SINGLE_ID)) And (Not(CreateNewId))) Then
		ImpLog.LogError("CreateCoach attempt to create coach with wrong ID")
		Return False
	End If
	
	If (CreateNewId) Then
		' we only have one id for coaches so just use it.
		' If we wanted to allow multiple coaches then we'd need to find an available coach id here
		CoachToStore.SetCoachId(AppConsts.COACH_SINGLE_ID)
	End If

	Dim ThisCoachDir As String = GetCoachDirName(CoachToStore)
	
	If (ImpStr.StrNullOrEmpty(ThisCoachDir)) Then
		' bad coach dir
		Return False
	End If
		
	If (CoachDirExists(CoachToStore)) Then
		' Coach dir exists.  If overwrite flag set then delete it and create new one
		If (Not (Overwrite)) Then
			' Not overwriting, the coach directory exists already.
			' check if the Coach data file exists too
			Dim TheId As String = CoachToStore.GetCoachId
			Dim Path As String = GetCoachDirFullPathForId(TheId)
			Dim FileName As String = GetCoachFileNameForId(TheId)
			If (File.Exists(Path, FileName)) Then
				' Coach data file does exist, return true
				Return True
			End If
		End If
	Else
		' Directory doesn't exist so try to create it
		File.MakeDir(DmBaseDirFullPath, ThisCoachDir)
		If (Not(File.Exists(DmBaseDirFullPath, ThisCoachDir))) Then
			ImpLog.LogError("Could not create dir: " & ThisCoachDir)
			Return False
		End If
		If (Not(File.IsDirectory(DmBaseDirFullPath, ThisCoachDir))) Then
			ImpLog.LogError("Did not properly create directory: " & ThisCoachDir)
			Return False
		End If
	End If
	
	' now there is a coach diretory it may or may not have a coach file in it.  If there
	' is a coach file in it then we know overwrite is true so just overwrite the file

	Dim FileName As String = GetCoachFileNameForId(CoachToStore.GetCoachId)
	If (ImpStr.StrNullOrEmpty(FileName)) Then
		ImpLog.LogError("CreateCoach passed a coach with bad CoachId")
		Return False
	End If
	
	Dim Serializer As B4XSerializator
	Dim ByteArr() As Byte = Serializer.ConvertObjectToBytes(CoachToStore.GetCoachData)
	Dim OutStream As OutputStream = File.OpenOutput(GetCoachDirFullPath(CoachToStore), FileName, False)
	OutStream.WriteBytes(ByteArr, 0, ByteArr.Length)
	OutStream.Close

	Return True
End Sub

' Determine if Coach with passed ID Exists in Data Store
Public Sub CoachExistsForId(CoachId As String) As Boolean

	' first make sure the base directory exists for the coach
	If (Not(CoachDirExistsForId(AppConsts.COACH_SINGLE_ID))) Then
		Return False
	End If
	
	' Now make sure a valid coach file exists in the coach dir
	Dim Path As String = GetCoachDirFullPathForId(CoachId)
	Dim FileName As String = GetCoachFileNameForId(CoachId)
	If (File.Exists(Path, FileName)) Then
		' Coach data file does exist, return true
		Return True
	End If
	
	Return True
End Sub

' update coach in persistent storage based on the CoachId in object
' if no such id exists in persistent storage then return false
Public Sub CoachUpdate(CoachToUpdate As Coach) As Boolean
	If Not((CoachToUpdate.GetCoachId == AppConsts.COACH_SINGLE_ID)) Then
		Return False
	End If
	
	Return CoachCreate(CoachToUpdate, True, False)
End Sub

' Get an instance of Coach with specified ID from persistent storage
' if no coach with passed Id exists then return Null
Public Sub CoachGetForId(CoachId As String) As Coach
	If Not((CoachId == AppConsts.COACH_SINGLE_ID)) Then
		Return Null
	End If
	
	If (Not(CoachDirExistsForId(CoachId))) Then
		' The coach directory doesn't exist so no coach file can exists in it.
		Return Null
	End If
	
	
	If (Not(File.Exists(GetCoachDirFullPathForId(CoachId), GetCoachFileNameForId(CoachId)))) Then
		' no coach's file to read from in the coach directory for this coach.
		Return Null
	End If
	
	'At this point we know there is a coach dir and coach file to read from. 
	
	Dim Serializer As B4XSerializator
	Dim InStream As InputStream = File.OpenInput(GetCoachDirFullPathForId(CoachId), GetCoachFileNameForId(CoachId))
	Dim ByteArr() As Byte = Bit.InputStreamToBytes(InStream)
	Dim Data As CoachData = Serializer.ConvertBytesToObject(ByteArr)
	Dim TheCoach As Coach
	TheCoach.Initialize
	TheCoach.AssignCoachDataFrom(Data)
	Return TheCoach

End Sub