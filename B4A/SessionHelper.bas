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
	
	'------------------------------------------------------------------------
	' Terminology
	'------------------------------------------------------------------------
	' Universal Muscle ID:
	' This is a single Int that can be used to identify a muscle sensor from either the top
	' or bottom garment core.  If you know a muscle sensor index and if it came from the top or bottom garment
	' then you can create a universal ID for it.  Also if you have universal muscle ID you can determine if it came
	' from the top or bottom and which sensor it came from.  Note that the Universal IDs are only universal
	' within a sensor configuration and only for one motion (Pitching or Hitting)  a universal muscle ID may 
	' represent different muscles for different sensor configs and/or different motions
	' UNIVERSAL_MUSCLE_ID_INVALID is an invalid value
	'
	' Sensor ID or Sensor Index:
	' This is an Int between 0 and SESSION_TOP_NUM_SENSORS-1 for top sensors or
	' between 0 and SESSION_BOTTOM_NUM_SENSORS-1.  When a sample is read from the top or bottom core
	' it will provide values for each sensor in an array and the index of the value is what indicates
	' which sensor each sample came from.
	
	' Top Sensor ID or Top Sensor Index:
	' This is a Sensor ID from the top (shirt) garment's core device
	
	' Bottom Sensor ID or Bottom Sensor Index:
	' This is a Sensor ID from the bottom (pants) garment's core device

	' Muscle Name ID:
	' Is a string that uniquely identifies a muscle that is supported by the app
	' The valid MuscleNameIds are in the constants MUSCLE_NAME_XXX in this file.
	' Not every supported muscle in this set of muscles needs to be configured for
	' For or even have a corresponding sensor in the garments.  But this set of muscles
	' are the only muscles possible to configure and the only muscles for which
	' the avatars have corresponding color levels.  This is used as a key to get other info
	' for a muscle.  If MuscleNameIds are changed via the MUSCLE_NAME_ID_XXX consts
	' then contents of the sensor_config_X.txt files in the Assets dir must be changed to match
	
	' Muscle Display Name or Display Name:
	' Is the name for a muscle that is suitable to display to the user.  It should also be unique 
	' but should be clear and consise for user so it can be displayed in a list or dropdown
	'------------------------------------------------------------------------
	
	' Invalid value for universal muscle IDs
	Public Const UNIVERSAL_MUSCLE_ID_INVALID As Int = -1

	Public Const SESSION_DEFAULT_VIDEO_FILE_NAME As String = "SessionVideo.mp4"
	
	' Number of sensors per core and hence the number of data values per sample
	Public Const SESSION_TOP_NUM_SENSORS As Int = 16
	Public Const SESSION_BOTTOM_NUM_SENSORS As Int = 16
	
	' Top Sensor definitions from 0 to SESSION_TOP_NUM_SENSORS-1
	' These can be used as indcies into the data values in the 
	' TopSensorList in the session.  Note a few of the top sensor
	' definitions share the same values usch as right bicept and 
	' right peck.  The type of session hitting or pitching must be known
	' to know how to interpret the data at that index and map it to a muscle
	Private Const TOP_SEN_FIRST As Int  = 0  ' First sensor
	Public Const TOP_SEN_INVALID As Int = -1 ' an invalid Sensor ID
	
	' Single garment model constants for top (shirt)
	Private TOP_SEN_LF_LOW_AB As Int  = TOP_SEN_FIRST + 0  '1  in doc, aka oblique. Left Lower Ab
	Private TOP_SEN_RT_LOW_AB As Int  = TOP_SEN_FIRST + 1  '2  in doc, aka oblique. Right Lower Ab
	Private TOP_SEN_RT_TRAP As Int    = TOP_SEN_FIRST + 2  '3  in doc, Right Trap
	Private TOP_SEN_RT_PECK As Int    = TOP_SEN_FIRST + 3  '4  in doc, Right Peck
	Private TOP_SEN_RT_BICEPT As Int  = TOP_SEN_FIRST + 4  '5  in doc, Right Bicept
	Private TOP_SEN_RT_DELT As Int    = TOP_SEN_FIRST + 5  '6  in doc, Right Deltoid
	Private TOP_SEN_RT_TRICEPT As Int = TOP_SEN_FIRST + 6 ' 7  in doc, Right Tricept
	Private TOP_SEN_RT_FOREARM As Int = TOP_SEN_FIRST + 7  '8  in doc, Right Forearm
	Private TOP_SEN_LF_TRAP As Int    = TOP_SEN_FIRST + 8  '9 in doc, Left Trap
	Private TOP_SEN_LF_TRICEPT As Int = TOP_SEN_FIRST + 9  '10  in doc, Left Tricept
	Private TOP_SEN_LF_FOREARM As Int = TOP_SEN_FIRST + 10 '11 in doc, Left Forearm
	' What is    TOP_SEN_XXXXXXX As Int      TOP_SEN_FIRST + 11 '12 in doc, ???
	Private TOP_SEN_LF_DELT As Int    = TOP_SEN_FIRST + 12 '13 in doc, Left Deltoid
	Private TOP_SEN_LF_BICEPT As Int  = TOP_SEN_FIRST + 13 '14 in doc, Left Bicept
	Private TOP_SEN_LF_PECK As Int    = TOP_SEN_FIRST + 14 '15 in doc, Left Peck
	' No longer valid: TOP_SEN_LF_UP_AB and TOP_SEN_RT_UP_AB
	Private TOP_SEN_LF_UP_AB As Int = TOP_SEN_INVALID
	Private TOP_SEN_RT_UP_AB As Int = TOP_SEN_INVALID
	

' Two garment model (one for pitching and one for hitting) constants for top garment (shirt)
'	Public Const TOP_SEN_LF_LOW_AB As Int  = TOP_SEN_FIRST + 0 ' 1 in doc, aka oblique.Hitting.. Left Lower Ab
'	Public Const TOP_SEN_RT_LOW_AB As Int  = TOP_SEN_FIRST + 1 ' 2 in doc, aka oblique.Hitting.. Right Lower Ab
'	' What is    TOP_SEN_XXXXXXX As Int      TOP_SEN_FIRST + 2 ' 3 in doc?
'	Public Const TOP_SEN_RT_UP_AB As Int   = TOP_SEN_FIRST + 3 ' 4 in doc, aka just ab.......... Right Upper Ab
'	Public Const TOP_SEN_RT_BICEPT As Int  = TOP_SEN_FIRST + 4 ' 5 in doc, Pitching only........ Right Bicept
'	Public Const TOP_SEN_RT_PECK As Int    = TOP_SEN_FIRST + 4 ' 5 in doc, Hitting only......... Right Peck
'	Public Const TOP_SEN_RT_FOREARM As Int = TOP_SEN_FIRST + 5 ' 6 in doc....................... Right Forearm
'	Public Const TOP_SEN_RT_TRAP As Int    = TOP_SEN_FIRST + 6 ' 7 in doc. Hitting Only......... Right Trap
'	Public Const TOP_SEN_RT_TRICEPT As Int = TOP_SEN_FIRST + 6 ' 7 in doc. Pitching Only........ Right Tricept
'	Public Const TOP_SEN_RT_DELT As Int    = TOP_SEN_FIRST + 7 ' 8 in doc....................... Right Deltoid
'	' What is    TOP_SEN_XXXXXXX As Int      TOP_SEN_FIRST + 8 ' 9 in doc?
'	Public Const TOP_SEN_LF_TRAP As Int    = TOP_SEN_FIRST + 9 ' 10 in doc. Hitting Only........ Left Trap
'	Public Const TOP_SEN_LF_TRICEPT As Int = TOP_SEN_FIRST + 9 ' 10 in doc. Pitching Only....... Left Tricept
'	Public Const TOP_SEN_LF_DELT As Int    = TOP_SEN_FIRST + 10 ' 11 in doc..................... Left Deltoid
'	' What is    TOP_SEN_XXXXXXX As Int      TOP_SEN_FIRST + 11 ' 12 in doc?
'	Public Const TOP_SEN_LF_FOREARM As Int = TOP_SEN_FIRST + 12 ' 13 in doc..................... Left Forearm
'	Public Const TOP_SEN_LF_BICEPT As Int  = TOP_SEN_FIRST + 13 ' 14 in doc, Pitching Only...... Left Bicept
'	Public Const TOP_SEN_LF_PECK As Int    = TOP_SEN_FIRST + 13 ' 14 in doc, Hitting Only....... Left Peck
'	Public Const TOP_SEN_LF_UP_AB As Int   = TOP_SEN_FIRST + 14 ' 15 in doc, aka just ab ....... Left Upper Ab
'	' What is    TOP_SEN_XXXXXXX As Int      TOP_SEN_FIRST + 15 ' 16 in doc?
'								   
	Public Const TOP_SEN_LAST As Int  = SESSION_TOP_NUM_SENSORS-1        ' last sensor,  but its unknown
	Public Const TOP_SEN_COUNT As Int = TOP_SEN_LAST - TOP_SEN_FIRST + 1 ' number of possible top sensors


	' Bottom Sensor muscle definitions
	' These can be used as indcies into the data values in the
	' Bottom SensorList in the session.  Note a few of the sensor values
	' only apply to hitting or only to pitching motions
	' so the type of session must be known in order to translate the sensor
	' values to appropriate muscles
	Public Const BOT_SEN_FIRST As Int  = 0  ' First sensor
	Public Const BOT_SEN_INVALID As Int = -1 ' an invalid Sensor ID
	
' Two garment model (one for pitching and one for hitting) constants for bottom garment (pants)
'	' What is    BOT_SEN_XXXXXXX As Int         BOT_SEN_FIRST + 0 ' 1 in doc?
'	Public Const BOT_SEN_RT_THIGH As Int      = BOT_SEN_FIRST + 1 ' 2 in doc. AKA Rectus Femoris.. Right Thigh
'	Public Const BOT_SEN_LF_BACK_THIGH As Int = BOT_SEN_FIRST + 2 ' 3 in doc. AKA Femoris in doc.. Left Back Thigh
'	Public Const BOT_SEN_RT_TIB As Int        = BOT_SEN_FIRST + 3 ' 4 in doc, Pitching only ...... Right Tibialis
'	Public Const BOT_SEN_RT_CALF As Int       = BOT_SEN_FIRST + 4 ' 5 in doc, Pitching only ...... Right Calf
'	Public Const BOT_SEN_RT_BACK_THIGH As Int = BOT_SEN_FIRST + 5 ' 6 in doc. AKA Femoris in doc.. Right Back thigh
'	Public Const BOT_SEN_LF_GLUTE As Int      = BOT_SEN_FIRST + 6 ' 7 in doc...................... Left Glute
'	Public Const BOT_SEN_RT_GLUTE As Int      = BOT_SEN_FIRST + 7 ' 8 in doc...................... Right Glute
'	Public Const BOT_SEN_LF_TIB As Int        = BOT_SEN_FIRST + 8 ' 9 in doc, Pitching only....... Left Tibialis
'	Public Const BOT_SEN_LF_THIGH As Int      = BOT_SEN_FIRST + 9 ' 10 in doc AKA Rectus Femoris.. Left Thigh
'	' What is    BOT_SEN_XXXXXXX As Int         BOT_SEN_FIRST + 10 '11 in doc?
'	Public Const BOT_SEN_LF_CALF As Int       = BOT_SEN_FIRST + 11 '12 in doc, Pitching only ..... Left Calf
'	' What is    BOT_SEN_XXXXXXX As Int         BOT_SEN_FIRST + 12 '13 in doc?
'	' What is    BOT_SEN_XXXXXXX As Int         BOT_SEN_FIRST + 13 '14 in doc?
'	' What is    BOT_SEN_XXXXXXX As Int         BOT_SEN_FIRST + 14 '15 in doc?
'	' What is    BOT_SEN_XXXXXXX As Int         BOT_SEN_FIRST + 15 '16 in doc?

' Single garment model (blue samples) consts for bottom garment (pants)
	' What is    BOT_SEN_XXXXXXX As Int         BOT_SEN_FIRST + 0 ' 1 in doc?
	Private BOT_SEN_RT_THIGH As Int      = BOT_SEN_FIRST + 1 ' 2 in doc. AKA Rectus Femoris.. Right Thigh
	Private BOT_SEN_LF_BACK_THIGH As Int = BOT_SEN_FIRST + 2 ' 3 in doc. AKA Femoris in doc.. Left Back Thigh
	'What is    BOT_SEN_XXXXXXX As Int        = BOT_SEN_FIRST + 3 ' 4 in doc, Pitching only ...... Right Tibialis
	'What is    BOT_SEN_XXXXXXX As Int        = BOT_SEN_FIRST + 4 ' 5 in doc, Pitching only ...... Right Calf
	Private BOT_SEN_RT_BACK_THIGH As Int = BOT_SEN_FIRST + 5 ' 6 in doc. AKA Femoris in doc.. Right Back thigh
	Private BOT_SEN_LF_GLUTE As Int      = BOT_SEN_FIRST + 6 ' 7 in doc...................... Left Glute
	Private BOT_SEN_RT_GLUTE As Int      = BOT_SEN_FIRST + 7 ' 8 in doc...................... Right Glute
	'What is    BOT_SEN_XXXXXXX As Int          BOT_SEN_FIRST + 8 ' 9 in doc, ?
	Private BOT_SEN_LF_THIGH As Int      = BOT_SEN_FIRST + 9 ' 10 in doc AKA Rectus Femoris.. Left Thigh
	'What is    BOT_SEN_XXXXXXX As Int          BOT_SEN_FIRST + 10 '11 in doc, ?
	'What is    BOT_SEN_XXXXXXX As Int          BOT_SEN_FIRST + 11 '12 in doc, ?
	'What is    BOT_SEN_XXXXXXX As Int          BOT_SEN_FIRST + 12 '13 in doc, ?
	'What is    BOT_SEN_XXXXXXX As Int          BOT_SEN_FIRST + 13 '14 in doc, ?
	'What is    BOT_SEN_XXXXXXX As Int          BOT_SEN_FIRST + 14 '15 in doc, ?
	'What is    BOT_SEN_XXXXXXX As Int          BOT_SEN_FIRST + 15 '16 in doc, ?
	' no longer valid: BOT_SEN_RT_TIB, BOT_SEN_LF_TIB, BOT_SEN_RT_CALF, BOT_SEN_LF_CALF
	Private BOT_SEN_RT_TIB As Int = BOT_SEN_INVALID
	Private BOT_SEN_LF_TIB As Int = BOT_SEN_INVALID
	Private BOT_SEN_RT_CALF As Int = BOT_SEN_INVALID
	Private BOT_SEN_LF_CALF As Int = BOT_SEN_INVALID
	
	Public Const BOT_SEN_LAST As Int  = SESSION_BOTTOM_NUM_SENSORS-1        ' last muscle, but its known
	Public Const BOT_SEN_COUNT As Int = BOT_SEN_LAST - BOT_SEN_FIRST + 1    ' number of possible bottom sensors
	
	' All the muscle name Ids  These are Unique IDs for each supported muscle.
	' Not all supported muscles must be configured as an actively configured muscle
	Public Const MUSCLE_NAME_ID_LF_AB As String = "Left Ab"
	Public Const MUSCLE_NAME_ID_LF_BACK_THIGH As String = "Left Back Thigh"
	Public Const MUSCLE_NAME_ID_LF_DELT As String = "Left Delt"
	Public Const MUSCLE_NAME_ID_LF_FOREARM As String = "Left Forearm"
	Public Const MUSCLE_NAME_ID_LF_FRONT_THIGH As String = "Left Front Thigh"
	Public Const MUSCLE_NAME_ID_LF_GLUTE As String = "Left Glute"
	Public Const MUSCLE_NAME_ID_LF_OBLIQUE As String = "Left Oblique"
	Public Const MUSCLE_NAME_ID_LF_PEC As String = "Left Pec"
	Public Const MUSCLE_NAME_ID_LF_TRAP As String = "Left Trap"
	Public Const MUSCLE_NAME_ID_LF_BICEPT As String = "Left Bicept"
	Public Const MUSCLE_NAME_ID_LF_TRICEPT As String = "Left Tricept"
	Public Const MUSCLE_NAME_ID_LF_TIB As String = "Left Tib"
	Public Const MUSCLE_NAME_ID_LF_CALF As String = "Left Calf"
	
	Public Const MUSCLE_NAME_ID_RT_AB As String = "Right Ab"
	Public Const MUSCLE_NAME_ID_RT_BACK_THIGH As String = "Right Back Thigh"
	Public Const MUSCLE_NAME_ID_RT_DELT As String = "Right Delt"
	Public Const MUSCLE_NAME_ID_RT_FOREARM As String = "Right Forearm"
	Public Const MUSCLE_NAME_ID_RT_FRONT_THIGH As String = "Right Front Thigh"
	Public Const MUSCLE_NAME_ID_RT_GLUTE As String = "Right Glute"
	Public Const MUSCLE_NAME_ID_RT_OBLIQUE As String = "Right Oblique"
	Public Const MUSCLE_NAME_ID_RT_PEC As String = "Right Pec"
	Public Const MUSCLE_NAME_ID_RT_TRAP As String = "Right Trap"
	Public Const MUSCLE_NAME_ID_RT_BICEPT As String = "Right Bicept"
	Public Const MUSCLE_NAME_ID_RT_TRICEPT As String = "Right Tricept"
	Public Const MUSCLE_NAME_ID_RT_TIB As String = "Right Tib"
	Public Const MUSCLE_NAME_ID_RT_CALF As String = "Right Calf"
	
	
	' Map the Top sensor Ids (indices) (0 to SESSION_TOP_NUM_SENSORS) to the Front avatar muscle IDs from FrontAvatarHelper.FT_XXX
	Private TopSensorIdToFrontAvatarHittingMap As Map
	Private TopSensorIdToFrontAvatarPitchingMap As Map
	Private TopSensorIdToFrontAvatarDefaultMap As Map = Null
	
	' Map the Top sensor Ids (indices) (0 to SESSION_TOP_NUM_SENSORS) to the Back avatar muscle IDs from BackAvatarHelper.BK_XXX
	Private TopSensorIdToBackAvatarHittingMap As Map
	Private TopSensorIdToBackAvatarPitchingMap As Map	
	Private TopSensorIdToBackAvatarDefaultMap As Map = Null

	' Map the bottom sensor Ids (indices) (0 to SESSION_BOTTOM_NUM_SENSORS) to the Front avatar muscle IDs from FrontAvatarHelper.FT_XXX
	Private BottomSensorIdToFrontAvatarHittingMap As Map
	Private BottomSensorIdToFrontAvatarPitchingMap As Map
	Private BottomSensorIdToFrontAvatarDefaultMap As Map = Null

	' Map the bottom sensor Ids (indices) (0 to SESSION_BOTTOM_NUM_SENSORS) to the Back avatar muscle IDs from BackAvatarHelper.BK_XXX
	Private BottomSensorIdToBackAvatarHittingMap As Map
	Private BottomSensorIdToBackAvatarPitchingMap As Map
	Private BottomSensorIdToBackAvatarDefaultMap As Map = Null
	
	' The Keys For these maps are are universal muscle Ids
	' The Values for these maps are the Muscle Name Ids.
	Private UnivMuscleIdToMuscleNameIdHittingMap As Map
	Private UnivMuscleIdToMuscleNameIdPitchingMap As Map
	Private UnivMuscleIdToMuscleNameIdDefaultMap As Map = Null
	
	' Muscle Name Id String is key and Universal muscle Id is the value for these
	Private MuscleNameIdToUnivMuscleIdHittingMap As Map
	Private MuscleNameIdToUnivMuscleIdPitchingMap As Map
	Private MuscleNameIdToUnivMuscleIdDefaultMap As Map = Null
	
	' Session Import/Export filename suffixes that are appended onto
	' the base file name when importing and exporting a session
	Private SESS_EXP_HEAD_SUFIX As String = "_header.txt"
	Private SESS_EXP_TOP_SUFIX As String = "_top.csv"
	Private SESS_EXP_TOP_ENHANCED_SUFIX As String = "_top_enh.csv"
	Private SESS_EXP_BOT_SUFIX As String = "_bottom.csv"
	Private SESS_EXP_BOT_ENHANCED_SUFIX As String = "_bottom_enh.csv"
	Private SESS_EXP_VID_SUFIX As String = "_vid.mp4"
	Private SESS_EXP_SESS_SUFIX As String = "_all.zip"
	
	
	' Session import/export Header file fields that are within the session class
	Dim Const KEY_SESS_EXP_TICKS As String = "DateTimeTicks"
	Dim Const KEY_SESS_EXP_NAME As String = "Name"
	Dim Const KEY_SESS_EXP_SESS_ID As String = "SessionId"
	Dim Const KEY_SESS_EXP_SESS_ATH_ID As String = "SessionAthleteId"
	Dim Const KEY_SESS_EXP_SESS_DATA_VER As String = "SessionDataVersion"
	Dim Const KEY_SESS_EXP_IS_HITTING As String = "IsMotionHitting"
	Dim Const KEY_SESS_EXP_IS_PITCHING As String = "IsMotionPitching"
	Dim Const KEY_SESS_EXP_IS_LEFT_HANDED As String = "IsLeftHanded"
	Dim Const KEY_SESS_EXP_IS_RIGHT_HANDED As String = "IsRightHanded"
	Dim Const KEY_SESS_EXP_DB_VID_FILENAME As String = "VideoFileName"
	Dim Const KEY_SESS_EXP_SENSOR_CONFIG_VER As String = "SensorConfigVersion"
	
	' Session import/export header file fields that are meta data.
	' Meta data fields are not meant to be imported back in but are there for
	' conveying extra info about the exported data or for reability and convience
	Dim Const KEY_SESS_EXP_EXPORTED_VIDEO_FILENAME As String = "ExportedVideoFileName"
	Dim Const KEY_SESS_EXP_EXPORTED_TOP_SAMPLES_FILENAME As String = "ExportedTopFileName"
	Dim Const KEY_SESS_EXP_EXPORTED_BOTTOM_SAMPLES_FILENAME As String = "ExportedBottomFileName"
	Dim Const KEY_SESS_EXP_EXTRA_SESS_DATE As String = "FormatedSessionDate"
	Dim Const KEY_SESS_EXP_EXTRA_SESS_TIME As String = "FormatedSessionTime"
	Dim Const KEY_SESS_EXP_EXTRA_SESS_DURATION_READABLE As String = "SessionDurationReadable"
	
	Dim Const KEY_SESS_EXP_EXTRA_SESS_DURATION_TICKS As String = "SessionDurationTicks"
	Dim Const KEY_SESS_EXP_EXTRA_APP_VER As String = "AppVersion"
	
	Dim Const KEY_SESS_EXP_EXTRA_SESS_ENHANCED_USE_MOVING_AVG As String = "EnhancedSamplesUseMovingAvg"
	Dim Const KEY_SESS_EXP_EXTRA_SESS_ENHANCED_MOVING_AVG_SECS As String = "EnhancedSamplesMovingAvgSeconds"

	
	Private AllMuscleNameIdsSet As B4XSet				' set of all muscle name IDs that are supported
	Private TopMuscleNameIdsSet As B4XSet				' Set of all top muscles that are supported
	Private BottomMuscleNameIdsSet As B4XSet			' Set of all bottom muscles that are supported
	Private MuscleNameIdToFrontAvatarMap As Map 		' Map of muscle name id strings to front avatar muscles in FrontAvatarHelper
	Private MuscleNameIdToBackAvatarMap As Map  		' Map of muscle name id strings to back avatar muscles in BackAvatarHelper
	Private MuscleNameIdToMuscleDisplayNameMap As Map 	' Map of muscle name id strings to a display name suitable for the user
	Private MuscleDisplayNameToMuscleNameIdMap As Map 	' map of muscle display name strings to muscle name id strings

	Private CURRENT_SENSOR_CONFIG_FILE_FORMAT_VERSION As Int = 1
	Private SENSOR_CONFIG_BASE_FILENAME As String = "sensor_config"
	Private SENSOR_CONFIG_EXTENSION As String = ".txt"
	Private SENSOR_CONFIG_FILENAME As String = "sensor_config.txt"
	Private SENSOR_CONFIG_DEFAULT_FILENAME As String = "sensor_config_2.txt"
	Private SENSOR_CONFIG_DEFAULT_DIR As String
	Private SENSOR_CONFIG_DIR As String
	
	' Keys for the extended data map go here.  These are public so that the
	' session can access them and they are in this file so that import/export 
	' subroutines can access them
	Public Const EXT_KEY_SESS_SENSOR_CONFIG_VER As String = "SensorConfigVersion"

	
