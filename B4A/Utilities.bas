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

End Sub

' call one time before calling other functions in here
Public Sub Initialize
	Dim DataMgr As DataManager = DataFactory.GetDataManager()
	CurCoach.Initialize(DataMgr.COACH_SINGLE_ID, "", "", "", "", "", "")
	If (LoadCurrentCoach == False) Then
		ImpLog.LogWarn("Could not load current coach")
	End If
	
End Sub


Public Sub StrNoNull(InStr As String) As String
	If (InStr == Null) Then
		Return ""
	Else
		Return InStr
	End If
End Sub

Public Sub StrNullOrEmpty (InStr As String) As Boolean
	If ((InStr == Null) Or (InStr.Length == 0)) Then
		Return True
	End If
	Return False
End Sub

' get the current coach from persistent storage.  If there is not a persistent
' coach then this method will not change CurCoach
Public Sub LoadCurrentCoach() As Boolean
	Dim DataMgr As DataManager = DataFactory.GetDataManager()
	Dim TempCoach As Coach
	TempCoach.Initialize(DataMgr.COACH_SINGLE_ID, "", "", "", "", "", "")

	TempCoach = DataFactory.GetDataManager().GetCoach(DataFactory.GetDataManager().COACH_SINGLE_ID)
	If (TempCoach == Null) Then
		ImpLog.LogError("No Current Coach found")
		Return False
	Else
		CurCoach.CopyFrom(TempCoach)
	End If
	Return True
End Sub

' Get the current coach.  This Does not read from persistent storage
' it just gets the current in memory coach which will never be null after initialize 
' has been called
Public Sub GetCurrentCoach() As Coach
	Return CurCoach
End Sub

' Store the current coach into persistent storage. 
' If there is already a persistent coach with the CoachId in
' CurCoach then it is updated.  if there is not currently a 
' persisted Coach with that ID then it will be created.
' 
' Return True If saved the current coach Or False If there
' was an error saving the coach to persistent storage. 
Public Sub StoreCurrentCoach() As Boolean
	Dim RetVal As Boolean = False
	Dim DataMgr As DataManager = DataFactory.GetDataManager()
	RetVal = DataMgr.UpdateCoach(CurCoach)
	If (RetVal == False) Then
		RetVal = DataMgr.CreateCoach(CurCoach, True, True)
	End If
	
	Return RetVal
End Sub



