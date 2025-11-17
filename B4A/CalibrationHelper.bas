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
'         Is expected in CI_CoreInterface. A Device Calibration Map contains Keys that are sensor calibration IDs (0-26)
'         and values that are CalibSensorData instances (See CI_Interface module for more).
'         Note that the keys for top garments are 0-14 (1-15 in docs) and keys for 
'              bottom garments are 15-26 (16 - 27 in docs)
Sub Process_Globals
	'These global variables will be declared once when the application starts.
	'These variables can be accessed from all modules.

	' map muscle name Id strings to a CalibSensorData type instances that have a multiplier for
	' min and max values which should be applied to a calibration map prior to 
	' sending the calibration to the core devices
	Private CalibMultMap As Map

	' Directory for multipliers file and for the default values file
	' These files are copied from File.DirAssets to this directory 
	' so that they can be modified at runtime in developer mode.
	Private CALIB_DIR_NAME As String = "calibration_info"
End Sub


' Must be called once and only once before using any of the subroutines in this module
Public Sub InitCalibrationHelper
	
	Dim CalibFileNameList As List
	CalibFileNameList.Initialize2(Array As String(AppConsts.CALIB_MULTIPLIERS_FILE_NAME, AppConsts.CALIB_DEFAULT_FILE_NAME))
	Dim AlreadyInstalled As Boolean = AppVars.SettingsGetCalibDirInstalled
	Dim PopulatedOk As Boolean = FileHelper.PopulateDirWithAssets(CalibFileNameList, CALIB_DIR_NAME, AlreadyInstalled)
	If (PopulatedOk) Then
		AppVars.SettingsSetCalibDirInstalled(True)
	End If
	
	InitCalibMultMap
End Sub

' Reset the default calibration values to the ones provided in the files directory with the relase
' by overwriting the default calibration map that is in the CALIB_DIR_NAME directory.  
' future calls to create the default calibration map will get the reset values.
Public Sub ResetCalibDefaults As Boolean
	Dim DestDir As String = File.Combine(File.DirInternal, CALIB_DIR_NAME)
	If (File.Exists(DestDir,  AppConsts.CALIB_DEFAULT_FILE_NAME)) Then
		File.Delete(DestDir, AppConsts.CALIB_DEFAULT_FILE_NAME)
	End If
	File.Copy(File.DirAssets, AppConsts.CALIB_DEFAULT_FILE_NAME, DestDir, AppConsts.CALIB_DEFAULT_FILE_NAME)
	Return True
End Sub


' Reset the calibration multipliers file to the values provided in the release in the files directory
' by copying this file to the CALIB_DIR_NAME directory and overwrite anything thats there.
' also refresh the internal CalibMultMap with the values from the reset file so that any 
' calls to get the multiplier for a muscle will immediately reflect the reset values
Public Sub ResetCalibMultipliers As Boolean
	Dim DestDir As String = File.Combine(File.DirInternal, CALIB_DIR_NAME)
	If (File.Exists(DestDir,  AppConsts.CALIB_MULTIPLIERS_FILE_NAME)) Then
		File.Delete(DestDir, AppConsts.CALIB_MULTIPLIERS_FILE_NAME)
	End If
	File.Copy(File.DirAssets, AppConsts.CALIB_MULTIPLIERS_FILE_NAME, DestDir, AppConsts.CALIB_MULTIPLIERS_FILE_NAME)
	
	Return InitCalibMultMap
End Sub


' Initialize the calibration multiplier map by reading it from the CALIB_MULTIPLIERS_FILE_NAME file
' and filling in any gaps with hardcoded values. Upon return the internal CalibMultMap variable will be 
' populated with appropriate multiplier values for each muscle.
' Returns true if no issues initializing the map from the file.  Returns false if had to 
' use hardcoded values.
Private Sub InitCalibMultMap As Boolean
	Dim RetVal As Boolean = True
	CalibMultMap = ReadAppCalibMap(GetCalibDirPath, AppConsts.CALIB_MULTIPLIERS_FILE_NAME)

	If (CalibMultMap == Null Or Not((CalibMultMap.IsInitialized))) Then
		ImpLog.LogError("CalibrationHelper - Could not read the app calibration multipliers file, using hardcoded values")
		Dim NewMap As Map
		CalibMultMap = NewMap
		CalibMultMap.Initialize
		CalibHardCodeMultiplierMap(CalibMultMap)
		RetVal = False
	Else
		ImpLog.LogInfo("CalibrationHelper - Read in multipliers for " & CalibMultMap.Size & " muscles.")
	End If
	Return RetVal
