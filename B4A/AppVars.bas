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
	
	' Login info
	Private LoggedIn As Boolean
	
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
	Private Const KEY_SESSIONS_MAX_PER_ATHLETE As String = "MaxSessionsPerAthlete"   ' Deprecated, now in license Key
	Private Const KEY_ATHLETES_MAX As String = "MaxAthletes"						 ' Deprecated, now in license Key
	Private Const KEY_SESSION_MAX_SECS As String = "MaxSessionSeconds"
	Private Const KEY_CUR_ATHLETE_ID As String = "CurrentAthleteId"
	Private Const KEY_SESSION_EXPORT_INCLUDE_VIDEO As String = "SessionExportIncludeVideo"
	'Private Const KEY_SESSION_EXPORT_AS_ZIP As String = "SessionExportAsZip"
	Private Const KEY_RECORD_SESSION_SIMULATE_EMG As String = "SessionRecSimEmg"
	Private Const KEY_ALLOW_SKIP_PAIRING As String = "AllowSkipPairing"
	
	Private Const KEY_VIEW_SESSION_BOTTOM_TRANSPARENT As String = "ViewSessionBottomTransparent"
	Private Const KEY_VIEW_SESSION_ONLY_STATUS_TRANS As String = "ViewSessionOnlyStatusTransparent"
	Private Const KEY_ENHANCED_SAMPLES_PER_SECOND As String = "EnhancedSamplesPerSecond"
	
	Private Const KEY_USE_ENHANCED_SAMPLES As String = "UseEnhancedSamples"
	Private Const KEY_USE_MOVING_AVG_FOR_ENHANCED_SAMPLES As String = "UseMovingAvgForEnhancedSamples"
	Private Const KEY_ENHANCED_SAMPLES_MOVING_AVG_SECS As String = "EnhancedSamplesMovingAvgSeconds"
	Private Const KEY_USE_ENHANCED_SINGLE_MAX As String = "UseEnhancedSingleMax"
	Private Const KEY_USE_ENHANCED_ADAPTIVE_SCALE As String = "UseEnhancedAdaptiveScale"
	
	Private Const KEY_LICENSE_KEY As String = "LicKey"
	
	Private Const KEY_LAST_LICENSE_EXPIRE_WARN As String = "LastLicenseExpireWarn"
	
	Private Const KEY_SCORE_VISUAL_VARIANT As String = "ScoreVisualVariant"
	Private Const KEY_SCORE_VIEW_SESS_SHOW_SCORE_SCALE As String = "ViewSessionShowScoreScale"
	Private Const KEY_SCORE_VIEW_SESS_SCORE_ON_SCALE As String = "ViewSessionScoreOnTopOfScale"
	Private Const KEY_SCORE_VIEW_SESS_SHOW_SCALE_INDICATOR As String = "ViewSessionShowScaleIndicator"
	Private Const KEY_SCORE_VIEW_SESS_SCALE_VARIANT As String = "ViewSessionScaleVariant"

	Private Const KEY_SESS_BRIEF_VER As String = "SessionBriefVersion"
	Private Const KEY_EULA_ACCEPTED As String = "EulaAccepted"
	
	Private Const KEY_LAST_VIDEO_PLAYER_TOP As String = "LastVideoPlayerTop"
	
	Private Const KEY_SENSOR_CONFIG_VERSION As String = "SensorConfigVersion"
	
	Private Const KEY_BATTERY_LEVEL_WARN As String = "BatteryLevelWarn"
	
	Private Const KEY_EXER_PACK_INSTALLED As String = "ExerPackInstalled"
	Private Const KEY_SCOREVIS_PACK_INSTALLED As String = "ScoreVisPackInstalled"
	Private Const KEY_FRONTAVATAR_PACK_INSTALLED As String = "FrontAvatarPackInstalled"
	Private Const KEY_BACKAVATAR_PACK_INSTALLED As String = "BackAvatarPackInstalled"
	Private Const KEY_CALIB_DIR_INSTALLED As String = "CalibDirInstalled"
	Private Const KEY_FRONTHEATMAP_PACK_INSTALLED As String = "FrontHeatMapPackInstalled"
	Private Const KEY_BACKHEATMAP_PACK_INSTALLED As String = "BackHeatMapPackInstalled"
	
	Private Const KEY_INSTALLED_DISPLAY_STR_VER As String = "InstalledDisplayStrVer"

	Private Const KEY_INTRO_MUTE As String = "IntroMute"
	
	Private Const KEY_CALIB_USE_DEFAULT As String = "CalibUseDefault"
	Private Const KEY_CALIB_AFTER_PAIR As String = "CalibAfterPair"
	Private Const KEY_PROMPT_IF_NO_ATHLETE_CALIB As String = "PromptIfNoAthleteCalibration"
	Private Const KEY_CALIB_MOVING_AVG_NUM_SAMPLES As String = "CalibNumMovAvgSamples"
	Private Const KEY_CALIB_ENABLE_MULTIPLIERS As String = "CalibEnableMultipliers"
	
	Private Const KEY_BIOMETRIC_ENABLED As String = "BioMetricEnabled"
	
	Private Const KEY_LANDSCAPE_RECORD_SESSION As String = "LandscapeRecordSession"
	
	Private Const KEY_FORCE_DASHBOARD_RECORD_SESSION As String = "ForceDashRecordSession"
	
	Private Const KEY_AUTO_CAPITAL_ENABLED As String = "AutoCapitalEnabled"
	
	Private Const KEY_MIN_CAMERA_ASPECT_RATIO_SCORE As String = "MinCameraAspectRatioScore"
	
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
		Try
			SettingsMap = File.ReadMap(SETTINGS_DIR_PATH, SETTINGS_FILE_NAME)
		Catch
			FixSettingsMap
			SettingsMap.Clear
			SettingsMapToDefaults
			SettingsSave
		End Try
		'ForceNewDefaults
		SettingsMapAddMissingDefaults
	Else
		' no setting file exists so set everything in map to default values
		ImpLog.LogInfo("AppVars, No Setting file, creating one")
		SettingsMap.Initialize
		SettingsMapToDefaults
		SettingsSave
	End If
	CheckAndUpdateInstalledVersion
	
	SettingsLog
End Sub