End Sub

Public Sub InitSessionHelper
	
	' initialize the muscle name id to front avatar map
	If (Not(MuscleNameIdToFrontAvatarMap.IsInitialized)) Then
		MuscleNameIdToFrontAvatarMap.Initialize
		
		' Front Left Muscles
		MuscleNameIdToFrontAvatarMap.Put(MUSCLE_NAME_ID_LF_AB, FrontAvatarHelper.FT_LF_UP_AB)
		MuscleNameIdToFrontAvatarMap.Put(MUSCLE_NAME_ID_LF_DELT, FrontAvatarHelper.FT_LF_DELT)
		MuscleNameIdToFrontAvatarMap.Put(MUSCLE_NAME_ID_LF_FOREARM, FrontAvatarHelper.FT_LF_FOREARM)
		MuscleNameIdToFrontAvatarMap.Put(MUSCLE_NAME_ID_LF_FRONT_THIGH, FrontAvatarHelper.FT_LF_THIGH)
		MuscleNameIdToFrontAvatarMap.Put(MUSCLE_NAME_ID_LF_OBLIQUE, FrontAvatarHelper.FT_LF_LOW_AB)
		MuscleNameIdToFrontAvatarMap.Put(MUSCLE_NAME_ID_LF_PEC, FrontAvatarHelper.FT_LF_PECK)
		MuscleNameIdToFrontAvatarMap.Put(MUSCLE_NAME_ID_LF_BICEPT, FrontAvatarHelper.FT_LF_BICEPT)
		MuscleNameIdToFrontAvatarMap.Put(MUSCLE_NAME_ID_LF_TIB, FrontAvatarHelper.FT_LF_TIB)
		
		'Front Right Muscles
		MuscleNameIdToFrontAvatarMap.Put(MUSCLE_NAME_ID_RT_AB, FrontAvatarHelper.FT_RT_UP_AB)
		MuscleNameIdToFrontAvatarMap.Put(MUSCLE_NAME_ID_RT_DELT, FrontAvatarHelper.FT_RT_DELT)
		MuscleNameIdToFrontAvatarMap.Put(MUSCLE_NAME_ID_RT_FOREARM, FrontAvatarHelper.FT_RT_FOREARM)
		MuscleNameIdToFrontAvatarMap.Put(MUSCLE_NAME_ID_RT_FRONT_THIGH, FrontAvatarHelper.FT_RT_THIGH)
		MuscleNameIdToFrontAvatarMap.Put(MUSCLE_NAME_ID_RT_OBLIQUE, FrontAvatarHelper.FT_RT_LOW_AB)
		MuscleNameIdToFrontAvatarMap.Put(MUSCLE_NAME_ID_RT_PEC, FrontAvatarHelper.FT_RT_PECK)
		MuscleNameIdToFrontAvatarMap.Put(MUSCLE_NAME_ID_RT_BICEPT, FrontAvatarHelper.FT_RT_BICEPT)
		MuscleNameIdToFrontAvatarMap.Put(MUSCLE_NAME_ID_RT_TIB, FrontAvatarHelper.FT_RT_TIB)
	End If

	' initialize the muscle name id to back avatar map
	If (Not(MuscleNameIdToBackAvatarMap.IsInitialized)) Then
		MuscleNameIdToBackAvatarMap.Initialize

		' Back Left muscles
		MuscleNameIdToBackAvatarMap.Put(MUSCLE_NAME_ID_LF_BACK_THIGH, BackAvatarHelper.BK_LF_THIGH)
		MuscleNameIdToBackAvatarMap.Put(MUSCLE_NAME_ID_LF_GLUTE, BackAvatarHelper.BK_LF_GLUTE)
		MuscleNameIdToBackAvatarMap.Put(MUSCLE_NAME_ID_LF_TRAP, BackAvatarHelper.BK_LF_TRAP)
		MuscleNameIdToBackAvatarMap.Put(MUSCLE_NAME_ID_LF_TRICEPT, BackAvatarHelper.BK_LF_TRICEPT)
		MuscleNameIdToBackAvatarMap.Put(MUSCLE_NAME_ID_LF_CALF, BackAvatarHelper.BK_LF_CALF)

		' Back Right muscles
		MuscleNameIdToBackAvatarMap.Put(MUSCLE_NAME_ID_RT_BACK_THIGH, BackAvatarHelper.BK_RT_THIGH)
		MuscleNameIdToBackAvatarMap.Put(MUSCLE_NAME_ID_RT_GLUTE, BackAvatarHelper.BK_RT_GLUTE)
		MuscleNameIdToBackAvatarMap.Put(MUSCLE_NAME_ID_RT_TRAP, BackAvatarHelper.BK_RT_TRAP)
		MuscleNameIdToBackAvatarMap.Put(MUSCLE_NAME_ID_RT_TRICEPT, BackAvatarHelper.BK_RT_TRICEPT)
		MuscleNameIdToBackAvatarMap.Put(MUSCLE_NAME_ID_RT_CALF, BackAvatarHelper.BK_RT_CALF)
	End If

	
	SENSOR_CONFIG_DEFAULT_DIR = File.DirAssets
	SENSOR_CONFIG_DIR = File.DirInternal
	
	If (Not(TopMuscleNameIdsSet.IsInitialized)) Then
		TopMuscleNameIdsSet.Initialize

		' Left side top muscles
		TopMuscleNameIdsSet.Add(MUSCLE_NAME_ID_LF_AB)
		TopMuscleNameIdsSet.Add(MUSCLE_NAME_ID_LF_DELT)
		TopMuscleNameIdsSet.Add(MUSCLE_NAME_ID_LF_FOREARM)
		TopMuscleNameIdsSet.Add(MUSCLE_NAME_ID_LF_OBLIQUE)
		TopMuscleNameIdsSet.Add(MUSCLE_NAME_ID_LF_PEC)
		TopMuscleNameIdsSet.Add(MUSCLE_NAME_ID_LF_TRAP)
		TopMuscleNameIdsSet.Add(MUSCLE_NAME_ID_LF_BICEPT)
		TopMuscleNameIdsSet.Add(MUSCLE_NAME_ID_LF_TRICEPT)

		' Right side top muscles
		TopMuscleNameIdsSet.Add(MUSCLE_NAME_ID_RT_AB)
		TopMuscleNameIdsSet.Add(MUSCLE_NAME_ID_RT_DELT)
		TopMuscleNameIdsSet.Add(MUSCLE_NAME_ID_RT_FOREARM)
		TopMuscleNameIdsSet.Add(MUSCLE_NAME_ID_RT_OBLIQUE)
		TopMuscleNameIdsSet.Add(MUSCLE_NAME_ID_RT_PEC)
		TopMuscleNameIdsSet.Add(MUSCLE_NAME_ID_RT_TRAP)
		TopMuscleNameIdsSet.Add(MUSCLE_NAME_ID_RT_BICEPT)
		TopMuscleNameIdsSet.Add(MUSCLE_NAME_ID_RT_TRICEPT)
	
	End If
	
	If (Not(BottomMuscleNameIdsSet.IsInitialized)) Then
		BottomMuscleNameIdsSet.Initialize
		
		' left side bottom muscles
		BottomMuscleNameIdsSet.Add(MUSCLE_NAME_ID_LF_BACK_THIGH)
		BottomMuscleNameIdsSet.Add(MUSCLE_NAME_ID_LF_FRONT_THIGH)
		BottomMuscleNameIdsSet.Add(MUSCLE_NAME_ID_LF_GLUTE)
		BottomMuscleNameIdsSet.Add(MUSCLE_NAME_ID_LF_TIB)
		BottomMuscleNameIdsSet.Add(MUSCLE_NAME_ID_LF_CALF)

		' Right Side bottom muscles
		BottomMuscleNameIdsSet.Add(MUSCLE_NAME_ID_RT_BACK_THIGH)
		BottomMuscleNameIdsSet.Add(MUSCLE_NAME_ID_RT_FRONT_THIGH)
		BottomMuscleNameIdsSet.Add(MUSCLE_NAME_ID_RT_GLUTE)
		BottomMuscleNameIdsSet.Add(MUSCLE_NAME_ID_RT_TIB)
		BottomMuscleNameIdsSet.Add(MUSCLE_NAME_ID_RT_CALF)
		
	End If
	
	If  (Not(AllMuscleNameIdsSet.IsInitialized)) Then
		' Initialize the list of all possible muscles.  Note that each muscle here
		' can be highlighted in the avatars but garments may not support each one.
		AllMuscleNameIdsSet.Initialize
	
		' Add all the top muscles	
		For Each TopMuscle In TopMuscleNameIdsSet.AsList
			AllMuscleNameIdsSet.Add(TopMuscle)
		Next

		' Add all the bottom muscles
		For Each BottomMuscle In BottomMuscleNameIdsSet.AsList
			AllMuscleNameIdsSet.Add(BottomMuscle)
		Next
	End If


	' Initialize the MuscleNameIdToDisplayNameMap
	' until configured otherwise the display name will be the MuscleNameId
	If (Not(MuscleNameIdToMuscleDisplayNameMap.IsInitialized)) Then
		MuscleNameIdToMuscleDisplayNameMap.Initialize
		For Each NameId As String In AllMuscleNameIdsSet.AsList
			MuscleNameIdToMuscleDisplayNameMap.Put(NameId, NameId)
		Next
	End If

	' Initialize the MuscleDisplayNameToMuscleNameIdMap
	' until configured otherwise the display name and muscle name id will be the same
	If (Not(MuscleDisplayNameToMuscleNameIdMap.IsInitialized)) Then
		MuscleDisplayNameToMuscleNameIdMap.Initialize
		For Each NameId As String In AllMuscleNameIdsSet.AsList
			MuscleDisplayNameToMuscleNameIdMap.Put(NameId, NameId)
		Next
	End If


	' Top sensor to front avatar map for HITTING (note hitting and pitching are now the same maps)
	If (Not(TopSensorIdToFrontAvatarHittingMap.IsInitialized)) Then
		TopSensorIdToFrontAvatarHittingMap.Initialize
		TopSensorIdToFrontAvatarHittingMap.Put(TOP_SEN_LF_LOW_AB, FrontAvatarHelper.FT_LF_LOW_AB)
		TopSensorIdToFrontAvatarHittingMap.Put(TOP_SEN_RT_LOW_AB, FrontAvatarHelper.FT_RT_LOW_AB)
		'TopSensorToFrontAvatarHittingMap.Put(TOP_SEN_RT_UP_AB, FrontAvatarHelper.FT_RT_UP_AB)
		TopSensorIdToFrontAvatarHittingMap.Put(TOP_SEN_RT_PECK, FrontAvatarHelper.FT_RT_PECK)
		TopSensorIdToFrontAvatarHittingMap.Put(TOP_SEN_RT_FOREARM, FrontAvatarHelper.FT_RT_FOREARM)
		TopSensorIdToFrontAvatarHittingMap.Put(TOP_SEN_RT_DELT, FrontAvatarHelper.FT_RT_DELT)
		TopSensorIdToFrontAvatarHittingMap.Put(TOP_SEN_LF_DELT, FrontAvatarHelper.FT_LF_DELT)
		TopSensorIdToFrontAvatarHittingMap.Put(TOP_SEN_LF_FOREARM, FrontAvatarHelper.FT_LF_FOREARM)
		TopSensorIdToFrontAvatarHittingMap.Put(TOP_SEN_LF_PECK, FrontAvatarHelper.FT_LF_PECK)
		'TopSensorIdToFrontAvatarHittingMap.Put(TOP_SEN_LF_UP_AB, FrontAvatarHelper.FT_LF_UP_AB)
		TopSensorIdToFrontAvatarHittingMap.Put(TOP_SEN_LF_BICEPT, FrontAvatarHelper.FT_LF_BICEPT)
		TopSensorIdToFrontAvatarHittingMap.Put(TOP_SEN_RT_BICEPT, FrontAvatarHelper.FT_RT_BICEPT)

	End If
	
	' Top Sensor to front avatar map for PITCHING (note hitting and pitching are now the same maps)
	If (Not(TopSensorIdToFrontAvatarPitchingMap.IsInitialized)) Then
		TopSensorIdToFrontAvatarPitchingMap.Initialize
		TopSensorIdToFrontAvatarPitchingMap.Put(TOP_SEN_LF_LOW_AB, FrontAvatarHelper.FT_LF_LOW_AB)
		TopSensorIdToFrontAvatarPitchingMap.Put(TOP_SEN_RT_LOW_AB, FrontAvatarHelper.FT_RT_LOW_AB)
		'TopSensorToFrontAvatarPitchingMap.Put(TOP_SEN_RT_UP_AB, FrontAvatarHelper.FT_RT_UP_AB)
		TopSensorIdToFrontAvatarPitchingMap.Put(TOP_SEN_RT_PECK, FrontAvatarHelper.FT_RT_PECK)
		TopSensorIdToFrontAvatarPitchingMap.Put(TOP_SEN_RT_FOREARM, FrontAvatarHelper.FT_RT_FOREARM)
		TopSensorIdToFrontAvatarPitchingMap.Put(TOP_SEN_RT_DELT, FrontAvatarHelper.FT_RT_DELT)
		TopSensorIdToFrontAvatarPitchingMap.Put(TOP_SEN_LF_DELT, FrontAvatarHelper.FT_LF_DELT)
		TopSensorIdToFrontAvatarPitchingMap.Put(TOP_SEN_LF_FOREARM, FrontAvatarHelper.FT_LF_FOREARM)
		TopSensorIdToFrontAvatarPitchingMap.Put(TOP_SEN_LF_PECK, FrontAvatarHelper.FT_LF_PECK)
		'TopSensorIdToFrontAvatarPitchingMap.Put(TOP_SEN_LF_UP_AB, FrontAvatarHelper.FT_LF_UP_AB)
		TopSensorIdToFrontAvatarPitchingMap.Put(TOP_SEN_LF_BICEPT, FrontAvatarHelper.FT_LF_BICEPT)
		TopSensorIdToFrontAvatarPitchingMap.Put(TOP_SEN_RT_BICEPT, FrontAvatarHelper.FT_RT_BICEPT)
	End If

	' Bottom Sensor to front avatar map for HITTING (note hitting and pitching are now the same maps)
	If (Not(BottomSensorIdToFrontAvatarHittingMap.IsInitialized)) Then
		BottomSensorIdToFrontAvatarHittingMap.Initialize
		BottomSensorIdToFrontAvatarHittingMap.Put(BOT_SEN_RT_THIGH, FrontAvatarHelper.FT_RT_THIGH)
		BottomSensorIdToFrontAvatarHittingMap.Put(BOT_SEN_LF_THIGH, FrontAvatarHelper.FT_LF_THIGH)
	End If

	' Bottom Sensor to front avatar map for PITCHING (note hitting and pitching are now the same maps)
	If (Not(BottomSensorIdToFrontAvatarPitchingMap.IsInitialized)) Then
		BottomSensorIdToFrontAvatarPitchingMap.Initialize
		BottomSensorIdToFrontAvatarPitchingMap.Put(BOT_SEN_RT_THIGH, FrontAvatarHelper.FT_RT_THIGH)
		BottomSensorIdToFrontAvatarPitchingMap.Put(BOT_SEN_LF_THIGH, FrontAvatarHelper.FT_LF_THIGH)
		'BottomSensorToFrontAvatarPitchingMap.Put(BOT_SEN_RT_TIB, FrontAvatarHelper.FT_RT_TIB)
		'BottomSensorToFrontAvatarPitchingMap.Put(BOT_SEN_LF_TIB, FrontAvatarHelper.FT_LF_TIB)
	End If

	' Top Sensor to back avatar for HITTING (note hitting and pitching are now the same maps)
	If (Not(TopSensorIdToBackAvatarHittingMap.IsInitialized)) Then
		TopSensorIdToBackAvatarHittingMap.Initialize
		TopSensorIdToBackAvatarHittingMap.Put(TOP_SEN_RT_TRAP, BackAvatarHelper.BK_RT_TRAP)
		TopSensorIdToBackAvatarHittingMap.Put(TOP_SEN_LF_TRAP, BackAvatarHelper.BK_LF_TRAP)
		TopSensorIdToBackAvatarHittingMap.Put(TOP_SEN_RT_TRICEPT, BackAvatarHelper.BK_RT_TRICEPT)
		TopSensorIdToBackAvatarHittingMap.Put(TOP_SEN_LF_TRICEPT, BackAvatarHelper.BK_LF_TRICEPT)
	End If
	
	
	'Top Sensor to back avatar for PITCHING (note hitting and pitching are now the same maps)
	If (Not(TopSensorIdToBackAvatarPitchingMap.IsInitialized)) Then
		TopSensorIdToBackAvatarPitchingMap.Initialize
		TopSensorIdToBackAvatarPitchingMap.Put(TOP_SEN_RT_TRAP, BackAvatarHelper.BK_RT_TRAP)
		TopSensorIdToBackAvatarPitchingMap.Put(TOP_SEN_LF_TRAP, BackAvatarHelper.BK_LF_TRAP)
		TopSensorIdToBackAvatarPitchingMap.Put(TOP_SEN_RT_TRICEPT, BackAvatarHelper.BK_RT_TRICEPT)
		TopSensorIdToBackAvatarPitchingMap.Put(TOP_SEN_LF_TRICEPT, BackAvatarHelper.BK_LF_TRICEPT)
	End If
	
	' Bottom Sensor to back avatar HITTING
	If (Not(BottomSensorIdToBackAvatarHittingMap.IsInitialized)) Then
		BottomSensorIdToBackAvatarHittingMap.Initialize
		BottomSensorIdToBackAvatarHittingMap.Put(BOT_SEN_RT_GLUTE, BackAvatarHelper.BK_RT_GLUTE)
		BottomSensorIdToBackAvatarHittingMap.Put(BOT_SEN_LF_GLUTE, BackAvatarHelper.BK_LF_GLUTE)
		BottomSensorIdToBackAvatarHittingMap.Put(BOT_SEN_RT_BACK_THIGH, BackAvatarHelper.BK_RT_THIGH)
		BottomSensorIdToBackAvatarHittingMap.Put(BOT_SEN_LF_BACK_THIGH, BackAvatarHelper.BK_LF_THIGH)
	End If
	
	' Bottom Sensor to Back Avatar PITCHING
	If (Not(BottomSensorIdToBackAvatarPitchingMap.IsInitialized)) Then
		BottomSensorIdToBackAvatarPitchingMap.Initialize
		BottomSensorIdToBackAvatarPitchingMap.Put(BOT_SEN_RT_GLUTE, BackAvatarHelper.BK_RT_GLUTE)
		BottomSensorIdToBackAvatarPitchingMap.Put(BOT_SEN_LF_GLUTE, BackAvatarHelper.BK_LF_GLUTE)

		BottomSensorIdToBackAvatarPitchingMap.Put(BOT_SEN_RT_BACK_THIGH, BackAvatarHelper.BK_RT_THIGH)
		BottomSensorIdToBackAvatarPitchingMap.Put(BOT_SEN_LF_BACK_THIGH, BackAvatarHelper.BK_LF_THIGH)

		' not in single garment 
		'BottomSensorToBackAvatarPitchingMap.Put(BOT_SEN_RT_THIGH, BackAvatarHelper.BK_RT_THIGH)
		'BottomSensorToBackAvatarPitchingMap.Put(BOT_SEN_LF_THIGH, BackAvatarHelper.BK_LF_THIGH)
		'BottomSensorToBackAvatarPitchingMap.Put(BOT_SEN_RT_CALF, BackAvatarHelper.BK_RT_CALF)
		'BottomSensorToBackAvatarPitchingMap.Put(BOT_SEN_LF_CALF, BackAvatarHelper.BK_LF_CALF)
	End If


	' map for universal muscle id to muscle name.  
	' to get the bottom muscles add SESSION_TOP_NUM_SENSORS to the key
	If (Not(UnivMuscleIdToMuscleNameIdHittingMap.IsInitialized)) Then
		UnivMuscleIdToMuscleNameIdHittingMap.Initialize
		UnivMuscleIdToMuscleNameIdHittingMap.Put(CreateUnivMuscleIdForTop(TOP_SEN_LF_LOW_AB), MUSCLE_NAME_ID_LF_OBLIQUE)
		UnivMuscleIdToMuscleNameIdHittingMap.Put(CreateUnivMuscleIdForTop(TOP_SEN_RT_LOW_AB), MUSCLE_NAME_ID_RT_OBLIQUE)
		UnivMuscleIdToMuscleNameIdHittingMap.Put(CreateUnivMuscleIdForTop(TOP_SEN_RT_BICEPT), MUSCLE_NAME_ID_RT_BICEPT)
		UnivMuscleIdToMuscleNameIdHittingMap.Put(CreateUnivMuscleIdForTop(TOP_SEN_LF_BICEPT), MUSCLE_NAME_ID_LF_BICEPT)
		UnivMuscleIdToMuscleNameIdHittingMap.Put(CreateUnivMuscleIdForTop(TOP_SEN_RT_FOREARM), MUSCLE_NAME_ID_RT_FOREARM)
		UnivMuscleIdToMuscleNameIdHittingMap.Put(CreateUnivMuscleIdForTop(TOP_SEN_LF_FOREARM), MUSCLE_NAME_ID_LF_FOREARM)
		UnivMuscleIdToMuscleNameIdHittingMap.Put(CreateUnivMuscleIdForTop(TOP_SEN_RT_TRICEPT), MUSCLE_NAME_ID_RT_TRICEPT)
		UnivMuscleIdToMuscleNameIdHittingMap.Put(CreateUnivMuscleIdForTop(TOP_SEN_LF_TRICEPT), MUSCLE_NAME_ID_LF_TRICEPT)
		UnivMuscleIdToMuscleNameIdHittingMap.Put(CreateUnivMuscleIdForTop(TOP_SEN_RT_DELT), MUSCLE_NAME_ID_RT_DELT)
		UnivMuscleIdToMuscleNameIdHittingMap.Put(CreateUnivMuscleIdForTop(TOP_SEN_LF_DELT), MUSCLE_NAME_ID_LF_DELT)
		UnivMuscleIdToMuscleNameIdHittingMap.Put(CreateUnivMuscleIdForTop(TOP_SEN_RT_PECK), MUSCLE_NAME_ID_RT_PEC)
		UnivMuscleIdToMuscleNameIdHittingMap.Put(CreateUnivMuscleIdForTop(TOP_SEN_LF_PECK), MUSCLE_NAME_ID_LF_PEC)
		UnivMuscleIdToMuscleNameIdHittingMap.Put(CreateUnivMuscleIdForTop(TOP_SEN_RT_TRAP), MUSCLE_NAME_ID_RT_TRAP)
		UnivMuscleIdToMuscleNameIdHittingMap.Put(CreateUnivMuscleIdForTop(TOP_SEN_LF_TRAP), MUSCLE_NAME_ID_LF_TRAP)

		' For the bottom muscles add number of top sensors to the key for the bottom sensors		
		UnivMuscleIdToMuscleNameIdHittingMap.Put(CreateUnivMuscleIdForBottom(BOT_SEN_RT_THIGH), MUSCLE_NAME_ID_RT_FRONT_THIGH)
		UnivMuscleIdToMuscleNameIdHittingMap.Put(CreateUnivMuscleIdForBottom(BOT_SEN_LF_BACK_THIGH), MUSCLE_NAME_ID_LF_BACK_THIGH)
		UnivMuscleIdToMuscleNameIdHittingMap.Put(CreateUnivMuscleIdForBottom(BOT_SEN_RT_BACK_THIGH), MUSCLE_NAME_ID_RT_BACK_THIGH)
		UnivMuscleIdToMuscleNameIdHittingMap.Put(CreateUnivMuscleIdForBottom(BOT_SEN_LF_GLUTE), MUSCLE_NAME_ID_LF_GLUTE)
		UnivMuscleIdToMuscleNameIdHittingMap.Put(CreateUnivMuscleIdForBottom(BOT_SEN_RT_GLUTE), MUSCLE_NAME_ID_RT_GLUTE)
		UnivMuscleIdToMuscleNameIdHittingMap.Put(CreateUnivMuscleIdForBottom(BOT_SEN_LF_THIGH), MUSCLE_NAME_ID_LF_FRONT_THIGH)
	End If

	' Set up a map to lookup hitting Muscle Ids based on muscle names
	If (Not(MuscleNameIdToUnivMuscleIdHittingMap.IsInitialized)) Then
		MuscleNameIdToUnivMuscleIdHittingMap.Initialize
		For Each MuscleId As Int In UnivMuscleIdToMuscleNameIdHittingMap.Keys
			MuscleNameIdToUnivMuscleIdHittingMap.Put(UnivMuscleIdToMuscleNameIdHittingMap.Get(MuscleId), MuscleId)
		Next
	End If

	' map for muscle id to muscle name.
	' to get the bottom muscles add SESSION_TOP_NUM_SENSORS to the key
	If (Not(UnivMuscleIdToMuscleNameIdPitchingMap.IsInitialized)) Then
		UnivMuscleIdToMuscleNameIdPitchingMap.Initialize
		UnivMuscleIdToMuscleNameIdPitchingMap.Put(CreateUnivMuscleIdForTop(TOP_SEN_LF_LOW_AB), MUSCLE_NAME_ID_LF_OBLIQUE)
		UnivMuscleIdToMuscleNameIdPitchingMap.Put(CreateUnivMuscleIdForTop(TOP_SEN_RT_LOW_AB), MUSCLE_NAME_ID_RT_OBLIQUE)
		UnivMuscleIdToMuscleNameIdPitchingMap.Put(CreateUnivMuscleIdForTop(TOP_SEN_RT_BICEPT),  MUSCLE_NAME_ID_RT_BICEPT)
		UnivMuscleIdToMuscleNameIdPitchingMap.Put(CreateUnivMuscleIdForTop(TOP_SEN_LF_BICEPT),  MUSCLE_NAME_ID_LF_BICEPT)
		UnivMuscleIdToMuscleNameIdPitchingMap.Put(CreateUnivMuscleIdForTop(TOP_SEN_RT_FOREARM), MUSCLE_NAME_ID_RT_FOREARM)
		UnivMuscleIdToMuscleNameIdPitchingMap.Put(CreateUnivMuscleIdForTop(TOP_SEN_LF_FOREARM), MUSCLE_NAME_ID_LF_FOREARM)
		UnivMuscleIdToMuscleNameIdPitchingMap.Put(CreateUnivMuscleIdForTop(TOP_SEN_RT_TRICEPT), MUSCLE_NAME_ID_RT_TRICEPT)
		UnivMuscleIdToMuscleNameIdPitchingMap.Put(CreateUnivMuscleIdForTop(TOP_SEN_LF_TRICEPT), MUSCLE_NAME_ID_LF_TRICEPT)
		UnivMuscleIdToMuscleNameIdPitchingMap.Put(CreateUnivMuscleIdForTop(TOP_SEN_RT_DELT),    MUSCLE_NAME_ID_RT_DELT)
		UnivMuscleIdToMuscleNameIdPitchingMap.Put(CreateUnivMuscleIdForTop(TOP_SEN_LF_DELT),    MUSCLE_NAME_ID_LF_DELT)
		UnivMuscleIdToMuscleNameIdPitchingMap.Put(CreateUnivMuscleIdForTop(TOP_SEN_RT_PECK), MUSCLE_NAME_ID_RT_PEC)
		UnivMuscleIdToMuscleNameIdPitchingMap.Put(CreateUnivMuscleIdForTop(TOP_SEN_LF_PECK), MUSCLE_NAME_ID_LF_PEC)
		UnivMuscleIdToMuscleNameIdPitchingMap.Put(CreateUnivMuscleIdForTop(TOP_SEN_RT_TRAP), MUSCLE_NAME_ID_RT_TRAP)
		UnivMuscleIdToMuscleNameIdPitchingMap.Put(CreateUnivMuscleIdForTop(TOP_SEN_LF_TRAP), MUSCLE_NAME_ID_LF_TRAP)
		
		' For the bottom muscles add number of top sensors to the key for the bottom sensors
		UnivMuscleIdToMuscleNameIdPitchingMap.Put(CreateUnivMuscleIdForBottom(BOT_SEN_RT_THIGH), 		MUSCLE_NAME_ID_RT_FRONT_THIGH)
		UnivMuscleIdToMuscleNameIdPitchingMap.Put(CreateUnivMuscleIdForBottom(BOT_SEN_LF_BACK_THIGH), 	MUSCLE_NAME_ID_LF_BACK_THIGH)
		UnivMuscleIdToMuscleNameIdPitchingMap.Put(CreateUnivMuscleIdForBottom(BOT_SEN_RT_BACK_THIGH), 	MUSCLE_NAME_ID_RT_BACK_THIGH)
		UnivMuscleIdToMuscleNameIdPitchingMap.Put(CreateUnivMuscleIdForBottom(BOT_SEN_LF_GLUTE), 		MUSCLE_NAME_ID_LF_GLUTE)
		UnivMuscleIdToMuscleNameIdPitchingMap.Put(CreateUnivMuscleIdForBottom(BOT_SEN_RT_GLUTE), 		MUSCLE_NAME_ID_RT_GLUTE)
		UnivMuscleIdToMuscleNameIdPitchingMap.Put(CreateUnivMuscleIdForBottom(BOT_SEN_LF_THIGH), 		MUSCLE_NAME_ID_LF_FRONT_THIGH)
	End If
	
	' Set up a map to lookup Pitching muscle Ids based on muscle names
	If (Not(MuscleNameIdToUnivMuscleIdPitchingMap.IsInitialized)) Then
		MuscleNameIdToUnivMuscleIdPitchingMap.Initialize
		For Each MuscleId As Int In UnivMuscleIdToMuscleNameIdPitchingMap.Keys
			MuscleNameIdToUnivMuscleIdPitchingMap.Put(UnivMuscleIdToMuscleNameIdPitchingMap.Get(MuscleId), MuscleId)
		Next
	End If
	
	
	Dim SetConfigOk As Boolean = SetSensorConfigForCurrentVersion
	If (Not(SetConfigOk)) Then
		' No configuration file so use the default configuration
		ImpLog.LogInfo("SessionHelper - Could not set sensor config based on app settings")
		If (Not(SetSensorConfigToDefault)) Then
			ImpLog.LogFatal("SessionHelper - Could not set sensor configuration")
			ExitApplication
		End If
	End If

