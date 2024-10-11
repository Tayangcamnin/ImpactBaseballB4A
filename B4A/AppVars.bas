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

	' a scale factor to multiply any dimension to get the proportional width dimension for the current screen size
	Private WidthFactorPages As Double
	
	' a scale factor to multiply any dimension to get the proportional height dimension for the current screen size
	Private HeightFactorPages As Double
	
	' the smaller of Hight and width factors
	Private MinFactorPages As Double
	
	' Map of settings.  Keys are strings from the KEY_XXX consts and values are objects (Strings, Ints, Booleans)
	' or anything that can be written to and then read from text file via File.ReadMap and File.WriteMap
	Private SettingsMap As Map
	Private SettingsDefaultMap As Map
	
	Private SETTINGS_PARENT_DIR_PATH As String  ' The parent of the settings directory
	Private SETTINGS_DIR_NAME As String			' The directory name within parent dir into which all settings go
	Private SETTINGS_DIR_PATH As String			' The full path to setting directory into which a setting file goes
	Private Const SETTINGS_FILE_NAME As String = "ImpactBaseballSettings.txt"	' name of the setting file
	
	''''''''''''''''''''''' Keys for the SettingsMap and SettingsDefaultMap '''''''''''''''''''''''''''''''''''''
	' To add a new setting just add a new key here and then
	' add a default value for it in SettingsDefaultMapInit Subroutine
	Private Const KEY_DEV_MODE As String = "DevMode"
	Private Const KEY_LOG_LEVEL As String = "LogLevel"
	Private Const KEY_LOG_ENABLED As String = "LogEnabled"
	Private Const KEY_LOG_TO_FILE As String = "LogToFile"
	Private Const KEY_SESSIONS_MAX_PER_ATHLETE As String = "MaxSessionsPerAthlete"
	Private Const KEY_ATHLETES_MAX As String = "MaxAthletes"
	Private Const KEY_SESSION_MAX_SECS As String = "MaxSessionSeconds"
	Private Const KEY_CUR_ATHLETE_ID As String = "CurrentAthleteId"
	Private Const KEY_SESSION_EXPORT_INCLUDE_VIDEO As String = "SessionExportIncludeVideo"
	'Private Const KEY_SESSION_EXPORT_AS_ZIP As String = "SessionExportAsZip"
	Private Const KEY_RECORD_SESSION_SIMULATE_EMG As String = "SessionRecSimEmg"
	Private Const KEY_ALLOW_SKIP_PAIRING As String = "AllowSkipPairing"
	''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
	
End Sub

' Call once from starter
Public Sub InitAppVars
	SETTINGS_DIR_NAME = "Settings"
	SETTINGS_PARENT_DIR_PATH = File.DirInternal
	SETTINGS_DIR_PATH = SETTINGS_PARENT_DIR_PATH & "/" & SETTINGS_DIR_NAME
	SettingsDefaultMapInit
	SettingsCreateDirIfNeeded

	If (File.Exists(SETTINGS_DIR_PATH, SETTINGS_FILE_NAME)) Then
		' the settings file exists so read it into our map
		ImpLog.LogInfo("AppVars, Reading settings file")
		SettingsMap = File.ReadMap(SETTINGS_DIR_PATH, SETTINGS_FILE_NAME)
		SettingsMapAddMissingDefaults
	Else
		' no setting file exists so set everything in map to default values
		ImpLog.LogInfo("AppVars, No Setting file, creating one")
		SettingsMap.Initialize
		SettingsMapToDefaults
		SettingsSave
	End If
	SettingsLog
	
End Sub


' Initialize a map of all the default values for each setting.
Private Sub SettingsDefaultMapInit
	SettingsDefaultMap.Initialize
	SettingsDefaultMap.Put(KEY_DEV_MODE, False)
	SettingsDefaultMap.Put(KEY_LOG_LEVEL, ImpLog.LOG_LEVEL_ERROR)
	SettingsDefaultMap.Put(KEY_LOG_ENABLED, AppConsts.LOG_ENABLED_DEFAULT)
	SettingsDefaultMap.Put(KEY_LOG_TO_FILE, AppConsts.LOG_TO_FILE_DEFAULT)
	SettingsDefaultMap.Put(KEY_SESSIONS_MAX_PER_ATHLETE, AppConsts.SESSIONS_MAX_PER_ATHLETE_DEFAULT)
	SettingsDefaultMap.Put(KEY_ATHLETES_MAX, AppConsts.ATHLETES_MAX_DEFAULT)
	SettingsDefaultMap.Put(KEY_SESSION_MAX_SECS, AppConsts.SESSION_MAX_SECS_DEFAULT)
	SettingsDefaultMap.Put(KEY_CUR_ATHLETE_ID, AppConsts.ATHLETE_INVALID_ID)
	SettingsDefaultMap.Put(KEY_SESSION_EXPORT_INCLUDE_VIDEO, AppConsts.SESSION_EXPORT_INCLUDE_VIDEO_DEFAULT)
	
	'SettingsDefaultMap.Put(KEY_SESSION_EXPORT_AS_ZIP, AppConsts.SESSION_EXPORT_AS_ZIP_DEFAULT)
	
	SettingsDefaultMap.Put(KEY_RECORD_SESSION_SIMULATE_EMG, AppConsts.SESSION_RECORD_SIMULATE_EMG_DEFAULT)
	SettingsDefaultMap.Put(KEY_ALLOW_SKIP_PAIRING, AppConsts.ALLOW_SKIP_PAIRING_DEFAULT)
End Sub

' For any keys that are missing in the SettingsMap the keys are added with default values.
' Existing key/values in the settings map remain with existing values
Private Sub SettingsMapAddMissingDefaults
	For Each OneKey As String In SettingsDefaultMap.Keys
		Dim OneVal As Object = SettingsDefaultMap.Get(OneKey)
		If (Not(SettingsMap.ContainsKey(OneKey))) Then
			SettingsMap.Put(OneKey, OneVal)
		End If
	Next
End Sub


' Sets up the settings map to have all default values
' Removes all items in the settings map and then adds all the keys and their associated default values.
Private Sub SettingsMapToDefaults
	SettingsMap.Clear
	For Each OneKey As String In SettingsDefaultMap.Keys
		Dim OneVal As Object = SettingsDefaultMap.Get(OneKey)
		SettingsMap.Put(OneKey, OneVal)
	Next
End Sub


' Creates the directory into which settings will be saved if it doesn't already exist
Private Sub SettingsCreateDirIfNeeded
	
	If (Not(File.Exists(SETTINGS_PARENT_DIR_PATH, SETTINGS_DIR_NAME))) Then
		' the directory into which our settings file goes doesn't exist, create it.
		ImpLog.LogInfo("AppVars, Creating settings dir")
		File.MakeDir(SETTINGS_PARENT_DIR_PATH, SETTINGS_DIR_NAME)
	End If
	
End Sub

' Save all the current settings to a settings file in the settings directory
Public Sub SettingsSave
	SettingsCreateDirIfNeeded
	ImpLog.LogInfo("AppVars, Saving Settings")
	File.WriteMap(SETTINGS_DIR_PATH, SETTINGS_FILE_NAME, SettingsMap)
	SettingsLog
End Sub


' Forces all settings to their default values.
' This will delete the and replace current settings file
Public Sub SettingsToDefaults
	File.Delete(SETTINGS_DIR_PATH, SETTINGS_FILE_NAME)
	SettingsMapToDefaults
	SettingsSave
End Sub


' Call once from B4XMainPage in the B4XPage_Created subroutine
Public Sub InitAppVarsPages
	WidthFactorPages = 100%x / AppConsts.APP_DESIGNED_WIDTH
	HeightFactorPages = 100%y / AppConsts.APP_DESIGNED_HEIGHT
	MinFactorPages = Min(WidthFactorPages, HeightFactorPages)
End Sub


' Gets and returns the current developer mode setting
Public Sub SettingsGetDevMode As Boolean
	Dim Val As Boolean = SettingsMap.Get(KEY_DEV_MODE)
	Return Val
End Sub

' Sets the Developer mode setting.  It will be persisted in settings file
Public Sub SettingsSetDevMode(NewVal As Boolean)
	ImpLog.LogInfo("AppVars, setting DevMode to: " & NewVal)
	SettingsMap.Put(KEY_DEV_MODE, NewVal)
End Sub


' Gets and returns the current log level setting
Public Sub SettingsGetLogLevel As Int
	Dim Val As Int = SettingsMap.Get(KEY_LOG_LEVEL)
	Return Val
End Sub


' Sets the Log Level etting.  It will be persisted in settings file
Public Sub SettingsSetLogLevel(NewVal As Int)
	ImpLog.LogInfo("AppVars, setting log Level to: " & NewVal)
	SettingsMap.Put(KEY_LOG_LEVEL, NewVal)
End Sub


' Gets and returns the current log level setting
Public Sub SettingsGetLogEnabled As Boolean
	Return SettingsGetBoolean(KEY_LOG_ENABLED)
End Sub


' Sets the Log Level etting.  It will be persisted in settings file
Public Sub SettingsSetLogEnabled(NewVal As Boolean)
	SettingsSetBoolean(KEY_LOG_ENABLED, NewVal)
End Sub

' Gets and returns the current log level setting
Public Sub SettingsGetLogToFile As Boolean
	Return SettingsGetBoolean(KEY_LOG_TO_FILE)
End Sub


' Sets the Log Level etting.  It will be persisted in settings file
Public Sub SettingsSetLogToFile(NewVal As Boolean)
	SettingsSetBoolean(KEY_LOG_TO_FILE, NewVal)
End Sub


' Sets the max number of athletes for the app.  It will be persisted in settings file
Public Sub SettingsSetMaxAthletes(NewVal As Int)
	ImpLog.LogInfo("AppVars, setting MaxAthletes: " & NewVal)
	SettingsMap.Put(KEY_ATHLETES_MAX, NewVal)
End Sub


' Gets and returns the current max sessions per athlete setting
Public Sub SettingsGetMaxAthletes As Int
	Dim Val As Int = SettingsMap.Get(KEY_ATHLETES_MAX)
	Return Val
End Sub



' Gets and returns the current max sessions per athlete setting
Public Sub SettingsGetMaxSessionsPerAthlete As Int
	Dim Val As Int = SettingsMap.Get(KEY_SESSIONS_MAX_PER_ATHLETE)
	Return Val
End Sub

' Sets the max sessions per athlete setting.  It will be persisted in settings file
Public Sub SettingsSetMaxSessionsPerAthlete(NewVal As Int)
	ImpLog.LogInfo("AppVars, setting MaxSessionsPerAthlete to: " & NewVal)
	SettingsMap.Put(KEY_SESSIONS_MAX_PER_ATHLETE, NewVal)
End Sub


' Gets and returns the current max seconds for a session
Public Sub SettingsGetMaxSessionSeconds As Int
	Dim Val As Int = SettingsMap.Get(KEY_SESSION_MAX_SECS)
	Return Val
End Sub

' Sets the max seconds for a session.  It will be persisted in settings file
Public Sub SettingsSetMaxSessionSeconds(NewVal As Int)
	ImpLog.LogInfo("AppVars, setting " & KEY_SESSION_MAX_SECS & " To: " & NewVal)
	SettingsMap.Put(KEY_SESSION_MAX_SECS, NewVal)
End Sub


' Gets and returns the current max seconds for a session
Public Sub SettingsGetCurrentAthleteId As String
	Dim Val As String = SettingsMap.Get(KEY_CUR_ATHLETE_ID)
	Return Val
End Sub


' Sets the max seconds for a session.  It will be persisted in settings file
Public Sub SettingsSetCurrentAthleteId(NewVal As String)
	ImpLog.LogInfo("AppVars, setting " & KEY_CUR_ATHLETE_ID & " To: " & NewVal)
	SettingsMap.Put(KEY_CUR_ATHLETE_ID, NewVal)
End Sub


' Gets and returns setting that specifies if session export should include video files
Public Sub SettingsGetSessionExportIncludeVideo As Boolean
	Dim Val As Boolean = SettingsMap.Get(KEY_SESSION_EXPORT_INCLUDE_VIDEO)
	Return Val
End Sub

' Sets whether or not session export should include video files.
Public Sub SettingsSetSessionExportIncludeVideo(NewVal As Boolean)
	ImpLog.LogInfo("AppVars, setting " & KEY_SESSION_EXPORT_INCLUDE_VIDEO & " To: " & NewVal)
	SettingsMap.Put(KEY_SESSION_EXPORT_INCLUDE_VIDEO, NewVal)
End Sub


' For now forcing export to be single zip so removing the setting so no confusion, may revert 
' back later so keeping the code commented out.

' Gets and returns setting that specifies if session export should be a single zip file or
' multiple separate files.
'Public Sub SettingsGetSessionExportAsZip As Boolean
'	Dim Val As Boolean = SettingsMap.Get(KEY_SESSION_EXPORT_AS_ZIP)
'	Return Val
'End Sub
'
'
'' Sets whether or not session export should be a single zip file or separate files.
'Public Sub SettingsSetSessionExportAsZip(NewVal As Boolean)
'	ImpLog.LogInfo("AppVars, setting " & KEY_SESSION_EXPORT_AS_ZIP & " To: " & NewVal)
'	SettingsMap.Put(KEY_SESSION_EXPORT_AS_ZIP, NewVal)
'End Sub


' Gets and returns setting that specifies if session recording should simulate EMG data
' instead of using the EMG sensors
Public Sub SettingsGetSessionRecordSimulateEmg As Boolean
	Dim Val As Boolean = SettingsMap.Get(KEY_RECORD_SESSION_SIMULATE_EMG)
	Return Val
End Sub


' Sets whether or not session recording should simulate EMG data
' instead of using the EMG sensors
Public Sub SettingsSetSessionRecordSimulateEmg(NewVal As Boolean)
	ImpLog.LogInfo("AppVars, setting " & KEY_RECORD_SESSION_SIMULATE_EMG & " To: " & NewVal)
	SettingsMap.Put(KEY_RECORD_SESSION_SIMULATE_EMG, NewVal)
End Sub


' Gets and returns setting that specifies if session recording should simulate EMG data
' instead of using the EMG sensors
Public Sub SettingsGetAllowSkipPairing As Boolean
	Dim Val As Boolean = SettingsMap.Get(KEY_ALLOW_SKIP_PAIRING)
	Return Val
End Sub


' Sets whether or not session recording should simulate EMG data
' instead of using the EMG sensors
Public Sub SettingsSetAllowSkipPairing(NewVal As Boolean)
	ImpLog.LogInfo("AppVars, setting " & KEY_ALLOW_SKIP_PAIRING & " To: " & NewVal)
	SettingsMap.Put(KEY_ALLOW_SKIP_PAIRING, NewVal)
End Sub


' Set a boolean setting with a settings key and new value
Private Sub SettingsSetBoolean(SettingKey As String, NewVal As Boolean)
	ImpLog.LogInfo("AppVars, setting " & SettingKey & " to " & NewVal)
	SettingsMap.Put(SettingKey, NewVal)
End Sub


' Get a boolean setting for a key
Private Sub SettingsGetBoolean(SettingKey As String) As Boolean
	Dim Val As Boolean = SettingsMap.Get(SettingKey)
	Return Val
End Sub


' Logs the current settings 
Public Sub SettingsLog
	ImpLog.LogInfo("AppVars, Settings:")
	ImpLog.LogInfo("--------------")
	For Each OneKey As String In SettingsMap.Keys
		Dim OneVal As String = SettingsMap.Get(OneKey)
		ImpLog.LogInfo("   " & OneKey & " = " & OneVal)
	Next
	ImpLog.LogInfo("--------------")
End Sub


''''''''''''''''''' Non-settings app vars below here  '''''''''''''''''''''''''

' The width factor for typical pages (Not splash screen)
Public Sub GetWidthFactorPages As Double
	Return WidthFactorPages
End Sub


' The height factor for typical pages (not splash screen)
Public Sub GetHeightFactorPages As Double
	Return HeightFactorPages
End Sub


' The smaller of heightfactorpages and widthfactorpages
Public Sub GetMinFactorPages As Double
	Return MinFactorPages
End Sub