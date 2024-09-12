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
	
	Type AppSettings (SettingsVer As Int, DevModeOn As Boolean, LogLevel As Int)
	Private SettingsMap As Map
	
	Private SETTINGS_PARENT_DIR_PATH As String  ' The parent of the settings directory
	Private SETTINGS_DIR_NAME As String			' The directory name within parent dir into which all settings go
	Private SETTINGS_DIR_PATH As String			' The full path to setting directory into which a setting file goes
	Private Const SETTINGS_FILE_NAME As String = "ImpactBaseballSettings.txt"	' name of the setting file
	
	Private KEY_DEV_MODE As String = "DevMode"
	Private KEY_LOG_LEVEL As String = "LogLevel"
	
End Sub

' Call once from starter
Public Sub InitAppVars
	SETTINGS_DIR_NAME = "Settings"
	SETTINGS_PARENT_DIR_PATH = File.DirInternal
	SETTINGS_DIR_PATH = SETTINGS_PARENT_DIR_PATH & "/" & SETTINGS_DIR_NAME
	SettingsCreateDirIfNeeded

	If (File.Exists(SETTINGS_DIR_PATH, SETTINGS_FILE_NAME)) Then
		' the settings file exists so read it into our map
		ImpLog.LogInfo("AppVars, Reading settings file")
		SettingsMap = File.ReadMap(SETTINGS_DIR_PATH, SETTINGS_FILE_NAME)
		
	Else
		' no setting file exists so set everything in map to default values
		ImpLog.LogInfo("AppVars, No Setting file, creating one")
		SettingsMap.Initialize
		SettingsAddDefault
		SettingsSave
	End If
	SettingsLog
	
End Sub

Private Sub SettingsCreateDirIfNeeded
	
	If (Not(File.Exists(SETTINGS_PARENT_DIR_PATH, SETTINGS_DIR_NAME))) Then
		' the directory into which our settings file goes doesn't exist, create it.
		ImpLog.LogInfo("AppVars, Creating settings dir")
		File.MakeDir(SETTINGS_PARENT_DIR_PATH, SETTINGS_DIR_NAME)
	End If
	
End Sub



Private Sub SettingsAddDefault
	SettingsMap.Put(KEY_DEV_MODE, False)
	SettingsMap.Put(KEY_LOG_LEVEL, ImpLog.LOG_LEVEL_ERROR)
End Sub


Public Sub SettingsSave
	SettingsCreateDirIfNeeded
	ImpLog.LogInfo("AppVars, Saving Settings")
	File.WriteMap(SETTINGS_DIR_PATH, SETTINGS_FILE_NAME, SettingsMap)
	SettingsLog
End Sub


' Call once from B4XMainPage in the B4XPage_Created subroutine
Public Sub InitAppVarsPages
	WidthFactorPages = 100%x / AppConsts.APP_DESIGNED_WIDTH
	HeightFactorPages = 100%y / AppConsts.APP_DESIGNED_HEIGHT
	
	MinFactorPages = Min(WidthFactorPages, HeightFactorPages)
End Sub


Public Sub SettingsGetDevMode As Boolean
	Dim Val As Boolean = SettingsMap.Get(KEY_DEV_MODE)
	Return Val
End Sub


Public Sub SettingsSetDevMode(NewVal As Boolean)
	ImpLog.LogInfo("AppVars, setting DevMode to: " & NewVal)
	SettingsMap.Put(KEY_DEV_MODE, NewVal)
End Sub

Public Sub SettingsGetLogLevel As Int
	Dim Val As Int = SettingsMap.Get(KEY_LOG_LEVEL)
	Return Val
End Sub

Public Sub SettingsSetLogLevel(NewVal As Int)
	ImpLog.LogInfo("AppVars, setting log Level to: " & NewVal)
	SettingsMap.Put(KEY_LOG_LEVEL, NewVal)
End Sub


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

Private Sub SettingsLog
	ImpLog.LogInfo("AppVars, Settings:")
	ImpLog.LogInfo("--------------")
	For Each OneKey As String In SettingsMap.Keys
		Dim OneVal As String = SettingsMap.Get(OneKey)
		ImpLog.LogInfo("   " & OneKey & " = " & OneVal)
	Next
	ImpLog.LogInfo("--------------")
End Sub