End Sub


' Set the configuration for sensors to the default version and read in the configuration
Public Sub SetSensorConfigToDefault As Boolean
	File.Copy(SENSOR_CONFIG_DEFAULT_DIR, SENSOR_CONFIG_DEFAULT_FILENAME, SENSOR_CONFIG_DIR, SENSOR_CONFIG_FILENAME)
	If (ReadConfiguration) Then
		AppVars.SettingsSetSensorConfigVer(AppConsts.SENSOR_CONFIG_VERSION_DEFAULT)
		LogConfiguration
		Return True
	End If
	Return False
End Sub


' copies a configuration file from the assets directory to be the current sensor config file
' also reads the configuration in that file
' The configuration version to be used will come from app settings.  This version is different than
'           the file format version within the sensor config file
' Returns true if it works, or false if not.  If an error occurred setting the configuration
'         then will try to set the configuration to the default configuration and will return false
'         If the configuration file for the passed version isn't found then will return false and
'         configuration will remain as it was.
Public Sub SetSensorConfigForCurrentVersion As Boolean
'	If ((ConfigVer < SENSOR_CONFIG_VERSION_FIRST) Or (ConfigVer > SENSOR_CONFIG_VERSION_LAST)) Then
'		ImpLog.LogError("SessionHelper - SetSensorConfigByVersion received invalid config version: " & ConfigVer)
'		Return False
'	End If
	
	Dim ConfigVer As Int = AppVars.SettingsGetSensorConfigVer
	Return SetSensorConfigVersion(ConfigVer)
	
End Sub

' Sets Sensor Config to a specific version disregarding the 
' app setting for sensor config.
Public Sub SetSensorConfigVersion(ConfigVer As Int) As Boolean
	If ((ConfigVer < AppConsts.SENSOR_CONFIG_VER_FIRST) Or (ConfigVer > AppConsts.SENSOR_CONFIG_VER_LAST)) Then
		Return False
	End If
	
	ImpLog.LogInfo("SessionHelper setting sensor configuration for config ver: " & ConfigVer)
	Dim FileName As String = SENSOR_CONFIG_BASE_FILENAME & "_" & ConfigVer & SENSOR_CONFIG_EXTENSION
	If (Not(File.Exists(File.DirAssets, FileName))) Then
		ImpLog.LogError("SessionHelper - Could not find config file for version: " & ConfigVer)
		Return False
	End If
	File.Copy(File.DirAssets, FileName, SENSOR_CONFIG_DIR, SENSOR_CONFIG_FILENAME)
	
	Dim RetVal As Boolean = ReadConfiguration
	If (Not(RetVal)) Then
		ImpLog.LogError("SessionHelper - Could not read config version " & ConfigVer & " reverting to default config.")
		SetSensorConfigToDefault
		Return False
	End If
	
	ImpLog.LogInfo("SessionHelper - Sensor configuration successful for config ver: " & ConfigVer)
	
	LogConfiguration
	
	Return True
	
End Sub

' Gets a front avatar muscle id (FrontAvatarHelper.FT_XXX) for a muscle name id
' MuscleNameId is the muscle name string identifier to use
' Returns the corresponding FrontAvatar muscle id if there is one or
'         FrontAvatarHelper.FT_INVALID if there is not one. 
Private Sub MuscleNameIdToFrontAvatarId(MuscleNameId As String) As Int
	If (Not(MuscleNameIdToFrontAvatarMap.ContainsKey(MuscleNameId))) Then
		Return FrontAvatarHelper.FT_INVALID
	End If
	
	Dim RetVal As Int = MuscleNameIdToFrontAvatarMap.Get(MuscleNameId)
	Return RetVal
End Sub

' Gets a back avatar muscle id (BackAvatarHelper.FT_XXX) for a muscle name id
' MuscleNameId is the muscle name string identifier to use
' Returns the corresponding BackAvatar muscle id if there is one or
'         BackAvatarHelper.BK_INVALID if there is not one. 
Private Sub MuscleNameIdToBackAvatarId(MuscleNameId As String) As Int
	If (Not(MuscleNameIdToBackAvatarMap.ContainsKey(MuscleNameId))) Then
		Return BackAvatarHelper.BK_INVALID
	End If
	
	Dim RetVal As Int = MuscleNameIdToBackAvatarMap.Get(MuscleNameId)
	Return RetVal
End Sub


' Creates a universal sensor id for a sensor index that is on the top (shirt)
' TopSensorIndex is the sensor index should be between 0 and SESSION_TOP_NUM_SENSORS - 1
' Returns the universal sensor ID for the passed top sensor index
' Note for top sensor the sensor index is the universal sensor id
Private Sub CreateUnivMuscleIdForTop(TopSensorIndex As Int) As Int
	Return TopSensorIndex
End Sub


' Creates a universal sensor id for a sensor index that is on the bottom (pants)
' BottomSensorIndex is the sensor index should be between 0 and SESSION_BOTTOM_NUM_SENSORS - 1
' Returns the universal sensor ID for the passed bottom sensor index
' Note for bottom sensors the sensor index + number of top sensors is the universal sensor id
Private Sub CreateUnivMuscleIdForBottom(BottomSensorIndex As Int) As Int
	Return SESSION_TOP_NUM_SENSORS + BottomSensorIndex
End Sub

' Determines if a muscle name identifier is a top muscle 
' MuscleNameId is the muscle name id to check
' returns True if the passed muscle name id is a top (shirt) muscle
'         False if it is not a top muscle, or if its an invalid
'               or unknown muscle name id
Private Sub MuscleNameIdIsTop(MuscleNameId As String) As Boolean
	Return TopMuscleNameIdsSet.Contains(MuscleNameId)
End Sub