' updates the installed version of the app to the version compiled into this build.
' but before doing that checks if there was a previously installed version and if so
' then adjusts other settings that need to be set up on first run of a new version. 
' Note this should be called after the settingsmap has been adjusted with defaults 
' for missing values.
Private Sub CheckAndUpdateInstalledVersion
	Dim DisplayStrFromSettings As String = SettingsGetInstalledDisplayStringVer
	If (DisplayStrFromSettings <> AppConsts.APP_VER_DISPLAY_STR) Then
		' The settings file is from a different version of the app than 
		' is currently executing.  So this is basically an upgrade (or down grade) 
		' of the app.  In either case the following settings should be set back to 
		' their default values to force things like accepting EULA
		
		' First time run this apk force the zip file packs back to not installed state until until installed
		SettingsMap.Put(KEY_EXER_PACK_INSTALLED, AppConsts.EXER_PACK_INSTALLED_DEFAULT)
		SettingsMap.Put(KEY_SCOREVIS_PACK_INSTALLED, AppConsts.SCOREVIS_PACK_INSTALLED_DEFAULT)
		SettingsMap.Put(KEY_FRONTAVATAR_PACK_INSTALLED, AppConsts.FRONTAVATAR_PACK_INSTALLED_DEFAULT)
		SettingsMap.Put(KEY_BACKAVATAR_PACK_INSTALLED, AppConsts.BACKAVATAR_PACK_INSTALLED_DEFAULT)
		SettingsMap.Put(KEY_FRONTHEATMAP_PACK_INSTALLED, AppConsts.FRONTHEATMAP_PACK_INSTALLED_DEFAULT)
		SettingsMap.Put(KEY_BACKHEATMAP_PACK_INSTALLED, AppConsts.BACKHEATMAP_PACK_INSTALLED_DEFAULT)
		SettingsMap.Put(KEY_CALIB_DIR_INSTALLED, AppConsts.CALIB_DIR_INSTALLED_DEFAULT)
	
		' max sessions per athlete are now determined by product ID, remove the setting in settings map if it exists
		If (SettingsMap.ContainsKey(KEY_SESSIONS_MAX_PER_ATHLETE)) Then
			SettingsMap.Remove(KEY_SESSIONS_MAX_PER_ATHLETE)
		End If
		
		' max athletes are now determined by product ID, remove the setting in settings map if it exists
		If (SettingsMap.ContainsKey(KEY_ATHLETES_MAX)) Then
			SettingsMap.Remove(KEY_ATHLETES_MAX)
		End If

	
		' if there is a setting for sensor config version and is beyond the last valid one then
		' set it to the default value
		If (SettingsMap.ContainsKey(KEY_SENSOR_CONFIG_VERSION) And (SettingsGetSensorConfigVer > AppConsts.SENSOR_CONFIG_VER_LAST)) Then
			SettingsMap.Put(KEY_SENSOR_CONFIG_VERSION, AppConsts.SENSOR_CONFIG_VERSION_DEFAULT)
		End If
	
		' check just incase the previous version of the app had a score visual variant that this version doesn't have.
		If (SettingsMap.ContainsKey(KEY_SCORE_VISUAL_VARIANT) And _
			((SettingsGetScoreVisualVariant > AppConsts.SCOREVIS_VARIANT_LAST) Or (SettingsGetScoreVisualVariant < AppConsts.SCOREVIS_VARIANT_FIRST))) Then
			SettingsMap.Put(KEY_SCORE_VISUAL_VARIANT, AppConsts.SCOREVIS_VARIANT_DEFAULT)
		End If
			
		' Force EULA to be accepted with each build/release
		SettingsMap.Put(KEY_EULA_ACCEPTED, False)
		
		SettingsMap.Put(KEY_CALIB_AFTER_PAIR, True)
		
		' There is no way to change this in UI so force it to the default value in case the default
		' changes in the future.
		SettingsMap.Put(KEY_MIN_CAMERA_ASPECT_RATIO_SCORE, AppConsts.MIN_CAMERA_ASPECT_RATIO_SCORE_DEFAULT)
		
		' Now set the new value for the installed version so that next time the app is executed
		' we won't set these to their default values
		SettingsSetInstalledDisplayStringVer(AppConsts.APP_VER_DISPLAY_STR)
		
	End If
End Sub


'' If there are any settings where the default changed from previous releases but
'' that setting has no UI to update it.  Then it can be forced to the new default value here
'' by removing it from the settings map.  All such settings should be removed from the 
'' settings map here in which case the default will become the new setting.
'' Note that if there is a UI to change a setting that UI value will be ignored 
'' if its removed from the settings map here.
'Private Sub ForceNewDefaults
'	
'
'	
'End Sub

' fixes the settingsmap in the case that it was improperly attempted to be 
' populated via File.ReadMap but an exception occured
Private Sub FixSettingsMap
	Dim NewSettingsMap As Map
	NewSettingsMap.Initialize
	SettingsMap = NewSettingsMap
End Sub

' Reads the vars from the settings file.
' Returns True if worked or False if there was any error
Public Sub RefreshAppVarsFromFile(UseDefaultsForMissingFile As Boolean) As Boolean
	Try 
		Dim BackupSettingsMap As Map
		BackupSettingsMap.Initialize
		For Each OneKey In SettingsMap.Keys
			BackupSettingsMap.Put(OneKey, SettingsMap.Get(OneKey))
		Next
		
		If (File.Exists(SETTINGS_DIR_PATH, SETTINGS_FILE_NAME)) Then
			' the settings file exists so read it into our map
			ImpLog.LogInfo("AppVars, Refreshing settings from file")
			If (Not(SettingsMap.IsInitialized)) Then 
				SettingsMap.Initialize
			End If
			SettingsMap.Clear
			SettingsMap = File.ReadMap(SETTINGS_DIR_PATH, SETTINGS_FILE_NAME)
			'ForceNewDefaults
			SettingsMapAddMissingDefaults
			CheckAndUpdateInstalledVersion
			SettingsSave
			SettingsLog
		Else 
			' No file exists.
			If (UseDefaultsForMissingFile) Then
				If (Not(SettingsMap.IsInitialized)) Then
					SettingsMap.Initialize
				End If
				SettingsMap.Clear
				SettingsMapToDefaults
				SettingsSave
			Else
				Return False
			End If
		End If
	Catch
		FixSettingsMap
		For Each OneKey In BackupSettingsMap.Keys
			SettingsMap.Put(OneKey, BackupSettingsMap.Get(OneKey))
		Next
		ImpLog.LogError("AppVars Exception refreshing vars from file: " & LastException.Message)
		Return False
	End Try
	
	Return True
End Sub

