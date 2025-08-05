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
	
	'Lists of exercize Name Ids for each muscle.  This specifies which exersizes (name id) should be
	'specified to train the muscle. 
	Private ExerShoulderList As List
	Private ExerChestList As List
	Private ExerBiceptList As List
	Private ExerAbList As List
	Private ExerQuadList As List
	Private ExerHamList As List
	Private ExerTricepList As List
	Private ExerGluteList As List
	Private ExerForearmList As List
	Private ExerTrapList As List
	Private CheckWithTrainerList As List
	
	' Maps MuscleNames (String) to Exercizes (List of Strings)
	Private MuscleNameIdToExerListMap As Map
	
	' EXER_NAME_ID_XXX are unique string identifiers for each exercise.  
	' These IDs should not be displayed to the user
	
	' Chest exercise name IDs
	Private Const EXER_NAME_ID_BENCH_PRESS As String       = "exer_bench_press"
	Private Const EXER_NAME_ID_SEATED_CABLE_ROW As String  = "exer_seated_cable_row"
	Private Const EXER_NAME_ID_ONE_ARM_DUMBBELL_ROW As String = "exer_one_arm_dumbbell_row"
	Private Const EXER_NAME_ID_PULL_UP As String = "exer_pull_up"
	Private Const EXER_NAME_ID_PUSH_UP As String = "exer_push_up"
	
	' Shoulder exercise name IDs
	Private Const EXER_NAME_ID_DUMBBELL_SHOULDER_PRESS As String = "exer_dumbbell_shoulder_press"
	'Private Const EXER_NAME_ID_EXTERNAL_ROTATION As String = "exer_ext_rotation"
	Private Const EXER_NAME_ID_EXTERNAL_ROTATION_WITH_BAND As String = "exer_ext_rotation_with_band"
	Private Const EXER_NAME_ID_EXTERNAL_ROTATION_SIDE_LYING As String = "exer_ext_rotation_side_lying"
	Private Const EXER_NAME_ID_BAND_PULL_APART As String = "exer_band_pull_apart"
	
	
	' Bicept exercise name IDs
	Private Const EXER_NAME_ID_DUMBBELL_CURL As String = "exer_dumbbell_curl"
	Private Const EXER_NAME_ID_BARBELL_CURL As String = "exer_barbell_curl"
	Private Const EXER_NAME_ID_MEDICINE_BALL_ROTATION As String = "exer_med_ball_rotation"
	
	' Ab exercise name IDs
	Private Const EXER_NAME_ID_OBLIQUE_CRUNCH As String = "exer_oblique_crunch"
	Private Const EXER_NAME_ID_CRUNCH As String = "exer_crunch"
	Private Const EXER_NAME_ID_ELBOW_PLANK As String = "exer_elbow_plank"
	Private Const EXER_NAME_ID_SIDE_BRIDGE As String = "exer_side_bridge"
	Private Const EXER_NAME_ID_MILITARY_CRUNCH As String = "exer_military_crunch"
	Private Const EXER_NAME_ID_PLYO_PUSH_UP As String = "exer_plyo_push_up"
	'Private Const EXER_NAME_ID_SIDE_CRUNCH As String = "exer_side_crunch"

	' quad exercise name ids
	Private Const EXER_NAME_ID_BARBELL_SQUAT As String = "exer_barbell_squat"
	Private Const EXER_NAME_ID_LEG_LIFT As String = "exer_leg_lift"
	Private Const EXER_NAME_ID_LATERAL_BOUND As String = "exer_lateral_bound"
	Private Const EXER_NAME_ID_VERTICAL_JUMP As String = "exer_vertical_jump"
	Private Const EXER_NAME_ID_SINGLE_DEADLIFT As String = "exer_single_deadlift"

	' hamstring exercise name ids
	Private Const EXER_NAME_ID_GLUTE_HAM_RAISE As String = "exer_glute_ham_raise"
	Private Const EXER_NAME_ID_KETTLEBELL_SWING As String = "exer_kettlebell_swing"
	Private Const EXER_NAME_ID_GOBLET_SQUAT As String = "exer_goblet_squat"
	Private Const EXER_NAME_ID_KETTLE_SWING As String = "exer_kettle_swing"

	' tricep exercise name IDs
	Private Const EXER_NAME_ID_BARBELL_SHOULDER_PRESS As String = "exer_barbell_shoulder_press"
	Private Const EXER_NAME_ID_TRICEP_PUSH_DOWN As String = "exer_tricep_push_down"
	Private Const EXER_NAME_ID_TRICEP_DIP As String = "exer_tricep_dip"

	'glute exercise name IDs
	Private Const EXER_NAME_ID_DUMBBELL_LUNGE As String = "exer_dumbbell_lunge"
	Private Const EXER_NAME_ID_HIP_THRUST As String = "exer_hip_thrust"
	'Private Const EXER_NAME_ID_SQUAT As String = "exer_squat"
	Private Const EXER_NAME_ID_GLUTE_BRIDGE As String = "exer_glute_bridge"
	
	' forearm exercise name IDs
	Private Const EXER_NAME_ID_BARBELL_WRIST_CURL As String = "exer_barbell_wrist_curl"
	Private Const EXER_NAME_ID_DUMBBELL_WRIST_CURL_ISOLATED As String = "exer_dumbbell_wrist_curl"
	Private Const EXER_NAME_ID_BARBELL_REVERSE_CURL As String = "exer_barbell_reverse_curl"
	Private Const EXER_NAME_ID_DUMBBELL_FARMERS_WALK As String = "exer_dumbbell_farmers_walk"
	
	'trap exer name IDs
	Private Const EXER_NAME_ID_INCLINED_DUMBBELL_PRESS As String = "exer_inclined_dumbbell_press"
	Private Const EXER_NAME_ID_BARBELL_HIGH_PULL As String = "exer_barbell_high_pull"
	Private Const EXER_NAME_ID_DEADLIFT As String = "exer_deadlift"
	
	' mapping of exercise name ID (String) to display name (String)
	Private ExerNameIdToDisplayNameMap As Map
	
	Private DEFAULT_EXER_ICON_FILENAME As String = "exer_generic_icon.png"
	
	Private EXER_PACK_ZIP_FILENAME As String = "exer_pack.zip"
	Private EXER_PACK_DEST_SUB_DIR As String = "exer_pack"
	Private EXER_PACK_DEST_FULL_PATH As String = ""             ' full path to the destination directory of the populated exer pack
																' this is the direcotry that has the icon and desc files for all exers