End Sub

Private Sub GetCalibDirPath As String
	Return File.Combine(File.DirInternal, CALIB_DIR_NAME)
End Sub

' populate the multiplier map passed in with hardcoded values.
' typically these values should be read from a file rather than
' hardcoded, but if the file read fails for any reason these values can 
' be used.  The values hardcoded in this subroutine were derived from 
' the body plus app json that was captured during login.  The actual derivation
' of these values is unknown.
' MultMap is the Map to populate.  Its keys will be muscle name Id strings
'         and its values will be CalibSensorData type instances.
'         it must be initialized priror to calling and it will be cleared
'         of any existing key/values prior to populating it
Private Sub CalibHardCodeMultiplierMap(MultMap As Map) As Boolean
	If ((MultMap == Null) Or (Not(MultMap.IsInitialized))) Then
		ImpLog.LogError("CalibrationHelper Multiplier Map not initialized.")
		Return False
	End If

	' Top Left
	MultMap.Put(SessionHelper.MUSCLE_NAME_ID_LF_AB,          CreateCalibSensorData(1, 1.3))
	MultMap.Put(SessionHelper.MUSCLE_NAME_ID_LF_DELT,        CreateCalibSensorData(1, 1.3))
	MultMap.Put(SessionHelper.MUSCLE_NAME_ID_LF_FOREARM,     CreateCalibSensorData(1, 1.3))
	MultMap.Put(SessionHelper.MUSCLE_NAME_ID_LF_OBLIQUE,     CreateCalibSensorData(1, 1.3))
	MultMap.Put(SessionHelper.MUSCLE_NAME_ID_LF_PEC,         CreateCalibSensorData(1, 1.3))
	MultMap.Put(SessionHelper.MUSCLE_NAME_ID_LF_TRAP,        CreateCalibSensorData(1, 1.3))
	MultMap.Put(SessionHelper.MUSCLE_NAME_ID_LF_BICEPT,      CreateCalibSensorData(1, 1.3))
	MultMap.Put(SessionHelper.MUSCLE_NAME_ID_LF_TRAP,        CreateCalibSensorData(1, 1.3))
	MultMap.Put(SessionHelper.MUSCLE_NAME_ID_LF_TRICEPT,     CreateCalibSensorData(1, 1.3))

	' Top Right
	MultMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_AB,          CreateCalibSensorData(1, 1.3))
	MultMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_DELT,        CreateCalibSensorData(1, 1.3))
	MultMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_FOREARM,     CreateCalibSensorData(1, 1.3))
	MultMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_OBLIQUE,     CreateCalibSensorData(1, 1.3))
	MultMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_PEC,         CreateCalibSensorData(1, 1.3))
	MultMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_TRAP,        CreateCalibSensorData(1, 1.3))
	MultMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_BICEPT,      CreateCalibSensorData(1, 1.3))
	MultMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_TRAP,        CreateCalibSensorData(1, 1.3))
	MultMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_TRICEPT,     CreateCalibSensorData(1, 1.3))

	' Bottom Left
	MultMap.Put(SessionHelper.MUSCLE_NAME_ID_LF_BACK_THIGH,  CreateCalibSensorData(1, 2.5))
	MultMap.Put(SessionHelper.MUSCLE_NAME_ID_LF_FRONT_THIGH, CreateCalibSensorData(1, 1.5))
	MultMap.Put(SessionHelper.MUSCLE_NAME_ID_LF_GLUTE,       CreateCalibSensorData(1, 2.0))
	MultMap.Put(SessionHelper.MUSCLE_NAME_ID_LF_TIB,         CreateCalibSensorData(1, 2.0))
	MultMap.Put(SessionHelper.MUSCLE_NAME_ID_LF_CALF,        CreateCalibSensorData(1, 2.5))

	' Bottom Right
	MultMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_BACK_THIGH,  CreateCalibSensorData(1, 15))
	MultMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_FRONT_THIGH, CreateCalibSensorData(1, 2))
	MultMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_GLUTE,       CreateCalibSensorData(1, 1.5))
	MultMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_TIB,         CreateCalibSensorData(1, 2))
	MultMap.Put(SessionHelper.MUSCLE_NAME_ID_RT_CALF,        CreateCalibSensorData(1, 12))

	Return True
