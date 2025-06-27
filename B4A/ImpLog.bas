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

	' invalid log level
	Public Const LOG_LEVEL_INVALID As Int = -1

	' Logging levels and a current log level.  The lower the number the more stuff gets logged
	Public Const LOG_LEVEL_HIGHEST As Int = 6					' If we set to LOG_LEVEL_CRITICAL it may not get set prior to Starter.Service_Create
	Public Const LOG_LEVEL_CRITICAL As Int = 6 					' No way to turn off this level of logging. It should only be used for debugging really
	'Public const LOG_LEVEL_NONE As Int = 5						' Log nothing (except the ALWAYS loggin)
	Public Const LOG_LEVEL_FATAL As Int = 5						' Log only Fatal errors
	Public const LOG_LEVEL_ERROR As Int = 4						' Log all errors
	Public const LOG_LEVEL_WARN As Int = 3						' Log all warnings
	Public const LOG_LEVEL_INFO As Int = 2						' Log all info messages
	Public const LOG_LEVEL_VERBOSE As Int = 1						' Log all info messages
	Public Const LOG_LEVEL_LOWEST As Int = 1					' If we set to LOG_LEVEL_INFO it may not get set prior to Starter.Service_Create
	
	' the current logging level for the app.  We only log messages that
	' are >=  than the current logging level
	Private CurLogLevel As Int = LOG_LEVEL_ERROR

	' Logging categories that can be enabled or disabled individually
	' To add a new category:
	'   - create the const for it here
	'   - increment LOG_CAT_LAST to the last category
	'   - Add a name for the category in LOG_CAT_NAMES array
	' 
	Public Const LOG_CAT_FIRST As Int = 0
	Public Const LOG_CAT_GENERAL As Int     	= LOG_CAT_FIRST + 0
	Public Const LOG_CAT_DEBUG As Int       	= LOG_CAT_FIRST + 1
	Public Const LOG_CAT_BLE_CORE As Int    	= LOG_CAT_FIRST + 2
	Public Const LOG_CAT_BLE_B4XMAIN As Int 	= LOG_CAT_FIRST + 3
	Public Const LOG_CAT_BLE_PAIRING As Int 	= LOG_CAT_FIRST + 4
	Public Const LOG_CAT_BLE_TESTING As Int 	= LOG_CAT_FIRST + 5
	Public Const LOG_CAT_BLE_RECORD As Int  	= LOG_CAT_FIRST + 6
	Public Const LOG_CAT_PAGE_NAVIGATION As Int = LOG_CAT_FIRST + 7
	Public Const LOG_CAT_DATA_MGR As Int        = LOG_CAT_FIRST + 8
	Public Const LOG_CAT_UTIL As Int			= LOG_CAT_FIRST + 9
	Public Const LOG_CAT_LAST As Int        	= LOG_CAT_UTIL
	
	Private Const LOG_CAT_BLE_FIRST As Int = LOG_CAT_BLE_CORE
	Private Const LOG_CAT_BLE_LAST As Int = LOG_CAT_BLE_RECORD
	
	Public Const LOG_CAT_NAMES() As String = Array As String("GEN", "DBG", "BLE-CORE", "BLE-MAIN", "BLE-PAIR", "BLE-TEST", "BLE-REC", "PG-NAV", "DATA-MGR", "UTIL")
	Public Const LOG_LEVEL_NAMES() As String = Array As String("Verbose", "Info", "Warning", "Error", "Fatal", "Critical")

	Private CurCatLogMap As Map
	
	Private LogLevelToNameMap As Map ' Maps log level Ints to their string name
	Private NameToLogLevelMap As Map ' Maps Names to log levels
	
	Private LOG_COLOR_ALWAYS As Int = Colors.ARGB(255, 83, 182, 83)
	Private LOG_COLOR_FATAL As Int = Colors.ARGB(255, 255, 0, 0)
	Private LOG_COLOR_ERROR As Int = Colors.ARGB(255, 198, 0, 0)
	Private LOG_COLOR_WARN As Int = Colors.ARGB(255, 189, 123, 0)
	Private LOG_COLOR_VERBOSE As Int = Colors.ARGB(255, 150, 150, 150)
	Private LOG_COLOR_INFO As Int = Colors.ARGB(255, 82, 82, 82)
	
	' Keep a list of strings that have been logged
	Private LogMsgList As List
	Private LogMsgFileName As String 
	Private LogMsgDirPath As String
	Private Const LOG_MSG_LIST_MAX As Int = 50
	
	Private LoggingIsInitialized As Boolean = False
	
	'Number formater with minimum of 2 chars, no commas, and no decimals.
	Private TwoCharFormat As B4XFormatter

