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
End Sub

'Initializes the object. You can add parameters to this method if needed.
Public Sub Initialize
	Utilities.LogInfo("DataManager.Initialized called ")
End Sub

' Creates new coach to the persistent storage using the CoachId in the object as its ID
' if it already exists (based on CoachId in CoachToStore) then it will return False
' If any other error occurs it will return False
' if it stores successfully then it will return True
Public Sub CreateCoach(CoachToStore As Coach) As Boolean
	If (CoachToStore == Null) Then
		Utilities.LogError("Utilities,CreateCoach Passed Null Coach")
		Return False
	End If
	If (Not(CoachToStore.GetCoachId() == COACH_SINGLE_ID)) Then
		Utilities.LogError("Utilities,CreateCoach attempt to create coach with wrong ID")
		Return False
	End If
	
	' NPS TODO Write to persistent storage instead of using single coach
	SingleCoach.CopyFrom(CoachToStore)
	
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
		'SingleCoach.Initialize(COACH_SINGLE_ID, "Neal", "Smith", "Nealster", "abc@def.com", "(555)123-4567", "OB-00001-1")
		SingleCoach.Initialize(COACH_SINGLE_ID, "", "", "", "", "", "OB-00001-1")

		' NPS TODO here is where we can fetch a coach from the DB or filesystem by ID 
		' instead of just initializing single coach and copying those values 
		
	End If
	
	Dim RetCoach As Coach
	RetCoach.Initialize(COACH_SINGLE_ID, "", "", "", "", "", "")
	RetCoach.CopyFrom(SingleCoach)
	Return RetCoach
	 
End Sub