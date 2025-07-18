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
	
	'Lists of exercizes
	Private ExerShoulderList As List
	Private ExerChestList As List
	Private ExerBiceptList As List
	Private ExerAbList As List
	Private ExerQuadList As List
	Private ExerHamList As List
	Private ExerTriceptList As List
	Private ExerGluteList As List
	Private ExerForearmList As List
	Private ExerTrapList As List
	Private CheckWithTrainerList As List
	
	' Maps MuscleNames (String) to Exercizes (List of Strings)
	Private MuscleNameIdToExerListMap As Map

End Sub

Public Sub InitTrainingHelper

	ExerShoulderList.Initialize
	ExerShoulderList.Add("Dumbell Shoulder Press")
	ExerShoulderList.Add("External Rotation")
	ExerShoulderList.Add("External Rotation with a Band")
	ExerShoulderList.Add("Side Lying External Rotation")
	ExerShoulderList.Add("Band Pull Apart")
	
	ExerChestList.Initialize
	ExerChestList.Add("Bench Press")
	ExerChestList.Add("Seated Cable Row")
	ExerChestList.Add("One-arm Dumbbell Row")
	ExerChestList.Add("Pull Up")
	ExerChestList.Add("Push Up")
	
	ExerBiceptList.Initialize
	ExerBiceptList.Add("Dumbbell Curl")
	ExerBiceptList.Add("Barbell Curl")
	ExerBiceptList.Add("Medicine Ball Rotation")
	
	ExerAbList.Initialize
	ExerAbList.Add("Oblique Crunch")
	ExerAbList.Add("Elbow Prank")
	ExerAbList.Add("Side Bridge")
	ExerAbList.Add("Military Crunch")
	ExerAbList.Add("Plyo Push Up")
	ExerAbList.Add("Side Crunch")
	
	ExerQuadList.Initialize
	ExerQuadList.Add("Barbell Squat")
	ExerQuadList.Add("Leg Lift")
	ExerQuadList.Add("Lateral Bound")
	ExerQuadList.Add("Vertical Jump")
	ExerQuadList.Add("Single Deadlift")
	
	ExerHamList.Initialize
	ExerHamList.Add("Glute Hamstring Raise")
	ExerHamList.Add("Kettlebell Swing")
	ExerHamList.Add("Goblet Squat")
	ExerHamList.Add("Kettle Swing")
	
	ExerTriceptList.Initialize
	ExerTriceptList.Add("Over the Shoulder Press")
	ExerTriceptList.Add("Push Down")
	ExerTriceptList.Add("Tricep Dip")

	ExerGluteList.Initialize
	ExerGluteList.Add("Lunge with Dumbbell")
	ExerGluteList.Add("Hip Thrust")
	ExerGluteList.Add("Squat")
	ExerGluteList.Add("Glute Bridge (on back)")
 
	ExerForearmList.Initialize
	ExerForearmList.Add("Barbell Wrist Curl")
	ExerForearmList.Add("Dumbbell Wrist Curl (Isolated Wrist)")
	ExerForearmList.Add("Reverse Curl with Barbell")
	ExerForearmList.Add("Farmers Walk with Dumbbells")
 
	ExerTrapList.Initialize
	ExerTrapList.Add("Pull-ups")
	ExerTrapList.Add("Inclined Dumbbell Press")
	ExerTrapList.Add("Deadlift")
	ExerTrapList.Add("Barbell High Pull")

	
 
	CheckWithTrainerList.Initialize
	CheckWithTrainerList.Add("Check with Team Trainer")
	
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
	MuscleNameIdToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_LF_TRICEPT, ExerTriceptList)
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
	MuscleNameIdToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_TRICEPT, ExerTriceptList)
	MuscleNameIdToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_TIB, CheckWithTrainerList)
	MuscleNameIdToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_CALF, CheckWithTrainerList)
	
End Sub


Public Sub GetExerListForMuscleNameId(MuscleNameId As String) As List
	Dim RetList As List
	
	If (MuscleNameIdToExerListMap.ContainsKey(MuscleNameId)) Then
		RetList = MuscleNameIdToExerListMap.Get(MuscleNameId)
	Else
		RetList = CheckWithTrainerList
	End If
	
	Return RetList
End Sub


Public Sub GetExerciseDesc(ExerNameId As String) As String
	Dim TestDesc As String
	
	
	TestDesc = $"[list style=ordered]
	[*]Begin by lying on the bench, getting your head beyond the bar if possible. Tuck your feet underneath you and arch your back. Using the bar to help support your weight, lift your shoulder off the bench and retract them, squeezing the shoulder blades together. Use your feet to drive your traps into the bench. Maintain this tight body position throughout the movement.
	[*]However wide your grip, it should cover the ring on the bar. Pull the bar out of the rack without protracting your shoulders. Focus on squeezing the bar and trying to pull it apart.
	[*]Lower the bar to your lower chest or upper stomach. The bar, wrist, and elbow should stay in line at all times.
	[*]Pause when the barbell touches your torso, and then drive the bar up with as much force as possible. The elbows should be tucked in until lockout.
	[/list]"$

	
	'TestDesc = "Begin by lying on the bench, getting your head beyond the bar if possible. Tuck your feet underneath you and arch your back. Using the bar to help support your weight, lift your shoulder off the bench and retract them, squeezing the shoulder blades together. Use your feet to drive your traps into the bench. Maintain this tight body position throughout the movement." & _
	'"However wide your grip, it should cover the ring on the bar. Pull the bar out of the rack without protracting your shoulders. Focus on squeezing the bar and trying to pull it apart." & _
	'"Lower the bar to your lower chest or upper stomach. The bar, wrist, and elbow should stay in line at all times." & _
	'"Pause when the barbell touches your torso, and then drive the bar up with as much force as possible. The elbows should be tucked in until lockout."
	
	Return TestDesc
End Sub