' Determines if a muscle name identifier is a Bottom muscle 
' MuscleNameId is the muscle name id to check
' returns True if the passed muscle name id is a bottom (pants) muscle
'         False if it is not a bottom muscle, or if its an invalid
'               or unknown muscle name id
Private Sub MuscleNameIdIsBottom(MuscleNameId As String) As Boolean
	Return BottomMuscleNameIdsSet.Contains(MuscleNameId)
End Sub



Private Sub GetUniversalMuscleIdForTopSensorId(SensorId As Int) As Int
	Return SensorId
End Sub

Private Sub GetUniversalMuscleIdForBottomSensorId(SensorId As Int) As Int
	Return SESSION_TOP_NUM_SENSORS + SensorId
End Sub

' Set the default maps to Pitching so that the caller 
' doesn't need to continually make a decision on which functions to call
' After calling this all the default mapping function will use pitching maps 
' until SetDefaultMapsToHitting is called.
Public Sub SetDefaultMapsToPitching
	TopSensorIdToBackAvatarDefaultMap = TopSensorIdToBackAvatarPitchingMap
	BottomSensorIdToBackAvatarDefaultMap = BottomSensorIdToBackAvatarPitchingMap
	MuscleNameIdToUnivMuscleIdDefaultMap = MuscleNameIdToUnivMuscleIdPitchingMap
	BottomSensorIdToFrontAvatarDefaultMap = BottomSensorIdToFrontAvatarPitchingMap
	TopSensorIdToFrontAvatarDefaultMap = TopSensorIdToFrontAvatarPitchingMap
	UnivMuscleIdToMuscleNameIdDefaultMap = UnivMuscleIdToMuscleNameIdPitchingMap
	'MuscleNameIdToUnivMuscleIdDefaultMap = MuscleNameIdToUnivMuscleIdPitchingMap


End Sub

' Set the default maps to Hitting so that the caller 
' doesn't need to continually make a decision on which functions to call
' After calling this all the default mapping function will use hitting maps 
' until SetDefaultMapsToPitching is called.
Public Sub SetDefaultMapsToHitting
	TopSensorIdToBackAvatarDefaultMap = TopSensorIdToBackAvatarHittingMap
	BottomSensorIdToBackAvatarDefaultMap = BottomSensorIdToBackAvatarHittingMap
	MuscleNameIdToUnivMuscleIdDefaultMap = MuscleNameIdToUnivMuscleIdHittingMap
	BottomSensorIdToFrontAvatarDefaultMap = BottomSensorIdToFrontAvatarHittingMap
	TopSensorIdToFrontAvatarDefaultMap = TopSensorIdToFrontAvatarHittingMap
	UnivMuscleIdToMuscleNameIdDefaultMap = UnivMuscleIdToMuscleNameIdHittingMap
	'MuscleNameIdToUnivMuscleIdDefaultMap = MuscleNameIdToUnivMuscleIdHittingMap
End Sub

' creates a new list of muscle names for pitching motion and returns it
Public Sub CreateMuscleNameIdHittingList As List
	Dim RetList As List
	RetList.Initialize
	For Each MuscleNameId As String In MuscleNameIdToUnivMuscleIdHittingMap.Keys
		RetList.Add(MuscleNameId)
	Next
	Return RetList
End Sub

' creates a new list of muscle names for pitching motion and returns it
Public Sub CreateMuscleNameIdPitchingList As List
	Dim RetList As List
	RetList.Initialize
	For Each MuscleNameId As String In MuscleNameIdToUnivMuscleIdPitchingMap.Keys
		RetList.Add(MuscleNameId)
	Next
	Return RetList
End Sub


' creates a new list of muscle names for default motion (hitting or pitchin) and returns it
' The default motion maps must be set prior to calling this routine via
' SetDefaultMapsToPitching or SetDefaultMapsToHitting
Public Sub CreateMuscleNameIdDefaultList As List
	Dim RetList As List
	RetList.Initialize
	For Each MuscleNameId As String In MuscleNameIdToUnivMuscleIdDefaultMap.Keys
		RetList.Add(MuscleNameId)
	Next
	Return RetList
End Sub


' Return a newly created list of all the MuscleNameIds (Top and Bottom).  Does not
' take into consideration any device configuration or motion.  All muscles that 
' are supported will be returned.  The list will be in no particular order
Public Sub CreateFullMuscleNameIdList As List
	Dim RetList As List
	RetList.Initialize
	For Each MuscleNameId In AllMuscleNameIdsSet.AsList
		RetList.Add(MuscleNameId)
	Next
	Return RetList
End Sub

' Return a newly created list of all the top MuscleNameIds.  Does not
' take into consideration any device configuration.  All Top muscles that 
' are supported will be returned.  The list will be in no particular order
Public Sub CreateFullTopMuscleNameIdList As List
	Dim RetList As List
	RetList.Initialize
	For Each MuscleNameId In TopMuscleNameIdsSet.AsList
		RetList.Add(MuscleNameId)	
	Next
	Return RetList
End Sub


' Return a newly created list of all the bottom MuscleNameIds.  Does not
' take into consideration any device configuration.  All bottom muscles that 
' are supported will be returned.The list will be in no particular order
Public Sub CreateFullBottomMuscleNameIdList As List
	Dim RetList As List
	RetList.Initialize
	For Each BottomMuscleNameId In BottomMuscleNameIdsSet.AsList
		RetList.Add(BottomMuscleNameId)
	Next
	Return RetList
End Sub


' Creates a new list of muscle display names for hitting motion and returns it
Public Sub CreateMuscleDisplayNameHittingList As List
	Dim MuscleDisplayNameHittingList As List
	MuscleDisplayNameHittingList.Initialize
	For Each MuscleNameId As String In MuscleNameIdToUnivMuscleIdHittingMap.Keys
		Dim MuscleDisplayName As String = MapMuscleNameIdToMuscleDisplayName(MuscleNameId)
		MuscleDisplayNameHittingList.Add(MuscleDisplayName)
	Next
	Return MuscleDisplayNameHittingList
End Sub


' creates a new list of muscle display names for pitching motion and returns it
Public Sub CreateMuscleDisplayNamePitchingList As List
	Dim RetList As List
	RetList.Initialize
	For Each MuscleNameId As String In MuscleNameIdToUnivMuscleIdPitchingMap.Keys
		Dim MuscleDisplayName As String = MapMuscleNameIdToMuscleDisplayName(MuscleNameId)
		RetList.Add(MuscleDisplayName)
	Next
	Return RetList
End Sub


' creates a new list of muscle display names for the default motion and returns it.
' The default motion must have been set prior to calling this subroutind via 
' SetDefaultMapsToPitching or SetDefaultMapsToHitting
Public Sub CreateMuscleDisplayNameDefaultList As List
	Dim RetList As List
	RetList.Initialize
	For Each MuscleNameId As String In MuscleNameIdToUnivMuscleIdDefaultMap.Keys
		Dim MuscleDisplayName As String = MapMuscleNameIdToMuscleDisplayName(MuscleNameId)
		RetList.Add(MuscleDisplayName)
	Next
	Return RetList
End Sub


' Saves a configuration file containing the current configuration
' of the sensors.  Note that if the file exists it will be overwriten
' Dir is the directory in which to create the file
' FileName is the name of the file to create.
Public Sub SaveConfiguration(Dir As String, FileName As String)

	Dim ConfigLineList As List
	ConfigLineList.Initialize
	
	' file format version
	ConfigLineList.Add("FileFormatVersion=" & CURRENT_SENSOR_CONFIG_FILE_FORMAT_VERSION)
	
	' column headers
	ConfigLineList.Add("'MuscleNameId', 'MuscleDisplayName', 'HittingSensorIndex', 'PitchingSensorIndex'")
	
	' the csv data
	For Each MuscleNameId As String In AllMuscleNameIdsSet.AsList
		Dim ConfigLine As String = CreateConfigLineForMuscleNameId(MuscleNameId)
		ConfigLineList.Add(ConfigLine)
	Next
	
	File.WriteList(Dir, FileName, ConfigLineList)
End Sub


' Logs the current sensor configuration.  This is not the current
' configuration file although they should roughly match, this is what 
' the app understands to be the current sensor configuration
' of the sensors.  
Public Sub LogConfiguration

	Dim ConfigLineList As List
	ConfigLineList.Initialize
	
	' file format version
	ConfigLineList.Add("FileFormatVersion=" & CURRENT_SENSOR_CONFIG_FILE_FORMAT_VERSION)
	ImpLog.LogInfo(ConfigLineList.Get(0))
	
	' column headers
	ConfigLineList.Add("'MuscleNameId', 'MuscleDisplayName', 'HittingSensorIndex', 'PitchingSensorIndex'")
	ImpLog.LogInfo(ConfigLineList.Get(1))
	
	' the csv data
	For Each MuscleNameId As String In AllMuscleNameIdsSet.AsList
		Dim ConfigLine As String = CreateConfigLineForMuscleNameId(MuscleNameId)
		ConfigLineList.Add(ConfigLine)
		ImpLog.LogInfo(ConfigLine)
	Next
	
	ImpLog.LogInfo("")
	ImpLog.LogInfo("MuscleNameIdToFrontAvatarMap:")
	ImpLog.LogMap(MuscleNameIdToFrontAvatarMap, ImpLog.LOG_LEVEL_INFO)
	ImpLog.LogInfo("----")

	ImpLog.LogInfo("TopSensorToFrontAvatarHittingMap:")
	ImpLog.LogMap(TopSensorIdToFrontAvatarHittingMap, ImpLog.LOG_LEVEL_INFO)
	ImpLog.LogInfo("----")
	
	ImpLog.LogInfo("TopSensorIdToFrontAvatarPitchingMap:")
	ImpLog.LogMap(TopSensorIdToFrontAvatarPitchingMap, ImpLog.LOG_LEVEL_INFO)
	ImpLog.LogInfo("----")
	
	ImpLog.LogInfo("")
	ImpLog.LogInfo("MuscleNameIdToBackAvatarMap:")
	ImpLog.LogMap(MuscleNameIdToBackAvatarMap, ImpLog.LOG_LEVEL_INFO)
	ImpLog.LogInfo("----")

	ImpLog.LogInfo("TopSensorIdToBackAvatarHittingMap:")
	ImpLog.LogMap(TopSensorIdToBackAvatarHittingMap, ImpLog.LOG_LEVEL_INFO)
	ImpLog.LogInfo("----")
	
	ImpLog.LogInfo("TopSensorIdToBackAvatarPitchingMap:")
	ImpLog.LogMap(TopSensorIdToBackAvatarPitchingMap, ImpLog.LOG_LEVEL_INFO)
	ImpLog.LogInfo("----")

	
	ImpLog.LogInfo("BottomSensorIdToFrontAvatarHittingMap:")
	ImpLog.LogMap(BottomSensorIdToFrontAvatarHittingMap, ImpLog.LOG_LEVEL_INFO)
	ImpLog.LogInfo("----")
	
	ImpLog.LogInfo("BottomSensorIdToFrontAvatarPitchingMap:")
	ImpLog.LogMap(BottomSensorIdToFrontAvatarPitchingMap, ImpLog.LOG_LEVEL_INFO)
	ImpLog.LogInfo("----")
	
	ImpLog.LogInfo("BottomSensorIdToBackAvatarPitchingMap:")
	ImpLog.LogMap(BottomSensorIdToBackAvatarPitchingMap, ImpLog.LOG_LEVEL_INFO)
	ImpLog.LogInfo("----")
	
	ImpLog.LogInfo("BottomSensorIdToBackAvatarHittingMap:")
	ImpLog.LogMap(BottomSensorIdToBackAvatarHittingMap, ImpLog.LOG_LEVEL_INFO)
	ImpLog.LogInfo("----")
	
	ImpLog.LogInfo("BottomSensorIdToBackAvatarPitchingMap:")
	ImpLog.LogMap(BottomSensorIdToBackAvatarPitchingMap, ImpLog.LOG_LEVEL_INFO)
	ImpLog.LogInfo("----")
	
	ImpLog.LogInfo("UnivMuscleIdToMuscleNameIdHittingMap: (Univ Muscle IDs to Muscle Name IDs)")
	ImpLog.LogMap(UnivMuscleIdToMuscleNameIdHittingMap, ImpLog.LOG_LEVEL_INFO)
	ImpLog.LogInfo("----")

	ImpLog.LogInfo("UnivMuscleIdToMuscleNameIdPitchingMap (Univ Muscle IDs to Muscle Name IDs):")
	ImpLog.LogMap(UnivMuscleIdToMuscleNameIdPitchingMap, ImpLog.LOG_LEVEL_INFO)
	ImpLog.LogInfo("----")
	
	ImpLog.LogInfo("MuscleNameIdToUnivMuscleIdHittingMap: (Muscle Name IDs to Univ Muscle IDs)")
	ImpLog.LogMap(MuscleNameIdToUnivMuscleIdHittingMap, ImpLog.LOG_LEVEL_INFO)
	ImpLog.LogInfo("----")

	ImpLog.LogInfo("MuscleNameIdToUnivMuscleIdPitchingMap (Muscle Name IDs to Univ Muscle IDs):")
	ImpLog.LogMap(MuscleNameIdToUnivMuscleIdPitchingMap, ImpLog.LOG_LEVEL_INFO)
	ImpLog.LogInfo("----")
	
	ImpLog.LogInfo("TopMuscleNameIdsSet:")
	ImpLog.LogSet(TopMuscleNameIdsSet, ImpLog.LOG_LEVEL_INFO)
	ImpLog.LogInfo("----")

	ImpLog.LogInfo("BottomMuscleNameIdsSet:")
	ImpLog.LogSet(BottomMuscleNameIdsSet, ImpLog.LOG_LEVEL_INFO)
	ImpLog.LogInfo("----")
	
	ImpLog.LogInfo("AllMuscleNameIdsSet:")
	ImpLog.LogSet(AllMuscleNameIdsSet, ImpLog.LOG_LEVEL_INFO)
	ImpLog.LogInfo("----")

	ImpLog.LogInfo("MuscleDisplayNameToMuscleNameIdMap:")
	ImpLog.LogMap(MuscleDisplayNameToMuscleNameIdMap, ImpLog.LOG_LEVEL_INFO)
	ImpLog.LogInfo("----")

	ImpLog.LogInfo("MuscleNameIdToMuscleDisplayNameMap:")
	ImpLog.LogMap(MuscleNameIdToMuscleDisplayNameMap, ImpLog.LOG_LEVEL_INFO)
	ImpLog.LogInfo("----")

End Sub



' Returns a csv line that represents the configuration for a specific 
' muscle name id string.
' the returned string will be in csv format, string will be contained in 
' single quote marks and the line will be in the following order
' MuscleNameId, DisplayName, HittingSensorIndex, PitchingSensorIndex
'   MuscleNameId: String, is the muscle name unique identifier for the supported muscle must be in AllMuscleNameSet
'   DisplayName: String, this is how the muscle should be displayed for the users
' 	HittingSensorIndex: Int -1 or (0-15), The Sensor index values are passed from the core or -1 if not a hitting muscle
' 	PitchingSensorIndex: Int -1 or (0-15), The Sensor index values are passed from the core or -1 if not a pitching muscle
Private Sub CreateConfigLineForMuscleNameId(MuscleNameId As String) As String
	If(Not(AllMuscleNameIdsSet.Contains(MuscleNameId))) Then
		Return Null
	End If
	
	Dim StrBld As StringBuilder
	StrBld.Initialize
	
	' MuscleNameId
	CsvHelper.AddStringField(StrBld, MuscleNameId)
	
	' MuscleDisplayName (for now just use MuscleNameId as the display name
	CsvHelper.AddStringField(StrBld, MuscleNameId)
	
	' Hitting Sensor Id
	Dim HittingUnivMuscleId As Int = -1
	Dim HittingSensorId As Int = -1
	If (MuscleNameIdToUnivMuscleIdHittingMap.ContainsKey(MuscleNameId)) Then
		HittingUnivMuscleId = MuscleNameIdToUnivMuscleIdHittingMap.Get(MuscleNameId)
		If (UniversalMuscleIdIsTop(HittingUnivMuscleId)) Then
			' top muscle
			HittingSensorId = UniversalMuscleIdToTopMuscleId(HittingUnivMuscleId)
		Else If (UniversalMuscleIdIsBottom(HittingUnivMuscleId)) Then
			' Bottom muscle
			HittingSensorId = UniversalMuscleIdToBottomMuscleId(HittingUnivMuscleId)
		End If
	End If
	CsvHelper.AddIntField(StrBld, HittingSensorId)
	
	' Pitching Sensor Id
	Dim PitchingUnivMuscleId As Int = -1
	Dim PitchingSensorId As Int = -1
	If (MuscleNameIdToUnivMuscleIdPitchingMap.ContainsKey(MuscleNameId)) Then
		PitchingUnivMuscleId = MuscleNameIdToUnivMuscleIdPitchingMap.Get(MuscleNameId)
		If (UniversalMuscleIdIsTop(PitchingUnivMuscleId)) Then
			' top muscle
			PitchingSensorId = UniversalMuscleIdToTopMuscleId(PitchingUnivMuscleId)
		Else If (UniversalMuscleIdIsBottom(PitchingUnivMuscleId)) Then
			' Bottom muscle
			PitchingSensorId = UniversalMuscleIdToBottomMuscleId(PitchingUnivMuscleId)
		End If
	End If
	CsvHelper.AddIntField(StrBld, PitchingSensorId)
	
	Return StrBld.ToString
End Sub


' Reads sensor configuration from the configuration file
' Returns True if worked or false if encountered an error
Private Sub ReadConfiguration As Boolean
	
	Dim ConfigLineList As List
	ConfigLineList = File.ReadList(SENSOR_CONFIG_DIR, SENSOR_CONFIG_FILENAME)
	
	' Remove all comment lines and blank lines from the configuration lines
	Dim Index As Int = 0
	Do While (Index < ConfigLineList.Size)
		Dim CurLine As String = ConfigLineList.Get(Index).As(String).Trim
		If ((CurLine.StartsWith("#")) Or (CurLine.Length < 1)) Then
			ConfigLineList.RemoveAt(Index)
		Else
			Index = Index + 1
		End If
	Loop
	
	Dim VerLine As String = ConfigLineList.Get(0)
	If (VerLine.Length<3) Then 
		Return False
	End If
	Dim TempStrArr() As String = Regex.Split("=", VerLine)
	If (TempStrArr.Length <> 2) Then
		' Version line was not a valid format
		Return False
	End If
	Dim FileFormatVersion As Int
	Try
		FileFormatVersion = TempStrArr(1).Trim
	Catch
		' couldn't get the file format version as an int.
		Return False
	End Try
	If (FileFormatVersion <> 1) Then
		' unexpected version of the file
		Return False
	End If
	
	' Remove the version line
	ConfigLineList.RemoveAt(0)
	
	' remove the column header line
	ConfigLineList.RemoveAt(0)
	
	
	' Clear all the maps and then repopulate them based on the configuration file
	TopSensorIdToFrontAvatarHittingMap.Clear
	TopSensorIdToFrontAvatarPitchingMap.Clear
	BottomSensorIdToFrontAvatarHittingMap.Clear
	BottomSensorIdToFrontAvatarPitchingMap.Clear
	TopSensorIdToBackAvatarHittingMap.Clear
	TopSensorIdToBackAvatarPitchingMap.Clear
	BottomSensorIdToBackAvatarHittingMap.Clear
	BottomSensorIdToBackAvatarPitchingMap.Clear
	UnivMuscleIdToMuscleNameIdHittingMap.Clear
	MuscleNameIdToUnivMuscleIdHittingMap.Clear
	UnivMuscleIdToMuscleNameIdPitchingMap.Clear
	MuscleNameIdToUnivMuscleIdPitchingMap.Clear
	MuscleNameIdToMuscleDisplayNameMap.Clear
	MuscleDisplayNameToMuscleNameIdMap.Clear
	
	' Go through each line in the file and configure a muscle sensor
	For Each OneLine In ConfigLineList
		If (Not(ConfigureSensorIndexForOneMuscle(OneLine))) Then
			Return False
		End If
	Next
	
	Return True
End Sub