End Sub


' Create and initialize an instance of CalibSensorData
' MinVal is the min value to initialize the CalibSensorData created
' MaxVal is the max value to initialize the CalibSensorData created
' Return the newly created CalibSensorData instance.
Public Sub CreateCalibSensorData(MinVal As Float, MaxVal As Float) As CalibSensorData
	Dim SensorData As CalibSensorData
	SensorData.Initialize
	SensorData.MinVal = MinVal
	SensorData.MaxVal = MaxVal
	Return SensorData
End Sub


' Create an app calibration map for all muscles that contain the same min and max
' values for every muscle sensor.
' MinVal is the min calibration value to set for each sensor
' MaxVal is the max calibration value to set for each sensor.
' returns the app calibration map
Public Sub CreateSingleValueAppCalibMap(MinVal As Float, MaxVal As Float) As Map
	Dim AppCalibMap As Map
	AppCalibMap.Initialize
	
	Dim MuscleNameIdList As List = SessionHelper.CreateFullMuscleNameIdList
	For Each MuscleNameId As String In MuscleNameIdList
		Dim CalibData As CalibSensorData = CreateCalibSensorData(MinVal, MaxVal)
		AppCalibMap.Put(MuscleNameId, CalibData)
	Next
	
	Return AppCalibMap
End Sub


' Create a default App Calibration Map with values that should provide some
' usable calibration.  
' Returns the default app calibration map if worked or Null if didn't
Public Sub CreateDefaultAppCalibMap As Map
	Dim AppCalibMap As Map = ReadAppCalibMap(GetCalibDirPath, AppConsts.CALIB_DEFAULT_FILE_NAME)
	Return AppCalibMap
End Sub

Public Sub SaveDefaultAppCalibMap(NewDefaultAppCalibMap As Map) As Boolean
	Dim RetVal As Boolean = WriteAppCalibMap(GetCalibDirPath, AppConsts.CALIB_DEFAULT_FILE_NAME, NewDefaultAppCalibMap)
	Return RetVal
End Sub

Public Sub CreateMultAppCalibMap As Map
	Dim AppCalibMap As Map = ReadAppCalibMap(GetCalibDirPath, AppConsts.CALIB_MULTIPLIERS_FILE_NAME)
	Return AppCalibMap
End Sub


' Save a new app calibration multiplier map and update the cached copy 
' in this module so that the GetMultiplierForMuscleNameId will use the new map. 
' NewMultAppCalibMap is the new map to save. Its keys are muscle name ids and its
'                    values are CalibSensorData instances.  After collecting data from
'                    each muscle during calibration the min and max values captured will
'                    be multiplied by the min and max in this map for the same muscle
' Returns true if worked or false if did not.
Public Sub SaveMultAppCalibMap(NewMultAppCalibMap As Map) As Boolean
	Dim RetVal As Boolean = WriteAppCalibMap(GetCalibDirPath, AppConsts.CALIB_MULTIPLIERS_FILE_NAME, NewMultAppCalibMap)
	If (RetVal) Then
		' the Write of the multiplier map above worked so now update the internal cached map
		' so that calls to GetMultiplierForMuscleNameId will use new map.
		RetVal = InitCalibMultMap
	End If
	Return RetVal
End Sub


