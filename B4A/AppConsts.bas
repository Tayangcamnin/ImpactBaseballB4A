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
	Public Const APP_BUILD_NUMBER As String = "525"
	
	' The version string to display in the UI.  Will be like this "v1.0.0-dev b19"
	Public Const APP_VER_DISPLAY_STR As String = "v" & APP_VERSION & APP_BUILD_TYPE & " b" & APP_BUILD_NUMBER

	Public Const APP_NAME As String = "coreimpact Baseball"
	Public Const APP_NAME_AND_VER As String = APP_NAME & " " & APP_VER_DISPLAY_STR
	
	' Coach and And DataManager coach constants
	Public Const COACH_SINGLE_ID As String = "C-1"
	Public Const COACH_DATA_VERSION As Int = 1
	Public Const COACH_INVALID_ID As String = "C-0"
	
	' Athlete and Data Manager Athlete consts
	Public Const ATHLETE_DATA_VERSION As Int = 1
	Public Const ATHLETE_INVALID_ID As String = "A-0"
	
	' Org Consts
	'Public Const DEFAULT_ORG_ID As String = "Org-0"
	Public Const INVALID_ORG_ID As String = "Org-0"
	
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
	
	Public Const SESSION_DATA_VER_CUR As Int = 2	' Current version for session data
	Public Const SESSION_DATA_VER_ORIG As Int = 1	' Original version of session data (no extended attributes)
	Public Const SESSION_DATA_VER_EXT As Int = 2	' Extended version of session data (with extended attributes)
	
	Public Const SESSION_INVALID_ID As String = "S-0"
	
	
	' File names of files in the app's assets directory
	Public Const ASSETS_DEFAULT_PROFILE_GENERAL_FILENAME As String = "profile_default_pic_general.png"
	Public Const ASSETS_DEFAULT_PROFILE_HITTING_FILENAME As String = "profile_default_pic_hitting.png"
	Public Const ASSETS_DEFAULT_PROFILE_PITCHING_FILENAME As String = "profile_default_pic_pitching.png"
	Public Const ASSETS_DEFAULT_PROFILE_CAMERA_BUTTON_FILENAME As String = "profile_camera_button.png"
	Public Const ASSETS_DEFAULT_PROFILE_REMOVE_BUTTON_FILENAME As String = "profile_remove_button.png"

	Public Const ASSETS_COMPANY_NAME_LOGO_BLACK_FILENAME As String = "company_name_logo_black.png"
	Public Const ASSETS_COMPANY_NAME_LOGO_WHITE_FILENAME As String = "company_name_logo_white.png"
	Public Const ASSETS_APP_LOGO_BLACK_FILENAME As String = "app_logo_black.png"
	Public Const ASSETS_APP_LOGO_WHITE_FILENAME As String = "app_logo_white.png"
	
	'File names for the images to use on dashboard buttons
	Public Const ASSETS_DASH_RECORD_SESSION_FILENAME As String = "dash_record_session.png"
	Public Const ASSETS_DASH_VIEW_SESSIONS_FILENAME As String = "dash_view_sessions.png"
	Public Const ASSETS_DASH_METRICS_FILENAME As String = "dash_metrics.png"

	' Filenames for the core device images to show during pairing	
	Public Const ASSESTS_DEV_CORE_IMG_IDLE_FILENAME As String = "core_device_idle.png"
	Public Const ASSESTS_DEV_CORE_IMG_CONNECTING_FILENAME As String = "core_device_connecting.png"
	Public Const ASSESTS_DEV_CORE_IMG_CONNECTED_FILENAME As String = "core_device_connected.png"

	Public Const ASSETS_DEMO_DB_FILENAME As String = "demo_db.zip"
	Public Const ASSETS_TOAST_ICON_FILENAME As String = "toast_icon.png"
	Public Const ASSETS_SCORE_BACKGROUND_NONE_FILENAME As String = "score_background_none.png"
	Public Const ASSETS_SCORE_BACKGROUND_VERY_LOW_FILENAME As String = "score_background_very_low.png"
	Public Const ASSETS_SCORE_BACKGROUND_LOW_FILENAME As String = "score_background_low.png"
	Public Const ASSETS_SCORE_BACKGROUND_MED_FILENAME As String = "score_background_med.png"
	Public Const ASSETS_SCORE_BACKGROUND_HIGH_FILENAME As String = "score_background_high.png"
	Public Const ASSETS_SCORE_BACKGROUND_SCALE_FILENAME As String = "score_background_scale.png"
	
	Public MAX_TICKS As Long = 9223372036854775807
	Public MIN_TICKS As Long = -9223372036854775808
	
	Public MAX_INT As Int = 2147483647
	
	' Core Impact Colors to be used throughout app
	Public CORE_IMPACT_GREEN_RGB As Int = Colors.RGB(204, 220, 72)
	Public CORE_IMPACT_GREEN_ARGB As Int = Colors.ARGB(255, 204, 220, 72)
	Public CORE_IMPACT_GREEN_SEMI_TRANS_ARGB As Int = Colors.ARGB(128, 204, 220, 72)
	Public CORE_IMPACT_BLACK_RGB As Int = Colors.RGB(0, 0, 0)
	Public CORE_IMPACT_BLACK_ARGB As Int = Colors.ARGB(255, 0, 0, 0)
	
	' Use for all buttons unless they are a different color to call out some special functionality
	Public DEFAULT_BUTTON_BG_RGB As Int = CORE_IMPACT_GREEN_RGB
	Public DEFAULT_BUTTON_BG_ARGB As Int = CORE_IMPACT_GREEN_ARGB
	Public DEFAULT_BUTTON_TEXT_ARGB As Int = Colors.ARGB(255, 0, 0, 0)
	Public DEFAULT_BUTTON_DISABLED_TEXT_ARGB As Int = Colors.ARGB(255, 200, 200, 200)
	
	Public DEFAULT_COMBO_BG_ARGB As Int = Colors.ARGB(255, 218, 218, 218)
	Public DEFAULT_COMBO_RADIUS As Int = 10
	
	' Most controls should have 10 dip units between other controls and edges.
	' this can be used in calculations that move controls to match screen size
	Public DEFAULT_CONTROL_SPACING As Int = 10dip
	
	' Use for all buttons
	Public DEFAULT_BUTTON_RADIUS As Int = 30
	Public DEFAULT_BUTTON_HEIGHT As Int = 60dip
	

	' Use for spotlight buttons.  These are supposed to stand out from the default buttons
	Public SPOTLIGHT_BUTTON_BG_ARGB As Int = Colors.ARGB(255, 0, 0, 0)
	Public SPOTLIGHT_BUTTON_TEXT_ARGB As Int = Colors.ARGB(255, 255, 255, 255)

	' Use For page background colors
	Public DEFAULT_PAGE_BG_RGB As Int = Colors.RGB(235, 235, 235)
	Public DEFAULT_PAGE_BG_ARGB As Int = Colors.ARGB(255, 235, 235, 235)
	
	Public LIST_ITEM_UNSELECTED_ARGB As Int = Colors.White
	Public List_ITEM_SELECTED_ARGB As Int = CORE_IMPACT_GREEN_ARGB

	' Activation Level for muscles.  These are the different descrete levels a muscle can be in
	' They may be used to index into lists and arrays and are garunteed to be sequential starting at zero
	Public Const MUSCLE_LEVEL_FIRST As Int = 0
	Public Const MUSCLE_LEVEL_INVALID As Int = -1
	Public Const MUSCLE_LEVEL_NONE As Int  = MUSCLE_LEVEL_FIRST + 0
	Public Const MUSCLE_LEVEL_VERY_LOW As Int = MUSCLE_LEVEL_FIRST +1
	Public Const MUSCLE_LEVEL_LOW As Int   = MUSCLE_LEVEL_FIRST + 2
	Public Const MUSCLE_LEVEL_MED As Int   = MUSCLE_LEVEL_FIRST + 3
	Public Const MUSCLE_LEVEL_HIGH As Int  = MUSCLE_LEVEL_FIRST + 4
	Public Const MUSCLE_LEVEL_LAST As Int  = MUSCLE_LEVEL_HIGH
	Public Const MUSCLE_LEVEL_COUNT As Int = MUSCLE_LEVEL_LAST - MUSCLE_LEVEL_FIRST + 1
	
	Public Const MUSCLE_LEVEL_COLOR_TEXT_ARR() As String = Array As String ("Unknown", "Red", "Orange", "Yellow", "Green")
	Public Const MUSCLE_LEVEL_ARGB_ARR() As Int =          Array As Int(Colors.Black, Colors.RGB(200, 32, 30), Colors.RGB(255, 140, 0), Colors.RGB(229, 205, 20), Colors.RGB(94, 182, 90))
	
	' Sensor values above or equal to these threshold values 
	' are classified as high, med, low, very low 
	Public Const SENSOR_HIGH_THRESHOLD As Int     = 89 ' 89 to 100 are HIGH
	Public Const SENSOR_MED_THRESHOLD As Int      = 75 ' 75 to 88 are MED
	Public Const SENSOR_LOW_THRESHOLD As Int      = 60 ' 60 to 74 are LOW
	Public Const SENSOR_VERY_LOW_THRESHOLD As Int = 1  '1 to 59 are VERY_LOW


	' Maximum number of sessions that can be selected for Metrics
	Public Const MAX_METRICS_SESSIONS As Int = 30
	
	Public Const SESSION_NAME_REGEX As String = "^[\w :\-,\.]{1,40}$"
	
	' The 100%x value for the tablet the app was designed for
	Public Const APP_DESIGNED_WIDTH As Int = 1200
	
	' The !00%y value for the tablet the app was designed for
	Public Const APP_DESIGNED_HEIGHT As Int = 1716
	
	' The date the app expires.  The must be in the format "MM/dd/yyyy"
	'Public Const APP_EXPIRATION_DATE_STRING As String = "12/31/2025"
	
	' Some default values for AppVars
	'Public Const SESSIONS_MAX_PER_ATHLETE_DEFAULT As Int = 300				' Default Max number sessions for an athlete
	'Public Const ATHLETES_MAX_DEFAULT As Int = 20							' Default Max number of athletes
	
	Public Const SESSION_MAX_SECS_DEFAULT As Int = 20						' Default Max number of seconds for a session
	Public Const SESSION_EXPORT_INCLUDE_VIDEO_DEFAULT As Boolean = False	' Default setting for exporting video files with sessions
	'Public Const SESSION_EXPORT_AS_ZIP_DEFAULT As Boolean = True			' Default setting for exporting as zip or separate files
	Public Const SESSION_RECORD_SIMULATE_EMG_DEFAULT As Boolean = False     ' Default setting for simulating EMG data when recording session
	Public Const ALLOW_SKIP_PAIRING_DEFAULT As Boolean = False				' Default setting for Allowing the user to skip the pairing page
	Public Const LOG_ENABLED_DEFAULT As Boolean = False						' Default setting for logging enabled in the app
	Public Const LOG_TO_FILE_DEFAULT As Boolean = True						' Default setting for logging to a file rather than the b4a Logs tab
	Public Const VIEW_SESSION_BOTTOM_TRANSPARENT_DEFAULT As Boolean = False	' Default setting for viewing sessions with bottom of screen transparent
	Public Const VIEW_SESSION_ONLY_STATUS_TRANS_DEFAULT As Boolean = False  ' Default setting for only status bar transparent when bottom view session is transparent
	Public Const USE_ENHANCED_SAMPLES_DEFAULT As Boolean = True				' Default setting for viewing sessions with enhanced samples rather than raw samples.
	
	Public Const ENHANCED_SAMPLES_PER_SECOND_DEFAULT As Int = 50.0			' Default number of samples per second for the enhanced samples.
	Public Const USE_MOVING_AVG_FOR_ENHANCED_SAMPLES_DEFAULT As Boolean = True ' Default setting for using moving avg when enhancing samples.
	Public Const ENHANCED_SAMPLES_MOVING_AVG_SECS_DEFAULT As Double = 0.1   ' Default number of seconds to average when calculating moving average for enhanced samples'
	Public Const USE_ENHANCED_SINGLE_MAX_DEFAULT As Boolean = True          ' Default setting that specifies if we should use a single max value to scale enhanced samples
	Public Const USE_ENHANCED_ADAPTIVE_SCALE_DEFAULT As Boolean = True      ' Default setting specifying if we should use adaptive scaling when we declip vs const scale
	Public Const SESS_BRIEF_VER_DEFAULT As Int = 1                          ' the version of the session brief file
	Public Const EULA_ACCEPTED_DEFAULT As Boolean = False					' default setting specifying if the user has accepted the EULA
	Public Const LAST_VIDEO_PLAYER_TOP_DEFAULT As Int = 0					' default setting for the last top for video player.
	
	Public Const EXER_PACK_INSTALLED_DEFAULT As Boolean = False
	Public Const SCOREVIS_PACK_INSTALLED_DEFAULT As Boolean = False
	Public Const FRONTAVATAR_PACK_INSTALLED_DEFAULT As Boolean = False
	Public Const BACKAVATAR_PACK_INSTALLED_DEFAULT As Boolean = False
	Public Const FRONTHEATMAP_PACK_INSTALLED_DEFAULT As Boolean = False
	Public Const BACKHEATMAP_PACK_INSTALLED_DEFAULT As Boolean = False
	Public Const CALIB_DIR_INSTALLED_DEFAULT As Boolean = False
	
	Public Const SENSOR_CONFIG_VERSION_DEFAULT As Int = 2					' default sensor config version.
	
	' To add a new sensor configuration do the following:
	'   - Add one to SENSOR_CONFIG_VER_LAST
	'   - Create a new file in assets directory named "sensor_config_X.text" where X is the new incremented SENSOR_CONFIG_VER_LAST
	'   - Add values to the end of the arrays below for your new sensor configuration
	Public Const SENSOR_CONFIG_VER_FIRST As Int = 0							' the first sensor config version value.  Its not shown in the UI
	Public Const SENSOR_CONFIG_VER_DUAL_GARMENT As Int = 1					' separate garments for hitting/pitching
	Public Const SENSOR_CONFIG_VER_SINGLE_GARMENT As Int = 2				' single garment for pitching and hitting
	Public Const SENSOR_CONFIG_VER_LAST As Int = 2							' The last sensor config version
	Public Const SENSOR_CONFIG_VER_INVALID As Int = SENSOR_CONFIG_VER_FIRST - 1    ' an invalid sensor config version
	Public Const SENSOR_CONFIG_VER_SHORT_DESC() As String = Array As String ("Unknown", "Dual garment", "Single garment")
	Public Const SENSOR_CONFIG_VER_LONG_DESC() As String = Array As String ("Unknown", "Separate pitching and hitting garments.  Pre H2 2025.", "Single garment for pitching and hitting.  Introduced H2 2025.")
	Public Const SENSOR_CONFIG_VER_SHOW_IN_UI() As Boolean  = Array As Boolean (False, True, True)

	Public Const BATTERY_LEVEL_WARN_DEFAULT As Int = 20						' default battery level for which a warning is shown if level is below this percentage
	
	Public Const MIN_CAMERA_ASPECT_RATIO_SCORE_DEFAULT As Double = "0.94"	' default minimum aspect ratio match for camera when picking a camera to record with.
	
	Public Const SCOREVIS_PACK_SUBDIR As String = "scorevis_pack"
	Public Const SCOREVIS_PACK_ZIP_FILE_NAME As String = "scorevis_pack.zip"
	
	' Score scale variant consts
	Public Const SCORE_SCALE_BASE_FILE_NAME As String = "score_scale.png"   ' score scale variants should be named X_score_scale.png where X is the variant number.
	Public Const SCORE_SCALE_VARIANT_FIRST As Int = 0
	Public Const SCORE_SCALE_VARIANT_LAST As Int = 5
	
	' Name of the file that contains multipliers for each muscle.
	' Its a CSV file per CsvHelper module it has a version and optional comments.
	Public Const CALIB_MULTIPLIERS_FILE_NAME As String = "app_calibration_multipliers.txt"
	
	' Name of the file that contains the default calibration data.  This is used 
	' when athletes don't have an individual calibration, or to fill in any missing
	' calibration data for muscles in athletes individual calibration 
	Public Const CALIB_DEFAULT_FILE_NAME As String = "app_calibration_default.txt"
	
	' Stores the options for session length
	Public Const SESSION_MAX_SECS_LIST() As String = Array As String ("Single Swing", "1 Minute", "2 Minutes", "15 Minutes", "30 Minutes")
	Public Const SESSION_MAX_SECS_VALUES() As Int = Array As Int(20, 60, 120, 900, 1800)
	
	
	' Score visualization stuff
	' To add a new variant do the following
	' Add a const to this list and adjust the SCOREVIS_VARIANT_LAST
	' Add the bitmap files to the files directory named n_score_background_xxx.png  where n is the number added 
	'   and xxx is none, very_low, low, med, high.  Each bitmap should be square, typically 200x200 but any square is ok
	' Add a value to the SCOREVIS_VERT_FACTOR_ARR 
	' Add a value to the SCOREVIS_FONT_SIZE_FACTOR_ARR
	' Add a value to the SCOREVIS_FONT_COLOR_ARR for the color of the score
	Public Const SCOREVIS_VARIANT_FIRST As Int				= 0
	Public Const SCOREVIS_VARIANT_CIRCLE_WITH_SCORE As Int 	= 0 	
	Public Const SCOREVIS_VARIANT_ROUND_SQUARE As Int		= 1		
	Public Const SCOREVIS_VARIANT_CIRCLE_ONLY As Int 		= 2		
	Public Const SCOREVIS_VARIANT_FANCY_CIRCLE As Int 		= 3
	Public Const SCOREVIS_VARIANT_MEDALIAN As Int 			= 4
	Public Const SCOREVIS_VARIANT_SIMPLE_GAUGE As Int		= 5
	Public Const SCOREVIS_VARIANT_SHIELD_GAUGE As Int		= 6
	Public Const SCOREVIS_VARIANT_SHIELD_NEEDLE As Int		= 7
	Public Const SCOREVIS_VARIANT_CAPSULE_FLUID As Int		= 8
	Public Const SCOREVIS_VARIANT_HEX_EQUALIZER As Int		= 9
	Public Const SCOREVIS_VARIANT_FAT_POINTER As Int 		= 10

	Public Const SCOREVIS_VARIANT_LAST As Int 				= 10
	Public Const SCOREVIS_VARIANT_DEFAULT As Int            = SCOREVIS_VARIANT_ROUND_SQUARE
	
	' indicates where the center of the score label should be verticall within the image.
	
	' how far down in the visualization should the center of the text (score number) be for the variant. 
	' Value of 0.5 is centered vertically, greater than that and it moves down
	Public SCOREVIS_VERT_FACTOR_ARR() As Double = Array As Double(0.55, 0.5, 0.5, 0.5, 0.5, 0.60, 0.55, 0.60, 0.52, 0.5, 0.70)

	' how far to the right in visualization should the center of the text (score number) be for the variant.
	' Value of 0.5 is centered horizontally, greater than that and it moves to the right
	Public SCOREVIS_HORIZ_FACTOR_ARR() As Double = Array As Double(0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5)

	
	' how big should the font be for the variant.  1.0 means the font should be the "normal" size determined by ScoreVis
	Public SCOREVIS_FONT_SIZE_FACTOR_ARR() As Double = Array As Double(1.0, 1.0, 1.0, 1.0, 0.9, 0.5, 0.6, 0.7, 0.6, 0.9, 0.57)
	
	' what color should the score number text be for the variant
	Public SCOREVIS_FONT_COLOR_ARR() As Int = Array As Int(Colors.Black, Colors.Black, Colors.Black, Colors.Black, Colors.Black, Colors.Black, Colors.Black, Colors.ARGB(255, 220, 220, 220), Colors.Black, Colors.ARGB(255, 220, 220, 220), Colors.Black)
	

	Public Const SCORE_VIEW_SESS_SHOW_SCORE_SCALE_DEFAULT As Boolean = False ' Default setting for showing the scale in viewsession page.
	Public Const SCORE_VIEW_SESS_SCORE_ON_SCALE_DEFAULT As Boolean = False   ' Default setting for placing the score right on top of the scale on viewsession page.
	Public Const SCORE_VIEW_SESS_SHOW_SCALE_INDICATOR_DEFAULT As Boolean = True ' Default setting that determines if the scale indicator is shown on view settings page.
	Public Const SCORE_VIEW_SESS_SCALE_VARIANT_DEFAULT As Int = 4			' the default scale variant on view session page. must be between SCORE_SCALE_VARIANT_FIRST and SCORE_SCALE_VARIANT_LAST
	Public Const INTRO_MUTE_DEFAULT As Boolean = False

	Public Const CALIB_USE_DEFAULT_DEFAULT As Boolean = False
	Public Const CALIB_AFTER_PAIR_DEFAULT As Boolean = True
	Public Const PROMPT_IF_NO_ATHLETE_CALIB_DEFAULT As Boolean = True
	Public Const CALIB_MOVING_AVG_NUM_SAMPLES_DEFAULT As Int = 5
	Public Const CALIB_ENABLE_MULTIPLIERS_DEFAULT As Boolean = True
	Public Const BIOMETRIC_ENABLE_DEFAULT As Boolean = False
	Public Const LANDSCAPE_RECORD_SESSION_DEFAULT As Boolean = False
	Public Const AUTO_CAPITAL_NAMES_DEFAULT As Boolean = True

	' Lowest calibration value that will be used. Values below this are considered 0, ie not calibrated
	Public Const CALIB_LOWEST_MAX_OK As Float = 0.01
	
	' The slot to use when reading/writing the device flag
	' it can only be 1 or 2
	Public Const CALIB_DEV_FLAG_MAJOR_VER_SLOT As Int = 1
	Public Const CALIB_DEV_FLAG_MINOR_VER_SLOT As Int = 2

	' Product IDs the product ID is encoded in the license key
	Public Const PRODUCT_ID_FIRST As Int = 0
	Public Const PRODUCT_ID_BASEBALL_SILVER As Int = 0
	Public Const PRODUCT_ID_BASEBALL_GOLD As Int = 1
	Public Const PRODUCT_ID_BASEBALL_DIAMOND As Int = 2
	Public Const PRODUCT_ID_LAST As Int = 2

	' values that go with the product IDs
	Public PROD_ATHLETE_MAX_ARR() As Int = Array As Int(2147483647, 2147483647, 2147483647)
	Public PROD_SESS_PER_ATHLETE_ARR()  As Int = Array As Int(2147483647, 2147483647, 2147483647)
	Public PROD_TIER_NAME_ARR() As String = Array As String("Silver", "Gold", "Diamond")

End Sub