' Initialize a map of all the default values for each setting.
Private Sub SettingsDefaultMapInit
	SettingsDefaultMap.Initialize
	SettingsDefaultMap.Put(KEY_DEV_MODE, False)
	SettingsDefaultMap.Put(KEY_LOG_LEVEL, ImpLog.LOG_LEVEL_ERROR)
	SettingsDefaultMap.Put(KEY_LOG_ENABLED, AppConsts.LOG_ENABLED_DEFAULT)
	SettingsDefaultMap.Put(KEY_LOG_TO_FILE, AppConsts.LOG_TO_FILE_DEFAULT)
	'SettingsDefaultMap.Put(KEY_SESSIONS_MAX_PER_ATHLETE, AppConsts.SESSIONS_MAX_PER_ATHLETE_DEFAULT)
	'SettingsDefaultMap.Put(KEY_ATHLETES_MAX, AppConsts.ATHLETES_MAX_DEFAULT)
	SettingsDefaultMap.Put(KEY_SESSION_MAX_SECS, AppConsts.SESSION_MAX_SECS_DEFAULT)
	SettingsDefaultMap.Put(KEY_CUR_ATHLETE_ID, AppConsts.ATHLETE_INVALID_ID)
	SettingsDefaultMap.Put(KEY_SESSION_EXPORT_INCLUDE_VIDEO, AppConsts.SESSION_EXPORT_INCLUDE_VIDEO_DEFAULT)
	
	'SettingsDefaultMap.Put(KEY_SESSION_EXPORT_AS_ZIP, AppConsts.SESSION_EXPORT_AS_ZIP_DEFAULT)
	
	SettingsDefaultMap.Put(KEY_RECORD_SESSION_SIMULATE_EMG, AppConsts.SESSION_RECORD_SIMULATE_EMG_DEFAULT)
	SettingsDefaultMap.Put(KEY_ALLOW_SKIP_PAIRING, AppConsts.ALLOW_SKIP_PAIRING_DEFAULT)
	SettingsDefaultMap.Put(KEY_VIEW_SESSION_BOTTOM_TRANSPARENT, AppConsts.VIEW_SESSION_BOTTOM_TRANSPARENT_DEFAULT)
	SettingsDefaultMap.Put(KEY_VIEW_SESSION_ONLY_STATUS_TRANS, AppConsts.VIEW_SESSION_ONLY_STATUS_TRANS_DEFAULT)
	SettingsDefaultMap.Put(KEY_USE_ENHANCED_SAMPLES, AppConsts.USE_ENHANCED_SAMPLES_DEFAULT)

	SettingsDefaultMap.Put(KEY_ENHANCED_SAMPLES_PER_SECOND, AppConsts.ENHANCED_SAMPLES_PER_SECOND_DEFAULT)
	SettingsDefaultMap.Put(KEY_USE_MOVING_AVG_FOR_ENHANCED_SAMPLES, AppConsts.USE_MOVING_AVG_FOR_ENHANCED_SAMPLES_DEFAULT)
	SettingsDefaultMap.Put(KEY_ENHANCED_SAMPLES_MOVING_AVG_SECS, AppConsts.ENHANCED_SAMPLES_MOVING_AVG_SECS_DEFAULT)
	SettingsDefaultMap.Put(KEY_USE_ENHANCED_SINGLE_MAX, AppConsts.USE_ENHANCED_SINGLE_MAX_DEFAULT)
	SettingsDefaultMap.Put(KEY_USE_ENHANCED_ADAPTIVE_SCALE, AppConsts.USE_ENHANCED_ADAPTIVE_SCALE_DEFAULT)
	
	Dim LastExpireWarn As Long = 0
	SettingsDefaultMap.Put(KEY_LAST_LICENSE_EXPIRE_WARN, LastExpireWarn)
	
	SettingsDefaultMap.Put(KEY_SCORE_VISUAL_VARIANT, AppConsts.SCOREVIS_VARIANT_DEFAULT)
	SettingsDefaultMap.Put(KEY_SCORE_VIEW_SESS_SHOW_SCORE_SCALE, AppConsts.SCORE_VIEW_SESS_SHOW_SCORE_SCALE_DEFAULT)
	SettingsDefaultMap.Put(KEY_SCORE_VIEW_SESS_SCORE_ON_SCALE, AppConsts.SCORE_VIEW_SESS_SCORE_ON_SCALE_DEFAULT)
	SettingsDefaultMap.Put(KEY_SCORE_VIEW_SESS_SHOW_SCALE_INDICATOR, AppConsts.SCORE_VIEW_SESS_SHOW_SCALE_INDICATOR_DEFAULT)
	SettingsDefaultMap.Put(KEY_SCORE_VIEW_SESS_SCALE_VARIANT, AppConsts.SCORE_VIEW_SESS_SCALE_VARIANT_DEFAULT)
	
	SettingsDefaultMap.Put(KEY_SESS_BRIEF_VER, AppConsts.SESS_BRIEF_VER_DEFAULT)
	SettingsDefaultMap.Put(KEY_EULA_ACCEPTED, AppConsts.EULA_ACCEPTED_DEFAULT)
	SettingsDefaultMap.Put(KEY_LAST_VIDEO_PLAYER_TOP, AppConsts.LAST_VIDEO_PLAYER_TOP_DEFAULT)
	
	SettingsDefaultMap.Put(KEY_SENSOR_CONFIG_VERSION, AppConsts.SENSOR_CONFIG_VERSION_DEFAULT)
	SettingsDefaultMap.Put(KEY_BATTERY_LEVEL_WARN, AppConsts.BATTERY_LEVEL_WARN_DEFAULT)
	
	SettingsDefaultMap.Put(KEY_EXER_PACK_INSTALLED, AppConsts.EXER_PACK_INSTALLED_DEFAULT)
	SettingsDefaultMap.Put(KEY_SCOREVIS_PACK_INSTALLED, AppConsts.SCOREVIS_PACK_INSTALLED_DEFAULT)
	SettingsDefaultMap.Put(KEY_FRONTAVATAR_PACK_INSTALLED, AppConsts.FRONTAVATAR_PACK_INSTALLED_DEFAULT)
	SettingsDefaultMap.Put(KEY_BACKAVATAR_PACK_INSTALLED, AppConsts.BACKAVATAR_PACK_INSTALLED_DEFAULT)
	SettingsDefaultMap.Put(KEY_CALIB_DIR_INSTALLED, AppConsts.CALIB_DIR_INSTALLED_DEFAULT)
	
	SettingsDefaultMap.Put(KEY_INSTALLED_DISPLAY_STR_VER, "v0.0.0-dev b0")
	SettingsDefaultMap.Put(KEY_INTRO_MUTE, AppConsts.INTRO_MUTE_DEFAULT)
	
	SettingsDefaultMap.Put(KEY_CALIB_USE_DEFAULT, AppConsts.CALIB_USE_DEFAULT_DEFAULT)
	SettingsDefaultMap.Put(KEY_CALIB_AFTER_PAIR, AppConsts.CALIB_AFTER_PAIR_DEFAULT)
	SettingsDefaultMap.Put(KEY_PROMPT_IF_NO_ATHLETE_CALIB, AppConsts.PROMPT_IF_NO_ATHLETE_CALIB_DEFAULT)
	SettingsDefaultMap.Put(KEY_CALIB_MOVING_AVG_NUM_SAMPLES, AppConsts.CALIB_MOVING_AVG_NUM_SAMPLES_DEFAULT)
	SettingsDefaultMap.Put(KEY_CALIB_ENABLE_MULTIPLIERS, AppConsts.CALIB_ENABLE_MULTIPLIERS_DEFAULT)
	SettingsDefaultMap.Put(KEY_BIOMETRIC_ENABLED, AppConsts.BIOMETRIC_ENABLE_DEFAULT)
	SettingsDefaultMap.Put(KEY_LANDSCAPE_RECORD_SESSION, AppConsts.LANDSCAPE_RECORD_SESSION_DEFAULT)
	SettingsDefaultMap.Put(KEY_FORCE_DASHBOARD_RECORD_SESSION, False)
	SettingsDefaultMap.Put(KEY_AUTO_CAPITAL_ENABLED, AppConsts.AUTO_CAPITAL_NAMES_DEFAULT)
	SettingsDefaultMap.Put(KEY_MIN_CAMERA_ASPECT_RATIO_SCORE, AppConsts.MIN_CAMERA_ASPECT_RATIO_SCORE_DEFAULT)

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

