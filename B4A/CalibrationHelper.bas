B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=13.4
@EndOfDesignText@
'Code module
'Subs in this code module will be accessible from all modules.
' Note this module contains helper subroutines related to calibration
' Some definitions are needed:
'   - Application Calibration Map (AppCalibMap) is a Map that contains calibration information  
'         for Shirt and Pants (top and bottom) but has no knowledge or idea of device 1 vs device 2
'         The CI_CoreInterface module deals with Device Calibration Maps which are not the same as
'         App Calibration Maps.  App Calibration Maps contain keys that are muscle name IDs as found in 
'         SessionHelper module and values that are CalibSensorData instances.
'   - Device Calibration Map (DevCalibMap) is What is needed to actually calibrate a device and what 
'         Is expected in CI_CoreInterface. A Device Calibration Map contains Keys that are sensor IDs (0-26)
'         and values that are CalibSensorData instances (See CI_Interface module for more).
'         Note that the keys for top garments are 0-14 (1-15 in docs) and keys for 
'              bottom garments are 15-26 (16 - 27 in docs)
Sub Process_Globals
	'These global variables will be declared once when the application starts.
	'These variables can be accessed from all modules.

End Sub


Public Sub InitCalibrationHelper
	
End Sub


' Create a default App Calibration Map with values that should provide some
' usable calibration 
Public Sub CreateDefaultAppCalibMap As Map
	Dim AppCalibMap As Map
	AppCalibMap.Initialize

	Dim MuscleNameIdList As List = SessionHelper.CreateFullMuscleNameIdList
	For Each MuscleNameId As String In MuscleNameIdList
		Dim CalibData As CalibSensorData
		CalibData.Initialize
		CalibData.MinVal = 0.0
		CalibData.MaxVal = 800.0
		AppCalibMap.Put(MuscleNameId, CalibData)
	Next
	
	Return AppCalibMap
End Sub