End Sub

Public Sub InitTrainingHelper

	EXER_PACK_DEST_FULL_PATH = File.Combine(File.DirInternal, EXER_PACK_DEST_SUB_DIR)

	''''''' initialize the exer name id to display name mapping
	ExerNameIdToDisplayNameMap.Initialize
	
	' chest exer display names
	ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_BENCH_PRESS, "Bench Press")
	ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_SEATED_CABLE_ROW, "Seated Cable Row")
	ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_ONE_ARM_DUMBBELL_ROW, "One-arm Dumbbell Row")
	ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_PULL_UP, "Pull Up")
	ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_PUSH_UP, "Push Up")
	
	' shoulder exer display names
	ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_DUMBBELL_SHOULDER_PRESS, "Dumbbell Shoulder Press")
	'ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_EXTERNAL_ROTATION, "External Rotation")
	ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_EXTERNAL_ROTATION_WITH_BAND, "External Rotation with a Band")
	ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_EXTERNAL_ROTATION_SIDE_LYING, "Side Lying External Rotation")
	ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_BAND_PULL_APART, "Band Pull Apart")
	
	' bicept exer display names
	ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_DUMBBELL_CURL, "Dumbbell Curl")
	ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_BARBELL_CURL, "Barbell Curl")
	ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_MEDICINE_BALL_ROTATION, "Medicine Ball Rotation")
	
	' ab exer display names
	ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_OBLIQUE_CRUNCH, "Oblique Crunch")
	ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_CRUNCH, "Crunch")
	ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_ELBOW_PLANK, "Elbow Plank")
	ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_SIDE_BRIDGE, "Side Bridge")
	ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_MILITARY_CRUNCH, "Military Crunch")
	ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_PLYO_PUSH_UP, "Plyo Push Up")
	'ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_SIDE_CRUNCH, "Side Crunch")

	' quad display names
	ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_BARBELL_SQUAT, "Barbell Squat")
	ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_LEG_LIFT, "Leg Lift")
	ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_LATERAL_BOUND, "Lateral Bound")
	ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_VERTICAL_JUMP, "Vertical Jump")
	ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_SINGLE_DEADLIFT, "Single Leg Deadlift")

	'hamstring display names
	ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_GLUTE_HAM_RAISE, "Glute Hamstring Raise")
	ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_KETTLEBELL_SWING, "Kettlebell Swing")
	ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_GOBLET_SQUAT, "Goblet Squat")
	ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_KETTLE_SWING, "Kettle Swing")

	' tricep display names
	ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_BARBELL_SHOULDER_PRESS, "Barbell Shoulder Press")
	ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_TRICEP_PUSH_DOWN, "Tricep Push Down")
	ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_TRICEP_DIP, "Tricep Dip")
	
	' glute exer display names
	ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_DUMBBELL_LUNGE, "Dumbbell Lunge")
	ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_HIP_THRUST, "Hip Thrust")
	ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_BARBELL_SQUAT, "Barbell Squat")
	ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_GLUTE_BRIDGE, "Glute Bridge")

	' forearm exer display names
	ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_BARBELL_WRIST_CURL, "Barbell Wrist Curl")
	ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_DUMBBELL_WRIST_CURL_ISOLATED, "Dumbbell Wrist Curl")
	ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_BARBELL_REVERSE_CURL, "Barbell Reverse Curl")
	ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_DUMBBELL_FARMERS_WALK, "Dumbbell Farmers Walk")

	' Trap exer display names
	ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_INCLINED_DUMBBELL_PRESS, "Inclined Dumbbell Press")
	ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_BARBELL_HIGH_PULL, "Barbell High Pull")
	ExerNameIdToDisplayNameMap.Put(EXER_NAME_ID_DEADLIFT, "Deadlift")


	''''''' Now setup all the exercise lists

	ExerShoulderList.Initialize
	ExerShoulderList.Add(EXER_NAME_ID_DUMBBELL_SHOULDER_PRESS)
	ExerShoulderList.Add(EXER_NAME_ID_BARBELL_SHOULDER_PRESS)
	'ExerShoulderList.Add(EXER_NAME_ID_EXTERNAL_ROTATION)
	ExerShoulderList.Add(EXER_NAME_ID_EXTERNAL_ROTATION_WITH_BAND)
	ExerShoulderList.Add(EXER_NAME_ID_EXTERNAL_ROTATION_SIDE_LYING)
	ExerShoulderList.Add(EXER_NAME_ID_BAND_PULL_APART)
	
	
	ExerChestList.Initialize
	ExerChestList.Add(EXER_NAME_ID_BENCH_PRESS)
	ExerChestList.Add(EXER_NAME_ID_SEATED_CABLE_ROW)
	ExerChestList.Add(EXER_NAME_ID_ONE_ARM_DUMBBELL_ROW)
	ExerChestList.Add(EXER_NAME_ID_PULL_UP)
	ExerChestList.Add(EXER_NAME_ID_PUSH_UP)
	
	ExerBiceptList.Initialize
	ExerBiceptList.Add(EXER_NAME_ID_DUMBBELL_CURL)
	ExerBiceptList.Add(EXER_NAME_ID_BARBELL_CURL)
	ExerBiceptList.Add(EXER_NAME_ID_MEDICINE_BALL_ROTATION)
	
	ExerAbList.Initialize
	ExerAbList.Add(EXER_NAME_ID_OBLIQUE_CRUNCH)
	ExerAbList.Add(EXER_NAME_ID_CRUNCH)
	ExerAbList.Add(EXER_NAME_ID_ELBOW_PLANK)
	ExerAbList.Add(EXER_NAME_ID_SIDE_BRIDGE)
	ExerAbList.Add(EXER_NAME_ID_MILITARY_CRUNCH)
	ExerAbList.Add(EXER_NAME_ID_PLYO_PUSH_UP)
	'ExerAbList.Add(EXER_NAME_ID_SIDE_CRUNCH)
	
	ExerQuadList.Initialize
	ExerQuadList.Add(EXER_NAME_ID_BARBELL_SQUAT)
	ExerQuadList.Add(EXER_NAME_ID_LEG_LIFT)
	ExerQuadList.Add(EXER_NAME_ID_LATERAL_BOUND)
	ExerQuadList.Add(EXER_NAME_ID_VERTICAL_JUMP)
	ExerQuadList.Add(EXER_NAME_ID_SINGLE_DEADLIFT)

	ExerHamList.Initialize
	ExerHamList.Add(EXER_NAME_ID_GLUTE_HAM_RAISE)
	ExerHamList.Add(EXER_NAME_ID_KETTLEBELL_SWING)
	ExerHamList.Add(EXER_NAME_ID_GOBLET_SQUAT)
	ExerHamList.Add(EXER_NAME_ID_KETTLE_SWING)
	
	ExerTricepList.Initialize
	ExerTricepList.Add(EXER_NAME_ID_BARBELL_SHOULDER_PRESS)
	ExerTricepList.Add(EXER_NAME_ID_TRICEP_PUSH_DOWN)
	ExerTricepList.Add(EXER_NAME_ID_TRICEP_DIP)
	

	ExerGluteList.Initialize
	ExerGluteList.Add(EXER_NAME_ID_DUMBBELL_LUNGE)
	ExerGluteList.Add(EXER_NAME_ID_HIP_THRUST)
	ExerGluteList.Add(EXER_NAME_ID_BARBELL_SQUAT)
	ExerGluteList.Add(EXER_NAME_ID_GLUTE_BRIDGE)
	ExerGluteList.Add(EXER_NAME_ID_GLUTE_HAM_RAISE)
 
	ExerForearmList.Initialize
	ExerForearmList.Add(EXER_NAME_ID_BARBELL_WRIST_CURL)
	ExerForearmList.Add(EXER_NAME_ID_DUMBBELL_WRIST_CURL_ISOLATED)
	ExerForearmList.Add(EXER_NAME_ID_BARBELL_REVERSE_CURL)
	ExerForearmList.Add(EXER_NAME_ID_DUMBBELL_FARMERS_WALK)
	
 	ExerTrapList.Initialize
	ExerTrapList.Add(EXER_NAME_ID_PULL_UP)
	ExerTrapList.Add(EXER_NAME_ID_INCLINED_DUMBBELL_PRESS)
	ExerTrapList.Add(EXER_NAME_ID_DEADLIFT)
	ExerTrapList.Add(EXER_NAME_ID_BARBELL_HIGH_PULL)
 
	CheckWithTrainerList.Initialize
	'CheckWithTrainerList.Add("Check with Team Trainer")
	
	MuscleNameIdToExerListMap.Initialize
	MuscleNameIdToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_LF_AB, ExerAbList)
	MuscleNameIdToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_LF_BACK_THIGH, ExerQuadList)
	MuscleNameIdToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_LF_DELT, ExerShoulderList)
	MuscleNameIdToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_LF_FOREARM, ExerForearmList)
	MuscleNameIdToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_LF_FRONT_THIGH, ExerQuadList)
	MuscleNameIdToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_LF_GLUTE, ExerGluteList)
	MuscleNameIdToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_LF_OBLIQUE, ExerAbList)
	MuscleNameIdToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_LF_PEC, ExerChestList)
	MuscleNameIdToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_LF_TRAP, ExerTrapList)
	MuscleNameIdToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_LF_BICEPT, ExerBiceptList)
	MuscleNameIdToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_LF_TRICEPT, ExerTricepList)
	MuscleNameIdToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_LF_TIB, CheckWithTrainerList)
	MuscleNameIdToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_LF_CALF, CheckWithTrainerList)
	
	MuscleNameIdToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_AB, ExerAbList)
	MuscleNameIdToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_BACK_THIGH, ExerQuadList)
	MuscleNameIdToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_DELT, ExerShoulderList)
	MuscleNameIdToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_FOREARM, ExerForearmList)
	MuscleNameIdToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_FRONT_THIGH, ExerQuadList)
	MuscleNameIdToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_GLUTE, ExerGluteList)
	MuscleNameIdToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_OBLIQUE, ExerAbList)
	MuscleNameIdToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_PEC, ExerChestList)
	MuscleNameIdToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_TRAP, ExerTrapList)
	MuscleNameIdToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_BICEPT, ExerBiceptList)
	MuscleNameIdToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_TRICEPT, ExerTricepList)
	MuscleNameIdToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_TIB, CheckWithTrainerList)
	MuscleNameIdToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_CALF, CheckWithTrainerList)
	
	PopulateExerPackSubDir