Public Sub SettingsGetDirPath As String
	Return SETTINGS_DIR_PATH
End Sub

Public Sub SettingsGetFileName As String
	Return SETTINGS_FILE_NAME
End Sub

Public Sub GetFileMime As String
	Return "text/plain"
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
	LoggedIn = False
End Sub


' Logs the all current settings 
Public Sub SettingsLog
	ImpLog.LogInfo("AppVars, Settings:")
	ImpLog.LogInfo("--------------")
	For Each OneKey As String In SettingsMap.Keys
		Dim OneVal As String = SettingsMap.Get(OneKey)
		ImpLog.LogInfo(OneKey & " = " & OneVal)
	Next
	ImpLog.LogInfo("--------------")
End Sub



''''''''''''''''''' Specific settings subroutines here ''''''''''''''''''''


' Gets and returns the current developer mode setting
Public Sub SettingsGetDevMode As Boolean
	Return SettingsGetBoolean(KEY_DEV_MODE)
End Sub

' Sets the Developer mode setting.  It will be persisted in settings file
Public Sub SettingsSetDevMode(NewVal As Boolean)
	SettingsSetBoolean(KEY_DEV_MODE, NewVal)
End Sub

''''

' Gets and returns the current log level setting
Public Sub SettingsGetLogLevel As Int
	Return SettingsGetInt(KEY_LOG_LEVEL)
End Sub

' Sets the Log Level etting.  It will be persisted in settings file
Public Sub SettingsSetLogLevel(NewVal As Int)
	SettingsSetInt(KEY_LOG_LEVEL, NewVal)
End Sub

''''
' Gets and returns the Top of the video playback window in view session page.
Public Sub SettingsGetLastVideoPlayerTop As Int
	Return SettingsGetInt(KEY_LAST_VIDEO_PLAYER_TOP)
End Sub

' Sets the top last set top position for the video player window in view session page
Public Sub SettingsSetLastVideoPlayerTop(NewVal As Int)
	SettingsSetInt(KEY_LAST_VIDEO_PLAYER_TOP, NewVal)
End Sub


''''
' Gets and returns the sensor config version that is in use
Public Sub SettingsGetSensorConfigVer As Int
	Return SettingsGetInt(KEY_SENSOR_CONFIG_VERSION)
End Sub

' Sets the sensor config version that is in use
Public Sub SettingsSetSensorConfigVer(NewVal As Int)
	SettingsSetInt(KEY_SENSOR_CONFIG_VERSION, NewVal)
End Sub


''''

' Gets and returns the current log level setting
Public Sub SettingsGetIntroMute As Boolean
	Return SettingsGetBoolean(KEY_INTRO_MUTE)
End Sub

' Sets the Log Level etting.  It will be persisted in settings file
Public Sub SettingsSetIntroMute(NewVal As Boolean)
	SettingsSetBoolean(KEY_INTRO_MUTE, NewVal)
End Sub

''''

' Gets and returns the setting that specifies if we should
' prompt to calibrate when athlete hasn't calibrated yet
Public Sub SettingsGetPromptIfNoAthleteCalib As Boolean
	Return SettingsGetBoolean(KEY_PROMPT_IF_NO_ATHLETE_CALIB)
End Sub

' Sets the setting that specifies if we should
' prompt to calibrate when athlete hasn't calibrated yet
Public Sub SettingsSetPromptIfNoAthleteCalib(NewVal As Boolean)
	SettingsSetBoolean(KEY_PROMPT_IF_NO_ATHLETE_CALIB, NewVal)
End Sub

''''


' Gets and returns the current log level setting
Public Sub SettingsGetLogEnabled As Boolean
	Return SettingsGetBoolean(KEY_LOG_ENABLED)
End Sub

' Sets the Log Level etting.  It will be persisted in settings file
Public Sub SettingsSetLogEnabled(NewVal As Boolean)
	SettingsSetBoolean(KEY_LOG_ENABLED, NewVal)
End Sub

''''

' Gets and returns the current log level setting
Public Sub SettingsGetLogToFile As Boolean
	Return SettingsGetBoolean(KEY_LOG_TO_FILE)
End Sub

' Sets the Log Level etting.  It will be persisted in settings file
Public Sub SettingsSetLogToFile(NewVal As Boolean)
	SettingsSetBoolean(KEY_LOG_TO_FILE, NewVal)
End Sub

' Gets and returns the current biometric setting
Public Sub SettingsGetBiometricEnabled As Boolean
	Return SettingsGetBoolean(KEY_BIOMETRIC_ENABLED)
End Sub

''''

' Sets the biometric switch on/off
Public Sub SettingsSetBiometricEnabled(NewVal As Boolean)
	SettingsSetBoolean(KEY_BIOMETRIC_ENABLED, NewVal)
End Sub

''''

' Gets and returns the current auto capital settings
Public Sub SettingsGetAutoCapitalEnabled As Boolean
	Return SettingsGetBoolean(KEY_AUTO_CAPITAL_ENABLED)
End Sub

''''

' Sets the auto capitalization settings on/off
Public Sub SettingsSetAutoCapitalEnabled(NewVal As Boolean)
	SettingsSetBoolean(KEY_AUTO_CAPITAL_ENABLED, NewVal)
End Sub

''''

'' Sets the max number of athletes for the app.  It will be persisted in settings file
'Public Sub SettingsSetMaxAthletes(NewVal As Int)
'	SettingsSetInt(KEY_ATHLETES_MAX, NewVal)
'End Sub

' Gets and returns the current max sessions per athlete setting
Public Sub SettingsGetMaxAthletes As Int
	'Return SettingsGetInt(KEY_ATHLETES_MAX)
	Try
		Dim LicKey As ImpKey = SettingsGetLicenseKey
		Dim ProdId As Int = LicKey.GetProductId
		Dim RetVal As Int = ProdMaxAthletesForProdId(ProdId)
		Return RetVal
	Catch
		ImpLog.LogError("Could not get product ID for athletes")
		Log(LastException)
		Return AppConsts.PROD_ATHLETE_MAX_ARR(AppConsts.PRODUCT_ID_BASEBALL_SILVER)
	End Try
End Sub

''''