End Sub


' Call once in app before calling any other methods
Public Sub InitImpLog

	TwoCharFormat.Initialize
	TwoCharFormat.GetDefaultFormat.MaximumFractions = 0
	TwoCharFormat.GetDefaultFormat.MinimumIntegers = 2
	TwoCharFormat.GetDefaultFormat.GroupingCharacter = ""

	' any initialization can be done here 
	LogMsgFileName = "ImpactBaseballLog.csv"
	LogMsgDirPath = File.DirInternal ' FileHelper.GetTempDirPath
	LogMsgList.Initialize
	'
	File.Delete(LogMsgDirPath, LogMsgFileName)
	If (File.Exists(LogMsgDirPath, LogMsgFileName)) Then
		LogColor("Could not delete log file: " & File.Combine(LogMsgDirPath, LogMsgFileName), LOG_COLOR_ERROR)
	End If
	
	' make sure we have a log file because it is assumed to be there
	LogHeaders
	
	CurCatLogMap.Initialize
	Dim LogCat As Int
	For LogCat = LOG_CAT_FIRST To LOG_CAT_LAST
		CurCatLogMap.Put(LogCat, True)
	Next
	
	NameToLogLevelMap.Initialize
	LogLevelToNameMap.Initialize
	Dim NumLogLevels As Int = LOG_LEVEL_HIGHEST - LOG_LEVEL_LOWEST + 1
	Dim NameIndex As Int
	For NameIndex = 0 To NumLogLevels - 1
		LogLevelToNameMap.Put(LOG_LEVEL_LOWEST + NameIndex, LOG_LEVEL_NAMES(NameIndex))
		NameToLogLevelMap.Put(LOG_LEVEL_NAMES(NameIndex), LOG_LEVEL_LOWEST + NameIndex)
	Next
	
	LoggingIsInitialized = True
	
End Sub

' provides a way for consumers to determine if logging has been initialized.
' Typically its not necessary to check but other module initializers may need 
' to check and not log unless its initialized.
Public Sub ImpLogIsInitialized As Boolean
	Return LoggingIsInitialized
End Sub


' Log Header info to the log file and to the console.  This is 
' done without use of normal logging functions so that it can be called
' before appvars is initialized since normal logging functions check 
' AppVars for the logging settings.
' This subroutine must not make a call to appvars.
Private Sub LogHeaders
	
	' Log header to file
	LogMsgList.Clear
	LogMsgList.Add("LogDate, LogTime, LogLevel, LogCategory, LogMessage")
	File.WriteList(LogMsgDirPath, LogMsgFileName, LogMsgList)
	LogMsgList.Clear

	' Log header to b4a log console
	Log("")
	LogColor("------------------------------------------------------------------------------------------", Colors.Blue)
	LogColor("LogDate, LogTime, LogLevel, LogCategory, LogMessage", Colors.Blue)
End Sub


' Get the directory path to the log file.  
' this is public so that the log file can be exported.
Public Sub GetLogDirPath As String
	Return LogMsgDirPath
End Sub


' Get the log file name.  This is public so that the log file 
' can be exported.
Public Sub GetLogFileName As String
	Return LogMsgFileName
End Sub


Public Sub GetLogFileMime As String
	Return "text/csv"
End Sub

' Enable a particular category to log.
' CatToEnable should be one of the LOG_CAT_XXX consts 
Public Sub EnableCategory(CatToEnable As Int)
	CurCatLogMap.Put(CatToEnable, True)
End Sub


' Disnable a particular category for logging
' CatToDisable should be one of the LOG_CAT_XXX consts 
Public Sub DisableCategory(CatToDisable As Int)
	CurCatLogMap.Put(CatToDisable, False)
End Sub


' Disables all logging categories
Public Sub DisableAllCategories
	Dim OneCat As Int
	For OneCat = LOG_CAT_FIRST To LOG_CAT_LAST
		DisableCategory(OneCat)
	Next
End Sub

' Enables all logging categories.
Public Sub EnableAllCategories
	Dim OneCat As Int
	For OneCat = LOG_CAT_FIRST To LOG_CAT_LAST
		EnableCategory(OneCat)
	Next
