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

End Sub

' call one time before calling other functions in here
Public Sub InitUtilities
	CurCoach.Initialize(AppConsts.COACH_SINGLE_ID, "", "", "", "", "", "")
	If (LoadCurrentCoachFromDb == False) Then
		ImpLog.LogWarn("Could not load current coach")
	End If
	
	
	CurAthlete.Initialize()
	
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

' Get the current coach.  This Does not read from persistent storage
' it just gets the current in memory coach which will never be null after initialize 
' has been called
Public Sub GetCurrentAthlete() As Athlete
	Return CurAthlete
End Sub


