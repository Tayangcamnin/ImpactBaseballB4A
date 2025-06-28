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
	Private CheckWithTrainerList As List
	
	' Maps MuscleNames (String) to Exercizes (List of Strings)
	Private MuscleNameToExerListMap As Map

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
 
	CheckWithTrainerList.Initialize
	CheckWithTrainerList.Add("Check with Team Trainer")
	
	MuscleNameToExerListMap.Initialize
	MuscleNameToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_LF_AB, ExerAbList)
	MuscleNameToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_LF_BACK_THIGH, ExerQuadList)
	MuscleNameToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_LF_DELT, ExerShoulderList)
	MuscleNameToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_LF_FOREARM, ExerForearmList)
	MuscleNameToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_LF_FRONT_THIGH, ExerQuadList)
	MuscleNameToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_LF_GLUTE, ExerGluteList)
	MuscleNameToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_LF_OBLIQUE, ExerAbList)
	MuscleNameToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_LF_PEC, ExerChestList)
	MuscleNameToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_LF_TRAP, CheckWithTrainerList)
	MuscleNameToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_LF_BICEPT, ExerBiceptList)
	MuscleNameToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_LF_TRICEPT, ExerTriceptList)
	MuscleNameToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_LF_TIB, CheckWithTrainerList)
	MuscleNameToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_LF_CALF, CheckWithTrainerList)
	
	MuscleNameToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_AB, ExerAbList)
	MuscleNameToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_BACK_THIGH, ExerQuadList)
	MuscleNameToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_DELT, ExerShoulderList)
	MuscleNameToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_FOREARM, ExerForearmList)
	MuscleNameToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_FRONT_THIGH, ExerQuadList)
	MuscleNameToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_GLUTE, ExerGluteList)
	MuscleNameToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_OBLIQUE, ExerAbList)
	MuscleNameToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_PEC, ExerChestList)
	MuscleNameToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_TRAP, CheckWithTrainerList)
	MuscleNameToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_BICEPT, ExerBiceptList)
	MuscleNameToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_TRICEPT, ExerTriceptList)
	MuscleNameToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_TIB, CheckWithTrainerList)
	MuscleNameToExerListMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_CALF, CheckWithTrainerList)
	
End Sub


Public Sub GetExerListForMuscleNameId(MuscleNameId As String) As List
	Dim RetList As List
	
	If (MuscleNameToExerListMap.ContainsKey(MuscleNameId)) Then
		RetList = MuscleNameToExerListMap.Get(MuscleNameId)
	Else
		RetList = CheckWithTrainerList
	End If
	
	Return RetList
End Sub