End Sub

' Disables all BLE related categories.
Public Sub DisableBleCategories
	Dim OneCat As Int
	For OneCat = LOG_CAT_BLE_FIRST To LOG_CAT_BLE_LAST
		DisableCategory(OneCat)
	Next
End Sub


' Determines if a particular logging category is enabled 
' CatToCheck is the logging category to check. it should be one of the LOG_CAT_XXX consts.
' Returns true if its enabled or false if its disabled.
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
		LogWarn("Invalid Log Level passed, too high: " & NewLevel)
		CurLogLevel = LOG_LEVEL_HIGHEST
	Else If (NewLevel < LOG_LEVEL_LOWEST) Then
		LogWarn("Invalid Log Level passed, too low: " & NewLevel)
		CurLogLevel = LOG_LEVEL_INFO
	Else
		CurLogLevel = NewLevel
	End If
End Sub

' Log a message depending on its log level.  All logging (except the logheaders) goes 
' through this subroutine.  This routine will check to make sure that logging level is appropriate, 
' and logging is enabled, and the logging category is enabled as well as any other checks that need
' to be done prior to logging a message.
' Msg can be any string to log
' Level should be one of the LOG_LEVEL_XXX consts
Public Sub LogMsg (Msg As String, Level As Int, Cat As Int)
	If ((Level < CurLogLevel) Or (Not(AppVars.SettingsGetLogEnabled))) Then
		' the passed level is to low so don't log this
		Return
	End If
	
	If (Not(CategoryIsEnabled(Cat))) Then
		Return
	End If
	
	Dim MsgToLog As StringBuilder
	MsgToLog.Initialize
	Dim NowTicks As Long = DateTime.Now
	'MsgToLog.Append(DateTime.GetYear(NowTicks) & "-" & DateTime.GetMonth(NowTicks) & "-" & DateTime.GetDayOfMonth(NowTicks) & ", " & DateTime.GetHour(NowTicks) & ":" & DateTime.GetMinute(NowTicks) & ":" & DateTime.GetSecond(NowTicks))
	'MsgToLog.Append(NumberFormat(DateTime.GetYear(NowTicks), 2, 0) & "-" & NumberFormat(DateTime.GetMonth(NowTicks), 2, 0) & "-" & NumberFormat(DateTime.GetDayOfMonth(NowTicks), 2, 0) & ", " & NumberFormat(DateTime.GetHour(NowTicks), 2, 0) & ":" & NumberFormat(DateTime.GetMinute(NowTicks), 2, 0) & ":" & NumberFormat(DateTime.GetSecond(NowTicks), 2, 0))
	MsgToLog.Append(TwoCharFormat.Format(DateTime.GetYear(NowTicks)) & "-" & TwoCharFormat.Format(DateTime.GetMonth(NowTicks)) & "-" & TwoCharFormat.Format(DateTime.GetDayOfMonth(NowTicks)) & ", " & TwoCharFormat.Format(DateTime.GetHour(NowTicks)) & ":" & TwoCharFormat.Format(DateTime.GetMinute(NowTicks)) & ":" & TwoCharFormat.Format(DateTime.GetSecond(NowTicks)))

	MsgToLog.Append(", ")
	Dim UseColor As Int = Colors.Black
	
	' Prepend a log level to the message
	If (Level == LOG_LEVEL_CRITICAL) Then
		MsgToLog.Append("CRITICAL, " & LOG_CAT_NAMES(Cat) & ", ")
		UseColor = LOG_COLOR_ALWAYS
	Else If (Level == LOG_LEVEL_FATAL) Then
		UseColor = LOG_COLOR_FATAL
		MsgToLog.Append("FATAL ERROR, " & LOG_CAT_NAMES(Cat) & ", ")
	Else If (Level == LOG_LEVEL_ERROR) Then
		MsgToLog.Append("ERROR, " & LOG_CAT_NAMES(Cat) & ", ")
		UseColor = LOG_COLOR_ERROR
	Else If (Level == LOG_LEVEL_WARN) Then
		MsgToLog.Append("WARNING, " & LOG_CAT_NAMES(Cat) & ", ")
		UseColor = LOG_COLOR_WARN
	Else If (Level == LOG_LEVEL_INFO) Then
		MsgToLog.Append("INFO, " & LOG_CAT_NAMES(Cat) & ", ")
		UseColor = LOG_COLOR_INFO
	Else If (Level == LOG_LEVEL_VERBOSE) Then
		MsgToLog.Append("VERBOSE, " & LOG_CAT_NAMES(Cat) & ", ")
		UseColor = LOG_COLOR_VERBOSE
	End If
	
	' append the actual message to the complete message to log
	MsgToLog.Append(QUOTE & Msg.Replace(",", "-") & QUOTE)
	
	'Log the complete message to file or log console
	If (AppVars.SettingsGetLogToFile) Then
		LogMsgList.Add(MsgToLog)
		If (LogMsgList.Size > LOG_MSG_LIST_MAX) Then
			FlushLogFile
		End If
	Else
		LogColor(MsgToLog, UseColor)
	End If
	