' Create a default App Calibration Map with values that should provide some
' usable calibration 
Public Sub CreateSingleMuscleAppCalibMap(MuscleNameIdToTurnOn As String) As Map
	Dim AppCalibMap As Map
	AppCalibMap.Initialize

	Dim MuscleNameIdList As List = SessionHelper.CreateFullMuscleNameIdList
	For Each MuscleNameId As String In MuscleNameIdList
		Dim CalibData As CalibSensorData = CreateCalibSensorData(0.0, 0.0)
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
	'Dim MuscleDisplayName As String = SessionHelper.MapMuscleNameIdToMuscleDisplayName(MuscleNameIdToTest)
'	Dim UnivMuscleId As Int = SessionHelper.UniversalMuscleGetIdForNameDefault(MuscleNameIdToTest)
'	Dim SensorId As Int = -1
'	If (SessionHelper.UniversalMuscleIdIsTop(UnivMuscleId)) Then
'		SensorId = SessionHelper.UniversalMuscleIdToTopMuscleId(UnivMuscleId)
'	Else
'		SensorId = SessionHelper.UniversalMuscleIdToBottomMuscleId(UnivMuscleId)
'	End If
	
'	Log("------------")
'	LogColor("Turning on only this muscle:", Colors.Red)
'	LogColor("  MuscleNameId: " & MuscleNameIdToTest, Colors.Red)
'	LogColor("  MuscleDisplayName: " & MuscleDisplayName, Colors.Red)
'	LogColor("  UniversalMuscleId: " & UnivMuscleId, Colors.Red)
'	LogColor("  SensorId: " & SensorId, Colors.Red)
'	Log("------------")
	
	
	If (AppCalibMap.ContainsKey(MuscleNameIdToTest)) Then
		AppCalibMap.Remove(MuscleNameIdToTest)
		Dim OneCalibData As CalibSensorData = CreateCalibSensorData(0.0, 800.0)
		AppCalibMap.Put(MuscleNameIdToTest, OneCalibData)
	Else
		ImpLog.LogError("CalibrationHelper.CreateDefaultAppCalibMap MuscleNameIdToTest not found")
	End If

	Return AppCalibMap	 
End Sub


' Adjust an application calibration map by multiplying each min and max by the 
' multiplier for that muscle.
' AppCalibMap is the map that will be adjusted.
' UseMinMultiplier specifies if the min values should be adjusted
' UseMaxMultiplier specifies if the max values should be adjusted
Public Sub AdjustAppCalibMap(AppCalibMap As Map, UseMinMultiplier As Boolean, UseMaxMultiplier As Boolean)
	For Each OneMuscleNameId As String In AppCalibMap.Keys
		Dim OneCalibData As CalibSensorData = AppCalibMap.Get(OneMuscleNameId).As(CalibSensorData)
		If (UseMinMultiplier Or UseMaxMultiplier) Then
			Dim MultiplierData As CalibSensorData = GetMultiplierForMuscleNameId(OneMuscleNameId)
			If (UseMinMultiplier) Then
				OneCalibData.MinVal	= OneCalibData.MinVal * MultiplierData.MinVal
			End If
			If (UseMaxMultiplier) Then
				OneCalibData.MaxVal = OneCalibData.MaxVal * MultiplierData.MaxVal
			End If
		End If
	Next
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
		DevCalibMap.Put(BotSensorId + CI_CoreInterface.SENSOR_CALIB_ID_BOTTOM_FIRST, DevCalibData)
	Next
	
	Return DevCalibMap
End Sub


