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

	' Logging levels and a current log level.  The lower the number the more stuff gets logged
	Public Const LOG_LEVEL_HIGHEST As Int = 7					' If we set to LOG_LEVEL_ALWAYS it may not get set prior to Starter.Service_Create
	Public Const LOG_LEVEL_ALWAYS As Int = 7 					' No way to turn off this level of logging. It should only be used for debugging really
	Public const LOG_LEVEL_NONE As Int = 5						' Log nothing (except the ALWAYS loggin)
	Public Const LOG_LEVEL_FATAL As Int = 5						' Log only Fatal errors
	Public const LOG_LEVEL_ERROR As Int = 4						' Log all errors
	Public const LOG_LEVEL_WARN As Int = 3						' Log all warnings
	Public const LOG_LEVEL_INFO As Int = 2						' Log all info messages
	Public const LOG_LEVEL_VERBOSE As Int = 1						' Log all info messages
	Public Const LOG_LEVEL_LOWEST As Int = 1					' If we set to LOG_LEVEL_INFO it may not get set prior to Starter.Service_Create
	
	' the current logging level for the app.  We only log messages that
	' are >=  than the current logging level
	Private CurLogLevel As Int = LOG_LEVEL_INFO

	' Logging categories that can be enabled or disabled individually
	Public Const LOG_CAT_FIRST As Int = 0
	Public Const LOG_CAT_GENERAL As Int     = LOG_CAT_FIRST + 0
	Public Const LOG_CAT_DEBUG As Int       = LOG_CAT_FIRST + 1
	Public Const LOG_CAT_BLE_CORE As Int    = LOG_CAT_FIRST + 2
	Public Const LOG_CAT_BLE_B4XMAIN As Int = LOG_CAT_FIRST + 3
	Public Const LOG_CAT_BLE_PAIRING As Int = LOG_CAT_FIRST + 4
	Public Const LOG_CAT_BLE_TESTING As Int = LOG_CAT_FIRST + 5
	Public Const LOG_CAT_BLE_RECORD As Int  = LOG_CAT_FIRST + 6
	Public Const LOG_CAT_LAST As Int        = LOG_CAT_BLE_RECORD
	
	Private Const LOG_CAT_BLE_FIRST As Int = LOG_CAT_BLE_CORE
	Private Const LOG_CAT_BLE_LAST As Int = LOG_CAT_BLE_RECORD
	
	Public Const LOG_CAT_NAMES() As String = Array As String("GEN", "DBG", "BLE-CORE", "BLE-MAIN", "BLE-PAIR", "BLE-TEST", "BLE_REC")
	
	Private CurCatLogMap As Map
	
	Private LOG_COLOR_ALWAYS As Int = Colors.ARGB(255, 83, 182, 83)
	Private LOG_COLOR_FATAL As Int = Colors.ARGB(255, 255, 0, 0)
	Private LOG_COLOR_ERROR As Int = Colors.ARGB(255, 198, 0, 0)
	Private LOG_COLOR_WARN As Int = Colors.ARGB(255, 189, 123, 0)
	Private LOG_COLOR_VERBOSE As Int = Colors.ARGB(255, 219, 219, 219)
	Private LOG_COLOR_INFO As Int = Colors.ARGB(255, 82, 82, 82)

End Sub


' Call once in app before calling any other methods
Public Sub InitImpLog
	' any initialization can be done here 
	CurCatLogMap.Initialize
	Dim LogCat As Int
	For LogCat = LOG_CAT_FIRST To LOG_CAT_LAST
		CurCatLogMap.Put(LogCat, True)
	Next
	LogInfo("ImpLog module initialized")
End Sub


Public Sub EnableCategory(CatToEnable As Int)
	CurCatLogMap.Put(CatToEnable, True)
End Sub


Public Sub DisableCategory(CatToDisable As Int)
	CurCatLogMap.Put(CatToDisable, False)
End Sub


Public Sub DisableAllCategories
	Dim OneCat As Int
	For OneCat = LOG_CAT_FIRST To LOG_CAT_LAST
		DisableCategory(OneCat)
	Next
End Sub


Public Sub EnableAllCategories
	Dim OneCat As Int
	For OneCat = LOG_CAT_FIRST To LOG_CAT_LAST
		EnableCategory(OneCat)
	Next
End Sub


Public Sub DisableBleCategories
	Dim OneCat As Int
	For OneCat = LOG_CAT_BLE_FIRST To LOG_CAT_BLE_LAST
		DisableCategory(OneCat)
	Next
End Sub