' configure a single muscle from its line in the configuration file
' ConfigLine is a line from the configuration file that represents
'            a single muscle.  it must be in the format:
'            MuscleNameId, DisplayName, HittingSensorIndex, PitchingSensorIndex
Private Sub ConfigureSensorIndexForOneMuscle(ConfigLine As String) As Boolean
	Try
		Dim FieldArr() As String = CsvHelper.GetAllFieldsFromLine(ConfigLine, True, True)
		If (FieldArr.Length <> 4) Then
			Return False
		End If
		
		' muscle Id name
		Dim MuscleNameId As String = CsvHelper.GetStringField(FieldArr, 0)
		If (Not(AllMuscleNameIdsSet.Contains(MuscleNameId))) Then
			' not a valid muscle name id
			Return False
		End If
		
		' display name
		Dim DisplayName As String = CsvHelper.GetStringField(FieldArr, 1) 
		If ((DisplayName == Null) Or (DisplayName.Length < 1)) Then
			DisplayName = MuscleNameId
		End If
		
		' Hitting sensor Id
		Dim HittingSensorIndex As Int = FieldArr(2)
		If (Not(IsValidSensorNumber(MuscleNameId, HittingSensorIndex))) Then
			Return False
		End If
		
		' Pitching sensor Id
		Dim PitchingSensorIndex As Int = FieldArr(3)
		If (Not(IsValidSensorNumber(MuscleNameId, PitchingSensorIndex))) Then
			Return False
		End If
		
		' Here we are assuming we have a valid muscle name id and valid sensor numbers (0-15) or -1
		' All the maps below need to be configured to match config line by adding a mapping
		' for ConfigLine

		' setup mappings between display name and muscle name IDs		
		MuscleNameIdToMuscleDisplayNameMap.Put(MuscleNameId, DisplayName)
		MuscleDisplayNameToMuscleNameIdMap.Put(DisplayName, MuscleNameId)
		
		' Hitting sensor ids handled in this if statement
		If (HittingSensorIndex <> -1) Then
			' The Hitting Id is valid
			Dim UnivMuscleId As Int = -1
			If (MuscleNameIdIsTop(MuscleNameId)) Then
				UnivMuscleId = CreateUnivMuscleIdForTop(HittingSensorIndex)
			Else If (MuscleNameIdIsBottom(MuscleNameId)) Then
				UnivMuscleId = CreateUnivMuscleIdForBottom(HittingSensorIndex)
			Else
				ImpLog.LogError("Session Helper - Muscle Name Id neither top nor bottom - could not get hitting universal id: " & MuscleNameId)
			End If
			
			' add a mapping from the MuscleNameId To the universal muscle Id
			MuscleNameIdToUnivMuscleIdHittingMap.Put(MuscleNameId, UnivMuscleId)
			UnivMuscleIdToMuscleNameIdHittingMap.Put(UnivMuscleId, MuscleNameId)

			' configure the front avatar hitting maps
			Dim FrontAvatarMuscleId As Int = MuscleNameIdToFrontAvatarId(MuscleNameId)
			If (FrontAvatarMuscleId <> FrontAvatarHelper.FT_INVALID) Then
				' This muscle has a corresponding front avatar muscle
				If (MuscleNameIdIsTop(MuscleNameId)) Then
					' its a top sensor so add to the top front avatar map
					TopSensorIdToFrontAvatarHittingMap.Put(HittingSensorIndex, FrontAvatarMuscleId)
				Else If (MuscleNameIdIsBottom(MuscleNameId)) Then
					' its a bottom muscle so add to the bottom front avatar map
					BottomSensorIdToFrontAvatarHittingMap.Put(HittingSensorIndex, FrontAvatarMuscleId)
				Else
					ImpLog.LogError("Session Helper - Muscle Name Id neither top nor bottom - could not add to front avatar hitting map: " & MuscleNameId)
				End If
			End If

			' configure the back avatar hitting maps
			Dim BackAvatarMuscleId As Int = MuscleNameIdToBackAvatarId(MuscleNameId)
			If (BackAvatarMuscleId <> BackAvatarHelper.BK_INVALID) Then
				' This muscle has a corresponding back avatar muscle
				If (MuscleNameIdIsTop(MuscleNameId)) Then
					' its a top sensor so add to the top back avatar map
					TopSensorIdToBackAvatarHittingMap.Put(HittingSensorIndex, BackAvatarMuscleId)
				Else If (MuscleNameIdIsBottom(MuscleNameId)) Then
					' its a bottom muscle so add to the bottom front avatar map
					BottomSensorIdToBackAvatarHittingMap.Put(HittingSensorIndex, BackAvatarMuscleId)
				Else
					ImpLog.LogError("Session Helper - Muscle Name Id neither top nor bottom - could not add to back avatar hitting map: " & MuscleNameId)
				End If
			End If


		End If
		
		' Pitching Sensor Ids handled in this if statement
		If (PitchingSensorIndex <> -1) Then
			' The Pitching sensor ID is valid
			Dim UnivMuscleId As Int = -1
			If (MuscleNameIdIsTop(MuscleNameId)) Then
				UnivMuscleId = CreateUnivMuscleIdForTop(PitchingSensorIndex)
			Else If (MuscleNameIdIsBottom(MuscleNameId)) Then
				UnivMuscleId = CreateUnivMuscleIdForBottom(PitchingSensorIndex)
			Else
				ImpLog.LogError("Session Helper - Muscle Name Id neither top nor bottom - could not get pitching universal id: " & MuscleNameId)

			End If
			
			' add a mapping from muscle name id to universal muscle ID
			MuscleNameIdToUnivMuscleIdPitchingMap.Put(MuscleNameId, UnivMuscleId)
			UnivMuscleIdToMuscleNameIdPitchingMap.Put(UnivMuscleId, MuscleNameId)

			' configure the front avatar pitching maps
			Dim FrontAvatarMuscleId As Int = MuscleNameIdToFrontAvatarId(MuscleNameId)
			If (FrontAvatarMuscleId <> FrontAvatarHelper.FT_INVALID) Then
				' This muscle has a corresponding front avatar muscle
				If (MuscleNameIdIsTop(MuscleNameId)) Then
					' its a top sensor so add to the top front avatar map
					TopSensorIdToFrontAvatarPitchingMap.Put(PitchingSensorIndex, FrontAvatarMuscleId)
				Else If (MuscleNameIdIsBottom(MuscleNameId)) Then
					' its a bottom muscle so add to the bottom front avatar map
					BottomSensorIdToFrontAvatarPitchingMap.Put(PitchingSensorIndex, FrontAvatarMuscleId)
				Else
					ImpLog.LogError("Session Helper - Muscle Name Id neither top nor bottom - could not add to front avatar hitting map: " & MuscleNameId)
				End If
			End If

			' configure the back avatar pitching maps
			Dim BackAvatarMuscleId As Int = MuscleNameIdToBackAvatarId(MuscleNameId)
			If (BackAvatarMuscleId <> BackAvatarHelper.BK_INVALID) Then
				' This muscle has a corresponding back avatar muscle
				If (MuscleNameIdIsTop(MuscleNameId)) Then
					' its a top sensor so add to the top back avatar map
					TopSensorIdToBackAvatarPitchingMap.Put(PitchingSensorIndex, BackAvatarMuscleId)
				Else If (MuscleNameIdIsBottom(MuscleNameId)) Then
					' its a bottom muscle so add to the bottom front avatar map
					BottomSensorIdToBackAvatarPitchingMap.Put(PitchingSensorIndex, BackAvatarMuscleId)
				Else
					ImpLog.LogError("Session Helper - Muscle Name Id neither top nor bottom - could not add to back avatar hitting map: " & MuscleNameId)
				End If
			End If
		End If

	Catch
		Log(LastException)
		Return False
	End Try

	Return True
End Sub


Private Sub IsValidSensorNumber(MuscleNameId As String, SensorIndex As Int) As Boolean
	If (TopMuscleNameIdsSet.Contains(MuscleNameId)) Then
		Return (SensorIndex >= -1 And SensorIndex < SESSION_TOP_NUM_SENSORS)
	Else If (BottomMuscleNameIdsSet.Contains(MuscleNameId)) Then
		Return (SensorIndex >= -1 And SensorIndex < SESSION_BOTTOM_NUM_SENSORS)
	Else
		Return False
	End If
End Sub




' Will return a universal muscle id for the specified muscle name ID.
' Universal muscle IDs can identify a top or bottom muscle
' MuscleNameId must be a MuscleNameId string returned from CreateMuscleNameHittingList
' IsHitting should be passed True for a hitting muscle or False for a pitching muscle
' The caller will need to pass the result of this subroutine to 
' UniversalMuscleIdIsTop or UniversialMuscleIdIsBottom to determine
' if its a top or bottom muscle
Public Sub UniversalMuscleGetIdForName(MuscleNameId As String, IsHitting As Boolean) As Int
	
	Dim UniversalId As Int = -1
	If (IsHitting) Then
		UniversalId = MuscleNameIdToUnivMuscleIdHittingMap.Get(MuscleNameId)
	Else
		UniversalId = MuscleNameIdToUnivMuscleIdPitchingMap.Get(MuscleNameId)
	End If
	
	Return UniversalId
End Sub


' Will return a universal muscle id for the specified muscle name Id.
' Universal muscle IDs can identify a top or bottom muscle
' MuscleName must be a string returned from CreateMuscleNameDefaultList
' The caller will need to pass the result of this subroutine to 
' UniversalMuscleIdIsTop or UniversialMuscleIdIsBottom to determine
' if its a top or bottom muscle.
' The default motion maps must be set prior to calling this routine via
' SetDefaultMapsToPitching or SetDefaultMapsToHitting
' Returns UNIVERSAL_MUSCLE_ID_INVALID if the MuscleName is invalid
Public Sub UniversalMuscleGetIdForNameDefault(MuscleNameId As String) As Int
	If (Not(MuscleNameIdToUnivMuscleIdDefaultMap.ContainsKey(MuscleNameId))) Then
		Return UNIVERSAL_MUSCLE_ID_INVALID
	End If
	
	Return MuscleNameIdToUnivMuscleIdDefaultMap.Get(MuscleNameId)
End Sub


' Determines if a muscle returned is from the top or bottom Core
Public Sub UniversalMuscleIdIsTop(UniversalMuscleId As Int) As Boolean
	If (UniversalMuscleId < SESSION_TOP_NUM_SENSORS) Then
		Return True
	End If
	Return False
End Sub


' Determines if a muscle returned is from the top or bottom Core
Public Sub UniversalMuscleIdIsBottom(UniversalMuscleId As Int) As Boolean
	If (UniversalMuscleId >= SESSION_TOP_NUM_SENSORS) Then
		Return True
	End If
	Return False
End Sub

' Returns the bottom muscle id for the universal muscle ID
' if the universal muscle id is not a bottom muscle id then returns BOT_SEN_INVALID
Public Sub UniversalMuscleIdToBottomMuscleId(UniversalMuscleId As Int) As Int
	If (Not(UniversalMuscleIdIsBottom(UniversalMuscleId))) Then
		Return BOT_SEN_INVALID
	End If
	
	Return UniversalMuscleId - SESSION_TOP_NUM_SENSORS
End Sub


' Returns the bottom muscle id for the universal muscle ID
' if the universal muscle id is not a top muscle id then returns TOP_SEN_INVALID
Public Sub UniversalMuscleIdToTopMuscleId(UniversalMuscleId As Int) As Int
	If (Not(UniversalMuscleIdIsTop(UniversalMuscleId))) Then
		Return TOP_SEN_INVALID
	End If
	
	' for top sensor the universal muscle ID and the top muscle ID are the same
	Return UniversalMuscleId
End Sub


' Gets the muscle name ID for passed universal muscle ID for the default 
' mapping (hitting or pitching)
' UniversalMuscleId is the universal muscle ID to find the muscle name Id for
' Returns the muscle Name ID if worked or empty string if didn't work.
Public Sub UniversalMuscleIdGetNameIdDefault(UniversalMuscleId As Int) As String
	If (UnivMuscleIdToMuscleNameIdDefaultMap.ContainsKey(UniversalMuscleId)) Then
		Return UnivMuscleIdToMuscleNameIdDefaultMap.Get(UniversalMuscleId)
	Else
		Return ""
	End If
End Sub


' Gets the muscle name ID for passed universal muscle ID for the hitting mapping 
' UniversalMuscleId is the universal muscle ID to find the muscle name Id for
' Returns the muscle Name ID if worked or empty string if didn't work.
Public Sub UniversalMuscleIdGetNameIdHitting(UniversalMuscleId As Int) As String 
	If (UnivMuscleIdToMuscleNameIdHittingMap.ContainsKey(UniversalMuscleId)) Then
		Return UnivMuscleIdToMuscleNameIdHittingMap.Get(UniversalMuscleId)
	Else
		Return ""
	End If
End Sub

' Gets the muscle name ID for passed universal muscle ID for the pitching mapping 
' UniversalMuscleId is the universal muscle ID to find the muscle name Id for
' Returns the muscle Name ID if worked or empty string if didn't work.
Public Sub UniversalMuscleIdGetNameIdPitching(UniversalMuscleId As Int) As String
	If (UnivMuscleIdToMuscleNameIdPitchingMap.ContainsKey(UniversalMuscleId)) Then
		Return UnivMuscleIdToMuscleNameIdPitchingMap.Get(UniversalMuscleId)
	Else
		Return ""
	End If
End Sub


' Translates the Top Sensor Id to a front avatar muscle Id if possible.
' if there is no corresponding front avatar muscle Id then FT_INVALID
' is returned
Public Sub MapHitterTopSensorIdToFrontAvatarMuscleId (TopSensorId As Int) As Int
	If (Not(TopSensorIdToFrontAvatarHittingMap.ContainsKey(TopSensorId))) Then
		Return FrontAvatarHelper.FT_INVALID
	End If
	Return TopSensorIdToFrontAvatarHittingMap.Get(TopSensorId)
End Sub


' Translates the Top Sensor Id to a front avatar muscle Id if possible.
' if there is no corresponding front avatar muscle Id then FT_INVALID
' is returned
Public Sub MapPitcherTopSensorIdToFrontAvatarMuscleId (TopSensorId As Int) As Int
	If (Not(TopSensorIdToFrontAvatarPitchingMap.ContainsKey(TopSensorId))) Then
		Return FrontAvatarHelper.FT_INVALID
	End If
	Return TopSensorIdToFrontAvatarPitchingMap.Get(TopSensorId)
End Sub


' Translates the Top Sensor Id to a front avatar muscle Id if possible.
' if there is no corresponding front avatar muscle Id then FT_INVALID
' is returned.  The default map will be used rather than a hitter or pitcher
' specific map. 
' The default motion maps must be set prior to calling this routine via
' SetDefaultMapsToPitching or SetDefaultMapsToHitting
Public Sub MapDefaultTopSensorIdToFrontAvatarMuscleId (TopSensorId As Int) As Int
	If (Not(TopSensorIdToFrontAvatarDefaultMap.ContainsKey(TopSensorId))) Then
		Return FrontAvatarHelper.FT_INVALID
	End If
	Return TopSensorIdToFrontAvatarDefaultMap.Get(TopSensorId)
End Sub


' Translates the Bottom Sensor Id to a front avatar muscle Id if possible.
' if there is no corresponding front avatar muscle Id then FT_INVALID
' is returned
Public Sub MapHitterBottomSensorIdToFrontAvatarMuscleId (BottomSensorId As Int) As Int
	If (Not(BottomSensorIdToFrontAvatarHittingMap.ContainsKey(BottomSensorId))) Then
		Return FrontAvatarHelper.FT_INVALID
	End If
	Return BottomSensorIdToFrontAvatarHittingMap.Get(BottomSensorId)
End Sub

' Translates the Top Sensor Id to a front avatar muscle Id if possible.
' if there is no corresponding front avatar muscle Id then FT_INVALID
' is returned
Public Sub MapPitcherBottomSensorIdToFrontAvatarMuscleId (BottomSensorId As Int) As Int
	If (Not(BottomSensorIdToFrontAvatarPitchingMap.ContainsKey(BottomSensorId))) Then
		Return FrontAvatarHelper.FT_INVALID
	End If
	Return BottomSensorIdToFrontAvatarPitchingMap.Get(BottomSensorId)
End Sub


' Translates the Bottom Sensor Id to a front avatar muscle Id if possible.
' if there is no corresponding front avatar muscle Id then FT_INVALID
' is returned. The default map will be used rather than a hitter or pitcher
' specific map.
' The default motion maps must be set prior to calling this routine via
' SetDefaultMapsToPitching or SetDefaultMapsToHitting
Public Sub MapDefaultBottomSensorIdToFrontAvatarMuscleId (BottomSensorId As Int) As Int
	If (Not(BottomSensorIdToFrontAvatarDefaultMap.ContainsKey(BottomSensorId))) Then
		Return FrontAvatarHelper.FT_INVALID
	End If
	Return BottomSensorIdToFrontAvatarDefaultMap.Get(BottomSensorId)
End Sub


' Translates the Top Sensor Id to a Back avatar muscle Id if possible.
' if there is no corresponding avatar muscle Id then FT_INVALID
' is returned
Public Sub MapHitterTopSensorIdToBackAvatarMuscleId (TopSensorId As Int) As Int
	If (Not(TopSensorIdToBackAvatarHittingMap.ContainsKey(TopSensorId))) Then
		Return BackAvatarHelper.BK_INVALID
	End If
	Return TopSensorIdToBackAvatarHittingMap.Get(TopSensorId)
End Sub

' Translates the Top Sensor Id to a back avatar muscle Id if possible.
' if there is no corresponding avatar muscle Id then FT_INVALID
' is returned
Public Sub MapPitcherTopSensorIdToBackAvatarMuscleId (TopSensorId As Int) As Int
	If (Not(TopSensorIdToBackAvatarPitchingMap.ContainsKey(TopSensorId))) Then
		Return BackAvatarHelper.BK_INVALID
	End If
	Return TopSensorIdToBackAvatarPitchingMap.Get(TopSensorId)
End Sub


' Translates the Top Sensor Id to a back avatar muscle Id if possible.
' if there is no corresponding avatar muscle Id then FT_INVALID
' is returned. The default map will be used rather than a hitter or pitcher
' specific map.
' The default motion maps must be set prior to calling this routine via
' SetDefaultMapsToPitching or SetDefaultMapsToHitting
Public Sub MapDefaultTopSensorIdToBackAvatarMuscleId (TopSensorId As Int) As Int
	If (Not(TopSensorIdToBackAvatarDefaultMap.ContainsKey(TopSensorId))) Then
		Return BackAvatarHelper.BK_INVALID
	End If
	Return TopSensorIdToBackAvatarDefaultMap.Get(TopSensorId)
End Sub


' Translates the Bottom Sensor Id to a back avatar muscle Id if possible.
' if there is no corresponding avatar muscle Id then FT_INVALID
' is returned
Public Sub MapHitterBottomSensorIdToBackAvatarMuscleId (BottomSensorId As Int) As Int
	If (Not(BottomSensorIdToBackAvatarHittingMap.ContainsKey(BottomSensorId))) Then
		Return BackAvatarHelper.BK_INVALID
	End If
	Return BottomSensorIdToBackAvatarHittingMap.Get(BottomSensorId)
End Sub

' Translates the Top Sensor Id to a front avatar muscle Id if possible.
' if there is no corresponding avatar muscle Id then FT_INVALID
' is returned
Public Sub MapPitcherBottomSensorIdToBackAvatarMuscleId (BottomSensorId As Int) As Int
	If (Not(BottomSensorIdToBackAvatarPitchingMap.ContainsKey(BottomSensorId))) Then
		Return BackAvatarHelper.BK_INVALID
	End If
	Return BottomSensorIdToBackAvatarPitchingMap.Get(BottomSensorId)
End Sub


' Translates the Top Sensor Id to a front avatar muscle Id if possible.
' if there is no corresponding avatar muscle Id then FT_INVALID
' is returned. The default map will be used rather than a hitter or pitcher
' specific map.
' The default motion maps must be set prior to calling this routine via
' SetDefaultMapsToPitching or SetDefaultMapsToHitting
Public Sub MapDefaultBottomSensorIdToBackAvatarMuscleId (BottomSensorId As Int) As Int
	If (Not(BottomSensorIdToBackAvatarDefaultMap.ContainsKey(BottomSensorId))) Then
		Return BackAvatarHelper.BK_INVALID
	End If
	Return BottomSensorIdToBackAvatarDefaultMap.Get(BottomSensorId)