' Gets and returns the current max sessions per athlete setting
Public Sub SettingsGetMaxSessionsPerAthlete As Int
	'Return SettingsGetInt(KEY_SESSIONS_MAX_PER_ATHLETE)
	Try
		Dim LicKey As ImpKey = SettingsGetLicenseKey
		Dim ProdId As Int = LicKey.GetProductId
		Dim RetVal As Int = ProdMaxSessPerAthleteForProdId(ProdId)
		Return RetVal
	Catch
		ImpLog.LogError("Could not get product ID for sessions")
		Log(LastException)
		Return AppConsts.PROD_SESS_PER_ATHLETE_ARR(AppConsts.PRODUCT_ID_BASEBALL_SILVER)
	End Try
End Sub

' Gets and returns the current product tier string
Public Sub SettingsGetProductTier As String
	Try
		Dim LicKey As ImpKey = SettingsGetLicenseKey
		Dim ProdId As Int = LicKey.GetProductId
		Dim RetStr As String = ProdTierNameForProdId(ProdId)
		Return RetStr
	Catch
		ImpLog.LogError("Could not get product ID for sessions")
		Log(LastException)
		Return AppConsts.PROD_TIER_NAME_ARR(AppConsts.PRODUCT_ID_BASEBALL_SILVER)
	End Try
End Sub

Public Sub ProdTierNameForProdId(ProdId As Int) As String
	Return AppConsts.PROD_TIER_NAME_ARR(ProdId)
End Sub

Public Sub ProdMaxAthletesForProdId(ProdId As Int) As String
	Return AppConsts.PROD_ATHLETE_MAX_ARR(ProdId)
End Sub

Public Sub ProdMaxSessPerAthleteForProdId(ProdId As Int) As String
	Return AppConsts.PROD_SESS_PER_ATHLETE_ARR(ProdId)
End Sub

'' Sets the max sessions per athlete setting.  It will be persisted in settings file
'Public Sub SettingsSetMaxSessionsPerAthlete(NewVal As Int)
'	SettingsSetInt(KEY_SESSIONS_MAX_PER_ATHLETE, NewVal)
'End Sub



' Gets and returns the setting that specifies if the devices should 
' be sent calibration data after pairing.  If it is false then
' the only time devices will be calibrated will be after the calibration
' page has been completed and saved
Public Sub SettingsGetCalibrateAfterPair As Boolean
	Return SettingsGetBoolean(KEY_CALIB_AFTER_PAIR)
End Sub

' Sets the setting that specifies if the devices should 
' be sent calibration data after pairing.  If it is false then
' the only time devices will be calibrated will be after the calibration
' page has been completed and saved
Public Sub SettingsSetCalibratAfterPair(NewVal As Boolean)
	SettingsSetBoolean(KEY_CALIB_AFTER_PAIR, NewVal)
End Sub

''''

' Gets and returns the current max seconds for a session
Public Sub SettingsGetMaxSessionSeconds As Int
	Return SettingsGetInt(KEY_SESSION_MAX_SECS)
End Sub

' Sets the max seconds for a session.  It will be persisted in settings file
Public Sub SettingsSetMaxSessionSeconds(NewVal As Int)
	SettingsSetInt(KEY_SESSION_MAX_SECS, NewVal)
End Sub


''''

' Gets and returns the number of samples to include in calibration moving average
Public Sub SettingsGetCalibNumMovAvgSamples As Int
	Return SettingsGetInt(KEY_CALIB_MOVING_AVG_NUM_SAMPLES)
End Sub

' Sets the number of samples to include in the calibration moving average
Public Sub SettingsSetCalibNumMovAvgSamples(NewVal As Int)
	SettingsSetInt(KEY_CALIB_MOVING_AVG_NUM_SAMPLES, NewVal)
End Sub

''''

' Gets and returns the setting that specifies if the multipliers
' are enabled when the core devices are calibrated.  Multipliers
' are applied when cores are sent the calibration values, not 
' as part of the calibration process and multipliers don't 
' affect the calibration maps saved for athletes
Public Sub SettingsGetCalibEnableMults As Boolean
	Return SettingsGetBoolean(KEY_CALIB_ENABLE_MULTIPLIERS)
End Sub


' Sets the setting that specifies if the multipliers
' are enabled when the core devices are calibrated.  Multipliers
' are applied when cores are sent the calibration values, not 
' as part of the calibration process and multipliers don't 
' affect the calibration maps saved for athletes
Public Sub SettingsSetCalibEnableMults(NewVal As Boolean)
	SettingsSetBoolean(KEY_CALIB_ENABLE_MULTIPLIERS, NewVal)
End Sub


''''

' Gets and returns the version of the session brief file
Public Sub SettingsGetSessionBriefVersion As Int
	Return SettingsGetInt(KEY_SESS_BRIEF_VER)
End Sub

' Sets the Session brief version
Public Sub SettingsSetSessionBriefVersion(NewVal As Int)
	SettingsSetInt(KEY_SESS_BRIEF_VER, NewVal)
End Sub

''''

' Gets and returns the score visual variant
' Valid values are in AppConsts.SCOREVIS_XXX
Public Sub SettingsGetScoreVisualVariant As Int
	Return SettingsGetInt(KEY_SCORE_VISUAL_VARIANT)
End Sub

' Sets the score visual variant
' Valid values are in AppConsts.SCOREVIS_XXX
Public Sub SettingsSetScoreVisualVariant(NewVal As Int)
	If ((NewVal < AppConsts.SCOREVIS_VARIANT_FIRST) Or (NewVal > AppConsts.SCOREVIS_VARIANT_LAST)) Then
		ImpLog.LogWarn("SettingsSetScoreVisualVariant invalid value")
		Return
	End If
	SettingsSetInt(KEY_SCORE_VISUAL_VARIANT, NewVal)
End Sub


' Gets and returns the score scale visual variant on view sessions page
' Valid values are between AppConsts.SCORE_SCALE_VARIANT_FIRST and SCORE_SCALE_VARIANT_LAST
Public Sub SettingsGetScoreScaleVariant As Int
	Dim RetVal As Int = SettingsGetInt(KEY_SCORE_VIEW_SESS_SCALE_VARIANT)
	If ((RetVal < AppConsts.SCORE_SCALE_VARIANT_FIRST) Or (RetVal > AppConsts.SCORE_SCALE_VARIANT_LAST)) Then
		' should never get here, if we are here then somehow the setting was saved to an invalid value
		' go ahead and set it to a valid value and move on.
		RetVal = AppConsts.SCORE_SCALE_VARIANT_FIRST
		SettingsSetInt(KEY_SCORE_VIEW_SESS_SCALE_VARIANT, AppConsts.SCORE_SCALE_VARIANT_FIRST)
	End If
	Return RetVal
End Sub

' Sets the score visual variant
' Valid values are in AppConsts.SCOREVIS_XXX
Public Sub SettingsSetScoreScaleVariant(NewVal As Int)
	If ((NewVal < AppConsts.SCORE_SCALE_VARIANT_FIRST) Or (NewVal > AppConsts.SCORE_SCALE_VARIANT_LAST)) Then
		ImpLog.LogWarn("SettingsSetScoreScaleVariant invalid value")
		Return
	End If
	SettingsSetInt(KEY_SCORE_VIEW_SESS_SCALE_VARIANT, NewVal)
End Sub


''''

