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

	' Logging levels and a current log level.  
	Public const LOG_LEVEL_NONE As Int = 4
	Public const LOG_LEVEL_ERROR As Int = 3
	Public const LOG_LEVEL_WARN As Int = 2
	Public const LOG_LEVEL_INFO As Int = 1
	
	' the current logging level for the app.  We only log messages that
	' are >=  than the current logging level
	Private CurLogLevel As Int = LOG_LEVEL_INFO
	Private CurCoach As Coach

End Sub

' call one time before calling other functions in here
Public Sub Initialize
	LoadCurrentCoach
End Sub

Public Sub SetLogLevel(NewLevel As Int)
	If (NewLevel > LOG_LEVEL_NONE) Then
		Log("WARN - Invalid Log Level passed, too high")
		CurLogLevel = LOG_LEVEL_NONE
	Else If (NewLevel < LOG_LEVEL_INFO) Then
		Log("WARN - Invalid Log Level passed, too low")
		CurLogLevel = LOG_LEVEL_INFO
	Else
		CurLogLevel = NewLevel	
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

' get the current coach from persistent storage
Public Sub LoadCurrentCoach() As Boolean
	CurCoach = DataFactory.GetDataManager().GetCoach(DataFactory.GetDataManager().COACH_SINGLE_ID)
	If (CurCoach == Null) Then
		LogError("No Current Coach found")
		Return False
	End If
	Return True
End Sub

' get the current coach.  This Does not read from persistent storage, just gets the current in memory coach
Public Sub GetCurrentCoach() As Coach
	Return CurCoach
End Sub

' store the current coach into persistent storage
Public Sub StoreCurrentCoach() As Boolean
	DataFactory.GetDataManager().UpdateCoach(CurCoach)
End Sub

' Log a message depending on its log level
' Msg can be any string to log
' Level should be one of the LOG_LEVEL_XXX consts
Public Sub LogMsg (Msg As String, Level As Int)
	If (Level < CurLogLevel) Then
		' the passed level is to low so don't log this
		Return
	End If
	
	Dim MsgToLog As StringBuilder
	MsgToLog.Initialize
	
	' Prepend a log level to the message
	If (Level == LOG_LEVEL_ERROR) Then
		MsgToLog.Append("ERROR - ")
	Else If (Level == LOG_LEVEL_WARN) Then
		MsgToLog.Append("WARNING - ")
	Else If (Level == LOG_LEVEL_INFO) Then
		MsgToLog.Append("INFO - ")
	End If
	
	' append the actual message
	MsgToLog.Append(Msg)
	
	
	'Log the message
	Log(MsgToLog.ToString)
End Sub

Public Sub LogError(Msg As String)
	LogMsg(Msg, LOG_LEVEL_ERROR)
End Sub

Public Sub LogWarn(Msg As String)
	LogMsg(Msg, LOG_LEVEL_WARN)
End Sub

Public Sub LogInfo(Msg As String)
	LogMsg(Msg, LOG_LEVEL_INFO)
End Sub