' Converts a device calibration map to an app calibration map.
Public Sub DeviceMapToAppMap(DevCalibMap As Map) As Map
	Dim AppCalibMap As Map
	AppCalibMap.Initialize
	
	Dim MuscleNameIdList As List = SessionHelper.CreateFullMuscleNameIdList
	For Each MuscleNameId As String In MuscleNameIdList
		Dim UnivMuscleId As Int = SessionHelper.UniversalMuscleGetIdForNameDefault(MuscleNameId)
		If (UnivMuscleId <> SessionHelper.UNIVERSAL_MUSCLE_ID_INVALID) Then
			Dim CalibSensorId As Int = -1
			If (SessionHelper.UniversalMuscleIdIsTop(UnivMuscleId)) Then
				' Top muscle ID is 0 to 15
				Dim TopMuscleId As Int = SessionHelper.UniversalMuscleIdToTopMuscleId(UnivMuscleId)
				CalibSensorId = TopMuscleId + CI_CoreInterface.SENSOR_CALIB_ID_TOP_FIRST
				
			Else
				' Bottom muscle ID 0 to 15
				Dim BotMuscleId As Int = SessionHelper.UniversalMuscleIdToBottomMuscleId(UnivMuscleId)
				CalibSensorId = BotMuscleId + CI_CoreInterface.SENSOR_CALIB_ID_BOTTOM_FIRST
			End If
			
			If (DevCalibMap.ContainsKey(CalibSensorId)) Then
				Dim OneCalibData As CalibSensorData = DevCalibMap.Get(CalibSensorId)
				Dim CopyOfCalibData As CalibSensorData = CreateCalibSensorData(OneCalibData.MinVal, OneCalibData.MaxVal)
				AppCalibMap.Put(MuscleNameId, CopyOfCalibData)
			End If
		End If
	Next
	
	Return AppCalibMap
End Sub


' Read an App Calibration Map from file that was written with 
' the WriteAppCalibMap subroutine.
' Returns the map read if worked or Null if did not work.  
' Note when Null is returned the caller should also test for an uninitialized object.
Public Sub ReadAppCalibMap(Dir As String, FileName As String) As Map
	If ((Dir == Null) Or (FileName == Null)) Then
		ImpLog.LogError("CalibrationHelper - ReadAppCalibMap received null parameter")
		Return Null
	End If
	
	If (FileName.Length<1) Then
		ImpLog.LogError("CalibrationHelper - ReadAppCalibMap FileName was empty.")
		Return Null
	End If
	
	Dim AppCalibMap As Map
	AppCalibMap.Initialize

	Try
		Dim AppCalibLineList As List
		AppCalibLineList = File.ReadList(Dir, FileName)
		CsvHelper.RemoveExtraLines(AppCalibLineList)
		Dim AppCalibFileVer As Int = CsvHelper.GetFileVersionAndRemoveHeader(AppCalibLineList)
		If (AppCalibFileVer == -1) Then
			Return Null
		End If
		If (AppCalibFileVer <> 1) Then
			ImpLog.LogError("CalibrationHelper - ReadAppCalibMap unexpected file version "& AppCalibFileVer)
			Return Null
		End If
		
		For Each OneLine As String In AppCalibLineList
			
			Dim FieldArr() As String = CsvHelper.GetAllFieldsFromLine(OneLine, True, True)
			If (FieldArr.Length <> 3) Then
				ImpLog.LogWarn("CalibrationHelper - ReadAppCalibMap ignoring bad line: " & OneLine)
				Continue
			End If
			
			' First field is Muscle Name Id
			Dim MuscleNameId As String = CsvHelper.GetStringField(FieldArr, 0)
			
			' Second field is min calibration value
			Dim CalibMinVal As Float = FieldArr(1)
			
			' third field is max calibration value
			Dim CalibMaxVal As Float = FieldArr(2)

			Dim OneCalibData As CalibSensorData = CreateCalibSensorData(CalibMinVal, CalibMaxVal)
			
			AppCalibMap.Put(MuscleNameId, OneCalibData)
		Next
	Catch
		Log(LastException)
		Return Null
	End Try
	
	Return AppCalibMap
End Sub


