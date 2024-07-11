B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=12.8
@EndOfDesignText@
'Code module ImpLog ((Core)Impact Logger)

'Subs in this code module will be accessible from all modules.
Sub Process_Globals
	'These global variables will be declared once when the application starts.
	'These variables can be accessed from all modules.

	' Logging levels and a current log level.
	Public const LOG_LEVEL_NONE As Int = 5
	Public Const LOG_LEVEL_FATAL As Int = 4
	Public const LOG_LEVEL_ERROR As Int = 3
	Public const LOG_LEVEL_WARN As Int = 2
	Public const LOG_LEVEL_INFO As Int = 1
	
	' the current logging level for the app.  We only log messages that
	' are >=  than the current logging level
	Private CurLogLevel As Int = LOG_LEVEL_INFO


End Sub

' Call once in app before calling any other methods
Public Sub InitImpLog
	' any initialization can be done here 
	
	LogInfo("ImpLog module initialized")
End Sub

' Set the global logging level for the app
' NewLevel should be one of the LOG_LEVEL_xxx constants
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
	If (Level == LOG_LEVEL_FATAL) Then
		MsgToLog.Append("FATAL ERROR - ")
	Else If (Level == LOG_LEVEL_ERROR) Then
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


' Convenience Subs below here

Public Sub LogFatal(Msg As String)
	LogMsg(Msg, LOG_LEVEL_FATAL)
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