' Gets and returns the current setting that specifies if score scale is shown in view sessions page
Public Sub SettingsGetViewSessionShowScoreScale As Boolean
	Return SettingsGetBoolean(KEY_SCORE_VIEW_SESS_SHOW_SCORE_SCALE)
End Sub

' Sets the whether the score scale is shown in view sessions page.
Public Sub SettingsSetViewSessionShowScoreScale(NewVal As Boolean)
	SettingsSetBoolean(KEY_SCORE_VIEW_SESS_SHOW_SCORE_SCALE, NewVal)
End Sub

''''

' Gets and returns the current setting that specifies if score should be on top of the scale in view sessions page
Public Sub SettingsGetViewSessionScoreOnScale As Boolean
	Return SettingsGetBoolean(KEY_SCORE_VIEW_SESS_SCORE_ON_SCALE)
End Sub

' Sets the whether the score is shown on top of the scale in the view sessions page.
Public Sub SettingsSetViewSessionScoreOnScale(NewVal As Boolean)
	SettingsSetBoolean(KEY_SCORE_VIEW_SESS_SCORE_ON_SCALE, NewVal)
End Sub

''''

' Gets and returns the current setting that specifies if score should be on top of the scale in view sessions page
Public Sub SettingsGetViewSessionShowScaleIndicator As Boolean
	Return SettingsGetBoolean(KEY_SCORE_VIEW_SESS_SHOW_SCALE_INDICATOR)
End Sub

' Sets the whether the score is shown on top of the scale in the view sessions page.
Public Sub SettingsSetViewSessionShowScaleIndicator(NewVal As Boolean)
	SettingsSetBoolean(KEY_SCORE_VIEW_SESS_SHOW_SCALE_INDICATOR, NewVal)
End Sub

''''

' Gets and returns the current Athlete ID
Public Sub SettingsGetCurrentAthleteId As String
	Return SettingsGetString(KEY_CUR_ATHLETE_ID)
End Sub

' Sets current athlete ID
Public Sub SettingsSetCurrentAthleteId(NewVal As String)
	SettingsSetString(KEY_CUR_ATHLETE_ID, NewVal)
End Sub

''''

' Gets and returns the currently installed display string version
Public Sub SettingsGetInstalledDisplayStringVer As String
	Return SettingsGetString(KEY_INSTALLED_DISPLAY_STR_VER)
End Sub

' Sets the currently installed display string version
Public Sub SettingsSetInstalledDisplayStringVer(NewVal As String)
	SettingsSetString(KEY_INSTALLED_DISPLAY_STR_VER, NewVal)
End Sub

''''

' Gets and returns setting that specifies if session export should include video files
Public Sub SettingsGetSessionExportIncludeVideo As Boolean
	Return SettingsGetBoolean(KEY_SESSION_EXPORT_INCLUDE_VIDEO)
End Sub

' Sets whether or not session export should include video files.
Public Sub SettingsSetSessionExportIncludeVideo(NewVal As Boolean)
	SettingsSetBoolean(KEY_SESSION_EXPORT_INCLUDE_VIDEO, NewVal)
End Sub

''''

' Gets and returns setting that specifies if session recording should simulate EMG data
' instead of using the EMG sensors
Public Sub SettingsGetSessionRecordSimulateEmg As Boolean
	Return SettingsGetBoolean(KEY_RECORD_SESSION_SIMULATE_EMG)
End Sub

' Sets whether or not session recording should simulate EMG data
' instead of using the EMG sensors
Public Sub SettingsSetSessionRecordSimulateEmg(NewVal As Boolean)
	SettingsSetBoolean(KEY_RECORD_SESSION_SIMULATE_EMG, NewVal)
End Sub

''''

' Gets and returns setting that specifies if the user should be allowed to
' skip the pairing when recording a session
Public Sub SettingsGetAllowSkipPairing As Boolean
	Return SettingsGetBoolean(KEY_ALLOW_SKIP_PAIRING)
End Sub

' Sets whether or not the user can skip pairing when recording
' a session.
Public Sub SettingsSetAllowSkipPairing(NewVal As Boolean)
	SettingsSetBoolean(KEY_ALLOW_SKIP_PAIRING, NewVal)
End Sub


''''

' Gets and returns setting that specifies if sessions should be
' viewed with semi transparency of page elements over video
Public Sub SettingsGetViewSessionTransparent As Boolean
	Return SettingsGetBoolean(KEY_VIEW_SESSION_BOTTOM_TRANSPARENT)
End Sub

' Sets whether or not session should be viewed with the other
' page elements semi transparent
Public Sub SettingsSetViewSessionTransparent(NewVal As Boolean)
	SettingsSetBoolean(KEY_VIEW_SESSION_BOTTOM_TRANSPARENT, NewVal)
End Sub


''''

' Gets and returns setting that specifies if only the status bar should be 
' transparent when view sessions transparency is on
Public Sub SettingsGetViewSessionOnlyStatusTransparent As Boolean
	Return SettingsGetBoolean(KEY_VIEW_SESSION_ONLY_STATUS_TRANS)
End Sub

' Sets whether or not only the status bar should be transparent when 
' view session transparent is on
Public Sub SettingsSetViewSessionOnlyStatusTransparent(NewVal As Boolean)
	SettingsSetBoolean(KEY_VIEW_SESSION_ONLY_STATUS_TRANS, NewVal)
End Sub


''''

' Gets and returns setting that specifies if we 
' should use enhanced samples rather than raw when visualizing sessions
Public Sub SettingsGetUseEnhancedSamples As Boolean
	Return SettingsGetBoolean(KEY_USE_ENHANCED_SAMPLES)
End Sub

' Sets whether or not sessions visualizations should use 
' enhanced samples rather than raw
Public Sub SettingsSetUseEnhancedSamples(NewVal As Boolean)
	SettingsSetBoolean(KEY_USE_ENHANCED_SAMPLES, NewVal)
End Sub

''''

' Gets and returns the number of samples per second for enhanced samples
Public Sub SettingsGetEnhancedSamplesPerSecond As Double
	Return SettingsGetDouble(KEY_ENHANCED_SAMPLES_PER_SECOND)
End Sub

' Sets the number of samples per second for enhanced samples
Public Sub SettingsSetEnhancedSamplesPerSecond(NewVal As Double)
	SettingsSetDouble(KEY_ENHANCED_SAMPLES_PER_SECOND, NewVal)
End Sub

''''