' Write an app calibration map to file that can later be read via ReadAppCalibMap.
' If the file already exists it will be overwritten.
' Dir is the directory into which the file will be created
' FileName is the name of the file to write that will contain the app calibration map
' AppCalibMap is the Application Calibration map to write 
Public Sub WriteAppCalibMap(Dir As String, FileName As String, AppCalibMap As Map) As Boolean
	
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
	
	Try
		Dim AppCalibFileStrList As List
		AppCalibFileStrList.Initialize
		AppCalibFileStrList.Add("AppCalibrationMapFileVer=1")
		AppCalibFileStrList.Add("'MuscleNameId', 'MinVal', 'MaxVal'")
	
		For Each OneKey In AppCalibMap.Keys
			Dim OneLineStrBld As StringBuilder
			OneLineStrBld.Initialize
			Dim OneCalibSensorData As CalibSensorData
			OneCalibSensorData = AppCalibMap.Get(OneKey).As(CalibSensorData)
			CsvHelper.AddStringField(OneLineStrBld, OneKey)
			CsvHelper.AddDoubleField(OneLineStrBld, OneCalibSensorData.MinVal)
			CsvHelper.AddDoubleField(OneLineStrBld, OneCalibSensorData.MaxVal)
			AppCalibFileStrList.Add(OneLineStrBld.ToString)
		Next
	
		File.WriteList(Dir, FileName, AppCalibFileStrList)
	Catch
		Log(LastException)
		ImpLog.LogError("CalibrationHelper - WriteAppCalibMap - Exception caught")
		Return False
	End Try

	Return True
End Sub


' Creates a multi line string that can be displayed to user with all the calibration values from
' the passed Application calibration sensor map
' AppCalibMap is the application sensor calibration map to create string for
' IncludeSummary specifies if a summary line should be at the top of the string
' IncludeTooLow specifies if calibration data where the max is too low should be included
' Returns the multi line string that can be displayed.  CRLF will be at the end of each line
Public Sub CreateCalibDisplayMessage(AppCalibMap As Map, IncludeSummary As Boolean, IncludeTooLow As Boolean) As String
	Dim Msg As StringBuilder
	Msg.Initialize
	Msg.Append("------ Calibration Values -------" & CRLF)
	Dim TotalMuscleCount As Int = 0
	Dim MaxOkMuscleCount As Int = 0
	
	For Each OneKey As String In AppCalibMap.Keys
		Dim OneVal As CalibSensorData = AppCalibMap.Get(OneKey)
		Dim OneKeyDisplay As String = SessionHelper.MapMuscleNameIdToMuscleDisplayName(OneKey)
		If (IncludeTooLow Or (OneVal.MaxVal >= AppConsts.CALIB_LOWEST_MAX_OK)) Then
			Msg.Append(OneKeyDisplay & " -> (" & NumberFormat2(OneVal.MinVal, 1, 2, 1, False) & ", " & NumberFormat2(OneVal.MaxVal, 1, 2, 1, False) & ")" & CRLF)
		End If
		TotalMuscleCount = TotalMuscleCount + 1
		If (OneVal.MaxVal >= AppConsts.CALIB_LOWEST_MAX_OK) Then
			MaxOkMuscleCount = MaxOkMuscleCount + 1
		End If
		
	Next
	
	Msg.Append("---------------------------------" & CRLF)

	If (IncludeSummary) Then
		' give a summary line at the top of the message.
		Msg.Insert(0, "Calibration values for " & MaxOkMuscleCount & " out of " & TotalMuscleCount & " sensors."  & CRLF & CRLF)
	End If

	Return Msg.ToString
End Sub