End Sub


Private Sub PopulateExerPackSubDir As Boolean
	Dim RetVal As Boolean = True
	Dim AlreadyPopulated As Boolean = File.Exists(File.DirInternal, EXER_PACK_DEST_SUB_DIR)

	If (Not(AlreadyPopulated)) Then
		' not populated yet
		ImpLog.LogInfo("TrainingHelper - the exercise pack is not already populated, do it now")
		RetVal = OverWriteExerPackSubDir(EXER_PACK_ZIP_FILENAME)
		If (RetVal) Then AppVars.SettingsSetExerPackInstalled(True)
	Else
		' is populated, it may have been from a different apk file though, in which case we need to
		' overwrite / repopulate with this apk's exer pack
		ImpLog.LogInfo("TrainingHelper - the exercise pack is already populated, see if we need to overwrite")
		Dim HasBeenPopulatedFromThisApk As Boolean = AppVars.SettingsGetExerPackInstalled
		If (Not(HasBeenPopulatedFromThisApk)) Then
			' hasn't been populated from this version of the app.
			ImpLog.LogInfo("TrainingHelper - overwriting exercise pack from previous installation of the app")
			RetVal = OverWriteExerPackSubDir(EXER_PACK_ZIP_FILENAME)
			If (RetVal) Then AppVars.SettingsSetExerPackInstalled(True)
		Else
			' has already been populated from this version of the apk
			ImpLog.LogInfo("TrainingHelper - the exercise pack has already been populated from this installation.")
		End If
	End If

	Return RetVal