Private Sub CategoryIsEnabled(CatToCheck As Int) As Boolean
	If (Not(CurCatLogMap.ContainsKey(CatToCheck))) Then
		Return False		
	End If
	Return CurCatLogMap.Get(CatToCheck).As(Boolean)
End Sub

' Set the global logging level for the app
' NewLevel should be one of the LOG_LEVEL_xxx constants
Public Sub SetLogLevel(NewLevel As Int)
	If (NewLevel > LOG_LEVEL_HIGHEST) Then
		Log("WARN - Invalid Log Level passed, too high")
		CurLogLevel = LOG_LEVEL_NONE
	Else If (NewLevel < LOG_LEVEL_LOWEST) Then
		Log("WARN - Invalid Log Level passed, too low")
		CurLogLevel = LOG_LEVEL_INFO
	Else
		CurLogLevel = NewLevel
	End If
End Sub

' Log a message depending on its log level
' Msg can be any string to log
' Level should be one of the LOG_LEVEL_XXX consts
Public Sub LogMsg (Msg As String, Level As Int, Cat As Int)
	If (Level < CurLogLevel) Then
		' the passed level is to low so don't log this
		Return
	End If
	
	If (Not(CategoryIsEnabled(Cat))) Then
		Return
	End If
	
	Dim MsgToLog As StringBuilder
	MsgToLog.Initialize
	
	Dim UseColor As Int = Colors.Black
	
	' Prepend a log level to the message
	If (Level == LOG_LEVEL_ALWAYS) Then
		MsgToLog.Append("ALWAYS - " & LOG_CAT_NAMES(Cat) & " - ")
		UseColor = LOG_COLOR_ALWAYS
	Else If (Level == LOG_LEVEL_FATAL) Then
		UseColor = LOG_COLOR_FATAL
		MsgToLog.Append("FATAL ERROR - " & LOG_CAT_NAMES(Cat) & " - ")
	Else If (Level == LOG_LEVEL_ERROR) Then
		MsgToLog.Append("ERROR - " & LOG_CAT_NAMES(Cat) & " - ")
		UseColor = LOG_COLOR_ERROR
	Else If (Level == LOG_LEVEL_WARN) Then
		MsgToLog.Append("WARNING - " & LOG_CAT_NAMES(Cat) & " - ")
		UseColor = LOG_COLOR_WARN
	Else If (Level == LOG_LEVEL_INFO) Then
		MsgToLog.Append("INFO - " & LOG_CAT_NAMES(Cat) & " - ")
		UseColor = LOG_COLOR_INFO
	Else If (Level == LOG_LEVEL_VERBOSE) Then
		MsgToLog.Append("VERBOSE - " & LOG_CAT_NAMES(Cat) & " - ")
		UseColor = LOG_COLOR_VERBOSE
	End If
	
	' append the actual message
	MsgToLog.Append(Msg)
	
	'Log the message
	LogColor(MsgToLog, UseColor)


End Sub


' Convenience Subs below here

Public Sub LogFatal(Msg As String)
	LogMsg(Msg, LOG_LEVEL_FATAL, LOG_CAT_GENERAL)
End Sub


Public Sub LogError(Msg As String)
	LogMsg(Msg, LOG_LEVEL_ERROR, LOG_CAT_GENERAL)
End Sub

Public Sub LogWarn(Msg As String)
	LogMsg(Msg, LOG_LEVEL_WARN, LOG_CAT_GENERAL)
End Sub

Public Sub LogInfo(Msg As String)
	LogMsg(Msg, LOG_LEVEL_INFO, LOG_CAT_GENERAL)
End Sub

Public Sub LogVerbose(Msg As String)
	LogMsg(Msg, LOG_LEVEL_VERBOSE, LOG_CAT_GENERAL)
End Sub

Public Sub LogDebug(Msg As String)
	LogMsg(Msg, LOG_LEVEL_ALWAYS, LOG_CAT_DEBUG)
End Sub


Public Sub LogCatError(Msg As String, Cat As Int)
	LogMsg(Msg, LOG_LEVEL_ERROR, Cat)
End Sub

Public Sub LogCatWarn(Msg As String, Cat As Int)
	LogMsg(Msg, LOG_LEVEL_WARN, Cat)
End Sub

Public Sub LogCatInfo(Msg As String, Cat As Int)
	LogMsg(Msg, LOG_LEVEL_INFO, Cat)
End Sub

Public Sub LogCatVerbose(Msg As String, Cat As Int)
	LogMsg(Msg, LOG_LEVEL_VERBOSE, Cat)
End Sub