End Sub


' Translates a muscle name ID to a muscle Display name
' If the passed muscle name Id doesn't have a configured display name then 
' the muscle name id is returned of it was a valid muscle name id.  if 
' the passed muscle name id was in valid then an empty string is returned.
Public Sub MapMuscleNameIdToMuscleDisplayName(MuscleNameId As String) As String
	If (Not(AllMuscleNameIdsSet.Contains(MuscleNameId))) Then
		' Invalid muscle name id was passed
		Return ""
	End If
	
	If (Not(MuscleNameIdToMuscleDisplayNameMap.ContainsKey(MuscleNameId))) Then
		Return MuscleNameId
	End If
	
	Return MuscleNameIdToMuscleDisplayNameMap.Get(MuscleNameId)
End Sub


' Translates a muscle display name to a muscle name id
' If the passed muscle display name Id wasn't configured but it is the same as 
'    a muscleNameId then that muscle name id will be returned.  
' If the MuscleDisplayName wasn't configured and also isn't a muscle name id then
'    the empty string will be returned
' an empty string is returned.
Public Sub MapMuscleDisplayNameToMuscleNameId(MuscleDisplayName As String) As String
	If (MuscleDisplayNameToMuscleNameIdMap.ContainsKey(MuscleDisplayName)) Then
		Return MuscleDisplayNameToMuscleNameIdMap.Get(MuscleDisplayName)
	End If
	
	If (AllMuscleNameIdsSet.Contains(MuscleDisplayName)) Then
		' Invalid muscle name id was passed
		Return MuscleDisplayName
	End If
	
	Return ""
End Sub


'Creates a new instance of SensorSampleData with values cloned from InSensorSampleData
'and returns that new object
Public Sub CloneSensorSampleData(InSensorSampleData As SensorSampleData) As SensorSampleData
	Dim NewData As SensorSampleData
	NewData.Initialize
	NewData.SensorValList.Initialize
	NewData.HeartRate = InSensorSampleData.HeartRate
	NewData.RespitoryRate = InSensorSampleData.RespitoryRate
	NewData.SampleDateTimeTick = InSensorSampleData.SampleDateTimeTick
	For Each Value As Int In InSensorSampleData.SensorValList
		NewData.SensorValList.Add(Value)
	Next
	Return NewData
End Sub


' Copy values in SrcData to the DestData including top and bottom sample lists.
' Return True if worked or false if did not work.
' does not set the data version
Public Sub CopySessionData (SrcData As SessionData, DestData As SessionData) As Boolean
	If ((SrcData == Null) Or (DestData == Null)) Then
		Return False
	End If
	If ((SrcData.IsInitialized == False) Or (DestData.IsInitialized == False)) Then
		Return False
	End If
	
	DestData.SessionId = SrcData.SessionId
	DestData.SessionName = SrcData.SessionName
	DestData.SessionHanded = SrcData.SessionHanded
	DestData.SessionMotion = SrcData.SessionMotion
	DestData.AthleteId = SrcData.AthleteId
	DestData.SessionVideoFileName = SrcData.SessionVideoFileName
	DestData.SessionDateTimeTicks = SrcData.SessionDateTimeTicks
	
	DestData.TopSensorSampleList.Clear
	For Each OneSensorSample As SensorSampleData In SrcData.TopSensorSampleList
		DestData.TopSensorSampleList.Add(CloneSensorSampleData(OneSensorSample))
	Next

	DestData.BottomSensorSampleList.Clear
	For Each OneSensorSample As SensorSampleData In SrcData.BottomSensorSampleList
		DestData.BottomSensorSampleList.Add(CloneSensorSampleData(OneSensorSample))
	Next

	Return True
End Sub


' Creates and initializes a SensorSampleData instance.
' no values are set but everything is initialized
Public Sub SensorSampleDataCreateAndInitialize As SensorSampleData
	Dim SensorSamp As SensorSampleData
	SensorSamp.Initialize
	SensorSamp.SensorValList.initialize
	Return SensorSamp
End Sub

' Create and return a single Sensor Sample Data
' filled with semi random values
' NumSensors is the number of sensor values for to add to the SensorValList 
' Returns the new instance or Null if error occured
Public Sub SensorSampleDataCreateRandom(NumSensors As Int) As SensorSampleData
	Dim SensorSamp As SensorSampleData = SensorSampleDataCreateAndInitialize
	SensorSamp.HeartRate = Rnd(20, 80)
	SensorSamp.RespitoryRate = Rnd(20, 45)
	SensorSamp.SampleDateTimeTick = DateTime.Now
	Dim Index As Int
	For Index = 0 To NumSensors - 1
		SensorSamp.SensorValList.Add(Rnd(20, 100))
	Next
	
	Return SensorSamp
End Sub


' Create and return a single Sensor Sample Data filled with values such that each sensor's value
' is set to some percent of a max value.  HR and RR will be random values within a range.
' NumSensors is the number of sensor values for to add to the SensorValList 
' PeakValueList is the list of peak values (Ints from 0 to 100) for each sensor.  It must have NumSensors values in it.
' PercentToPeakList is a list of floats for each sensor that  indicates how close to the max value the sensor should be.
' For example A value of 0.5 in this list indicates that the corresponding sensor value should be half of its max value. 
' A value of 1.0 indicates that the corresponding sensor value should be the max value.  Values higher than one indicate
' that the value for the corresponding sensor should drop off from the max at the same rate in which it built up but no
' sesnor values should be under 0
' Returns the new instance or Null if error occured
Public Sub SensorSampleDataCreateRandom2(NumSensors As Int, PeakValueList As List, PercentToPeakList As List) As SensorSampleData
	If ((PeakValueList.Size <> NumSensors) Or (PercentToPeakList.Size <> NumSensors)) Then
		Return Null
	End If
	
	' Min and max values for HR, random number between these numbers will be selected
	' The DateTime stuff at the end will make it plus or minus 6 depending on the current time
	Dim Const HEART_RATE_MIN As Int = 60 + ((DateTime.GetMinute(DateTime.Now) - 30) * 2) / 10
	Dim Const HEART_RATE_MAX As Int = 68 + ((DateTime.GetMinute(DateTime.Now) - 30) * 2) / 10
	
	' Min and max values for RR, random number between these numbers will be selected
	' The DateTime stuff at the end will make it plus or minus 6 depending on the current time
	Dim Const RESP_RATE_MIN As Int = 18 + ((DateTime.GetMinute(DateTime.Now) - 30) * 2) / 10
	Dim Const RESP_RATE_MAX As Int = 25 + ((DateTime.GetMinute(DateTime.Now) - 30) * 2) / 10
	
	Dim SensorSamp As SensorSampleData = SensorSampleDataCreateAndInitialize
	SensorSamp.HeartRate = Rnd(HEART_RATE_MIN, HEART_RATE_MAX+1)
	SensorSamp.RespitoryRate = Rnd(RESP_RATE_MIN, RESP_RATE_MAX+1)
	SensorSamp.SampleDateTimeTick = DateTime.Now
	Dim Index As Int
	For Index = 0 To NumSensors - 1
		Dim Peak As Int = PeakValueList.Get(Index)
		Dim PercentToPeak As Float = PercentToPeakList.Get(Index)
		Dim OneVal As Int = Round(PercentToPeak * Peak)
		If (PercentToPeak > 1.0) Then
			OneVal = Max(0, Round(Peak - ((PercentToPeak - 1.0) * Peak)))
		End If

		' To prevent the min muscle value from being 0 every session we'll pick a number between 20 and 30
		' and add or subtract -12 to +12 from it depending on the current minute
		If (OneVal < 20.0) Then
			OneVal = Rnd(20, 31) + ((DateTime.GetMinute(DateTime.Now) - 30) * 2) / 5
		End If
		SensorSamp.SensorValList.Add(OneVal)
	Next
	
	Return SensorSamp
End Sub



' Create a session with random data for the specified Athlete ID and with the 
' specified number of samples.  This subroutine will create random max values
' for each muscle and random times in the session at which the peak will be reached
' the rest of the data will be extrapolated.
' Return the newly created session or Null if could not create it for any reason
Public Sub SessionCreateRandom2(Ath As Athlete, NumSamples As Int, SamplesPerSec As Int) As Session
	Dim Sess As Session
	Sess.Initialize
	Dim TopSampleList As List
	TopSampleList.Initialize
	Dim BottomSampleList As List
	BottomSampleList.Initialize
	
	' Lowest and highest peak values for sensor max values
	' random values between these two will be used for peak values
	Dim Const SENSOR_VALUE_MIN As Int = 50
	Dim Const SENSOR_VALUE_MAX As Int = 95
	
	' Earliest and latest percentage through the session at which time
	' the peak value can be hit.  Random percentage between these
	' two values will be used as the time at which peak values are hit.
	Dim Const PEAK_TIME_PERCENT_MIN As Int = 35
	Dim Const PEAK_TIME_PERCENT_MAX As Int = 75
	
	Dim SessId As String = AppConsts.SESSION_INVALID_ID
	Dim SessName As String = "My Session " & Rnd(0, 1000)
	Dim SessHanded As Int = Rnd(AppConsts.HANDED_FIRST_VALUE, AppConsts.HANDED_LAST_VALUE+1)
	Dim SessMotion As Int
	If (Ath.IsMotionPitching) Then
		SessMotion = AppConsts.MOTION_PITCHING
	Else
		SessMotion = AppConsts.MOTION_HITTING
	End If
	
	'Dim SessVideoFileName As String = SESSION_DEFAULT_VIDEO_FILE_NAME
	Dim SessDateTimeTicks As Long = DateTime.Now
	Sess.SetAllExceptSamples(SessId, SessName, SessHanded, SessMotion, Ath.GetAthleteId, SessDateTimeTicks, AppVars.SettingsGetSensorConfigVer)
	
	Dim SampleCount As Int
	Dim AvgTicksBetweenSamples As Long = DateTime.TicksPerSecond / SamplesPerSec
	Dim GiveOrTakeTicks As Int = 5
	
	' List of peak Int values (valid values are 0 to 100), one for each sensor in the top core.  
	Dim PeakTopValueList As List
	PeakTopValueList.Initialize
	
	' List of floats (valid values between 0.0 and 1.0), one for each sensor in top core that specify how 	
	' far through the session the peak value should occur.  A value of 0.5 indicates that the sensor/muscle
	' identified by the index into the array should hit the peak value in PeakTopValueList halfway 
	' through the session 
	Dim PeakTopTimePercent As List
	PeakTopTimePercent.Initialize
	
	
	' List of peak Int values (valid values are 0 to 100), one for each sensor in the bottom core.
	Dim PeakBotValueList As List
	PeakBotValueList.Initialize
	
	' List of floats (valid values between 0.0 and 1.0), one for each sensor in bottom core that specify how
	' far through the session the peak value should occur.  A value of 0.5 indicates that the sensor/muscle
	' identified by the index into the array should hit the peak value in PeakBotValueList halfway
	' through the session	
	Dim PeakBotTimePercent As List
	PeakBotTimePercent.Initialize
	
	' Loop through each sensor in top core and set a 
	' random peak value for it for this session
	For TopSensorCounter = 0 To SESSION_TOP_NUM_SENSORS - 1
		
		' Set a peak value for this sensor 
		Dim OneTopPeakVal As Int = Rnd(SENSOR_VALUE_MIN, SENSOR_VALUE_MAX+1)
		PeakTopValueList.Add(OneTopPeakVal)
		
		' Set a percentage through the session at which the peak should be hit.
		' divide by 100 to get Float value between 0.0 and 1.0
		PeakTopTimePercent.Add((Rnd(PEAK_TIME_PERCENT_MIN, PEAK_TIME_PERCENT_MAX+1)/100))
	Next


	' Loop through each sensor in bottom core and set a
	' random peak value for it for this session
	For BotSensorCounter = 0 To SESSION_BOTTOM_NUM_SENSORS - 1
		
		' Set a peak value for this sensor
		Dim OneBotPeakVal As Int = Rnd(SENSOR_VALUE_MIN, SENSOR_VALUE_MAX+1)
		PeakBotValueList.Add(OneBotPeakVal)
		
		' Set a percentage through the session at which the peak should be hit.
		' divide by 100 to get Float value between 0.0 and 1.0
		PeakBotTimePercent.Add((Rnd(PEAK_TIME_PERCENT_MIN, PEAK_TIME_PERCENT_MAX+1)/100))
	Next


	' Loop through each sample that we need to create
	For SampleCount = 0 To NumSamples - 1
		
		' This is the percent of the way through the session this sample is
		Dim PercentOfSession As Float = SampleCount / NumSamples
		
		' Create a list of floats, one for each sensor that contains a number from 0.0 to 1.0 
		' that indicates how close this sample is to the peak value for each sensor.
		Dim TopPercentOfPeakList As List
		TopPercentOfPeakList.Initialize
		Dim TopSensorIndex As Int
		For TopSensorIndex = 0 To SESSION_TOP_NUM_SENSORS - 1
			Dim PercentOfOnePeakTop As Float = PercentOfSession / PeakTopTimePercent.Get(TopSensorIndex)
			TopPercentOfPeakList.Add(PercentOfOnePeakTop)
		Next
		
		' Create the SensorSampleData for this sample's top core based on how close the current sample is to each sensor's peak value
		Dim SensorSampTop As SensorSampleData = SensorSampleDataCreateRandom2(SESSION_TOP_NUM_SENSORS, PeakTopValueList, TopPercentOfPeakList)
		
		' Update the time stamp to look like there is time between samples.
		SensorSampTop.SampleDateTimeTick = (SessDateTimeTicks + (AvgTicksBetweenSamples * (SampleCount+1))) + Rnd(0-GiveOrTakeTicks, GiveOrTakeTicks+1)
		
		' Add to the top core's sample list
		TopSampleList.Add(SensorSampTop)


		' Create a list of floats, one for each sensor that contains a number from 0.0 to 1.0
		' that indicates how close this sample is to the peak value for each sensor.
		Dim BotPercentOfPeakList As List
		BotPercentOfPeakList.Initialize
		Dim BotSensorIndex As Int
		For BotSensorIndex = 0 To SESSION_BOTTOM_NUM_SENSORS - 1
			Dim PercentOfOnePeakBot As Float = PercentOfSession / PeakBotTimePercent.Get(BotSensorIndex)
			BotPercentOfPeakList.Add(PercentOfOnePeakBot)
		Next
		Dim SensorSampBottom As SensorSampleData = SensorSampleDataCreateRandom2(SESSION_BOTTOM_NUM_SENSORS, PeakBotValueList, BotPercentOfPeakList)

		' Update the time stamp to look like there is time between samples.
		SensorSampBottom.SampleDateTimeTick = (SessDateTimeTicks + (AvgTicksBetweenSamples * (SampleCount+1))) + Rnd(0-GiveOrTakeTicks, GiveOrTakeTicks+1)

		' Add To the bottom core's sample list
		BottomSampleList.Add(SensorSampBottom)

	Next

	' Set the session's top and bottom sample lists to the lists created above.
	Sess.SetTopSensorSampleList(TopSampleList)
	Sess.SetBottomSensorSampleList(BottomSampleList)
	
	Return Sess

End Sub


' Create a session with random data for the specified Athlete ID and with the 
' specified number of samples.
' Return the newly created session or Null if could not create it for any reason
Public Sub SessionCreateRandom(Ath As Athlete, NumSamples As Int, SamplesPerSec As Int) As Session
	Dim Sess As Session
	Sess.Initialize
	Dim TopSampleList As List
	TopSampleList.Initialize
	Dim BottomSampleList As List
	BottomSampleList.Initialize
	
	Dim SessId As String = AppConsts.SESSION_INVALID_ID
	Dim SessName As String = "My Session " & Rnd(0, 1000)
	Dim SessHanded As Int = Rnd(AppConsts.HANDED_FIRST_VALUE, AppConsts.HANDED_LAST_VALUE+1)
	Dim SessMotion As Int 
	If (Ath.IsMotionPitching) Then
		SessMotion = AppConsts.MOTION_PITCHING
	Else
		SessMotion = AppConsts.MOTION_HITTING
	End If
	
	'Dim SessVideoFileName As String = SESSION_DEFAULT_VIDEO_FILE_NAME
	Dim SessDateTimeTicks As Long = DateTime.Now
	Sess.SetAllExceptSamples(SessId, SessName, SessHanded, SessMotion, Ath.GetAthleteId, SessDateTimeTicks, AppVars.SettingsGetSensorConfigVer) 
	
	Dim SampleCount As Int
	Dim AvgTicksBetweenSamples As Long = DateTime.TicksPerSecond / SamplesPerSec
	Dim GiveOrTakeTicks As Int = 5
	
	For SampleCount = 0 To NumSamples - 1
		Dim SensorSampTop As SensorSampleData = SensorSampleDataCreateRandom(SESSION_TOP_NUM_SENSORS)
		
		' Update the time stamp to look like there is time between samples.
		SensorSampTop.SampleDateTimeTick = (SessDateTimeTicks + (AvgTicksBetweenSamples * (SampleCount+1))) + Rnd(0-GiveOrTakeTicks, GiveOrTakeTicks+1)
		
		' Add to the list
		TopSampleList.Add(SensorSampTop)

		Dim SensorSampBottom As SensorSampleData = SensorSampleDataCreateRandom(SESSION_BOTTOM_NUM_SENSORS)

		' Update the time stamp to look like there is time between samples.
		SensorSampBottom.SampleDateTimeTick = (SessDateTimeTicks + (AvgTicksBetweenSamples * (SampleCount+1))) + Rnd(0-GiveOrTakeTicks, GiveOrTakeTicks+1)

		BottomSampleList.Add(SensorSampBottom)
		
	Next

	Sess.SetTopSensorSampleList(TopSampleList)
	Sess.SetBottomSensorSampleList(BottomSampleList)	
	
	Return Sess

End Sub


' Change a sensor value to a muscle Level.  Sensor values are integers from 
' 0 to 100 and muscle levels are on of the AppConsts.MUSCLE_LEVEL_XXX consts
Public Sub SensorValueToMuscleLevel(SensorValue As Int) As Int
	' We have mapped the sensor id to a muscle id in the front avatar
	' Now get the level for the muscle based on its value
	
	If (SensorValue >= AppConsts.SENSOR_HIGH_THRESHOLD) Then
		' 89 to 100 is high (Green)
		Return AppConsts.MUSCLE_LEVEL_HIGH
		
	Else if (SensorValue >= AppConsts.SENSOR_MED_THRESHOLD) Then
		' 75 to 88 is medium (Yellow)
		Return AppConsts.MUSCLE_LEVEL_MED
			
	Else if (SensorValue >= AppConsts.SENSOR_LOW_THRESHOLD) Then
		' 60 to 74 is Low (Orange)
		Return AppConsts.MUSCLE_LEVEL_LOW
			
	Else If (SensorValue >= AppConsts.SENSOR_VERY_LOW_THRESHOLD) Then
		' 1 to 59 is very low (Red)
		Return AppConsts.MUSCLE_LEVEL_VERY_LOW
	Else 
		' must be zero
		Return AppConsts.MUSCLE_LEVEL_NONE
	End If

End Sub


' Find and return a string that is the the name of the color that corresponds to a level
' Level is the muscle level for which a color text string will be returned.  Must  be one of AppConsts.MUSCLE_LEVEL_XXX
' LevelForNone specifies a level to use if the passed level is AppConsts.MUSCLE_LEVEL_NONE.  Any AppConsts.MUSCLE_LEVEL_XXX  
'              value can be passed including AppConsts_MUSCLE_LEVEL_NONE   
Public Sub MuscleLevelToColorText(Level As Int,  LevelForNone As Int) As String
	Dim LevelToUse As Int = Level
	
	If ((LevelForNone <> AppConsts.MUSCLE_LEVEL_NONE) And (Level == AppConsts.MUSCLE_LEVEL_NONE)) Then
		LevelToUse = LevelForNone
	End If


	If (((LevelToUse < AppConsts.MUSCLE_LEVEL_FIRST) Or (LevelToUse > AppConsts.MUSCLE_LEVEL_LAST)) Or ((LevelToUse < 0) Or (LevelToUse > AppConsts.MUSCLE_LEVEL_COLOR_TEXT_ARR.Length-1))) Then
		Return AppConsts.MUSCLE_LEVEL_COLOR_TEXT_ARR(AppConsts.MUSCLE_LEVEL_NONE)
	End If
	
	Return AppConsts.MUSCLE_LEVEL_COLOR_TEXT_ARR(LevelToUse)
	