' Gets and returns setting that specifies if we should use moving avg 
' when enhancing samples
Public Sub SettingsGetUseMovingAvgForEnhancedSamples As Boolean
	Return SettingsGetBoolean(KEY_USE_MOVING_AVG_FOR_ENHANCED_SAMPLES)
End Sub

' Sets whether or not a moving avg is used when enhancing samples
Public Sub SettingsSetUseMovingAvgForEnhancedSamples(NewVal As Boolean)
	SettingsSetBoolean(KEY_USE_MOVING_AVG_FOR_ENHANCED_SAMPLES, NewVal)
End Sub

''''

' Gets and returns the number of seconds to average when calculating
' the moving average
Public Sub SettingsGetEnhancedSamplesMovingAvgSecs As Double
	Return SettingsGetDouble(KEY_ENHANCED_SAMPLES_MOVING_AVG_SECS)
End Sub

' Sets the number of seconds to average when calculating
' the moving average
Public Sub SettingsSetEnhancedSamplesMovingAvgSecs(NewVal As Double)
	SettingsSetDouble(KEY_ENHANCED_SAMPLES_MOVING_AVG_SECS, NewVal)
End Sub


' Gets and returns the current setting that specifies auto calibration is on.
Public Sub SettingsGetCalibForceDefault As Boolean
	Return SettingsGetBoolean(KEY_CALIB_USE_DEFAULT)
End Sub

' Sets the whether the score scale is shown in view sessions page.
Public Sub SettingsSetCalibForceDefault(NewVal As Boolean)
	SettingsSetBoolean(KEY_CALIB_USE_DEFAULT, NewVal)
End Sub



''''

' Gets and returns setting that specifies if we should use a single 
' max muscle value when scaling enhanced samples
Public Sub SettingsGetUseEnhancedSingleMax As Boolean
	Return SettingsGetBoolean(KEY_USE_ENHANCED_SINGLE_MAX)
End Sub

' Sets whether or not we should use a single 
' max muscle value when scaling enhanced samples
Public Sub SettingsSetUseEnhancedSingleMax(NewVal As Boolean)
	SettingsSetBoolean(KEY_USE_ENHANCED_SINGLE_MAX, NewVal)
End Sub

''''

' Gets and returns setting that specifies if we should use a single 
' max muscle value when scaling enhanced samples
Public Sub SettingsGetUseEnhancedAdaptiveScale As Boolean
	Return SettingsGetBoolean(KEY_USE_ENHANCED_ADAPTIVE_SCALE)
End Sub

' Sets whether or not we should use a single 
' max muscle value when scaling enhanced samples
Public Sub SettingsSetUseEnhancedAdaptiveScale(NewVal As Boolean)
	SettingsSetBoolean(KEY_USE_ENHANCED_ADAPTIVE_SCALE, NewVal)
End Sub

''''

' Gets and returns the datetime ticks when the last license expiration warning
' was given to the user
Public Sub SettingsGetLastLicenseExpireWarn As Long
	Return SettingsGetLong(KEY_LAST_LICENSE_EXPIRE_WARN)
End Sub

' Sets the datetime ticks when the last license expiration warning
' was given to the user
Public Sub SettingsSetLastLicenseExpireWarn(NewVal As Long)
	SettingsSetLong(KEY_LAST_LICENSE_EXPIRE_WARN, NewVal)
End Sub

''''

' Gets and returns whether the user has accepted the EULA or not
Public Sub SettingsGetEulaAccepted As Boolean
	Return SettingsGetBoolean(KEY_EULA_ACCEPTED)
End Sub

' Sets the the setting specifying if user has accepted the EULA
Public Sub SettingsSetEulaAccpeted(NewVal As Boolean)
	SettingsSetBoolean(KEY_EULA_ACCEPTED, NewVal)
End Sub

''''


Public Sub SettingsGetLicenseKey As ImpKey
	Dim LicKeyStr As String = SettingsGetString(KEY_LICENSE_KEY)
	Dim NewLicKey As ImpKey
	NewLicKey.Initialize(LicKeyStr, ImpKeyConUtil.GetLocalImpactId, AppConsts.APP_MAJOR_VERSION_NUM)
	If (Not(NewLicKey.Validate)) Then
		Return Null
	End If
	
	Return NewLicKey
End Sub


Public Sub SettingsSetLicenseKey(NewLicKeyVal As ImpKey)
	If (Not(NewLicKeyVal.Validate)) Then
		ImpLog.LogError("Attempt to save invalid license key, ignoring")
	End If
	
	SettingsMap.Put(KEY_LICENSE_KEY, NewLicKeyVal.GetKeyText)
End Sub


Public Sub SettingsDeleteLicenseKey 
	SettingsMap.Remove(KEY_LICENSE_KEY)
End Sub

'''

Public Sub SettingsGetOrgId As String
	Dim LicKey As ImpKey = SettingsGetLicenseKey
	If (LicKey == Null) Then 
		Return AppConsts.INVALID_ORG_ID
	End If
	Dim OrgIdInt As Int = LicKey.GetOrgId
	Return "Org-" & OrgIdInt
End Sub


' Gets and returns the current log level setting
Public Sub SettingsGetBatteryLevelWarn As Int
	Return SettingsGetInt(KEY_BATTERY_LEVEL_WARN)
End Sub

' Sets the Log Level etting.  It will be persisted in settings file
Public Sub SettingsSetBatteryLevelWarn(NewVal As Int)
	SettingsSetInt(KEY_BATTERY_LEVEL_WARN, NewVal)
End Sub

''''

' Gets and returns the status of exercise pack installation
Public Sub SettingsGetExerPackInstalled As Boolean
	Return SettingsGetBoolean(KEY_EXER_PACK_INSTALLED)
End Sub

' Sets the status of exercise pack installation. 
Public Sub SettingsSetExerPackInstalled(NewVal As Boolean)
	SettingsSetBoolean(KEY_EXER_PACK_INSTALLED, NewVal)
End Sub

''''

' Gets and returns the status of score visualization pack installation
Public Sub SettingsGetScoreVisPackInstalled As Boolean
	Return SettingsGetBoolean(KEY_SCOREVIS_PACK_INSTALLED)
End Sub

' Sets the status of score visualization pack installation. 
Public Sub SettingsSetScoreVisPackInstalled(NewVal As Boolean)
	SettingsSetBoolean(KEY_SCOREVIS_PACK_INSTALLED, NewVal)
End Sub

''''

' Gets and returns the status of front avatar pack installation
Public Sub SettingsGetFrontAvatarPackInstalled As Boolean
	Return SettingsGetBoolean(KEY_FRONTAVATAR_PACK_INSTALLED)
End Sub