End Sub

' Overwrite the existing exercise pack using the contents of a new exercise pack zip file
' ExerPackZipFileName is the name of a zip file in assets directory that will be unzipped
' into the exercise pack directory in the internal dir
Private Sub OverWriteExerPackSubDir(ExerPackZipFileName As String) As Boolean
	If (File.Exists(File.DirInternal, EXER_PACK_DEST_SUB_DIR)) Then
		' There is an existing file or directory where the exercise pack files go.
		If (File.IsDirectory(File.DirInternal, EXER_PACK_DEST_SUB_DIR)) Then
			' it is a directory, now delete it.
			ImpLog.LogInfo("TrainingHelper found existing exercise pack directory. Will delete it")
			If (Not(FileHelper.DeleteDir(File.Combine(File.DirInternal, EXER_PACK_DEST_SUB_DIR)))) Then
				ImpLog.LogError("TrainingHelper - could not delete existing directory for exercise pack")
				Return False
			End If
			ImpLog.LogInfo("TrainingHelper existing exercise pack directory was deleted")
		Else 
			' Should have been a directory not a file, 
			ImpLog.LogError("TrainingHelper - Expected directory")
			Return False
		End If
	End If
	
	' At this point we expect the subdirectory to not exist
	
	' try to create an empty sub directory
	File.MakeDir(File.DirInternal, EXER_PACK_DEST_SUB_DIR)
	
	' now check if succeeded.
	If (Not(File.Exists(File.DirInternal, EXER_PACK_DEST_SUB_DIR))) Then
		ImpLog.LogError("TrainingHelper - Could not create exercise pack directory")
		Return False
	End If
	
	' there is a file or a directory there, make sure its a directory.
	If (Not(File.IsDirectory(File.DirInternal, EXER_PACK_DEST_SUB_DIR))) Then
		ImpLog.LogError("TrainingHelper - Did not create directory for exercise pack")
		Return False
	End If
	
	ImpLog.LogInfo("TrainingHelper new (empty) exercise pack directory was created.")
	' At this point there is an empty directory created, now just need to unzip our exercise pack to it.
	
	' copy the zip file out of the assets directory because unzip doesn't seem to work for files in there.
	Dim TempDir As String = FileHelper.GetTempDirPath
	Dim TempFileName As String = FileHelper.GetUniqueTempFileNameWithPostfix(".zip")
	File.Copy(File.DirAssets, ExerPackZipFileName, TempDir, TempFileName)
	
	Dim NumFiles As Int = 0
	Try
		Dim Arc As Archiver
		
		' Check validity of the zip file by making sure every entry starts with "exer_"
		Dim ZipEnteries As Map = Arc.ListZipEntries(TempDir, TempFileName)
		For Each Key As String In ZipEnteries.Keys
			If (Key.StartsWith("exer_") == False) Then
				' This entry doesn't start with the name of the data store directory.  Every entry should start with this
				ImpLog.LogError("Training helper - unexpected file in exercise pack")
				Return False
			End If
		Next
		
		ImpLog.LogInfo("TrainingHelper - exercise pack contents ok, starting to unzip")
		
		NumFiles = Arc.UnZip(TempDir, TempFileName, File.Combine(File.DirInternal, EXER_PACK_DEST_SUB_DIR), "")
	Catch
		ImpLog.LogError("Training Helper could not populate exercise pack: " & LastException.Message)
	End Try

	File.Delete(TempDir, TempFileName)

	ImpLog.LogInfo("TrainingHelper - populated exercise pack with " & NumFiles & " files")
	
	Return True