End Sub


' Find and return an ARGB value for a muscle level
' Level is the muscle level for which a color is needed.  It must be one of AppConsts.MUSCLE_LEVEL_XXX values
' LevelForNone specifies a level to use if the passed level is AppConsts.MUSCLE_LEVEL_NONE.  Any AppConsts.MUSCLE_LEVEL_XXX  
'              value can be passed including AppConsts_MUSCLE_LEVEL_NONE   
Public Sub MuscleLevelToARGB(Level As Int, LevelForNone As Int) As Int
	
	Dim LevelToUse As Int = Level
	If ((LevelForNone <> AppConsts.MUSCLE_LEVEL_NONE) And (Level == AppConsts.MUSCLE_LEVEL_NONE)) Then
		LevelToUse = LevelForNone
	End If
	
	If (((LevelToUse < AppConsts.MUSCLE_LEVEL_FIRST) Or (LevelToUse > AppConsts.MUSCLE_LEVEL_LAST)) Or ((LevelToUse < 0) Or (LevelToUse > AppConsts.MUSCLE_LEVEL_ARGB_ARR.Length-1))) Then
		Return AppConsts.MUSCLE_LEVEL_ARGB_ARR(AppConsts.MUSCLE_LEVEL_NONE)
	End If

	Return AppConsts.MUSCLE_LEVEL_ARGB_ARR(LevelToUse)
	
End Sub


' Gets a list of universal muscle Ids for all hitting muscles
Public Sub UniversalMuscleIdGetAllHitting As List 
	Dim RetList As List 
	RetList.Initialize
	
	For Each OneId As Int In UnivMuscleIdToMuscleNameIdHittingMap.Keys
		Dim UniversalMuscleId As Int = OneId
		RetList.Add(UniversalMuscleId)
	Next
	Return RetList
End Sub


' Gets a list of universal muscle Ids for all Pitiching muscles
Public Sub UniversalMuscleIdGetAllPitching As List 
	Dim RetList As List 
	RetList.Initialize
	
	'MuscleIdToNameHittingMap
	For Each OneId As Int In UnivMuscleIdToMuscleNameIdPitchingMap.Keys
		Dim UniversalMuscleId As Int = OneId
		RetList.Add(UniversalMuscleId)
	Next
	Return RetList
End Sub


' For a Universal MuscleId, gets the value for that muscle from a passed in SensorSampleData (top and bottom)
' UniversalMuscleId is the universal muscle Id for which we want the value from the sample
' TopSensSampData is the SensorSampleData that holds the samples for all muscles from top sensor
' BotSensSampData is the SensorSampleData that holds the samples for all muscles from bottom sensor
Public Sub UniversalMuscleIdValue(UniversalMuscleId As Int, TopSensSampData As SensorSampleData, BotSensSampData As SensorSampleData) As Int
	Dim RetVal As Int = 0
	If (UniversalMuscleIdIsTop(UniversalMuscleId)) Then
		' Is top muscle
		Dim TopMuscleId As Int = UniversalMuscleIdToTopMuscleId(UniversalMuscleId)
		RetVal = TopSensSampData.SensorValList.Get(TopMuscleId)
	Else
		' must be bottom
		Dim BotMuscleId As Int = UniversalMuscleIdToBottomMuscleId(UniversalMuscleId)
		RetVal = BotSensSampData.SensorValList.Get(BotMuscleId)
	End If
	Return RetVal
End Sub


' Get a list of universal muscleIds for the default motion (Hitting or pitching)
' The default motion maps must be set prior to calling this routine via
' SetDefaultMapsToPitching or SetDefaultMapsToHitting
Public Sub UniversalMuscleIdGetAllDefault As List
	Dim RetList As List 
	RetList.Initialize
	
	For Each OneId As Int In UnivMuscleIdToMuscleNameIdDefaultMap.Keys
		Dim UniversalMuscleId As Int = OneId
		RetList.Add(UniversalMuscleId)
	Next
	Return RetList
End Sub

' Gets a list of Top sensor Ids for all hitting muscle sensors
Public Sub TopSensorIdGetAllHitting As List
	Dim RetList As List 
	RetList.Initialize
	
	For Each OneId As Int In UnivMuscleIdToMuscleNameIdHittingMap.Keys
		Dim UniversalMuscleId As Int = OneId
		If (UniversalMuscleIdIsTop(UniversalMuscleId)) Then
			RetList.Add(UniversalMuscleIdToTopMuscleId(UniversalMuscleId))
		End If
	Next
	Return RetList
End Sub


' Gets a list of Top sensor Ids for all pitching muscle sensors
Public Sub TopSensorIdGetAllPitching As List
	Dim RetList As List
	RetList.Initialize
	
	For Each OneId As Int In UnivMuscleIdToMuscleNameIdPitchingMap.Keys
		Dim UniversalMuscleId As Int = OneId
		If (UniversalMuscleIdIsTop(UniversalMuscleId)) Then
			RetList.Add(UniversalMuscleIdToTopMuscleId(UniversalMuscleId))
		End If
	Next
	Return RetList
End Sub


' Gets a list of Top sensor Ids for all the default motion (hitting/Pitching) muscle sensors
' The default motion maps must be set prior to calling this routine via
' SetDefaultMapsToPitching or SetDefaultMapsToHitting
Public Sub TopSensorIdGetAllDefault As List
	Dim RetList As List 
	RetList.Initialize
	
	For Each OneId As Int In UnivMuscleIdToMuscleNameIdDefaultMap.Keys
		Dim UniversalMuscleId As Int = OneId
		If (UniversalMuscleIdIsTop(UniversalMuscleId)) Then
			RetList.Add(UniversalMuscleIdToTopMuscleId(UniversalMuscleId))
		End If
	Next
	Return RetList
End Sub



' Gets a list of bottom sensor Ids for all Hitting muscle sensors
Public Sub BottomSensorIdGetAllHitting As List
	Dim RetList As List 
	RetList.Initialize
	
	For Each OneId As Int In UnivMuscleIdToMuscleNameIdHittingMap.Keys
		Dim UniversalMuscleId As Int = OneId
		If (UniversalMuscleIdIsBottom(UniversalMuscleId)) Then
			RetList.Add(UniversalMuscleIdToBottomMuscleId(UniversalMuscleId))
		End If
	Next
	Return RetList
End Sub


' Gets a list of bottom sensor Ids for all Hitting muscle sensors
public Sub BottomSensorIdGetAllPitching As List
	Dim RetList As List 
	RetList.Initialize
	
	For Each OneId As Int In UnivMuscleIdToMuscleNameIdPitchingMap.Keys
		Dim UniversalMuscleId As Int = OneId
		If (UniversalMuscleIdIsBottom(UniversalMuscleId)) Then
			RetList.Add(UniversalMuscleIdToBottomMuscleId(UniversalMuscleId))
		End If
	Next
	Return RetList
End Sub


' Gets a list of bottom sensor Ids for all muscle sensors for default motion (hitting or pitching)
' The default motion maps must be set prior to calling this routine via
' SetDefaultMapsToPitching or SetDefaultMapsToHitting
Public Sub BottomSensorIdGetAllDefault As List
	Dim RetList As List 
	RetList.Initialize
	
	For Each OneId As Int In UnivMuscleIdToMuscleNameIdDefaultMap.Keys
		Dim UniversalMuscleId As Int = OneId
		If (UniversalMuscleIdIsBottom(UniversalMuscleId)) Then
			RetList.Add(UniversalMuscleIdToBottomMuscleId(UniversalMuscleId))
		End If
	Next
	Return RetList
End Sub



' Reads a CSV file that was created via the CreateSessionCsv and populates a list of 
' SensorSampleData objects with the results.
' No user feedback will be provided regardless of success or failure
' CsvDirPath is the full path to the directory that contains the csv file to read
' CsvFileName is the file name of the csv file that exists in CsvDirPath
' SensorSampleList is a list that should be initialized before calling this subroutine
'   this subroutine will clear the list and then add a SensorSampleData instance for each 
'   line in the csv file
' Returns True if works or false if could not read the csv file.
Private Sub ReadSessionCsv(CsvDirPath As String, CsvFileName As String, SensorSampleList As List) As Boolean
	Try
		SensorSampleList.Clear
		
		Dim CsvLineList As List
		'CsvLineList.Initialize
		
		' Read the whole file into our list of lines
		CsvLineList = File.ReadList(CsvDirPath, CsvFileName)
		
		' Delete the header line
		CsvLineList.RemoveAt(0)
		
		' Loop through remaining lines and create a new SensorSampleData for each line and add
		' that to the SensorSampleList
		For Each OneCsvLine As String In CsvLineList
			Dim OneSenSampData As SensorSampleData = SensorSampleDataCreateAndInitialize
			Dim ValsArr() As String = Regex.Split(",", OneCsvLine)
			OneSenSampData.SampleDateTimeTick = ValsArr(0)
			OneSenSampData.HeartRate = ValsArr(1)
			OneSenSampData.RespitoryRate = ValsArr(2)
			
			Dim ValIndex As Int
			For ValIndex = 3 To ValsArr.Length-1
				Dim OneVal As Int = ValsArr(ValIndex)
				OneSenSampData.SensorValList.Add(OneVal)
			Next
			SensorSampleList.Add(OneSenSampData)
		Next
	Catch
		ImpLog.LogError("Exception encountered reading csv file: " & LastException.Message)
		Return False
	End Try
	
	Return True	
End Sub


' Write a csv file to the filesystem for a list of SensorSampleDatas
' OutDirPath is the path of the directory into which the file will be written
' OutFileName is the name of the file to create it it should include the ".csv" extension if desired
' SensorSampleList is the list of SensorSampleData that will be written. 
Private Sub CreateSessionCsv(OutDirPath As String, OutFileName As String, SensorSampList As List, IsTop As Boolean, IsHitting As Boolean)
	Dim UNUSED_MUSCLE_NAME As String = "Unused"
	Dim NameList As List
	NameList.Initialize
	Dim MuscleId As Int
	Dim UniversalMuscleId As Int
	Dim UnusedCount As Int = 1
	
	Dim NumMuscleSensors As Int
	If (IsTop) Then
		NumMuscleSensors = SESSION_TOP_NUM_SENSORS
	Else
		NumMuscleSensors = SESSION_BOTTOM_NUM_SENSORS
	End If
	
	For MuscleId = 0 To NumMuscleSensors - 1
		If (IsTop) Then
			UniversalMuscleId = GetUniversalMuscleIdForTopSensorId(MuscleId)
		Else
			UniversalMuscleId = GetUniversalMuscleIdForBottomSensorId(MuscleId)
		End If
		'Dim MuscleName As String
		Dim MuscleNameObj As Object
		If (IsHitting) Then
			MuscleNameObj = UnivMuscleIdToMuscleNameIdHittingMap.Get(UniversalMuscleId)
		Else
			MuscleNameObj = UnivMuscleIdToMuscleNameIdPitchingMap.Get(UniversalMuscleId)
		End If
		If (MuscleNameObj == Null) Then
			NameList.Add(UNUSED_MUSCLE_NAME & UnusedCount)
			UnusedCount = UnusedCount + 1
		Else
			NameList.Add(MuscleNameObj)
		End If
	Next
	
	Dim WriterTop As TextWriter
	WriterTop.Initialize(File.OpenOutput(OutDirPath, OutFileName, False))
	WriterTop.Write("Ticks, Heart Rate, Breathing Rate, ")

	For MuscleId = 0 To NumMuscleSensors - 1
		WriterTop.Write(NameList.Get(MuscleId))
		If (MuscleId < (NumMuscleSensors - 1)) Then
			WriterTop.Write(",")
		End If
	Next
	WriterTop.WriteLine("")
	
	'WriterTop.WriteLine("ts,hr,br,e1,e2,e3,e4,e5,e6,e7,e8,e9,e10,e11,e12,e13,e14,e15")
	
	For Each OneSamp As SensorSampleData In SensorSampList
		WriterTop.Write(OneSamp.SampleDateTimeTick & ",")		'timestamp
		WriterTop.Write(OneSamp.HeartRate & ",")		    	'heart rate
		WriterTop.Write(OneSamp.RespitoryRate & ",")			'respitory rate
		Dim SensorIndex As Int
		For SensorIndex = 0 To OneSamp.SensorValList.Size - 2
			If ((NameList.Get(SensorIndex)).As(String).StartsWith(UNUSED_MUSCLE_NAME)) Then
				' if its a muscle ID that is unused write a zero value even though
				' the device may have erroneously reported a value for the muscle
				WriterTop.Write("0,")
			Else
				WriterTop.Write(OneSamp.SensorValList.Get(SensorIndex) & ",")	'sensor values
			End If
		Next
		If ((NameList.Get(OneSamp.SensorValList.Size - 1)).As(String).StartsWith(UNUSED_MUSCLE_NAME)) Then
			WriterTop.WriteLine("0")
		Else
			WriterTop.WriteLine(OneSamp.SensorValList.Get(OneSamp.SensorValList.Size - 1))
		End If
	Next
	WriterTop.Close

End Sub


Private Sub SessionExportGetHeaderFileName(BaseFileName As String) As String
	Return FileHelper.CleanseFileName(BaseFileName & SESS_EXP_HEAD_SUFIX)
End Sub

Public Sub SessionExportGetTopSamplesFileName(BaseFileName As String) As String
	Return FileHelper.CleanseFileName(BaseFileName & SESS_EXP_TOP_SUFIX)
End Sub

Public Sub SessionExportGetTopEnhancedSamplesFileName(BaseFileName As String) As String
	Return FileHelper.CleanseFileName(BaseFileName & SESS_EXP_TOP_ENHANCED_SUFIX)
End Sub

Public Sub SessionExportGetBottomSamplesFileName(BaseFileName As String) As String
	Return FileHelper.CleanseFileName(BaseFileName & SESS_EXP_BOT_SUFIX)
End Sub

Public Sub SessionExportGetBottomEnhancedSamplesFileName(BaseFileName As String) As String
	Return FileHelper.CleanseFileName(BaseFileName & SESS_EXP_BOT_ENHANCED_SUFIX)
End Sub


Private Sub SessionExportGetVideoFileName(BaseFileName As String) As String
	Return FileHelper.CleanseFileName(BaseFileName & SESS_EXP_VID_SUFIX)
End Sub

Public Sub SessionExportGetZipFileName(BaseFileName As String) As String
	Return FileHelper.CleanseFileName(BaseFileName & SESS_EXP_SESS_SUFIX)
End Sub

' Create a text file that has all the info about the session besides the sampled data
Private Sub CreateSessionHeaderTextFile(Sess As Session, DirPath As String, BaseFileName As String)
	Dim MapToWrite As Map
	MapToWrite.Initialize
	
	' Put fields and values that are in the session to the map
	MapToWrite.Put(KEY_SESS_EXP_SESS_DATA_VER, Sess.GetSessionDataVersion)
	MapToWrite.Put(KEY_SESS_EXP_TICKS, Sess.GetDateTimeTicks)
	MapToWrite.Put(KEY_SESS_EXP_NAME, Sess.GetName)
	MapToWrite.Put(KEY_SESS_EXP_SESS_ID, Sess.GetSessionId)
	MapToWrite.Put(KEY_SESS_EXP_SESS_ATH_ID, Sess.GetSessionAthleteId)
	MapToWrite.Put(KEY_SESS_EXP_IS_HITTING, Sess.IsMotionHitting)
	MapToWrite.Put(KEY_SESS_EXP_IS_PITCHING, Sess.IsMotionPitching)
	MapToWrite.Put(KEY_SESS_EXP_IS_LEFT_HANDED, Sess.IsLeftHanded)
	MapToWrite.Put(KEY_SESS_EXP_IS_RIGHT_HANDED, Sess.IsRightHanded)
	MapToWrite.Put(KEY_SESS_EXP_DB_VID_FILENAME, Sess.GetVideoFileName)

	' Put meta fields and values for the session to the map.  These fields do not need to be imported 
	MapToWrite.Put(KEY_SESS_EXP_EXPORTED_VIDEO_FILENAME, SessionExportGetVideoFileName(BaseFileName))
	MapToWrite.Put(KEY_SESS_EXP_EXPORTED_TOP_SAMPLES_FILENAME, SessionExportGetTopSamplesFileName(BaseFileName))
	MapToWrite.Put(KEY_SESS_EXP_EXPORTED_BOTTOM_SAMPLES_FILENAME, SessionExportGetBottomSamplesFileName(BaseFileName))
	MapToWrite.Put(KEY_SESS_EXP_EXTRA_APP_VER, AppConsts.APP_VER_DISPLAY_STR)
	MapToWrite.Put(KEY_SESS_EXP_SENSOR_CONFIG_VER, Sess.GetSensorConfigVer)
	
	Dim SaveDateFormat As String = DateTime.DateFormat
	Dim SaveTimeFormat As String = DateTime.TimeFormat
	DateTime.DateFormat = "yyyy-MM-dd"
	DateTime.TimeFormat = "HH-mm-ss a (Z)"
	MapToWrite.Put(KEY_SESS_EXP_EXTRA_SESS_DATE, DateTime.Date(Sess.GetDateTimeTicks))
	MapToWrite.Put(KEY_SESS_EXP_EXTRA_SESS_TIME, DateTime.Time(Sess.GetDateTimeTicks))
	DateTime.DateFormat = SaveDateFormat
	DateTime.TimeFormat = SaveTimeFormat

	MapToWrite.Put(KEY_SESS_EXP_EXTRA_SESS_DURATION_READABLE, Sess.GetSessionDurationMinutes & " minutes and " & Round2((Sess.GetSessionDurationSeconds - (Sess.GetSessionDurationSeconds/60)), 0) & " seconds")
	  
	MapToWrite.Put(KEY_SESS_EXP_EXTRA_SESS_DURATION_TICKS, Sess.GetSessionDurationTicks)
	MapToWrite.Put(KEY_SESS_EXP_EXTRA_SESS_ENHANCED_USE_MOVING_AVG, AppVars.SettingsGetUseMovingAvgForEnhancedSamples)
	MapToWrite.Put(KEY_SESS_EXP_EXTRA_SESS_ENHANCED_MOVING_AVG_SECS, AppVars.SettingsGetEnhancedSamplesMovingAvgSecs)

	Dim HeaderFileName As String = SessionExportGetHeaderFileName(BaseFileName)
	File.WriteMap(DirPath, HeaderFileName, MapToWrite)

End Sub



Public Sub SessionExportTopSensorDataAsCsv(Sess As Session, DirPath As String, BaseFileName As String, IncludeEnhancedSamples As Boolean) As Boolean
	Dim ExportTopFileName As String = SessionExportGetTopSamplesFileName(BaseFileName)
	ImpLog.LogInfo("SessionHelper, Exporting session top sensor to file: " & ExportTopFileName)

	If (Sess.IsMotionHitting) Then
		CreateSessionCsv(DirPath, ExportTopFileName, Sess.GetTopSensorSampleList, True, True)
		If (IncludeEnhancedSamples) Then
			Dim ExportTopEnhancedFileName As String = SessionExportGetTopEnhancedSamplesFileName(BaseFileName)
			CreateSessionCsv(DirPath, ExportTopEnhancedFileName, Sess.GetTopEnhancedSampleList, True, True)
		End If
	Else If (Sess.IsMotionPitching) Then
		CreateSessionCsv(DirPath, ExportTopFileName, Sess.GetTopSensorSampleList, True, False)
		If (IncludeEnhancedSamples) Then
			Dim ExportTopEnhancedFileName As String = SessionExportGetTopEnhancedSamplesFileName(BaseFileName)
			CreateSessionCsv(DirPath, ExportTopEnhancedFileName, Sess.GetTopEnhancedSampleList, True, False)
		End If

	Else
		ImpLog.LogError("SessionHelper, SessionExportTopSensorDataAsCsv: session was not hitting or pitching")
		Return False
	End If

	Return True
