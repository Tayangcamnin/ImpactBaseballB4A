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

	' Current coach should never be null after Initialize has been called
	' if there is no persistent coach then it should filled with empty values 
	' so that it can always be used by the UI without fear..
	Private CurCoach As Coach
	
	Private CurAthlete As Athlete
	Private CurAthleteList As List

End Sub

' call one time before calling other functions in here
Public Sub InitUtilities
	CurCoach.Initialize
	If (CoachLoadCurrentFromDb == False) Then
		ImpLog.LogWarn("Could not load current coach")
	End If
	
	
	CurAthlete.Initialize
	CurAthleteList.Initialize
	AthleteListLoadFromDb
	
	If (CurAthleteList.Size > 0) Then
		CurAthlete.AssignFrom(CurAthleteList.Get(0))
	End If
	
	ImpLog.LogInfo("Utilities module initialized")
End Sub


''' Coach Methods

' Get the current coach.  This Does not read from persistent storage
' it just gets the current in memory coach which will never be null after initialize 
' has been called
'Public Sub GetCurrentCoach() As Coach
'	Return CurCoach
'End Sub

' Copy the current coach to the passed destination coach.  This Does not read from 
' persistent storage it just gets the current in memory object which Should never be 
' null after initialize has been called
Public Sub CoachCurrentCopyTo(Dest As Coach) As Boolean
	If ((Dest == Null) Or (Not(Dest.IsInitialized)) Or (CurCoach == Null)) Then
		Return False
	End If
	Dest.AssignFrom(CurCoach)
	Return True
End Sub

' Copy the passed Source instance to the current coach
' return false if either source or current coach are Null
' return true if copied successfully
Public Sub CoachCurrentAssignFrom(Src As Coach) As Boolean
	If ((Src == Null) Or (Not(Src.IsInitialized)) Or (CurCoach == Null)) Then
		Return False
	Else
		CurCoach.AssignFrom(Src)
	End If
	Return True
End Sub


' Check if there is a current coach in the DB
' Return True if there is one or false if is not one persistent in DB
Public Sub CoachCheckForCurrentInDb As Boolean
	Return DataFactory.GetDataManager().CoachExistsForId(AppConsts.COACH_SINGLE_ID)
End Sub


' Check if there is a current athlete in the DB
' Return True if there is one or false if is not one persistent in DB
Public Sub AthleteCheckForCurrentInDb As Boolean
	Return DataFactory.GetDataManager().AthleteExistsForId(CurAthlete.GetAthleteId)
End Sub


' get the current coach from persistent storage.  If there is not a persistent
' coach then this method will not change CurCoach
Public Sub CoachLoadCurrentFromDb() As Boolean
	Dim DataMgr As DataManager = DataFactory.GetDataManager()
	Dim TempCoach As Coach
	TempCoach.Initialize
	TempCoach = DataMgr.CoachGetForId(AppConsts.COACH_SINGLE_ID)
	If (TempCoach == Null) Then
		ImpLog.LogInfo("LoadCurrentCoachFromDb, No Current Coach found")
		Return False
	Else
		CurCoach.AssignFrom(TempCoach)
	End If
	Return True
End Sub


' Store the current coach into persistent storage. 
' If there is already a persistent coach with the CoachId in
' CurCoach then it is updated.  if there is not currently a 
' persisted Coach with that ID then it will be created.
' Return True If saved the current coach Or False If there
' was an error saving the coach to persistent storage. 
Public Sub CoachStoreCurrentToDb() As Boolean
	Dim RetVal As Boolean = False
	Dim DataMgr As DataManager = DataFactory.GetDataManager()
	If (CurCoach.GetCoachId == AppConsts.COACH_INVALID_ID) Then
		' new coach not in DB yet
		CurCoach.SetCoachId(AppConsts.COACH_SINGLE_ID)
		RetVal = DataMgr.CoachCreate(CurCoach, True, True)
	Else
		' Presumably an existing coach in DB
		RetVal = DataMgr.CoachUpdate(CurCoach)
	End If
	
	Return RetVal
End Sub


''' Athlete methods 