' Create a default App Calibration Map with values that should provide some
' usable calibration 
Public Sub CreateSingleMuscleAppCalibMap(MuscleNameIdToTurnOn As String) As Map
	Dim AppCalibMap As Map
	AppCalibMap.Initialize

	Dim MuscleNameIdList As List = SessionHelper.CreateFullMuscleNameIdList
	For Each MuscleNameId As String In MuscleNameIdList
		Dim CalibData As CalibSensorData
		CalibData.Initialize
		CalibData.MinVal = 0.0
		CalibData.MaxVal = 0.0
		AppCalibMap.Put(MuscleNameId, CalibData)
	Next


	'Dim MuscleNameIdToTest As String = SessionHelper.MUSCLE_NAME_ID_LF_AB
	'Dim MuscleNameIdToTest As String = SessionHelper.MUSCLE_NAME_ID_RT_AB
	'Dim MuscleNameIdToTest As String = SessionHelper.MUSCLE_NAME_ID_LF_DELT
	'Dim MuscleNameIdToTest As String = SessionHelper.MUSCLE_NAME_ID_RT_DELT
	'Dim MuscleNameIdToTest As String = SessionHelper.MUSCLE_NAME_ID_LF_FOREARM   ' doc reversed ids
	'Dim MuscleNameIdToTest As String = SessionHelper.MUSCLE_NAME_ID_RT_FOREARM   ' doc reversed left/right ids
	'Dim MuscleNameIdToTest As String = SessionHelper.MUSCLE_NAME_ID_LF_OBLIQUE
	'Dim MuscleNameIdToTest As String = SessionHelper.MUSCLE_NAME_ID_RT_OBLIQUE
	'Dim MuscleNameIdToTest As String = SessionHelper.MUSCLE_NAME_ID_LF_PEC       ' LF forearm also goes??
	'Dim MuscleNameIdToTest As String = SessionHelper.MUSCLE_NAME_ID_RT_PEC       ' LF forearm also goes??			
	'Dim MuscleNameIdToTest As String = SessionHelper.MUSCLE_NAME_ID_LF_TRAP
	'Dim MuscleNameIdToTest As String = SessionHelper.MUSCLE_NAME_ID_RT_TRAP
	'Dim MuscleNameIdToTest As String = SessionHelper.MUSCLE_NAME_ID_LF_BICEPT     
	'Dim MuscleNameIdToTest As String = SessionHelper.MUSCLE_NAME_ID_RT_BICEPT     
	'Dim MuscleNameIdToTest As String = SessionHelper.MUSCLE_NAME_ID_LF_TRICEPT    
	'Dim MuscleNameIdToTest As String = SessionHelper.MUSCLE_NAME_ID_RT_TRICEPT    
	
	'Dim MuscleNameIdToTest As String = SessionHelper.MUSCLE_NAME_ID_LF_BACK_THIGH  
	'Dim MuscleNameIdToTest As String = SessionHelper.MUSCLE_NAME_ID_RT_BACK_THIGH  
	'Dim MuscleNameIdToTest As String = SessionHelper.MUSCLE_NAME_ID_LF_FRONT_THIGH
	'Dim MuscleNameIdToTest As String = SessionHelper.MUSCLE_NAME_ID_RT_FRONT_THIGH
	'Dim MuscleNameIdToTest As String = SessionHelper.MUSCLE_NAME_ID_LF_GLUTE
	'Dim MuscleNameIdToTest As String = SessionHelper.MUSCLE_NAME_ID_RT_GLUTE
	'Dim MuscleNameIdToTest As String = SessionHelper.MUSCLE_NAME_ID_LF_TIB
	'Dim MuscleNameIdToTest As String = SessionHelper.MUSCLE_NAME_ID_RT_TIB
	'Dim MuscleNameIdToTest As String = SessionHelper.MUSCLE_NAME_ID_LF_CALF
	'Dim MuscleNameIdToTest As String = SessionHelper.MUSCLE_NAME_ID_RT_CALF
	
	Dim MuscleNameIdToTest As String = MuscleNameIdToTurnOn
	Dim MuscleDisplayName As String = SessionHelper.MapMuscleNameIdToMuscleDisplayName(MuscleNameIdToTest)
	Dim UnivMuscleId As Int = SessionHelper.UniversalMuscleGetIdForNameDefault(MuscleNameIdToTest)
	Dim SensorId As Int = -1
	If (SessionHelper.UniversalMuscleIdIsTop(UnivMuscleId)) Then
		SensorId = SessionHelper.UniversalMuscleIdToTopMuscleId(UnivMuscleId)
	Else
		SensorId = SessionHelper.UniversalMuscleIdToBottomMuscleId(UnivMuscleId)
	End If
	
	Log("------------")
	LogColor("Turning on only this muscle:", Colors.Red)
	LogColor("  MuscleNameId: " & MuscleNameIdToTest, Colors.Red)
	LogColor("  MuscleDisplayName: " & MuscleDisplayName, Colors.Red)
	LogColor("  UniversalMuscleId: " & UnivMuscleId, Colors.Red)
	LogColor("  SensorId: " & SensorId, Colors.Red)
	Log("------------")
	
	
	If (AppCalibMap.ContainsKey(MuscleNameIdToTest)) Then
		AppCalibMap.Remove(MuscleNameIdToTest)
		Dim OneCalibData As CalibSensorData
		OneCalibData.Initialize
		OneCalibData.MinVal = 0.0
		OneCalibData.MaxVal = 800.0
		AppCalibMap.Put(MuscleNameIdToTest, OneCalibData)
	Else
		LogColor("CalibrationHelper.CreateDefaultAppCalibMap MuscleNameIdToTest not found", Colors.Red)
	End If

	Return AppCalibMap	 
End Sub


' Creates a device calibration map from the app calibration map using the current
' Sensor config and the default motion (hitting or pitching)
' AppCalibMap is an application calibration map for which a device calib map will be created.
' ForceCompleteMap specifies if the map passed must have values for all top muscles
'    If it is true and the passed map is missing any top muscle then Null will be returned
'    If it is false then any missing muscles in the passed map will be ignored.
' Returns a DeviceCalibrationMap for the Top.  This is based on the default action(pitching or hitting)
'    in the SessionHelper and also the current sensor mapping also in SessionHelper
Public Sub CreateTopDeviceCalibMap(AppCalibMap As Map, ForceCompleteMap As Boolean) As Map
	Dim DevCalibMap As Map
	DevCalibMap.Initialize
	
	' get the full list of top muscle name Ids supported by the app and 
	' iterate through the list.  each list item also in the appcalibmap will
	' be translated to a device calibration data entry and added to DevCalibMap.
	' we loop through all top muscle name ids so that we can detect when 
	' the passed appcalibmap is missing an entry
	Dim FullTopMuscleNameIdList As List = SessionHelper.CreateFullTopMuscleNameIdList
	For Each MuscleNameId As String In FullTopMuscleNameIdList

		If (Not(AppCalibMap.ContainsKey(MuscleNameId))) Then
			' passed app calib map missing a muscle
			If (ForceCompleteMap) Then
				Return Null
			End If
			Continue
		End If
		
		Dim AppCalibData As CalibSensorData = AppCalibMap.Get(MuscleNameId)

		Dim UniversalMuscleId As Int

		UniversalMuscleId = SessionHelper.UniversalMuscleGetIdForNameDefault(MuscleNameId)
		If (UniversalMuscleId == SessionHelper.UNIVERSAL_MUSCLE_ID_INVALID) Then
			' this muscle ID isn't in the currently mapped muscles
			Continue
		End If
		
		Dim TopSensorId As Int = SessionHelper.UniversalMuscleIdToTopMuscleId(UniversalMuscleId)
		If (TopSensorId == SessionHelper.TOP_SEN_INVALID) Then
			ImpLog.LogError("CalibrationHelper - CreateTopDeviceCalibMap - Invalid Univ Muscle ID: " & UniversalMuscleId)
			Return Null
		End If
		Dim DevCalibData As CalibSensorData
		DevCalibData.Initialize
		
		' copy data field values from AppCalibData to DevCalibData
		DevCalibData = AppCalibData
		
		DevCalibMap.Put(TopSensorId, DevCalibData)
	Next
	
	Return DevCalibMap