End Sub


Public Sub SessionExportBottomSensorDataAsCsv(Sess As Session, DirPath As String, BaseFileName As String, IncludeEnhancedSamples As Boolean) As Boolean
	Dim ExportBotFileName As String = SessionExportGetBottomSamplesFileName(BaseFileName)
	ImpLog.LogInfo("SessionHelper, Exporting session bottom sensor to file: " & ExportBotFileName)

	If (Sess.IsMotionHitting) Then
		CreateSessionCsv(DirPath, ExportBotFileName, Sess.GetBottomSensorSampleList, False, True)
		If (IncludeEnhancedSamples) Then
			Dim ExportBotEnhancedFileName As String = SessionExportGetBottomEnhancedSamplesFileName(BaseFileName)
			CreateSessionCsv(DirPath, ExportBotEnhancedFileName, Sess.GetBottomEnhancedSampleList, False, True)
		End If
		
	Else If (Sess.IsMotionPitching) Then
		CreateSessionCsv(DirPath, ExportBotFileName, Sess.GetBottomSensorSampleList, False, False)
		If (IncludeEnhancedSamples) Then
			Dim ExportBotEnhancedFileName As String = SessionExportGetBottomEnhancedSamplesFileName(BaseFileName)
			CreateSessionCsv(DirPath, ExportBotEnhancedFileName, Sess.GetBottomSensorSampleList, False, False)
		End If
	Else
		ImpLog.LogError("SessionHelper, SessionExportAsText: session was not hitting or pitching")
		Return False
	End If

	Return True
End Sub


' Populates a session with data from an exported session zip file.
' The session returned will not have the session Id or Athlete id populated, they will be invalid IDs
' since there is no garuntee that the ID's would be valid for the database that they are 
' being imported into.
' ImportDir is the directory path to the directory that contains the zip file to read
' ImportFileName is the file name for the zip file to read
' MoveVidFileDirPath is a path to where the video file will be moved.  It can't be in the 
' database yet sense we don't know where in the database this session will endup so its 
' up to the caller to make sure the video file gets moved to the right spot in the database after its added.
' Returns a Session object or null if could not read the session
Public Sub SessionImportFromZip(ImportDir As String, ImportFileName As String, MoveVidFileDirPath As String) As Session
	
	Dim NumFiles As Int = 0
	Try
		Dim Arc As Archiver
		
		Dim HeadFileName As String = Null
		Dim FoundHeader As Boolean = False
		
		Dim TopFileName As String = Null
		Dim FoundTop As Boolean = False
		
		Dim BotFileName As String = Null
		Dim FoundBot As Boolean = False
		
		Dim VidFileName As String = Null
		Dim FoundVid As Boolean = False
		
		Dim EnhancedFilesFound As Int = 0
		Dim FoundExtendedDataMap As Boolean = False
		
		' Check validity of the zip file by making sure every entry is under DmDirName directory
		Dim ZipEnteries As Map = Arc.ListZipEntries(ImportDir, ImportFileName)
		For Each Key As String In ZipEnteries.Keys
			If (Key.EndsWith(SESS_EXP_HEAD_SUFIX)) Then
				' Found Header file
				HeadFileName = Key
				FoundHeader = True
			Else If (Key.EndsWith(SESS_EXP_TOP_SUFIX)) Then 
				' Found Top sensor file
				TopFileName = Key
				FoundTop = True
			Else If (Key.EndsWith(SESS_EXP_BOT_SUFIX)) Then
				' Found Bottom sensor file
				BotFileName = Key
				FoundBot = True
			Else If (Key.EndsWith(SESS_EXP_TOP_ENHANCED_SUFIX)) Then
				' Found Top enhanced sensor file
				EnhancedFilesFound = EnhancedFilesFound + 1
			Else If (Key.EndsWith(SESS_EXP_BOT_ENHANCED_SUFIX)) Then
				' Found Bottom enhanced sensor fil
				EnhancedFilesFound = EnhancedFilesFound + 1
			Else If (Key.EndsWith(SESS_EXP_VID_SUFIX)) Then
				' Found video sensor file
				VidFileName = Key
				FoundVid = True
			Else If (Key == DataFactory.GetDataManager.SESSION_EXT_DATA_MAP_FILE_NAME) Then
				FoundExtendedDataMap = True
			Else
				' Unexpected file encountered
				ImpToast.ShowError(Null, "Could not Import Session")
				ImpLog.LogWarn("SessionHelper- Could not Import Session, unexpected file in zip: " & Key)
				Return Null
			End If
		Next

		If (Not(FoundHeader)) Then
			ImpToast.ShowError(Null, "Could not Import Session, missing header")
			ImpLog.LogError("SessionImportFromZip- Could not Import Session, missing header file")			
			Return Null
		End If

		If (Not(FoundTop)) Then
			ImpToast.ShowError(Null, "Could not Import Session, missing top sensor data")
			ImpLog.LogError("SessionImportFromZip- Could not Import Session, missing top sensor data file")

			Return Null
		End If

		If (Not(FoundBot)) Then
			ImpToast.ShowError(Null, "Could not Import Session, mission bottom sensor data")
			ImpLog.LogError("SessionImportFromZip- Could not Import Session, missing bottom sensor data file")
			Return Null
		End If
		
		If (Not(FoundVid)) Then
			ImpToast.ShowError(Null, "Could not Import Session, missing video")
			ImpLog.LogError("SessionImportFromZip- Could not Import Session, missing video file")
			Return Null
		End If

		' If we get here then the zip file at least has all the files we expect it to have and no extra files.
		
		' Empty temp dir name to unzip into
		Dim TEMP_UNZIP_DIR As String = "SessImportUnziped"
		
		' directory path to the empty directory
		Dim UnzipDirPath As String = File.Combine(FileHelper.GetTempDirPath, TEMP_UNZIP_DIR)
		
		' Delete the directory that we expect to be empty
		If (File.Exists(FileHelper.GetTempDirPath, TEMP_UNZIP_DIR)) Then
			FileHelper.DeleteDir(UnzipDirPath)
		End If
		
		' Create the directory so we know it will be empty
		File.MakeDir(FileHelper.GetTempDirPath, TEMP_UNZIP_DIR)
		
		If (Not(File.Exists(FileHelper.GetTempDirPath, TEMP_UNZIP_DIR))) Then
			ImpToast.ShowError(Null, "Could not import session directory missing")
			ImpLog.LogError("SessionImportFromZip- Could not import session temp directory missing")
			Return Null
		End If
		
		' we expect a top, bottom, video, and header file plus any enhanced files
		Dim ExpectedNumberOfFilesInZip As Int = 4 + EnhancedFilesFound
		If (FoundExtendedDataMap) Then
			ExpectedNumberOfFilesInZip = ExpectedNumberOfFilesInZip + 1
		End If
		
		NumFiles = Arc.UnZip(ImportDir, ImportFileName, UnzipDirPath, "ImportSess")
		If (Not(NumFiles == ExpectedNumberOfFilesInZip)) Then
			ImpToast.ShowError(Null, "Could not import session. Zip file incorrect.")
			ImpLog.LogError("Could not import session. Zip file incorrect. Expected: " & ExpectedNumberOfFilesInZip & " files but got: " & NumFiles)
			Return Null
		End If
		
		' At this point we have a directory that contains only the unzipped session files that we are importing
		' The full directory path is UnzipDirPath
		
		' Read the header file info
		Dim HeaderMap As Map = File.ReadMap(UnzipDirPath, HeadFileName)
		
		Dim Sess As Session
		Sess.Initialize
		Dim SessHitting As Boolean = HeaderMap.Get(KEY_SESS_EXP_IS_HITTING)
		Dim SessPitching As Boolean = HeaderMap.Get(KEY_SESS_EXP_IS_PITCHING)
		If ((Not(SessHitting)) And (Not(SessPitching)))  Then
			ImpToast.ShowError(Null, "Could not import session. Missing session motion")
			ImpLog.LogError("Could not import session. Missing session motion")
			Return Null
		End If
		Dim SessMotion As Int = 0
		If (SessHitting) Then SessMotion = AppConsts.MOTION_HITTING
		If (SessPitching) Then SessMotion = AppConsts.MOTION_PITCHING

		Dim SessRightHand As Boolean = HeaderMap.Get(KEY_SESS_EXP_IS_RIGHT_HANDED)
		Dim SessLeftHand As Boolean = HeaderMap.Get(KEY_SESS_EXP_IS_LEFT_HANDED)
		If ((Not(SessHitting)) And (Not(SessPitching)))  Then
			ImpToast.ShowError(Null, "Could not import session. Handedness missing")
			ImpLog.LogError("Could not import session. Handedness missing")
			Return Null
		End If
		Dim SessHanded As Int = 0
		If (SessRightHand) Then SessHanded = AppConsts.HANDED_RIGHT
		If (SessLeftHand) Then SessHanded = AppConsts.HANDED_LEFT
		
		Dim SessName As String = HeaderMap.Get(KEY_SESS_EXP_NAME)
		Dim SessStartTicks As Long = HeaderMap.Get(KEY_SESS_EXP_TICKS)
		Dim SessDbVidFileName As String = HeaderMap.Get(KEY_SESS_EXP_DB_VID_FILENAME)
		
		Dim SessSensorConfigVer As Int = AppConsts.SENSOR_CONFIG_VER_DUAL_GARMENT
		If (FoundExtendedDataMap) Then
			Dim TempExtDataMap As Map = File.ReadMap(UnzipDirPath, DataFactory.GetDataManager.SESSION_EXT_DATA_MAP_FILE_NAME)
			If (TempExtDataMap.ContainsKey(EXT_KEY_SESS_SENSOR_CONFIG_VER)) Then
				SessSensorConfigVer = TempExtDataMap.Get(EXT_KEY_SESS_SENSOR_CONFIG_VER)
			End If
		End If
		
		Sess.SetAllExceptSamples(AppConsts.SESSION_INVALID_ID, SessName, SessHanded, SessMotion, AppConsts.ATHLETE_INVALID_ID, SessStartTicks, SessSensorConfigVer)
		
		' Now the new session is ready except we still need to populate the samples for the session
		
		' Read Top sensor sample list from csv file
		Dim TopSenSampList As List
		TopSenSampList.Initialize
		ReadSessionCsv(UnzipDirPath, TopFileName, TopSenSampList)
		Sess.SetTopSensorSampleList(TopSenSampList)
		
		' Read Bottom sensor sample list from csv file
		Dim BotSenSampList As List
		BotSenSampList.Initialize
		ReadSessionCsv(UnzipDirPath, BotFileName, BotSenSampList)
		Sess.SetBottomSensorSampleList(BotSenSampList)
		
		If (Not(ImpStr.StrNullOrEmpty(MoveVidFileDirPath))) Then
			FileHelper.MoveFile(UnzipDirPath, VidFileName, MoveVidFileDirPath, SessDbVidFileName)
		End If

	Catch
		ImpLog.LogError("SessionImportFromZip Exception: " & LastException.Message)
		Return Null
	End Try
	
	Return Sess
End Sub


Sub ImportSess_UnZipProgression(Count As Int, Filename As String)
	ImpLog.LogVerbose("ImportSess_UnZipProgression, Count: " & Count & " File: " & Filename)
End Sub

' Exports the passed session as text files (except the video file)
' If the appvars setting to export sessions as zip files is false, then the following 
' files will be created in DirPath directory
'   BaseFileName_header.txt
'   BaseFileName_top.csv
'   BaseFileName_bottom.csvd
'   BaseFileName_vid.mp4   (Only if the IncludeVideo is set to true)
' If ExportAsZip is true, then one zip file that contains the files above will be created in DirPath: 
'   BaseFileName_all.zip
' Sess is the session to export
' DirPathIn is the directory into which exported files will be created
' BaseFileName is the base file name of the files to create.  The actual filenames created
'    Will have other text appended to the end of the base filename like "_top.csv" and "_bottom.csv"
'    Note: FileHelper.ClenseFileName will be used to modify the base filename to remove invalid chars
' IncludeVideo: Pass true to export (copy) the session video file to DirPathIn
' ExportAsZip: Pass true to export as a single zip file instead of individual files.
' Return True if works or false if doesn't
Public Sub SessionExportAsText(Sess As Session, DirPathIn As String, BaseFileName As String, IncludeVideo As Boolean, ExportAsZip As Boolean) As Boolean
	
	Try
		ImpLog.LogInfo("SessionHelper, Exporting session")
		Dim DirPath As String = DirPathIn
		Dim ZipFileArr() As String 
		
		If (ExportAsZip) Then
			DirPath = FileHelper.GetTempDirPath
		End If
		
		Dim ExportTopFileName As String = SessionExportGetTopSamplesFileName(BaseFileName)
		Dim ExportBotFileName As String = SessionExportGetBottomSamplesFileName(BaseFileName)
		
		Dim IncludeEnhancedSamples As Boolean = True

		If (Not(SessionExportTopSensorDataAsCsv(Sess, DirPath, BaseFileName, IncludeEnhancedSamples))) Then
			ImpLog.LogError("SessionHelper, SessionExportAsText could not create top sensor data CSV file")
			Return False
		End If

		If (Not(SessionExportBottomSensorDataAsCsv(Sess, DirPath, BaseFileName, IncludeEnhancedSamples))) Then
			ImpLog.LogError("SessionHelper, SessionExportAsText could not create bottom sensor data CSV file")
			Return False
		End If

		' write the header file
		CreateSessionHeaderTextFile(Sess, DirPath, BaseFileName)

		If (IncludeVideo) Then
			' Need to copy the video file
			Dim ExportVideoFileName As String = SessionExportGetVideoFileName(BaseFileName)
			If (Not(DataFactory.GetDataManager.SessionCopyVideoFile(Sess, DirPath, ExportVideoFileName))) Then
				ImpLog.LogError("SessionHelper, SessionExportAsText could not copy video file")
				Return False
			End If
		End If
		
		If (ExportAsZip) Then
			Dim ZipFileName As String = SessionExportGetZipFileName(BaseFileName)
			Dim Arc As Archiver
			If (IncludeVideo) Then
				' include video file name
				If (IncludeEnhancedSamples) Then
					' Include enhanced top and bottom file names
					ZipFileArr = Array As String(SessionExportGetHeaderFileName(BaseFileName), ExportTopFileName, SessionExportGetTopEnhancedSamplesFileName(BaseFileName), _
					                             ExportBotFileName, SessionExportGetBottomEnhancedSamplesFileName(BaseFileName), SessionExportGetVideoFileName(BaseFileName))
				Else
					ZipFileArr = Array As String(SessionExportGetHeaderFileName(BaseFileName), ExportTopFileName, ExportBotFileName, SessionExportGetVideoFileName(BaseFileName))
				End If
			Else
				If (IncludeEnhancedSamples) Then
					' Include enhanced top and bottom file names
					ZipFileArr = Array As String(SessionExportGetHeaderFileName(BaseFileName), ExportTopFileName, SessionExportGetTopEnhancedSamplesFileName(BaseFileName), _
					                             ExportBotFileName, SessionExportGetBottomEnhancedSamplesFileName(BaseFileName))
				Else
					ZipFileArr = Array As String(SessionExportGetHeaderFileName(BaseFileName), ExportTopFileName, ExportBotFileName)
				End If
			End If

			Dim ZipFileList As List
			ZipFileList.Initialize
			For Each OneFileName In ZipFileArr
				ZipFileList.Add(OneFileName)
			Next
			If (Sess.GetSessionDataVersion >= AppConsts.SESSION_DATA_VER_EXT) Then
				File.WriteMap(DirPath, DataFactory.GetDataManager.SESSION_EXT_DATA_MAP_FILE_NAME, Sess.GetExtendedDataMap)
				ZipFileList.Add(DataFactory.GetDataManager.SESSION_EXT_DATA_MAP_FILE_NAME)
			End If
			
			Dim ZipFileArrToUse(ZipFileList.Size) As String
			For FileNameIndex = 0 To ZipFileArrToUse.Length - 1
				ZipFileArrToUse(FileNameIndex) = ZipFileList.Get(FileNameIndex)		
			Next

			Dim NumZipped As Int = Arc.ZipFiles(DirPath, ZipFileArrToUse, DirPathIn, ZipFileName, "ExportZip")
			If (Not(NumZipped == ZipFileArrToUse.Length)) Then
				Return False
			Else
				' worked, so delete our temp files.  if any particular files dont get deleted
				' they will be deleted when the temp dir is cleaned at app start.
				For Each FileToDelete As String In ZipFileArrToUse
					File.Delete(DirPath, FileToDelete)
				Next
			End If
		End If
		
	Catch
		ImpLog.LogError("SessionHelper, SessionExportAsText Caught exception: " & LastException.Message)
	End Try
	
	Return True
	
End Sub


' Find average max values for each sensor for sessions in a list of sessions
' SessList is the list of sessions find average max values in
' AvgOfMaxTop is a SensorSampleData, that will have the average max values for the top core.  This 
'             SensorSampleData instance must already be created and initialized via 
'             the SensorSampleDataCreateAndInitialize Subroutine or similar
' AvgOfMaxBottom is a SensorSampleData, that will have the average max values for the bottom core. This 
'             SensorSampleData instance must already be created and initialized via 
'             the SensorSampleDataCreateAndInitialize Subroutine or similar
' Returns true if works or false if not
Public Sub SessionFindAvgMax(SessList As List, AvgOfMaxTop As SensorSampleData, AvgOfMaxBottom As SensorSampleData, UseEnhanced As Boolean) As Boolean
	If ( (SessList == Null) Or (Not(SessList.IsInitialized)) Or (SessList.Size < 1) ) Then
		Return False
	End If
	
	Dim TopSumArr(SESSION_TOP_NUM_SENSORS) As Long
	Dim BotSumArr(SESSION_BOTTOM_NUM_SENSORS) As Long
	For Index = 0 To SESSION_TOP_NUM_SENSORS - 1
		TopSumArr(Index) = 0
	Next
	For Index = 0 To SESSION_BOTTOM_NUM_SENSORS - 1
		BotSumArr(Index) = 0
	Next

	' Sum all the max values
	For Each OneSess As Session In SessList
		
		Dim OneTopMaxSensorSampleData As SensorSampleData
		Dim OneBotMaxSensorSampleData As SensorSampleData
		
		If (UseEnhanced) Then
			OneTopMaxSensorSampleData = OneSess.GetCopyOfTopEnhancedMaxSensorSampleData
			OneBotMaxSensorSampleData = OneSess.GetCopyOfBottomEnhancedMaxSensorSampleData
		Else
			OneTopMaxSensorSampleData = OneSess.GetCopyOfTopMaxSensorSampleData
			OneBotMaxSensorSampleData = OneSess.GetCopyOfBottomMaxSensorSampleData
		End If
		
		
		Dim TopArrIndex As Int = 0
		For Each TopSensorVal As Int In OneTopMaxSensorSampleData.SensorValList
			TopSumArr(TopArrIndex) = TopSumArr(TopArrIndex) + TopSensorVal
			TopArrIndex = TopArrIndex + 1
		Next

		Dim BotArrIndex As Int = 0
		For Each BotSensorVal As Int In OneBotMaxSensorSampleData.SensorValList
			BotSumArr(BotArrIndex) = BotSumArr(BotArrIndex) + BotSensorVal
			BotArrIndex = BotArrIndex + 1
		Next
	Next
	
	For Each TopSum As Long In TopSumArr
		Dim TopAvg As Int = Round(TopSum / SessList.Size)
		AvgOfMaxTop.SensorValList.Add(TopAvg)
	Next
	For Each BotSum As Long In BotSumArr
		Dim BotAvg As Int = Round(BotSum / SessList.Size)
		AvgOfMaxBottom.SensorValList.Add(BotAvg)
	Next

	Return True
End Sub


' Calcuates a session score for a session using raw or enhanced samples whichever
' is currently active.
Public Sub CalcSessionScore(Sess As Session) As Int
	Dim UseEnh As Boolean = AppVars.SettingsGetUseEnhancedSamples
	If UseEnh Then
		Return Sess.GetSessionScoreEnhanced
	Else
		Return Sess.GetSessionScore
	End If
	
End Sub