'Private Sub AthleteGetNextId() As String
'	Dim LastIdNum As Int = 0
'	For Each Ath As Athlete In CurAthleteList 
'		Dim TheIdStr As String = Ath.GetAthleteId()
'		If (ImpStr.StrNullOrEmpty(TheIdStr)) Then
'			ImpLog.LogError("AthleteGetNextId, Bad Athlete ID (Null or Empty)")
'			Continue
'		End If
'		If (TheIdStr.Length < 3) Then
'			ImpLog.LogError("AthleteGetNextId, Bad Athlete ID (too short): " & TheIdStr)
'			Continue
'		End If
'		
'		Dim DashIndex As Int = TheIdStr.IndexOf("-")
'		If (DashIndex == -1) Then 
'			ImpLog.LogError("AthleteGetNextId, Bad Athlete ID (no dash): " & TheIdStr)
'			Continue
'		End If
'		If (DashIndex >= TheIdStr.Length) Then
'			ImpLog.LogError("AthleteGetNextId, Bad Athlete ID (dash is last character): " & TheIdStr)
'			Continue
'		End If
'		
'		Dim IdNumStr As String = TheIdStr.SubString(DashIndex+1)
'		ImpLog.LogInfo("AthleteGetNextId, Found the ID number part: " & IdNumStr)
'		
'		Dim IdNumInt As Int = IdNumStr.As(Int)
'		ImpLog.LogInfo("AthleteGetNextId, Converted ID to Int : " & IdNumInt.As(String))
'		If (IdNumInt > LastIdNum) Then
'			LastIdNum = IdNumInt
'		End If
'	Next
'	Dim NextIdNum As Int = LastIdNum + 1
'	Dim RetStr As String = "A-" & NextIdNum.As(String)
'	ImpLog.LogInfo("AthleteGetNextId, returning next Athlete ID: " & RetStr)
'	Return RetStr
'End Sub

' Find an athlete in the list by ID and return pointer to the Athlete
' Return null if none in list matches ID
Private Sub AthleteFindInListById(SearchId As String) As Athlete
	For Each Ath As Athlete In CurAthleteList
		If (Ath.GetAthleteId == SearchId) Then
			Return Ath
		End If
	Next
	Return Null
End Sub



' Copy the current athlete to the passed destination athlete.  This Does not read from 
' persistent storage it just gets the current in memory object which Should never be 
' null after initialize has been called
Public Sub AthleteCurrentCopyTo(Dest As Athlete) As Boolean
	If ((Dest == Null) Or (Not(Dest.IsInitialized)) Or (CurAthlete == Null)) Then
		Return False
	End If
	Dest.AssignFrom(CurAthlete)
	Return True
End Sub

' Copy the passed Source athlete to the current athlete
' return false if either source or current athlete are Null
' return true if copied successfully
Public Sub AthleteCurrentAssignFrom(Src As Athlete) As Boolean
	If ((Src == Null) Or (Not(Src.IsInitialized)) Or (CurAthlete == Null)) Then
		Return False
	Else 
		CurAthlete.AssignFrom(Src)
	End If
	Return True
End Sub

' Set the current athlete so that it is the same as athlete at index passed
' return true if worked or false if didnot work
Public Sub AthleteSetCurrentToIndex(Index As Int) As Boolean
	If (CurAthlete == Null) Then
		Return False
	End If
	
	If ((Index < 0) Or (Index > CurAthleteList.Size -1)) Then
		ImpLog.LogWarn("AthleteSetCurrentToIndex, index was out of range: " & Index.As(String))
		Return False
	End If
	CurAthlete.AssignFrom(CurAthleteList.Get(Index).As(Athlete)) 
	Return True
End Sub

Public Sub AthleteListGetSize() As Int
	Return CurAthleteList.Size
End Sub

Public Sub AthleteListGet() As List
	Return CurAthleteList	
End Sub

' Saves the current athlete to the persistent storage.
' If the current athlete hasn't been given an ID then it will 
' get an ID as a result of this method.
' returns true if works or false if doesn't work
Public Sub AthleteStoreCurrentToDb() As Boolean
	
	' First update the in memory list
	If (CurAthlete.GetAthleteId() == AppConsts.ATHLETE_INVALID_ID) Then
		' No ID for this athlete yet so create one before saving
		'CurAthlete.SetAthleteId(AthleteGetNextId)
		'Dim TempAth As Athlete
		'TempAth.Initialize
		'TempAth.AssignFrom(CurAthlete)
		' The athlete list has been adjusted, now save to persistent storage
		DataFactory.GetDataManager().AthleteCreate(CurAthlete, True, True)
		Dim TempAth As Athlete
		TempAth.Initialize
		TempAth.AssignFrom(CurAthlete)
		CurAthleteList.Add(TempAth)
	Else
		' this Athlete already in DB, so its an update
		' set the athlete in the list with same id with intenral values to match the current athlete.
		Dim TempAthPtr As Athlete = AthleteFindInListById(CurAthlete.GetAthleteId)
		' The athlete list has been adjusted, now save to persistent storage
		TempAthPtr.AssignFrom(CurAthlete)
		DataFactory.GetDataManager().AthleteCreate(CurAthlete, True, False)

	End If

	Return True
	
End Sub

' Loads a list of athletes from the data store
' returns the number of athletes loaded from DB
Public Sub AthleteListLoadFromDb() As Int

	' Get All athletes from the persistent storage into our current athlete list
	DataFactory.GetDataManager().AthleteGetAll(CurAthleteList)
	
	' return the size of the list (the number of athletes that were retrieved)
	Return CurAthleteList.Size
	
End Sub