End Sub


'' Called automatically from archiver as files are added to the export zip file
'Public Sub PopExerPack_UnZipProgression(Count As Int, Filename As String)
'	LogColor("unzipping", Colors.Red)
'	ImpLog.LogInfo("TrainingHelper - Populating exer pack, Count: " & Count & " File: " & Filename)
'End Sub
'
'' Called from the archiver when import is done.
'Public Sub PopExerPack_UnZipDone(Success As Boolean, NumFiles As Int)
'	LogColor("Done unzipping", Colors.Green)
'	ImpLog.LogInfo("TrainingHelper - Populate exer pack, success: " & Success & " Num Files: " & NumFiles)
'End Sub


' Return a new list of exercise name IDs for a muscle name id
Public Sub GetExerListForMuscleNameId(MuscleNameId As String) As List

	' Setup TempList to point to the appropriate list for the muscle name ID
	Dim TempList As List
	If (MuscleNameIdToExerListMap.ContainsKey(MuscleNameId)) Then
		TempList = MuscleNameIdToExerListMap.Get(MuscleNameId)
	Else
		TempList = CheckWithTrainerList
	End If
	
	' Create a new list and populate it with the same items
	' that are in TempList and then return that.
	Dim RetList As List
	RetList.Initialize
	For Each OneExerNameId In TempList
		RetList.Add(OneExerNameId)
	Next
	Return RetList