' Attempt to set the calibration for device 1 if it is connected.
' AppSensorCalibMap Is an application calibration map that specifies the calib data
' ReadBack specifies if after writing a value a read should be done which will 
'          trigger an asynchronous callback to be called if it was set during 
'          when CI_CoreInterface.ManagerX_Connected
' SetFlag specifies if the device flag should be set after successfully calibrating device.
'         the value set will be from appvars
Public Sub SetCalibrationDev1(AppSensorCalibMap As Map, ReadBack As Boolean, SetFlag As Boolean) As Boolean
	
	If (Not(CI_CoreInterface.IsDev1Connected)) Then
		ImpLog.LogInfo("CalibrationHelper - SetCalibrationDev1 - device not connected")
		Return False
	End If
	
	Dim DevCalibMap As Map = Null

	If (CI_CoreInterface.IsDev1Pants) Then
		DevCalibMap = CreateBottomDeviceCalibMap(AppSensorCalibMap, False)
	Else If (CI_CoreInterface.IsDev1Shirt) Then
		DevCalibMap = CreateTopDeviceCalibMap(AppSensorCalibMap, False)
	End If

	Dim RetVal As Boolean = False
	If (DevCalibMap <> Null And DevCalibMap.IsInitialized) Then
		' The device calibration map was set for pants or shirt above
		RetVal = CI_CoreInterface.CalibSetSelectSensorData(1, DevCalibMap, ReadBack)
	End If
	
	If (RetVal And SetFlag) Then
		'Dim FlagVal As Int = AppVars.SettingsGetCalibrationDevFlag
		CI_CoreInterface.CalibWriteDeviceFlag(1, AppConsts.CALIB_DEV_FLAG_MAJOR_VER_SLOT, AppConsts.APP_MAJOR_VERSION_NUM)
		CI_CoreInterface.CalibWriteDeviceFlag(1, AppConsts.CALIB_DEV_FLAG_MINOR_VER_SLOT, AppConsts.APP_MINOR_VERSION_NUM)
	End If

	
	Return RetVal
	
End Sub

' Attempt to set the calibration for device 1 if it is connected.
' AppSensorCalibMap Is an application calibration map that specifies the calib data
' ReadBack specifies if after writing a value a read should be done which will 
'          trigger an asynchronous callback to be called if it was set during 
'          when CI_CoreInterface.ManagerX_Connected
' SetFlag specifies if the device flag should be set after successfully calibrating device.
'         the value set will be from appvars
Public Sub SetCalibrationDev2(AppSensorCalibMap As Map, ReadBack As Boolean, SetFlag As Boolean) As Boolean
	
	If (Not(CI_CoreInterface.IsDev2Connected)) Then
		ImpLog.LogInfo("CalibrationHelper - SetCalibrationDev2 - device not connected")
		Return False
	End If
	
	Dim DevCalibMap As Map = Null
	
	If (CI_CoreInterface.IsDev2Pants) Then
		DevCalibMap = CreateBottomDeviceCalibMap(AppSensorCalibMap, False)
	Else If (CI_CoreInterface.IsDev2Shirt) Then
		DevCalibMap = CreateTopDeviceCalibMap(AppSensorCalibMap, False)
	End If

	Dim RetVal As Boolean = False
	If (DevCalibMap <> Null And DevCalibMap.IsInitialized) Then
		' The device calibration map was set for pants or shirt above
		RetVal = CI_CoreInterface.CalibSetSelectSensorData(2, DevCalibMap, ReadBack)
	End If
	
	If (RetVal And SetFlag) Then
		'Dim FlagVal As Int = AppVars.SettingsGetCalibrationDevFlag
		'LogColor("Dev 2 Flag Val to write: " & FlagVal, Colors.Red)
		CI_CoreInterface.CalibWriteDeviceFlag(2, AppConsts.CALIB_DEV_FLAG_MAJOR_VER_SLOT, AppConsts.APP_MAJOR_VERSION_NUM)
		CI_CoreInterface.CalibWriteDeviceFlag(2, AppConsts.CALIB_DEV_FLAG_MINOR_VER_SLOT, AppConsts.APP_MINOR_VERSION_NUM)
	End If
	
	Return RetVal
End Sub


