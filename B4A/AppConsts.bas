B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=12.8
@EndOfDesignText@
'Code module AppConsts (Application constants
' These are constants that can be used througout the application


'Subs in this code module will be accessible from all modules.
Sub Process_Globals
	'These global variables will be declared once when the application starts.
	'These variables can be accessed from all modules.
	
	Public Const CORE_IMPACT_URL As String = "www.coreimpactinc.com"
	
	' components of the version string to display
	Public Const APP_MAJOR_VERSION_NUM As Int = 1
	Public Const APP_MINOR_VERSION_NUM As Int = 0
	Public Const APP_PATCH_VERSION_NUM As Int = 0
	
	Public Const APP_BUILD_TYPE_DEVELOPMENT As String = "-dev"
	Public Const APP_BUILD_TYPE_RELEASE_CANDIDATE As String = "-rc"
	Public Const APP_BUILD_TYPE_BETA As String = "-beta"
	Public Const APP_BUILD_TYPE_ALPHA As String = "-alpha"
	Public Const APP_BUILD_TYPE_PRODUCTION As String = ""
	
	Public Const APP_VERSION As String = APP_MAJOR_VERSION_NUM & "." & APP_MINOR_VERSION_NUM & "." & APP_PATCH_VERSION_NUM
	Public Const APP_BUILD_TYPE As String = APP_BUILD_TYPE_DEVELOPMENT
	Public Const APP_BUILD_NUMBER As String = "74"
	
	' The version string to display in the UI.  Will be like this "v1.0.0-dev b19"
	Public Const APP_VER_DISPLAY_STR As String = "v" & APP_VERSION & APP_BUILD_TYPE & " b" & APP_BUILD_NUMBER

	Public Const APP_NAME As String = "Impact Baseball"
	Public Const APP_NAME_AND_VER As String = APP_NAME & " " & APP_VER_DISPLAY_STR
	
	' Coach and And DataManager coach constants
	Public Const COACH_SINGLE_ID As String = "C-1"
	Public Const COACH_DATA_VERSION As Int = 1
	Public Const COACH_INVALID_ID As String = "C-0"
	
	' Athlete and Data Manager Athlete consts
	Public Const ATHLETE_DATA_VERSION As Int = 1
	Public Const ATHLETE_INVALID_ID As String = "A-0"
	
	' Org Consts
	Public Const DEFAULT_ORG_ID As String = "Org-0"
	
	Public Const MOTION_FIRST_VALUE As Int = 1
	Public Const MOTION_PITCHING As Int    = MOTION_FIRST_VALUE + 0
	Public Const MOTION_HITTING As Int     = MOTION_FIRST_VALUE + 1
	Public Const MOTION_LAST_VALUE As Int  = MOTION_HITTING
	Public Const MOTION_UNKNOWN As Int     = 0
	
	Public Const HANDED_FIRST_VALUE As Int = 1
	Public Const HANDED_RIGHT As Int       = HANDED_FIRST_VALUE + 0
	Public Const HANDED_LEFT As Int        = HANDED_FIRST_VALUE + 1
	Public Const HANDED_LAST_VALUE As Int  = HANDED_LEFT
	Public Const HANDED_UNKNOWN As Int     = 0
	
	Public Const SESSION_DATA_VERSION As Int = 1
	Public Const SESSION_INVALID_ID As String = "S-0"
	
	
	' File names of files in the app's assets directory
	Public Const ASSETS_DEFAULT_PROFILE_GENERAL_FILENAME As String = "profile_default_pic_hitting.png"
	Public Const ASSETS_DEFAULT_PROFILE_HITTING_FILENAME As String = "profile_default_pic_hitting.png"
	Public Const ASSETS_DEFAULT_PROFILE_PITCHING_FILENAME As String = "profile_default_pic_pitching.png"
	
	Public MAX_TICKS As Long = 9223372036854775807
	Public MIN_TICKS As Long = -9223372036854775808
	
End Sub