End Sub


' Get the display name for a particular exercise name id
' ExerNameId is the exercise name id for which the display name should be returned
' Returns the display name, or if invalid/unknown name id was passed then an empty
'         string will be returned
Public Sub GetExerDisplayNameForNameId(ExerNameId As String) As String
	If (Not(ExerNameIdToDisplayNameMap.ContainsKey(ExerNameId))) Then
		Return "Unknown"
	End If
	Dim DispName As String = ExerNameIdToDisplayNameMap.Get(ExerNameId)
	Return DispName
End Sub



' Get the file name to use for a specified exercise that is an icon
' suitable for displaying with an exercise description to symbolize the 
' exercise.
' ExerNameId is the Exercise Name ID of the exercise for which an 
'            icon file name will be returned
' Returns the name of an image file to use as an exercise icon
'         If the algorithm to produce the file name is a file that doesnt
'         exist then a generic filename will be returned that could represent
'         any exercise.
Private Sub GetExerciseIconFileName(ExerNameId As String) As String
	Dim IconFileName As String = ExerNameId & "_icon.png"
	If (Not(File.Exists(File.Combine(File.DirInternal, EXER_PACK_DEST_SUB_DIR), IconFileName))) Then
		IconFileName = DEFAULT_EXER_ICON_FILENAME
	End If
	Return IconFileName