' Sets up an Application Sensor Calibration Map by reading the default map and then 
' reading the current athlete specific app calib map (if exists) and the overwriting 
' any default values with athlete specific values.  Finally any adjustments needed are applied.
' AppCalibMapToSet is the app calibration map that will be set. It must be initialized
' prior to calling and will be cleared before returned.
Public Sub SetupAppCalibMap(AppCalibMapToSet As Map) As Boolean
	
	AppCalibMapToSet.Clear
	
	' Get the current default app sensor calibration Map then make any adjustments
	' and keep the result locally in AppSensorCalibMap.  After connection we will
	' force these calibration values for each sensor.
	Dim DefaultAppSensorCalibMap As Map = CreateDefaultAppCalibMap
	If (DefaultAppSensorCalibMap == Null) Then
		ImpLog.LogError("CalibrationHelper - SetupAppCalibMap could not load default app calibration map")
		Return False
	End If

	' Get the athletes app calibration map if there is one.  if there isn't one
	' then this will be an empty map.
	Dim AthleteAppSensorCalibMap As Map
	AthleteAppSensorCalibMap.Initialize
	If (Not(AppVars.SettingsGetCalibForceDefault)) Then
		' not forcing to use only default sensor values
		AthleteAppSensorCalibMap = Utilities.AthleteCurrentGetAppCalibMapFromDb(True)
	End If
	
	ImpLog.LogInfo("PairingPage - SetupAppCalibMap - Athlete Calib Map has " & AthleteAppSensorCalibMap.Size & " entries")
	
	Dim MuscleNameIdList As List = SessionHelper.CreateFullMuscleNameIdList
	For Each MusNameId As String In MuscleNameIdList
		Dim DefaultCalibData As CalibSensorData = CreateCalibSensorData(0.0, 0.0)
		If (DefaultAppSensorCalibMap.ContainsKey(MusNameId)) Then
			DefaultCalibData = DefaultAppSensorCalibMap.Get(MusNameId)
		End If
		
		AppCalibMapToSet.Put(MusNameId, DefaultCalibData)

		If (AthleteAppSensorCalibMap.ContainsKey(MusNameId)) Then
			' the athlete's app sensor calibration map has a value for this muscle
			' so overwrite the default value that we wrote above
			Dim AthCalibData As CalibSensorData = AthleteAppSensorCalibMap.Get(MusNameId)
			If (AthCalibData.MaxVal >= AppConsts.CALIB_LOWEST_MAX_OK) Then
				AppCalibMapToSet.Put(MusNameId, AthCalibData)
			End If
		End If
	Next
	
	' we have all the values in the AppSensorCalibMap now we can make any adjustments
	Dim UseMults As Boolean = AppVars.SettingsGetCalibEnableMults
	AdjustAppCalibMap(AppCalibMapToSet, UseMults, UseMults)
	
	Return True
End Sub


' Calibrate both devices for the current athlete.  The Athlete's calibration map
' will be read if it exists, any missing calibration data will get the default
' values and then multiplier adjustements will be made per muscle
' both devices must be connected.
Public Sub AthleteCurrentCalib As Boolean
	Dim SuccessDev1 As Boolean = False
	Dim SuccessDev2 As Boolean = False
	
	Dim AppCalibMap As Map
	AppCalibMap.Initialize
	
	If (SetupAppCalibMap(AppCalibMap)) Then
		SuccessDev1 = SetCalibrationDev1(AppCalibMap, False, True)
		SuccessDev2 = SetCalibrationDev2(AppCalibMap, False, True)
	Else
		' ImpToast.ShowError(Null, "Saved, but could not update core devices, disconnect and reconnect devices.")
		ImpLog.LogError("CalibrationHelper - AthleteCurrentCalib - could not setup calibration map")
	End If
	
	Return (SuccessDev1 And SuccessDev2)
End Sub


' Get the min and max multipliers for a particular muscle ID
Public Sub GetMultiplierForMuscleNameId(MuscleNameId As String) As CalibSensorData
	Dim RetVal As CalibSensorData
	RetVal.Initialize
	
	If ((MuscleNameId == Null) Or (MuscleNameId.Length < 1) Or (Not(CalibMultMap.ContainsKey(MuscleNameId)))) Then
		ImpLog.LogError("CalibrationHelper - no multiplier found for : " & MuscleNameId)
		RetVal.MinVal = 1.0
		RetVal.MaxVal = 1.0
	Else
		Dim Multiplier As CalibSensorData = CalibMultMap.Get(MuscleNameId)
		RetVal.MinVal = Multiplier.MinVal
		RetVal.MaxVal = Multiplier.MaxVal
	End If

	ImpLog.LogInfo("Calibration Multiplier for " & MuscleNameId & " Min: " &  NumberFormat(RetVal.MinVal, 1, 2) & " Max: " &  NumberFormat(RetVal.MaxVal, 1, 2))
	Return RetVal
End Sub



