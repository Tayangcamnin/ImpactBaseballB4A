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
	CurCoach.Initialize(AppConsts.COACH_SINGLE_ID, "", "", "", "", "", "")
	If (LoadCurrentCoachFromDb == False) Then
		ImpLog.LogWarn("Could not load current coach")
	End If
	
	
	CurAthlete.Initialize
	CurAthleteList.Initialize
	LoadCurrentAthleteListFromDb
	
	If (CurAthleteList.Size > 0) Then
		CurAthlete.CopyFrom(CurAthleteList.Get(0))
	End If
	
	ImpLog.LogInfo("Utilities module initialized")
End Sub


''' Coach Methods

' Get the current coach.  This Does not read from persistent storage
' it just gets the current in memory coach which will never be null after initialize 
' has been called
Public Sub GetCurrentCoach() As Coach
	Return CurCoach
End Sub


' Check if there is a current coach in the DB
' Return True if there is one or false if is not one persistent in DB
Public Sub CheckForCurrentCoachInDb As Boolean
	Return DataFactory.GetDataManager().CoachExistsForId(AppConsts.COACH_SINGLE_ID)
End Sub

' get the current coach from persistent storage.  If there is not a persistent
' coach then this method will not change CurCoach
Public Sub LoadCurrentCoachFromDb() As Boolean
	Dim DataMgr As DataManager = DataFactory.GetDataManager()
	Dim TempCoach As Coach
	TempCoach.Initialize(AppConsts.COACH_SINGLE_ID, "", "", "", "", "", "")

	TempCoach = DataMgr.CoachGetForId(AppConsts.COACH_SINGLE_ID)
	If (TempCoach == Null) Then
		ImpLog.LogInfo("LoadCurrentCoachFromDb, No Current Coach found")
		Return False
	Else
		CurCoach.CopyFrom(TempCoach)
	End If
	Return True
End Sub


' Store the current coach into persistent storage. 
' If there is already a persistent coach with the CoachId in
' CurCoach then it is updated.  if there is not currently a 
' persisted Coach with that ID then it will be created.
' Return True If saved the current coach Or False If there
' was an error saving the coach to persistent storage. 
Public Sub StoreCurrentCoachToDb() As Boolean
	Dim RetVal As Boolean = False
	Dim DataMgr As DataManager = DataFactory.GetDataManager()
	RetVal = DataMgr.CoachUpdate(CurCoach)
	If (RetVal == False) Then
		RetVal = DataMgr.CoachCreate(CurCoach, True, True)
	End If
	
	Return RetVal
End Sub


''' Athlete methods 

Private Sub AthleteGetNextId() As String
	
	Dim LastIdNum As Int = 0
	For Each Ath As Athlete In CurAthleteList 
		Dim TheIdStr As String = Ath.GetAthleteId()
		If (ImpStr.StrNullOrEmpty(TheIdStr)) Then
			ImpLog.LogError("AthleteGetNextId, Bad Athlete ID (Null or Empty)")
			Continue
		End If
		If (TheIdStr.Length < 3) Then
			ImpLog.LogError("AthleteGetNextId, Bad Athlete ID (too short): " & TheIdStr)
			Continue
		End If
		
		Dim DashIndex As Int = TheIdStr.IndexOf("-")
		If (DashIndex == -1) Then 
			ImpLog.LogError("AthleteGetNextId, Bad Athlete ID (no dash): " & TheIdStr)
			Continue
		End If
		If (DashIndex >= TheIdStr.Length) Then
			ImpLog.LogError("AthleteGetNextId, Bad Athlete ID (dash is last character): " & TheIdStr)
			Continue
		End If
		
		Dim IdNumStr As String = TheIdStr.SubString(DashIndex+1)
		ImpLog.LogInfo("AthleteGetNextId, Found the ID number part: " & IdNumStr)
		
		Dim IdNumInt As Int = IdNumStr.As(Int)
		ImpLog.LogInfo("AthleteGetNextId, Converted ID to Int : " & IdNumInt.As(String))
		If (IdNumInt > LastIdNum) Then
			LastIdNum = IdNumInt
		End If
	Next
	Dim NextIdNum As Int = LastIdNum + 1
	Dim RetStr As String = "A-" & NextIdNum.As(String)
	ImpLog.LogInfo("AthleteGetNextId, returning next Athlete ID: " & RetStr)
	Return RetStr
End Sub

Private Sub AthleteFindInListById(SearchId As String) As Athlete
	For Each Ath As Athlete In CurAthleteList
		If (Ath.GetAthleteId == SearchId) Then
			Return Ath
		End If
	Next
	Return Null
End Sub

' Get the current coach.  This Does not read from persistent storage
' it just gets the current in memory coach which will never be null after initialize 
' has been called
Public Sub GetCurrentAthlete() As Athlete
	Return CurAthlete
End Sub

Public Sub GetAthleteListSize() As Int
	Return CurAthleteList.Size
End Sub

Public Sub GetCurrentAthleteList() As List
	Return CurAthleteList	
End Sub

Public Sub SaveCurrentAthleteToDb() As Boolean
	
	' First update the in memory list
	If (CurAthlete.GetAthleteId() == AppConsts.ATHLETE_INVALID_ID) Then
		' No ID for this athlete yet so create one before saving
		CurAthlete.SetAthleteId(AthleteGetNextId)
		Dim TempAth As Athlete
		TempAth.Initialize
		TempAth.CopyFrom(CurAthlete)
		CurAthleteList.Add(TempAth)
	Else
		' this Athlete already in DB, so its an update
		Dim TempAth As Athlete = AthleteFindInListById(CurAthlete.GetAthleteId)
		TempAth.CopyFrom(CurAthlete)
	End If
	
	' NPS TODO:
	' The athlete list has been adjusted, now save to persistent storage
	
	Return True
	
End Sub

' Loads a list of athletes from the data store
' returns the number of athletes loaded
Public Sub LoadCurrentAthleteListFromDb() As Int
	Dim AthNeal As Athlete
	AthNeal.Initialize
	AthNeal.SetAthleteId("A-1")
	AthNeal.SetFirstName("Neal")
	AthNeal.SetLastName("Smith")
	AthNeal.SetNickName("Nealster")
	AthNeal.SetRightHanded()
	AthNeal.SetMotionHitting()
	CurAthleteList.Add(AthNeal)

	Dim AthRobert As Athlete
	AthRobert.Initialize
	AthRobert.SetAthleteId("A-2")
	AthRobert.SetFirstName("Robert")
	AthRobert.SetLastName("Cooksey")
	AthRobert.SetNickName("Cooksey")
	AthRobert.SetLeftHanded()
	AthRobert.SetMotionPitching()
	CurAthleteList.Add(AthRobert)
	
	Return CurAthleteList.Size
End Sub