' Sets the status of front avatar pack installation. 
Public Sub SettingsSetFrontAvatarPackInstalled(NewVal As Boolean)
	SettingsSetBoolean(KEY_FRONTAVATAR_PACK_INSTALLED, NewVal)
End Sub

''''

' Gets and returns the status of front heat map pack installation
Public Sub SettingsGetFrontHeatMapPackInstalled As Boolean
	Return SettingsGetBoolean(KEY_FRONTHEATMAP_PACK_INSTALLED)
End Sub

' Sets the status of front heat map pack installation. 
Public Sub SettingsSetFrontHeatMapPackInstalled(NewVal As Boolean)
	SettingsSetBoolean(KEY_FRONTHEATMAP_PACK_INSTALLED, NewVal)
End Sub

''''

' Gets and returns the status of back heat map pack installation
Public Sub SettingsGetBackHeatMapPackInstalled As Boolean
	Return SettingsGetBoolean(KEY_BACKHEATMAP_PACK_INSTALLED)
End Sub

' Sets the status of back heat map pack installation. 
Public Sub SettingsSetBackHeatMapPackInstalled(NewVal As Boolean)
	SettingsSetBoolean(KEY_BACKHEATMAP_PACK_INSTALLED, NewVal)
End Sub

''''

' Gets and returns the status of front avatar pack installation
Public Sub SettingsGetBackAvatarPackInstalled As Boolean
	Return SettingsGetBoolean(KEY_BACKAVATAR_PACK_INSTALLED)
End Sub

' Sets the status of front avatar pack installation. 
Public Sub SettingsSetBackAvatarPackInstalled(NewVal As Boolean)
	SettingsSetBoolean(KEY_BACKAVATAR_PACK_INSTALLED, NewVal)
End Sub

''''

' Gets and returns the status of calibration dir installed
Public Sub SettingsGetCalibDirInstalled As Boolean
	Return SettingsGetBoolean(KEY_CALIB_DIR_INSTALLED)
End Sub

' Sets the status of calibration dir installed
Public Sub SettingsSetCalibDirInstalled(NewVal As Boolean)
	SettingsSetBoolean(KEY_CALIB_DIR_INSTALLED, NewVal)
End Sub

''''

Public Sub SettingsSetLandscapeRecordSession(NewVal As Boolean)
	SettingsSetBoolean(KEY_LANDSCAPE_RECORD_SESSION, NewVal)
End Sub

' Gets and returns the status of calibration dir installed
Public Sub SettingsGetLandscapeRecordSession As Boolean
	Return SettingsGetBoolean(KEY_LANDSCAPE_RECORD_SESSION)
End Sub


''''

' Gets and returns the minimum acceptable aspect ratio score
' to use when selecting a camera.  Only after this minimum is
' met will the overall pixel count be considered when selecting
' a camera.  This will be a value between 0.0 and 1.0
Public Sub SettingsGetMinCameraAspectRatioScore As Double
	Return SettingsGetDouble(KEY_MIN_CAMERA_ASPECT_RATIO_SCORE)
End Sub

' Sets the the minimum acceptable aspect ratio score
' to use when selecting a camera.  Only after this minimum is
' met will the overall pixel count be considered when selecting
' a camera.  This will be a value between 0.0 and 1.0
Public Sub SettingsSetMinCameraAspectRatioScore(NewVal As Double)
	SettingsSetDouble(KEY_MIN_CAMERA_ASPECT_RATIO_SCORE, NewVal)
End Sub


''''

' Set the Force Dashboard to open RecordSession page flag.
' When its true the dashboard will automatically open the 
' RecordSession page.  this is needed to support recording
' sessions in landscape mode because when changing screen orientation
' the entire page stack seems to be rebuilt
Public Sub SettingsSetForceDashboardRecordSession(NewVal As Boolean)
	SettingsSetBoolean(KEY_FORCE_DASHBOARD_RECORD_SESSION, NewVal)
End Sub

' Gets and returns the Force Dashboard to open RecordSession page flag.
Public Sub SettingsGetForceDashboardRecordSession As Boolean
	Return SettingsGetBoolean(KEY_FORCE_DASHBOARD_RECORD_SESSION)
End Sub

''''''''' General Purpose settings subroutines here get/set for each data type  '''''''''''''''''

' Set a int setting with a settings key and new value
Private Sub SettingsSetString(SettingKey As String, NewVal As String)
	ImpLog.LogInfo("AppVars, setting string " & SettingKey & " to " & NewVal)
	SettingsMap.Put(SettingKey, NewVal)
End Sub


' Get a int setting for a key
Private Sub SettingsGetString(SettingKey As String) As String
	Dim Val As String = SettingsMap.Get(SettingKey)
	Return Val
End Sub

''''

' Set a int setting with a settings key and new value
Private Sub SettingsSetInt(SettingKey As String, NewVal As Int)
	ImpLog.LogInfo("AppVars, setting Int " & SettingKey & " to " & NewVal)
	SettingsMap.Put(SettingKey, NewVal)
End Sub


' Get a int setting for a key
Private Sub SettingsGetInt(SettingKey As String) As Int
	Dim Val As Int = SettingsMap.Get(SettingKey)
	Return Val
End Sub

''''

' Set a int setting with a settings key and new value
Private Sub SettingsSetLong(SettingKey As String, NewVal As Long)
	ImpLog.LogInfo("AppVars, setting Long " & SettingKey & " to " & NewVal)
	SettingsMap.Put(SettingKey, NewVal)
End Sub


' Get a int setting for a key
Private Sub SettingsGetLong(SettingKey As String) As Long
	Dim Val As Long = SettingsMap.Get(SettingKey)
	Return Val
End Sub

''''

' Set a boolean setting with a settings key and new value
Private Sub SettingsSetBoolean(SettingKey As String, NewVal As Boolean)
	ImpLog.LogInfo("AppVars, setting Boolean " & SettingKey & " to " & NewVal)
	SettingsMap.Put(SettingKey, NewVal)
End Sub

' Get a boolean setting for a key
Private Sub SettingsGetBoolean(SettingKey As String) As Boolean
	Dim Val As Boolean = SettingsMap.Get(SettingKey)
	Return Val
End Sub


''''

' Set a int setting with a settings key and new value
Private Sub SettingsSetDouble(SettingKey As String, NewVal As Double)
	ImpLog.LogInfo("AppVars, setting Double " & SettingKey & " to " & NewVal)
	SettingsMap.Put(SettingKey, NewVal)
End Sub


' Get a int setting for a key
Private Sub SettingsGetDouble(SettingKey As String) As Double
	Dim Val As Double = SettingsMap.Get(SettingKey)
	Return Val
End Sub

''''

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

' Is the user logged in
Public Sub GetLoggedIn As Boolean
	Return LoggedIn
End Sub

Public Sub SetLoggedIn(NewVal As Boolean)
	LoggedIn = NewVal
End Sub