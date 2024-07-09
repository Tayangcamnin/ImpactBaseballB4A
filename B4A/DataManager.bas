B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=12.8
@EndOfDesignText@
' A class to manage data for the app.  
' Don't create a class instance of this, use the GetDataManager in the DataFactory code module

Sub Class_Globals
	Public Const COACH_SINGLE_ID As String = "C-1"
	Private SingleCoach As Coach
End Sub

'Initializes the object. You can add parameters to this method if needed.
Public Sub Initialize
	
End Sub

Public Sub GetCoach(CoachId As String) As Coach
	If Not((CoachId == COACH_SINGLE_ID)) Then
		Return Null
	End If
	
	If (Not(SingleCoach.IsInitialized)) Then
		SingleCoach.Initialize(COACH_SINGLE_ID, "", "", "", "", "", "")
		' NPS TODO here is where we can fetch a coach from the DB or filesystem by ID
		SingleCoach.SetFirstName("Neal")
		'SingleCoach.SetNickName("Nealster")
		SingleCoach.SetLastName("Smith")
	End If
	
	Return SingleCoach
	 
End Sub