End Sub

' If logging to a file there could be messages not yet in the file, this 
' routine will flush those messages to the file.
Public Sub FlushLogFile
	AppendToLogFile(LogMsgList)
	LogMsgList.Clear
End Sub


' Appends a list of strings to the log file.  Note this subroutine doesn't 
' verify that logging is enabled or that logging to file is enabled, it just
' does it.  The caller can check those conditions if needed
' LogAppendList is the list of strings to append to the log file.
Private Sub AppendToLogFile(LogAppendList As List)
	Dim LogOutStream As OutputStream = File.OpenOutput(LogMsgDirPath, LogMsgFileName, True)
	Dim LogTextWriter As TextWriter
	LogTextWriter.Initialize(LogOutStream)
	LogTextWriter.WriteList(LogAppendList)
	LogTextWriter.Close
End Sub


' Returns the name for a log level if there is one
' Returns empty string if the level passed doesn't map to a name
Public Sub GetNameForLogLevel(Level As Int) As String
	If (Not(LogLevelToNameMap.ContainsKey(Level))) Then
		Return ""
	End If
	
	Return LogLevelToNameMap.Get(Level)
End Sub

' Returns the name string for the current logging level
Public Sub GetNameForCurrentLogLevel As String
	Return GetNameForLogLevel(CurLogLevel)
End Sub


' Returns the current logging level
Public Sub GetCurrentLogLevel As Int
	Return CurLogLevel
End Sub


' Return the log level for a log level name string if there is one
' Return LOG_LEVEL_INVALID if Name does not map to a log level
Public Sub GetLogLevelForName(Name As String) As Int
	If (Not(NameToLogLevelMap.ContainsKey(Name))) Then
		Return LOG_LEVEL_INVALID
	End If
	
	Return NameToLogLevelMap.Get(Name)
End Sub

' Sets the current log level by name.
' Returns true if worked or false if didn't (invalide name)
Public Sub SetLogLevelByName(Name As String) As Boolean
	If (Not(NameToLogLevelMap.ContainsKey(Name))) Then
		Return False
	End If
		
	SetLogLevel(NameToLogLevelMap.Get(Name))
	Return True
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
	LogMsg(Msg, LOG_LEVEL_CRITICAL, LOG_CAT_DEBUG)
End Sub


Public Sub LogAlways(Msg As String)
	LogMsg(Msg, LOG_LEVEL_CRITICAL, LOG_CAT_GENERAL)
End Sub


Public Sub LogCatFatal(Msg As String, Cat As Int)
	LogMsg(Msg, LOG_LEVEL_FATAL, Cat)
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


Public Sub LogPageAppear(PageId As String)
	LogMsg("Page: " & PageId & " Appeared", LOG_LEVEL_INFO, LOG_CAT_PAGE_NAVIGATION)
End Sub

Public Sub LogPageDisappear(PageId As String)
	LogMsg("Page: " & PageId & " Disappeared", LOG_LEVEL_INFO, LOG_CAT_PAGE_NAVIGATION)
End Sub


' Log an entire map.  Each map Key and Value appears on a single line by converting key and values to strings
Public Sub LogMap(TheMap As Map, Level As Int) 
	For Each OneKey As Object In TheMap.Keys
		Dim Val As Object = TheMap.Get(OneKey)
		LogMsg("   " & OneKey & " -> " & Val, Level, LOG_CAT_GENERAL)
	Next
End Sub

' Log an entire set of values, each value will appear on a line by itself converted to a string.
Public Sub LogSet(TheSet As B4XSet, Level As Int) 
	Dim TheList As List = TheSet.AsList
	For Each OneItem As Object In TheList
		LogMsg("   " & OneItem, Level, LOG_CAT_GENERAL)
	Next
End Sub