End Sub



' Get a string that can be displayed in a BBCodeView for the specified exercise name ID
' 
Public Sub GetExerciseDesc(ExerNameId As String, MaxWidth As Int) As String

	Try
		' These are widths that can be used for column (span) min width in the desc files.
		' If the desc file has "${Width4Col}" in it it will be replaced with the value of Width4Col
		' and so on for all of these variables.  This is a little hokie but provides a way to 
		' specify column widths from in the text file.
		Dim Width4Col As Int = (MaxWidth / GetDeviceLayoutValues.Scale) * 0.24 'ignore
		Dim Width3Col As Int = (MaxWidth / GetDeviceLayoutValues.Scale) * 0.32 'ignore
		Dim Width2Col As Int = (MaxWidth / GetDeviceLayoutValues.Scale) * 0.49 'ignore

		Dim ExerDescFileName As String = ExerNameId & "_desc.txt"
		Dim ExerIconFileName As String = GetExerciseIconFileName(ExerNameId)
		'Dim ExerIconFileFullPath As String = File.Combine(EXER_PACK_DEST_FULL_PATH, IconFileName)

		If (Not(File.Exists(File.Combine(File.DirInternal, EXER_PACK_DEST_SUB_DIR), ExerDescFileName))) Then
			'exercise description file not found
			Return $"[Alignment=Center][img dir="${EXER_PACK_DEST_FULL_PATH}" FileName="${ExerIconFileName}" width=128 height=128/][/Alignment]${CRLF}Exercise description Not found."$
		End If
		
		' read exercise description file and replace any of ${WidthXCol} with the values above
		Dim StrFromFile As String = File.ReadString(EXER_PACK_DEST_FULL_PATH, ExerDescFileName)
		StrFromFile = StrFromFile.Replace("${Width4Col}", Width4Col)
		StrFromFile = StrFromFile.Replace("${Width3Col}", Width3Col)
		StrFromFile = StrFromFile.Replace("${Width2Col}", Width2Col)

		Dim ExerDescStr As String =  $"[Alignment=Center][img dir="${EXER_PACK_DEST_FULL_PATH}" FileName="${ExerIconFileName}" width=128 height=128/][/Alignment]${CRLF}"$ & StrFromFile
		Return ExerDescStr
	Catch
		ImpLog.LogError("TrainingHelper: GetExerciseDesc failed.")
		Return "Could not get exercise description."
	End Try


End Sub