End Sub


' Creates a device calibration map from the app calibration map using the current
' Sensor config and the default motion (hitting or pitching)
' AppCalibMap is an application calibration map for which a device calib map will be created.
' ForceCompleteMap specifies if the map passed must have values for all top muscles
'    If it is true and the passed map is missing any top muscle then Null will be returned
'    If it is false then any missing muscles in the passed map will be ignored.
' Returns a DeviceCalibrationMap for the Bottom 
Public Sub CreateBottomDeviceCalibMap(AppCalibMap As Map, ForceCompleteMap As Boolean) As Map
	Dim DevCalibMap As Map
	DevCalibMap.Initialize
	
	' get the full list of bottom muscle name Ids supported by the app and 
	' iterate through the list.  each list item also in the appcalibmap will
	' be translated to a device calibration data entry and added to DevCalibMap.
	' we loop through all bottom muscle name ids so that we can detect when 
	' the passed appcalibmap is missing an entry
	Dim FullBotMuscleNameIdList As List = SessionHelper.CreateFullBottomMuscleNameIdList
	For Each MuscleNameId As String In FullBotMuscleNameIdList

		If (Not(AppCalibMap.ContainsKey(MuscleNameId))) Then
			' passed app calib map missing a muscle
			If (ForceCompleteMap) Then
				Return Null
			End If
			
			Continue
		End If
		
		Dim AppCalibData As CalibSensorData = AppCalibMap.Get(MuscleNameId)

		Dim UniversalMuscleId As Int
		UniversalMuscleId = SessionHelper.UniversalMuscleGetIdForNameDefault(MuscleNameId)
		If (UniversalMuscleId == SessionHelper.UNIVERSAL_MUSCLE_ID_INVALID) Then
			' this muscle ID isn't in the currently mapped muscles
			Continue
		End If
		Dim BotSensorId As Int = SessionHelper.UniversalMuscleIdToBottomMuscleId(UniversalMuscleId)
		If (BotSensorId == SessionHelper.BOT_SEN_INVALID) Then
			ImpLog.LogError("CalibrationHelper - CreateBottomDeviceCalibMap - Invalid Univ Muscle ID: " & UniversalMuscleId)
			Return Null
		End If
		Dim DevCalibData As CalibSensorData
		DevCalibData.Initialize
		
		' copy data field values from AppCalibData to DevCalibData
		DevCalibData = AppCalibData
		
		' Note, for bottom sensor IDs the calibration data is stored at an offset from the 
		' top data.  this way each core can store both top and bottom calibration data.
		' sensors 0-15 are top and 16-26 are bottom
		DevCalibMap.Put(BotSensorId+15, DevCalibData)
	Next
	
	Return DevCalibMap
End Sub


Private Sub ReadAppCalibMap(Dir As String, FileName As String) As Map
	If ((Dir == Null) Or (FileName == Null)) Then
		ImpLog.LogError("CalibrationHelper - ReadAppCalibMap received null parameter")
		Return Null
	End If
	
	Dim AppCalibMap As Map
	AppCalibMap.Initialize
	
	
	
	Return AppCalibMap
End Sub


Public Sub WriteAppCalibMap(AppCalibMap As Map, Dir As String, FileName As String) As Boolean
	
	If ((AppCalibMap == Null) Or (Dir == Null) Or (FileName == Null)) Then
		ImpLog.LogError("CalibrationHelper - WriteCalibMap received null parameter")
		Return False
	End If

	If (Not(AppCalibMap.IsInitialized)) Then
		ImpLog.LogError("CalibrationHelper - WriteCalibMap CalibMap not initialized")
		Return False
	End If

	If (FileName.Length<1) Then
		ImpLog.LogError("CalibrationHelper - WriteCalibMap FileName was empty.")
		Return False
	End If
	

	Return True
End Sub


