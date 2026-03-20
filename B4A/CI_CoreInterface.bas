B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=12.8
@EndOfDesignText@
'Code module
Sub Process_Globals
	Dim Const CMD_DATA_MODE_READ As Byte = 0
	Dim Const CMD_DATA_MODE_WRITE As Byte = 1
	' ------------------------------------------------------------------------------
	'  BLE UUID VALUES
	' ------------------------------------------------------------------------------
	Dim Const BATTERY_SERVICE_UUID As String = "0000180f-0000-1000-8000-00805f9b34fb"
	Dim Const BATTERY_CHAR_UUID As String = "00002a19-0000-1000-8000-00805f9b34fb"
	
	Dim Const CMD_SERVICE_UUID As String = "6e400001-b5a3-f393-e0a9-e50e24dcca9e"
	Dim Const CMD_WRITE_CHAR_UUID As String = "6e400002-b5a3-f393-e0a9-e50e24dcca9e"
	Dim Const CMD_READ_CHAR As String = "6e400003-b5a3-f393-e0a9-e50e24dcca9e"
	Dim Const CMD_BT_READ_CHAR As String = "6e400012-b5a3-f393-e0a9-e50e24dcca9e"
	Dim Const CMD_BT_WRITE_CHAR As String = "6e400004-b5a3-f393-e0a9-e50e24dcca9e"
	Dim Const CMD_LOG_READ_CHAR As String = "6e400008-b5a3-f393-e0a9-e50e24dcca9e"
	
	Dim Const DATA_SERVICE_UUID As String = "6e400005-b5a3-f393-e0a9-e50e24dcca9e"
	Dim Const DATA_READ_CHAR As String = "6e400007-b5a3-f393-e0a9-e50e24dcca9e"
	Dim Const DATA_WRITE_CHAR As String = "6e400006-b5a3-f393-e0a9-e50e24dcca9e"
	
	Dim Const STM_SERVICE_UUID As String = "6e400009-b5a3-f393-e0a9-e50e24dcca9e"
	Dim Const STM_READ_CHAR As String = "6e400011-b5a3-f393-e0a9-e50e24dcca9e"
	Dim Const STM_WRTIE_CHAR As String = "6e400010-b5a3-f393-e0a9-e50e24dcca9e"
	
	' ------------------------------------------------------------------------------
	'  BLE CMD VALUES
	' ------------------------------------------------------------------------------
	Dim Const BLE_CMD_TIME As Short			= 4				'ignore
	
	Dim Const DFUSTA_APP As Short			= 1				'ignore
	Dim Const DFUSTA_BOOT_INIT As Short		= 2				'ignore
	Dim Const DFUSTA_BOOT_RECV As Short		= 3				'ignore
	Dim Const DFUSTA_MUST_INIT As Short		= 4				'ignore
	Dim Const DFUSTA_MUST_RECV As Short		= 5				'ignore
	Dim Const DFUSTA_BOOT_RVEND As Short	= 6				'ignore
	Dim Const DFUSTA_UP_JUMP As Short		= 7				'ignore
	
	Dim Const STM_CMD_DFU_APP2BOOT As Short	= 1				'ignore
	Dim Const STM_CMD_DFU_INIT As Short		= 2				'ignore
	Dim Const STM_CMD_DFU_SET As Short		= 3				'ignore
	Dim Const STM_CMD_DFU_EXEUP As Short	= 4				'ignore
	Dim Const STM_CMD_DFU_STATE As Short	= 5				'ignore
	Dim Const STM_CMD_DFU_BOOT2APP As Short	= 6				'ignore
	
	Dim Const BLE_CMD_UPLOAD_DATA As Short	= 12			'ignore
	Dim Const BLE_CMD_EMG_RUN As Short		= 13			'ignore
	Dim Const BLE_CMD_ECG_RUN As Short		= 14			'ignore
	Dim Const BLE_CMD_A3D_RUN As Short		= 15			'ignore
	Dim Const BLE_CMD_A3D_CLR As Short		= 16			'ignore
	Dim Const BLE_CMD_GPS_RUN As Short		= 17			'ignore
	Dim Const BLE_CMD_PRES_RUN As Short		= 18			'ignore
	Dim Const BLE_CMD_UPLOAD_OLDDATA As Short = 19			'ignore
	Dim Const BLE_CMD_EMG_1 As Short		= 20			'ignore
	Dim Const BLE_CMD_EMG_2 As Short		= 21			'ignore
	Dim Const BLE_CMD_EMG_3 As Short		= 22			'ignore
	Dim Const BLE_CMD_EMG_4 As Short		= 23			'ignore
	Dim Const BLE_CMD_EMG_5 As Short		= 24			'ignore
	Dim Const BLE_CMD_EMG_6 As Short		= 25			'ignore
	Dim Const BLE_CMD_EMG_7 As Short		= 26			'ignore
	Dim Const BLE_CMD_EMG_8 As Short		= 27			'ignore
	Dim Const BLE_CMD_EMG_9 As Short		= 28			'ignore
	Dim Const BLE_CMD_EMG_10 As Short		= 29			'ignore
	Dim Const BLE_CMD_EMG_11 As Short		= 30			'ignore
	Dim Const BLE_CMD_EMG_12 As Short		= 31			'ignore
	Dim Const BLE_CMD_EMG_13 As Short		= 32			'ignore
	Dim Const BLE_CMD_EMG_14 As Short		= 33			'ignore
	Dim Const BLE_CMD_EMG_15 As Short		= 34			'ignore
	Dim const BLE_CMD_LOG_LEVEL As Short	= 35			'ignore
	
	Dim Const BLE_CMD_CORE_TYPE As Short 	= 45			'ignore
	Dim Const BLE_CMD_DFU_VN As Short 		= 46			'ignore
	Dim const BLE_CMD_DFU_VN_APP As Short	= 78			'ignore
	Dim Const BLE_CMD_PASS_CHK As Short 	= 48			'ignore
	Dim Const BLE_CMD_POW_STATE As Short	= 56			'ignore
	Dim Const BLE_CMD_POW_LEV As Short 		= 57			'ignore
	Dim Const BLE_CMD_CORE_MODE As Short	= 60			'ignore
	Dim Const BLE_CMD_HW_VN As Short 		= 64			'ignore
	Dim Const BLE_CMD_SW_VN As Short 		= 66			'ignore
	Dim Const BLE_CMD_CORE_SN As Short 		= 68			'ignore
	
	Dim Const COREDATA_FLAG_SHIRT As Short 	= 78			'ignore
	Dim Const COREDATA_SLOT_1 As Short      = COREDATA_FLAG_SHIRT
	Dim Const COREDATA_FLAG_PANTS As Short 	= 79			'ignore
	Dim Const COREDATA_SLOT_2 As Short      = COREDATA_FLAG_PANTS
	
	Dim xui As XUI
	Public coreState As String
	Public manager1 As BleManager2
	Public manager2 As BleManager2
	Public currentStateText As String = "UNKNOWN"
	Public currentState As Int
	Private connected1 As Boolean = False
	Private connected2 As Boolean = False
	Public ConnectedServices1 As List
	Public ConnectedServices2 As List
	Public bleScanList As List
	Public devComStatus As String
	Public nextBodyData1 As Boolean
	Public nextBodyData2 As Boolean
	Public bodyDataLen1 As Int
	Public bodyDataLen2 As Int
	Public foundBattery1 As Boolean
	Public foundCmd1 As Boolean
	Public foundData1 As Boolean
	Public foundStm1 As Boolean
	Public foundAll1 As Boolean
	Public discoverOnce1 As Boolean
	Public foundBattery2 As Boolean
	Public foundCmd2 As Boolean
	Public foundData2 As Boolean
	Public foundStm2 As Boolean
	Public foundAll2 As Boolean
	Public discoverOnce2 As Boolean
	Public devSN As String
	Public devHWV1 As String
	Public devHWV2 As String
	Public AppStateTryCount As Short
	
	Private hwVer1 As String
	Private fwVer1 As String
	
	Public txtSerialNum1 As String 'this was initially an EditText type which provides onChange features
	Private txtMacAddr1 As String 'this was initially an EditText type which provides onChange features
	Private txtMacAddr2 As String 'this was initially an EditText type which provides onChange features
	Public txtSerialNum2 As String 'this was initially an EditText type which provides onChange features
	
	Private hwVer2 As String
	Private fwVer2 As String
	
	Public ActiveDevIdx As Byte = 1
	Public battState1 As String
	Public battState2 As String
	Public hr1 As Int

	Public Const MUSCLE_DATA_COUNT As Int= 16			  ' For reporting sake, both sensors report this many values
	
	Public muscleData1(MUSCLE_DATA_COUNT-1) As Int        ' Array of sensor values for device 1
	Public muscleData2(MUSCLE_DATA_COUNT-1) As Int        ' Array of sensor values for device 2
	Public rts1 As Int
	Public hr2 As Int
	Public rts2 As Int
	Public Writer1 As TextWriter
	Public isWriting1 As Boolean = False
	Public Writer2 As TextWriter
	Public isWriting2 As Boolean = False
	Public isRecording As Boolean = False
	Private devConnType1 As String
	Private devConnType2 As String
	Public br1 As Int
	Public br2 As Int
	Public txtFilePrefix As String
	Private btVer1 As String
	Private btVer2 As String
	Public devData1 As String
	Public devData2 As String
	
	' Sensor sample list pointers that are only valid after calling
	' the subroutine: StartRecordingSensorSampleData
	Private Device1SensorSampleDataList As List = Null
	Private Device2SensorSampleDataList As List = Null
	Private IsRecordingSensorSampleData As Boolean = False
	
	Private HW_VER_PREFIX As String = "HW Ver: "
	Private FW_VER_PREFIX As String = "FW Ver: "
	Private BT_VER_PREFIX As String = "BT Ver: "
	
	'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
	' NPS Calibration additions
	
	Public Const SENSOR_CALIB_COUNT As Int = 27 		  ' The total number of sensors calibration IDs
	Public Const SENSOR_CALIB_ID_TOP_FIRST As Int = 0	  ' the first sensor calibration ID for top garments
	Public Const SENSOR_CALIB_ID_TOP_LAST As Int = 14	  ' The last sensor calibration ID for top garments
	Public Const SENSOR_CALIB_ID_BOTTOM_FIRST As Int = 15 ' the first sensor calibration ID for bottom garments
	Public Const SENSOR_CALIB_ID_BOTTOM_LAST As Int = 26  ' The last sensor calibration ID for Bottom garments
	
	' Always use moving average. you can set the number of samples to be 1 to effectively not use a moving average.
	' This is how many samples to consider when doing the calibration moving average.
	'Private Const CALIB_MOVING_AVG_NUM_SAMPLES As Int = 5	
	Private CalibMovingAvgNumSamples As Int = 1
	
	Private RawMuscleDataListArr1(SENSOR_CALIB_COUNT) As List ' an array of lists for each sensor of dev 1 holding the last
															  ' CALIB_MOVING_AVG_NUM_SAMPLES samples for the sensor

	Private RawMuscleDataListArr2(SENSOR_CALIB_COUNT) As List ' an array of lists for each sensor of dev 2 holding the last
	                                                          ' CALIB_MOVING_AVG_NUM_SAMPLES samples for the sensor

															  
	Private RawMuscleData1(SENSOR_CALIB_COUNT) As Float ' the rms (raw) data from dev 1 if raw data streams enabled
	Private RawMuscleData2(SENSOR_CALIB_COUNT) As Float ' the rms (raw) data from dev 2 if raw data streams enabled
	
	Private RawMuscleDataMax1(SENSOR_CALIB_COUNT) As Float ' the rms (raw) Max values from dev 1 if raw data streams enabled
	Private RawMuscleDataMax2(SENSOR_CALIB_COUNT) As Float ' the rms (raw) Max values from dev 2 if raw data streams enabled

	Private CalibTrackingOn As Boolean = False
	
	Public DEVICE_UPLOAD_MODE_NONE As Int = 0
	Public DEVICE_UPLOAD_MODE_NORMALIZED As Int = 1
	Public DEVICE_UPLOAD_MODE_RAW As Int = 2
	
	Type CalibSensorData(MinVal As Float, MaxVal As Float)
	Type CalibSensorFullData(DevNum As Int, CalibSensorId As Int, MinVal As Float, MaxVal As Float)
	Type CalibFlagData(DevNum As Int, SlotNum As Int, FlagVal As Int)
	
	' Call back objects for device 1 and device 2
	Private CallBackObj1 As Object
	Private CallBackObj2 As Object
	
	' NPS Calibration end of additions
	'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
	
	Private InitDone As Boolean = False

End Sub


' Call once prior to using anything in this module
Public Sub CoreInterfaceInit(ForceReInit As Boolean)
	If (InitDone And Not(ForceReInit)) Then
		' init has been done and the force reinit isn't set.
		Return 
	End If
	
	' Do the initialization for devices
	DeviceInit
	
	' remember that we've initialized already.
	InitDone = True
End Sub

' Initializes everything related to both devices.  This should be called once
' prior to using anything device related in this modulee
Private Sub DeviceInit
	
	' Clear the call back object it will need to be set after connected.
	CallBackObj1 = Null
	CallBackObj2 = Null
	
	hr1 = 0 'Initialize values for device data such as connection state, hr, br, and emg data
	hr2 = 0
	rts1 = 0
	rts2 = 0
	br1 = 0
	br2 = 0
	For i = 0 To muscleData1.Length - 1
		muscleData1(i) = 0
	Next
	For i = 0 To muscleData2.Length -1
		muscleData2(i) = 0
	Next
	
	CalibClearRawMuscleData(1)
	CalibClearRawMuscleData(2)
	CalibTrackingOn = False
	
	devConnType1 = ""
	devConnType2 = ""
	bleScanList.initialize 	'Initialize the list used to store Cores found when pairing
	manager1.Initialize("manager1") 'Initialize each core manager
	manager2.Initialize("manager2")
	IsRecordingSensorSampleData = False
	StateChanged
End Sub


' Clear all the raw muscle data that is being stored.
Private Sub CalibClearRawMuscleData(DevNum As Int) As Boolean
	
	If (DevNum == 1) Then
		For Index = 0 To RawMuscleData1.Length - 1
			RawMuscleData1(Index) = 0
		Next
		For Index = 0 To RawMuscleDataMax1.Length - 1
			RawMuscleDataMax1(Index) = 0
		Next
		For Index = 0 To RawMuscleDataListArr1.Length - 1
			If (Not(RawMuscleDataListArr1(Index).IsInitialized)) Then
				RawMuscleDataListArr1(Index).Initialize
			End If
			RawMuscleDataListArr1(Index).Clear
		Next
	Else If (DevNum == 2) Then
		For Index = 0 To RawMuscleData2.Length - 1
			RawMuscleData2(Index) = 0
		Next
		For Index = 0 To RawMuscleDataMax2.Length - 1
			RawMuscleDataMax2(Index) = 0
		Next
		For Index = 0 To RawMuscleDataListArr2.Length - 1
			If (Not(RawMuscleDataListArr2(Index).IsInitialized)) Then
				RawMuscleDataListArr2(Index).Initialize
			End If
			RawMuscleDataListArr2(Index).Clear
		Next
	Else
		Return False
	End If
	
	Return True
End Sub

' Get the battery level for device 1 as an integer percentage
' If unable to get the battery level then return -1, otherwise return an
' int between 0 and 100 inclusive
Public Sub GetBatLevelPercentDev1 As Int
	' we expect battState1 to look like "4%" or "100%"
	If ((battState1.Length <= 2) Or (Not(battState1.EndsWith("%")))) Then
		' battState1 is not in expected format, return -1
		Return -1
	End If
	
	Dim RetVal As Int = -1
	Try
		RetVal = battState1.SubString2(0, battState1.Length-1).Trim
	Catch
		LogBleError("Dev1 invalid battery state. Could not get the battery level.")
	End Try
	
	Return RetVal
End Sub

Public Sub GetBatLevelPercentDev2 As Int
	' we expect battState2 to look like "4%" or "100%"
	If ((battState2.Length <= 2) Or (Not(battState2.EndsWith("%")))) Then
		' battState2 is not in expected format, return -1
		Return -1
	End If
	
	Dim RetVal As Int = -1
	Try
		RetVal = battState2.SubString2(0, battState2.Length-1).Trim
	Catch
		LogBleError("Dev2 invalid battery state. Could not get the battery level.")
	End Try
	
	Return RetVal
End Sub


Public Sub GetHwVerDev1 As String
	Return hwVer1.Replace(HW_VER_PREFIX, "")
End Sub

Public Sub GetHwVerDev2 As String
	Return hwVer2.Replace(HW_VER_PREFIX, "")
End Sub

Public Sub GetFwVerDev1 As String
	Return fwVer1.Replace(FW_VER_PREFIX, "")
End Sub

Public Sub GetFwVerDev2 As String
	Return fwVer2.Replace(FW_VER_PREFIX, "")
End Sub

Public Sub GetBtVerDev1 As String
	Return btVer1.Replace(BT_VER_PREFIX, "")
End Sub

Public Sub GetBtVerDev2 As String
	Return btVer2.Replace(BT_VER_PREFIX, "")
End Sub

Private Sub LogBleVerbose(Msg As String) 'ignore
	ImpLog.LogCatVerbose(Msg, ImpLog.LOG_CAT_BLE_CORE)
End Sub

Private Sub LogBleInfo(Msg As String)
	ImpLog.LogCatInfo(Msg, ImpLog.LOG_CAT_BLE_CORE)
End Sub

Private Sub LogBleError(Msg As String)
	ImpLog.LogCatError(Msg, ImpLog.LOG_CAT_BLE_CORE)
End Sub

Private Sub LogBleWarn(Msg As String)
	ImpLog.LogCatWarn(Msg, ImpLog.LOG_CAT_BLE_CORE)
End Sub

Public Sub IsDevPants(DevNum As Int) As Boolean
	If (DevNum == 1) Then
		Return IsDev1Pants
	Else If (DevNum == 2) Then
		Return IsDev2Pants
	End If
	
	Return False
End Sub

Public Sub IsDevShirt(DevNum As Int) As Boolean
	If (DevNum == 1) Then
		Return IsDev1Shirt
	Else If (DevNum == 2) Then
		Return IsDev2Shirt
	End If
	
	Return False
End Sub


Public Sub IsDev1Pants As Boolean
	Return (devConnType1 == "Pants")
End Sub

Public Sub IsDev2Pants As Boolean
	Return (devConnType2 == "Pants")
End Sub

Public Sub IsDev1Shirt As Boolean
	Return (devConnType1 == "Shirt")
End Sub

Public Sub IsDev2Shirt As Boolean
	Return (devConnType2 == "Shirt")
End Sub


Public Sub IsDev1Charging As Boolean
	Return (devConnType1 == "Charging")
End Sub

Public Sub IsDev2Charging As Boolean
	Return (devConnType2 == "Charging")
End Sub

Public Sub IsDev1Connected As Boolean
	Return connected1
End Sub

Public Sub IsDev2Connected As Boolean
	Return connected2
End Sub

' Determines if a device is connected
' DevNum is the device to check (1 or 2)
' Returns true if its connected or false if its not
Public Sub IsDevConnected(DevNum As Int) As Boolean
	If (DevNum == 1) Then
		Return IsDev1Connected
	Else If (DevNum == 2) Then 
		Return IsDev2Connected
	Else 
		LogBleError("CI_CoreInterface - IsDevConnected bad device number: " & DevNum)
		Return False
	End If
End Sub


' If dev 1 is connected then return the mac addr
' if not connected then return empty string
Public Sub GetMacAddr1 As String
	Return txtMacAddr1
End Sub

' If dev 2 is connected then return the mac addr
' if not connected then return empty string
Public Sub GetMacAddr2 As String
	Return txtMacAddr2
End Sub


' Get the type of connection for dev 1 its either
' "Pants" or "Shirt", or "Charging" or something else
' Caller should not compare values with hard coded strings as values may change from "Shirt" to "Top" etc.
' Instead use the IsDev1Shirt or IsDev1Pants etc subs
Public Sub GetDevConnType1 As String
	Return devConnType1
End Sub

' Get the type of connection for dev 2 its either
' "Pants" or "Shirt", or "Charging" or something else
' Caller should not compare values with hard coded strings as values may change from "Shirt" to "Top" etc.
' Instead use the IsDev2Shirt or IsDev2Pants etc subs
Public Sub GetDevConnType2 As String
	Return devConnType2
End Sub


Private Sub GetDataInt(inData() As Byte) As Int 'ignore
	Dim out As Int
	Dim bc As ByteConverter
	Dim cType(4) As Byte
	
	cType(0) = inData(3)
	cType(1) = inData(2)
	cType(2) = inData(1)
	cType(3) = inData(0)
	out = bc.IntsFromBytes(cType)(0)
	
	Return out
	
End Sub

Private Sub GetDataShort(inData() As Byte) As Short 'ignore
	Dim out As Int
	Dim bc As ByteConverter
	Dim cType(2) As Byte
	
	cType(0) = inData(1)
	cType(1) = inData(0)
	out = bc.ShortsFromBytes(cType)(0)
	
	Return out
	
End Sub

Private Sub GetDataByte(inData() As Byte) As Short
	Dim out As Short
	
	out = Bit.And(0xFF, inData(0))
	
	Return out
End Sub

Private Sub GeneratePassword(inData() As Byte) As Byte()
	
	Dim out(8) As Byte
	Dim str As String = "CoreImpact"
	Dim strArr() As Byte = str.GetBytes("UTF8")
	Dim b1 As Byte
	
	For i = 0 To 7
		b1 = Bit.Xor(inData(i+2), strArr(i))
		out(i) = Bit.Xor(b1, inData(i Mod 2))
	Next
	
	Return out
End Sub

Private Sub CmdDataRead(Cmd As Short, valLen As Byte) As Byte()
	Dim out(6) As Byte
	Dim bc As ByteConverter
	Dim sArr(1) As Short = Array As Short(Cmd)
	Dim cmdBytes() As Byte = bc.ShortsToBytes(sArr)
	

	out(0) = 0xB0			' Read
	out(1) = cmdBytes(1)	' CMD Low Byte
	out(2) = cmdBytes(0)	' Cmd High Byte
	out(3) = 0x01
	out(4) = valLen
	out(5) = CI_CRC8.CRC8_Calc(out, 5)	' CRC8
	
	Return out
End Sub

Private Sub CmdDataWrite(Cmd As Short) As Byte() 'ignore
	Dim out(5) As Byte
	Dim bc As ByteConverter
	Dim sArr(1) As Short = Array As Short(Cmd)
	Dim cmdBytes() As Byte = bc.ShortsToBytes(sArr)
	

	out(0) = 0xA0			' Write
	out(1) = cmdBytes(1)	' CMD Low Byte
	out(2) = cmdBytes(0)	' Cmd High Byte
	out(3) = 0x00			' No Params
	out(4) = CI_CRC8.CRC8_Calc(out, 4)	' CRC8
	
	' NPS added return
	Return out
End Sub

Private Sub CmdDataWriteParam(Cmd As Short, Param() As Byte) As Byte()
	Dim out(5 + Param.Length) As Byte
	Dim bc As ByteConverter
	Dim sArr(1) As Short = Array As Short(Cmd)
	Dim cmdBytes() As Byte = bc.ShortsToBytes(sArr)
	
	out(0) = 0xA0			' Write
	out(1) = cmdBytes(1)	' CMD Low Byte
	out(2) = cmdBytes(0)	' Cmd High Byte
	out(3) = Param.Length
	For i = 0 To Param.Length - 1
		out(i + 4) = Param(i)
	Next
	out(Param.Length + 4) = CI_CRC8.CRC8_Calc(out, (5 + Param.Length) - 1)	' CRC8
	
	Return out
End Sub

Private Sub StmData(Cmd As Short, val As Byte, mode As Byte) As Byte()
	Dim out(7) As Byte
	Dim bc As ByteConverter
	Dim sArr(1) As Short = Array As Short(Cmd)
	Dim cmdBytes() As Byte = bc.ShortsToBytes(sArr)
	
	If mode = 0 Then		' Read
		out(0) = 0xFC
		out(1) = 0xFD
	Else If mode = 1 Then	' Write
		out(0) = 0XFA
		out(1) = 0xFB
	End If
	out(2) = cmdBytes(1)	' CMD Low Byte
	out(3) = cmdBytes(0)	' Cmd High Byte
	out(4) = 0x01
	out(5) = val
	out(6) = CI_CRC8.CRC8_Calc(out, 6)	' CRC8
	
	Return out
End Sub


Private Sub stmProcess(inData() As Byte, devNum As Byte)
	'Dim cmd As Short = 0
	'Dim bc As ByteConverter
	Dim rw1, rw2 As Short
	
	rw1 = Bit.And(0xFF, inData(0))
	rw2 = Bit.And(0xFF, inData(1))
	If rw1 = 0xFC And rw2 = 0xFD Then
		If inData(2) = STM_CMD_DFU_STATE Then
			If inData.Length = 7 Then
				If inData(5) = DFUSTA_APP Then
					LogBleVerbose("Device Already in DFUSTA_APP")
					'CallSubDelayed2(B4XPages.MainPage, "GetDevInfo", devNum)
					GetDevInfo(devNum)
				Else
					LogBleInfo("Setting BOOT2APP")
					'CallSubDelayed2(B4XPages.MainPage, "SetDfuAppState", devNum)
					SetDfuAppState(devNum)
				End If
			End If
		Else
			LogBleInfo("Setting BOOT2APP")
			'CallSubDelayed2(B4XPages.MainPage, "SetDfuAppState", devNum)
			SetDfuAppState(devNum)
		End If
	End If
End Sub

Private Sub cmdProcess(inData() As Byte, devNum As Byte)
	Dim cmd As Short = 0
	Dim bc As ByteConverter
	Dim rw As Short
	
	rw = Bit.And(0xFF, inData(0))
	If rw = 0xB0 Then ' Read Command
		If inData.Length > 4 Then
			Dim payloadLen As Short = Bit.And(0xFF, inData(3))
			If payloadLen = 0xFF Then
				LogBleError("Error Cmd Recv")
			Else
				Dim cmdB(2) As Byte
				cmdB(0) = inData(2)
				cmdB(1) = inData(1)
				cmd = bc.ShortsFromBytes(cmdB)(0)
				'LogColor("Verbose (cmd=" & cmd & "): " & bc.HexFromBytes(inData), Colors.Red)
				LogBleVerbose("Cmd: " & cmd)
				If cmd = BLE_CMD_TIME Then
					If payloadLen = 8 Then
						Dim epoch As Int
						Dim ms As Int 'ignore
						Dim epochB(4) As Byte
						Dim msB(4) As Byte
						epochB(0) = inData(7)
						epochB(1) = inData(6)
						epochB(2) = inData(5)
						epochB(3) = inData(4)
						epoch = bc.IntsFromBytes(epochB)(0)
						msB(0) = inData(11)
						msB(1) = inData(10)
						msB(2) = inData(9)
						msB(3) = inData(8)
						ms = bc.IntsFromBytes(msB)(0)
						LogBleInfo("Cmd Process epoch: " & epoch)
					End If
				Else If cmd = BLE_CMD_SW_VN Then   
					If payloadLen = 2 Then
						Dim txt As String
						Dim major As Short = Bit.And(0xFF, inData(5))
						Dim minTmp As Short = Bit.And(0xFF, inData(4))
						Dim minor As Short = Bit.ShiftRight(minTmp, 4)
						Dim build As Short = Bit.And(15, minTmp)
						txt = FW_VER_PREFIX & major & "." & minor & build
						'CallSubDelayed3(B4XPages.MainPage, "UpdateFWVer", txt, devNum)
						UpdateFWVer(txt, devNum)
					End If
				Else If cmd = BLE_CMD_HW_VN Then
					If payloadLen = 2 Then
						Dim txt As String
						Dim major As Short = Bit.And(0xFF, inData(5))
						Dim minor As Short = Bit.And(0xFF, inData(4))
						txt = HW_VER_PREFIX & major & "." & minor
						If devNum = 1 Then
							devHWV1 = major & "." & minor
						else if devNum = 2 Then
							devHWV2 = major & "." & minor
						End If
					End If
				Else If cmd = BLE_CMD_CORE_SN Then
					If payloadLen = 10 Then
						Dim snB(10) As Byte
						For i = 0 To 9
							snB(i) = inData(i + 4)
						Next
						devSN = bc.StringFromBytes(snB, "UTF8")
						LogBleInfo("Serial #: " & devSN)
						UpdateSerial(devSN, devNum)
						Dim majorStr As String = devSN.SubString2(0,1)
						Dim minorStr As String = devSN.SubString2(1,4)
						Dim minor As Short = minorStr
						Dim txt As String = HW_VER_PREFIX & majorStr & "." & minor
						'CallSubDelayed3(B4XPages.MainPage, "UpdateHWVer", txt, devNum)
						'CallSubDelayed2(B4XPages.MainPage, "DoPasswordCheck", devNum)
						UpdateHWVer(txt, devNum)
						DoPasswordCheck(devNum)
					End If
					
				'''''''''''''''''''''''''''''''''''''''''''''''''''''
				' NPS Calibration, added these commands
				Else If cmd = BLE_CMD_UPLOAD_DATA Then
					' Command with response from reading the current upload data mode (raw/normalized)
					Dim startFlag As Int = -1
					Dim mask As Int = 0
					If payloadLen > 0 Then startFlag = Bit.And(0xFF, inData(4))
					If payloadLen > 1 Then mask = Bit.And(0xFF, inData(5))
					Dim sb As StringBuilder : sb.Initialize
					sb.Append("UploadData dev=").Append(devNum).Append(": len=").Append(payloadLen).Append(", bytes=[")
					For i = 0 To payloadLen - 1
						If i > 0 Then sb.Append(" ")
						sb.Append(NumberFormat(Bit.And(0xFF, inData(4 + i)), 0, 0))
					Next
					sb.Append("]")
					If startFlag <> -1 Then sb.Append(", start=").Append(startFlag)
					sb.Append(", mask=0x").Append(Bit.ToHexString(mask))
					Dim IsNormalizedMode As Boolean = Bit.And(mask, 0x01) <> 0
					Dim IsRawMode As Boolean = Bit.And(mask, 0x02) <> 0
					sb.Append(", IsNormalizedMode = ").Append(IsNormalizedMode)
					sb.Append(", raw = ").Append(IsRawMode)
					Dim msg As String = sb.ToString
					LogBleInfo("CI_CoreInterface - " & msg)
					'LogColor(msg, Colors.Blue)
					'CallSubDelayed3(B4XPages.MainPage, "OnUploadDataConfigResponse", devNum, msg)
					Dim UploadMode As Int = DEVICE_UPLOAD_MODE_NONE
					If (IsNormalizedMode) Then
						UploadMode = DEVICE_UPLOAD_MODE_NORMALIZED
					Else If (IsRawMode) Then
						UploadMode = DEVICE_UPLOAD_MODE_RAW
					End If
					If ((CallBackObj1 <> Null) And (devNum == 1)) Then
						CallSubDelayed3(CallBackObj1, "CI_UploadModeReceived", devNum, UploadMode)
					Else If ((CallBackObj2 <> Null) And (devNum == 2)) Then
						CallSubDelayed3(CallBackObj2, "CI_UploadModeReceived", devNum, UploadMode)
					Else
						' no callback setup
						LogBleWarn("No callback object set for BLE_CMD_UPLOAD_DATA")
					End If
				
				
				'Else If (cmd == COREDATA_FLAG_SHIRT) Or (cmd == COREDATA_FLAG_PANTS) Then
				Else If (cmd == COREDATA_SLOT_1) Or (cmd == COREDATA_SLOT_2) Then
					' Garment calibration flag: 4-byte payload (little-endian int, typically 0 or 1)
					Log("Calibration flag resp (cmd=" & cmd & "): " & bc.HexFromBytes(inData))
					Dim flagVal As Int = -1
					If payloadLen >= 4 Then
						Dim b0 As Int = Bit.And(0xFF, inData(4))
						Dim b1 As Int = Bit.And(0xFF, inData(5))
						Dim b2 As Int = Bit.And(0xFF, inData(6))
						Dim b3 As Int = Bit.And(0xFF, inData(7))
						flagVal = Bit.Or(Bit.Or(Bit.Or(b0, Bit.ShiftLeft(b1, 8)), Bit.ShiftLeft(b2, 16)), Bit.ShiftLeft(b3, 24))
						
					Else If payloadLen >= 1 Then
						flagVal = Bit.And(0xFF, inData(4))
					End If
					If flagVal <> -1 Then
						Dim Slot As Int = IIf(cmd == COREDATA_SLOT_1, 1, 2)
						LogBleInfo("Calibration flag read, devNum = " & devNum & " SlotNum: " & Slot & " Value: " & flagVal)
						If ((devNum == 1) And (CallBackObj1 <> Null)) Then
							Dim Data As CalibFlagData
							Data.Initialize
							Data.FlagVal = flagVal
							Data.DevNum = devNum
							Data.SlotNum = Slot
							CallSubDelayed2(CallBackObj1, "CI_CalibFlagValueReceived", Data)
							
						Else If ((devNum == 2) And (CallBackObj2 <> Null)) Then
							Dim Data As CalibFlagData
							Data.Initialize
							Data.FlagVal = flagVal
							Data.DevNum = devNum
							Data.SlotNum = Slot
							CallSubDelayed2(CallBackObj2, "CI_CalibFlagValueReceived", Data)

						End If
					End If
				Else If cmd >= 80 And cmd < 80 + (SENSOR_CALIB_COUNT * 8) And (((cmd - 80) Mod 8) = 0) Then
					' Muscle calibration read: 8-byte payload [max LE][min LE]
					'Log("Raw muscle calib resp (cmd=" & cmd & "): " & bc.HexFromBytes(inData))
					If payloadLen = 8 Then
						Dim maxB(4) As Byte, minB(4) As Byte
						' Convert from Little Endian to Big Endian for Float parsing
						maxB(0) = inData(7)
						maxB(1) = inData(6)
						maxB(2) = inData(5)
						maxB(3) = inData(4)
						minB(0) = inData(11)
						minB(1) = inData(10)
						minB(2) = inData(9)
						minB(3) = inData(8)
						Dim maxF As Float = bc.FloatsFromBytes(maxB)(0)
						Dim minF As Float = bc.FloatsFromBytes(minB)(0)
						
						' NPS Calibration translate from one based to zero based sensor index
						'Dim muscleIdx As Int = ((cmd - 80) / 8) + 1
						Dim SensorCalibId As Int = ((cmd - 80) / 8)
						
						'Log("Calibration: Dev: " & devNum & "    SensorCalibId " & NumberFormat(SensorCalibId, 2, 0) & "    (" & NumberFormat(minF, 1, 2) & ", " & NumberFormat(maxF, 1, 2) & ")")
						LogBleInfo("Calibration: Dev: " & devNum & "    SensorId " & NumberFormat(SensorCalibId, 2, 0) & "    (" & NumberFormat(minF, 1, 2) & " - " & NumberFormat(maxF, 1, 2) & ")")
						
						Dim CalibData As CalibSensorData
						CalibData.Initialize
						CalibData.MinVal = minF
						CalibData.MaxVal = maxF

						If ((CallBackObj1 <> Null) And (devNum == 1)) Then
							Dim FullData As CalibSensorFullData
							FullData.Initialize
							FullData.DevNum = devNum
							FullData.CalibSensorId = SensorCalibId
							FullData.MinVal = minF
							FullData.MaxVal = maxF
							CallSubDelayed2(CallBackObj1, "CI_CalibDataReceived", FullData)
						End If
						If ((CallBackObj2 <> Null) And (devNum == 2)) Then
							Dim FullData As CalibSensorFullData
							FullData.Initialize
							FullData.DevNum = devNum
							FullData.CalibSensorId = SensorCalibId
							FullData.MinVal = minF
							FullData.MaxVal = maxF
							CallSubDelayed2(CallBackObj2, "CI_CalibDataReceived", FullData)
						End If

					End If
				End If
				' NPS Calibration, End of added commands
				'''''''''''''''''''''''''''''''''''''''''''''''''''''
				
			End If
		End If
	Else If rw = 0xA0 Then ' Write Command
		If inData.Length > 4 Then
			Dim payloadLen As Short = Bit.And(0xFF, inData(3))
			If payloadLen = 0xFF Then
				LogBleError("Error Cmd Recv")
			Else
				Dim cmdB(2) As Byte
				cmdB(0) = inData(2)
				cmdB(1) = inData(1)
				cmd = bc.ShortsFromBytes(cmdB)(0)
				LogBleVerbose("Cmd: " & cmd)
				If cmd = BLE_CMD_PASS_CHK Then
					LogBleVerbose("CMD SN Validate Check")
					Dim state As String = inData(4)
					LogBleInfo("State: " & state)
					If state = 0 Then
						'CallSubDelayed2(B4XPages.MainPage, "SetDeviceTime", devNum)
						SetDeviceTime(devNum)
					End If
				Else If cmd = BLE_CMD_TIME Then
					LogBleInfo("Time Set")
					If inData(4) = 0 Then
						'CallSubDelayed2(B4XPages.MainPage, "GetDeviceTime", devNum)
						GetDeviceTime(devNum)
					End If
					'CallSubDelayed(B4XPages.MainPage, "EnableDataStreams")
				End If
			End If
		End If
	End If
End Sub


Private Sub dataProcess(inData() As Byte, devNum As Byte)
	Dim bc As ByteConverter
	Dim rw As Short
	Dim isBodyData As Boolean

	rw = Bit.And(0xFF, inData(0))
	Dim payloadLen As Short = inData.Length
	
	If ((devNum = 1) And (nextBodyData1 = True)) Then
		isBodyData = True
	Else If ((devNum = 2) And (nextBodyData2 = True)) Then
		isBodyData = True
	End If
	
	If isBodyData And rw <> 0xD0 Then
		If devNum = 1 Then
			nextBodyData1 = False
		Else If devNum = 2 Then
			nextBodyData2 = False
		End If
		'LogBleInfo("Body Data Frame Data")
		Dim rtB(4) As Byte
		rtB(0) = 0
		rtB(1) = 0
		rtB(2) = inData(2)
		rtB(3) = inData(1)
		Dim rt As Int = bc.IntsFromBytes(rtB)(0)
		'LogBleInfo(rt)
		UpdateDevRTS(rt, devNum)
		rw = Bit.And(0xFF, inData(0))
		
		'LogColor("rw = " & rw, Colors.RGB(80, 80, 190))
		
		If rw = 1 Then
			LogBleInfo("ECG Monitor")
			
		Else If rw = 2 Then
			LogBleInfo("Heart Rate")
			LogBleInfo(inData(3))
			UpdateDevHr(inData(3), devNum)
		Else If rw = 3 Then
			LogBleInfo("RR Intervals")
		Else If rw = 4 Then
			LogBleInfo("HRV Ratio")
		Else If rw = 5 Then
			LogBleInfo("Breathing Rate")
			UpdateDevBr(inData(3), devNum)
		Else If rw = 6 Then
			LogBleInfo("Breathing Strength")
		Else If rw = 7 Then
			'LogBleInfo("Muscle Monitor Upper")
			Dim data(15) As Byte
'			Dim str As String
			For i = 0 To 14
				'str = str & "  " & inData(i + 3)
				data(i) = inData(i + 3)
			Next
			UpdateDevDataValues(data, devNum)
'			LogBleInfo(str)
		Else If rw = 8 Then
			'LogBleInfo("Muscle Monitor Lower")
			Dim data(12) As Byte
'			Dim str As String
			For i = 0 To 11
				'str = str & "  " & inData(i + 3)
				data(i) = inData(i + 3)
			Next
			UpdateDevDataValues(data, devNum)
		Else If rw = 9 Then
			LogBleInfo("Muscle Imbalance Upper")
		Else If rw = 10 Then
			LogBleInfo("Muscle Imbalance Lower")
		Else If rw = 11 Then
			LogBleInfo("Step Counter")
		Else If rw = 12 Then
			LogBleInfo("Calories")
		Else If rw = 13 Then
			LogBleInfo("State")
		Else If rw = 14 Then
			LogBleInfo("GPS")
		Else If rw = 15 Then
			LogBleInfo("Speed")
		Else If rw = 16 Then
			LogBleInfo("Altitude")

		Else If (rw == 17) Then
			'LogColor("rw = " & rw & " MuscleCalibUpper", Colors.RGB(190, 80, 80))
			CalibUpdateDevDataValues(devNum, inData)

		Else If (rw == 18) Then
			'LogColor("rw = " & rw & " MuscleCalibLower", Colors.RGB(80, 80, 190))
			CalibUpdateDevDataValues(devNum, inData)
	
		End If
	Else
		If rw = 0xD0 Then ' Data Packet
			rw = Bit.And(0xFF, inData(1))
			If rw = 0xEF Then ' Timestamp Frame
				If payloadLen = 7 Then
					Dim epoch As Int
					Dim epochB(4) As Byte
					epochB(0) = inData(5)
					epochB(1) = inData(4)
					epochB(2) = inData(3)
					epochB(3) = inData(2)
					epoch = bc.IntsFromBytes(epochB)(0)
					LogBleInfo("Timestamp: " & epoch)
					'LogBleInfo(epoch)
					sendTsFrameResp(devNum)
				Else
					LogBleWarn("Timestamp Frame Error")
				End If
			Else If rw = 0xEE Then ' State Frame
				If payloadLen = 20 Then
					Dim stNum As Short = Bit.And(0xFF, inData(2))
					Dim state As Short = Bit.And(0xFF, inData(3))
					Dim exp(15) As Byte
					For i = 0 To 14
						exp(i) = inData(i + 4)
					Next
					Dim str As String = bc.StringFromBytes(exp, "UTF8")
					LogBleInfo("State Num: " & stNum)
					LogBleInfo("State: " & state)
					LogBleInfo("SN Code: " & str)
					If stNum = 1 Then
						If state = 0 Then
							UpdateState("Charging", devNum)
						Else If state = 1 Then
							UpdateState("Shirt", devNum)
						Else If state = 16 Then
							UpdateState("Pants", devNum)
						Else
							UpdateState("Other", devNum)
						End If
					Else If stNum = 2 Then
						UpdateState("Battery Low", devNum)
					End If
					sendStateFrameResp(devNum)
				Else
					LogBleWarn("State Frame Error")
				End If
			Else If rw = 0xDF Then ' Body Data Frame
				'LogBleInfo("Body Data Frame Header")
				Dim bl(4) As Byte
				bl(0) = inData(5)
				bl(1) = inData(4)
				bl(2) = inData(3)
				bl(3) = inData(2)
				If devNum = 1 Then
					bodyDataLen1 = bc.IntsFromBytes(bl)(0)
					nextBodyData1 = True
				Else If devNum = 2 Then
					bodyDataLen2 = bc.IntsFromBytes(bl)(0)
					nextBodyData2 = True
				End If
			End If
		End If
	End If
	
End Sub

Private Sub StateChanged
	coreState = currentStateText
End Sub

Private Sub UpdateHWVer(txt As String, devNum As Int)
	If devNum = 1 Then
		hwVer1 = txt
	Else If devNum = 2 Then
		hwVer2 = txt
	End If
End Sub

Private Sub UpdateFWVer(txt As String, devNum As Int)
	If devNum = 1 Then
		fwVer1 = txt
	Else If devNum = 2 Then
		fwVer2 = txt
	End If
End Sub

'Private Sub UpdateStatusLabel(txt As String) 
'	devComStatus = txt
'End Sub

Private Sub UpdateState(txt As String, devNum As Int)
	If devNum = 1 Then
		devConnType1 = txt
	Else If devNum = 2 Then
		devConnType2 = txt
	End If
End Sub

Private Sub UpdateSerial(txt As String, devNum As Int)
	If devNum = 1 Then
		txtSerialNum1 = txt
	Else If devNum = 2 Then
		txtSerialNum2 = txt
	End If
End Sub

Private Sub UpdateBatteryState(txt As String, devNum As Int)
	If devNum = 1 Then
		battState1 = txt
	Else If devNum = 2 Then
		battState2 = txt
	End If
End Sub

Private Sub UpdateDevDataValues(data() As Byte, devNum As Int)
	Dim cnv As Short
	If  devNum = 1 Then
		For i = 0 To data.Length - 1
			cnv = Bit.And(0xFF, data(i))
			muscleData1(i) = cnv
		Next
		
'		LogColor("CI_CoreInterface.UpdateDevDataValues Index 10: " & muscleData1(10), Colors.Red)
'		LogColor("CI_CoreInterface.UpdateDevDataValues Index 7: " & muscleData1(7), Colors.Red)
'		Log("-")
		
	Else If devNum = 2 Then
		For i = 0 To data.Length - 1
			cnv = Bit.And(0xFF, data(i))
			muscleData2(i) = cnv
		Next
	End If
	If isRecording Then
		Dim cTs As Long = DateTime.Now
		Dim tsStr As String = cTs
		If isWriting1 And devNum = 1 Then
			Writer1.Write(tsStr & "," & rts1 & "," & hr1 & "," & br1 & ",")
			For i = 0 To 13
				Writer1.Write(muscleData1(i) & ",")
			Next
			Writer1.WriteLine(muscleData1(14))
		End If
		If isWriting2 And devNum = 2 Then
			Writer2.Write(tsStr & "," & rts2 & "," & hr2 & "," & br2 & ",")
			For i = 0 To 13
				Writer2.Write(muscleData2(i) & ",")
			Next
			Writer2.WriteLine(muscleData2(14))
		End If
	End If
	
	If (IsRecordingSensorSampleData) Then
		Dim SampleTickTimeStamp As Long = DateTime.Now
		If (devNum == 1) Then
			' Device 1
			
			' create a sensor sample data struct for the sample
			Dim SenSampData As SensorSampleData = SessionHelper.SensorSampleDataCreateAndInitialize
			SenSampData.SampleDateTimeTick = SampleTickTimeStamp
			SenSampData.HeartRate = hr1
			SenSampData.RespitoryRate = br1
			Dim SensorIndex As Int
			For SensorIndex = 0 To muscleData1.Length - 1
				SenSampData.SensorValList.Add(muscleData1(SensorIndex))
			Next
			
			' NPS Adding an empty sensor value to match the assumption of 16 sensors per Core
			' NPS TODO: change the SessionHelper.SESSION_BOTTOM_NUM_SENSORS and SESSION_TOP_NUM_SENSORS 
			'           to match muscleData1.Length and muscleData2.Length so we can remove the extra value here
			SenSampData.SensorValList.Add(0)
			Device1SensorSampleDataList.Add(SenSampData)
			
		Else If (devNum == 2) Then
			' Device 2
			
			' create a sensor sample data struct for the sample
			Dim SenSampData As SensorSampleData = SessionHelper.SensorSampleDataCreateAndInitialize
			SenSampData.SampleDateTimeTick = SampleTickTimeStamp
			SenSampData.HeartRate = hr2
			SenSampData.RespitoryRate = br2
			Dim SensorIndex As Int
			For SensorIndex = 0 To muscleData2.Length - 1
				SenSampData.SensorValList.Add(muscleData2(SensorIndex))
			Next
			' NPS Adding an empty sensor value to match the assumption of 16 sensors per Core in the
			'     SessionHelper.SESSION_BOTTOM_NUM_SENSORS and SessionHelper.SESSION_TOP_NUM_SENSORS consts
			' NPS TODO: change the SessionHelper.SESSION_BOTTOM_NUM_SENSORS and SESSION_TOP_NUM_SENSORS
			'           to match muscleData1.Length and muscleData2.Length so we can remove the extra value here
			SenSampData.SensorValList.Add(0)
			Device2SensorSampleDataList.Add(SenSampData)
		Else
			' should not get here, we only have 2 devices
			LogBleError("CI_CoreInterface, UpdateDevDataValues: Invalid device number encountered " & devNum)
		End If
	End If
End Sub

Private Sub UpdateDevHr(hr As Byte, devNum As Int)
	Dim cnv As Short
	
	cnv = Bit.And(0xFF, hr)
	If devNum = 1 Then
		hr1 = cnv
	Else If devNum = 2 Then
		hr2 = cnv
	End If
End Sub

Private Sub UpdateDevBr(hr As Byte, devNum As Int)
	Dim cnv As Short
	
	cnv = Bit.And(0xFF, hr)
	If devNum = 1 Then
		br1 = cnv
	Else If devNum = 2 Then
		br2 = cnv
	End If
End Sub


Private Sub UpdateDevRTS(ts As Int, devNum As Int)
	If devNum = 1 Then
		rts1 = ts
	Else If devNum = 2 Then
		rts2 = ts
	End If
End Sub

Public Sub Disconnect1
	manager1.Disconnect
End Sub

Public Sub Disconnect2
	manager2.Disconnect
End Sub


Public Sub StopAllScanning(AlsoDisconnect As Boolean)
	manager1.StopScan
	manager2.StopScan
	If (AlsoDisconnect) Then
		manager1.Disconnect
		manager2.Disconnect
	End If
End Sub

Public Sub StartScanning
	manager1.StopScan
	manager2.StopScan
	StartScan
End Sub

Private Sub ResetState
	nextBodyData1 = False
	nextBodyData2 = False
	devSN = ""
	AppStateTryCount = 0
End Sub

Private Sub ClearDevInfo1
	txtMacAddr1 = ""
	txtSerialNum1 = ""
	hwVer1 = ""
	fwVer1 = ""
	btVer1 = ""
End Sub

Private Sub ClearDevInfo2
	txtMacAddr2 = ""
	txtSerialNum2 = ""
	hwVer2 = ""
	fwVer2 = ""
	btVer2 = ""
End Sub

Public Sub Manager1_StateChanged (State As Int)
	Select State
		Case manager1.STATE_POWERED_OFF
			currentStateText = "POWERED OFF"
		Case manager1.STATE_POWERED_ON
			currentStateText = "POWERED ON"
		Case manager1.STATE_UNSUPPORTED
			currentStateText = "UNSUPPORTED"
	End Select
	currentState = State
	StateChanged
End Sub

Public Sub Manager2_StateChanged (State As Int)
	Select State
		Case manager2.STATE_POWERED_OFF
			currentStateText = "POWERED OFF"
		Case manager2.STATE_POWERED_ON
			currentStateText = "POWERED ON"
		Case manager2.STATE_UNSUPPORTED
			currentStateText = "UNSUPPORTED"
	End Select
	currentState = State
	StateChanged
End Sub

Public Sub Manager1_DeviceFound (Name As String, Id As String, AdvertisingData As Map, RSSI As Double)
	'LogBleInfo("Found: " & Name & ", " & Id & ", RSSI = " & RSSI & ", " & AdvertisingData) 'ignore
	Dim devName As String
	Dim rssiStr As String
	
	If Name <> Null And Name.Length > 3 Then
		If Name.Contains("Body") And Name.Contains("Plus") Then
			rssiStr = RSSI
			devName = "CoreImpact" & "  :  " & rssiStr
			bleScanList.Add(Array As String(devName, Id))
		End If
	End If
End Sub

Public Sub Manager2_DeviceFound (Name As String, Id As String, AdvertisingData As Map, RSSI As Double)
	'LogBleInfo("Found: " & Name & ", " & Id & ", RSSI = " & RSSI & ", " & AdvertisingData) 'ignore
	Dim devName As String
	Dim rssiStr As String
	
	If Name <> Null And Name.Length > 3 Then
		If Name.Contains("Body") And Name.Contains("Plus") Then
			rssiStr = RSSI
			devName = "CoreImpact" & "  :  " & rssiStr
			bleScanList.Add(Array As String(devName, Id))
		End If
	End If
End Sub

Private Sub StartScan
	If ActiveDevIdx = 1 Then
		If manager1.State <> manager1.STATE_POWERED_ON Then
			LogBleInfo("Not powered on.")
		Else
			bleScanList.Clear()
			manager1.Scan2(Null, False)
			LogBleInfo("startscan...Device1")
		End If
	Else If ActiveDevIdx = 2 Then
		If manager2.State <> manager2.STATE_POWERED_ON Then
			LogBleInfo("Not powered on.")
		Else
			bleScanList.Clear()
			manager2.Scan2(Null, False)
			LogBleInfo("startscan...Device2")
		End If
	End If
End Sub

Private Sub BLE_Process_Data(ServiceId As String, Characteristics As Map, devNum As Int)
	For Each id As String In Characteristics.Keys
		'LogBleInfo("    " & id)
		Dim data() As Byte
		'Dim sData As String
		data = Characteristics.Get(id)
		'sData = BytesToString(data, 0, data.Length, "UTF8")
		'LogBleInfo(sData)
		If id.ToLowerCase() = BATTERY_CHAR_UUID And ServiceId.ToLowerCase() = BATTERY_SERVICE_UUID Then
			If devNum = 1 Then
				If foundBattery1 = False Then
					LogBleInfo("Found Battery UUID")
					foundBattery1 = True
				End If
			Else If devNum = 2 Then
				If foundBattery2 = False Then
					LogBleInfo("Found Battery UUID")
					foundBattery2 = True
				End If
			End If
			
			Dim dc As Int = GetDataByte(data)
			Dim intStr As String
			intStr = dc
			intStr = intStr & "%"
			UpdateBatteryState(intStr, devNum)
		Else If id.ToLowerCase() = CMD_READ_CHAR And ServiceId.ToLowerCase() = CMD_SERVICE_UUID Then
			If devNum = 1 Then
				If foundCmd1 = False Then
					LogBleInfo("Found Cmd UUID")
					foundCmd1 = True
				End If
			Else If devNum = 2 Then
				If foundCmd2 = False Then
					LogBleInfo("Found Cmd UUID")
					foundCmd2 = True
				End If
			End If
			If data.Length > 0 Then
				cmdProcess(data, devNum)
			Else
				LogBleInfo("No Data")
			End If
		Else If id.ToLowerCase() = DATA_READ_CHAR And ServiceId.ToLowerCase() = DATA_SERVICE_UUID Then
			If devNum = 1 Then
				If foundData1 = False Then
					LogBleInfo("Found Data UUID")
					foundData1 = True
				End If
			Else If devNum = 2 Then
				If foundData2 = False Then
					LogBleInfo("Found Data UUID")
					foundData2 = True
				End If
			End If
			If data.Length > 0 Then
				dataProcess(data, devNum)
			End If
		Else If id.ToLowerCase() = CMD_LOG_READ_CHAR And ServiceId.ToLowerCase() = CMD_SERVICE_UUID Then
			Dim sData As String
			sData = BytesToString(data, 0, data.Length, "UTF8")
			LogBleInfo("sData: " & sData)
		Else If id.ToLowerCase() = STM_READ_CHAR And ServiceId.ToLowerCase() = STM_SERVICE_UUID Then
			If devNum = 1 Then
				If foundStm1 = False Then
					LogBleInfo("Found STM UUID")
					foundStm1 = True
				End If
			Else If devNum = 2 Then
				If foundStm2 = False Then
					LogBleInfo("Found STM UUID")
					foundStm2 = True
				End If
			End If
			If data.Length > 0 Then
'				For i = 0 To data.Length - 1
'					Dim tmp As Short = Bit.And(0xFF, data(i))
'					LogBleInfo(tmp)
'				Next
				stmProcess(data, devNum)
			End If
		Else if id.ToLowerCase() = CMD_BT_READ_CHAR And ServiceId.ToLowerCase() = CMD_SERVICE_UUID Then
			If data.Length = 2 Then
				Dim major As Short = data(1)
				Dim minor As Short = data(0)
				Dim txt As String = major & "." & minor
				LogBleInfo("BT Ver Dev " & devNum & ": " & txt)
				If devNum = 1 Then
					btVer1 = BT_VER_PREFIX & txt
				else if devNum = 2 Then
					btVer2 = BT_VER_PREFIX & txt
				End If
				
			End If
		End If
	Next
End Sub

Public Sub Manager1_DataAvailable (ServiceId As String, Characteristics As Map)
	If discoverOnce1 = False Then
		discoverOnce1 = True
	End If
	BLE_Process_Data(ServiceId, Characteristics, 1)
	If foundAll1 = False Then
		If foundBattery1 And foundCmd1 And foundData1 And foundStm1 Then
			foundAll1 = True
			'CallSubDelayed2(B4XPages.MainPage, "SetNotifyFlags", 1)
			SetNotifyFlags(1)
		End If
	End If
End Sub

Public Sub Manager2_DataAvailable (ServiceId As String, Characteristics As Map)
	If discoverOnce2 = False Then
		discoverOnce2 = True
	End If
	BLE_Process_Data(ServiceId, Characteristics, 2)
	If foundAll2 = False Then
		If foundBattery2 And foundCmd2 And foundData2 And foundStm2 Then
			foundAll2 = True
			'CallSubDelayed2(B4XPages.MainPage, "SetNotifyFlags", 2)
			SetNotifyFlags(2)
		End If
	End If
End Sub

Public Sub Manager1_Disconnected
	IsRecordingSensorSampleData = False
	devComStatus = "Dev 1 Disconnected"
	LogBleInfo(devComStatus)
	connected1 = False
	ClearDevInfo1
	StateChanged
End Sub

Public Sub Manager2_Disconnected
	IsRecordingSensorSampleData = False
	devComStatus = "Dev 2 Disconnected"
	LogBleInfo(devComStatus)
	connected2 = False
	ClearDevInfo2
	StateChanged
End Sub

' The page that receives the Manager1_Connected call should do any processing
' it needs to do and then call this subroutine of the same name
' services is the same services that was passed from the BLE subsystem
' CallBackObjDev1 is an object that will be called back during the lifetime of the 
'    connection.  It must have the following subroutines defined on it which
'    will be called on the UI thread via CallSubDelayed:
'    Public Sub CI_CalibDataReceived(FullCalibData As CalibSensorFullData)
'    Public Sub CI_CalibFlagValueReceived(Data As CalibFlagData)
'    Public Sub CI_UploadModeReceived(DevNum As Int, UploadMode As Int)
Public Sub Manager1_Connected (services As List, CallBackObjDev1 As Object)
	connected1 = True
	
	CallBackObj1 = CallBackObjDev1
	
	devComStatus = "Dev 1 Connected"
	LogBleInfo(devComStatus)
	ConnectedServices1 = services
	For Each s As String In ConnectedServices1
		LogBleVerbose(s)
		manager1.ReadData(s)
	Next
	
	StateChanged
End Sub

Public Sub Manager2_Connected (services As List, CallBackObjDev2 As Object)
	connected2 = True
	
	CallBackObj2 = CallBackObjDev2
	
	devComStatus = "Dev 2 Connected"
	LogBleInfo(devComStatus)
	ConnectedServices2 = services
	For Each s As String In ConnectedServices2
		LogBleVerbose(s)
		manager2.ReadData(s)
	Next

	StateChanged
End Sub


' Connect to a core device that was found during the scan.
' Note that the device (1 or 2) being connected to is the one
' that has been indicated as the active device index by calling
' devPair1 or devPair2.
' DevId is a string that contains the device's identifier
'   It's format should be similar to this: "FB:44:FD:8B:C7:DE"
'   Note this is not the device number (1 or 2)
Public Sub ConnectToFoundDevice(DevId As String)
	ResetState
	devComStatus = "Connecting..."
	If ActiveDevIdx = 1 Then
		manager1.StopScan()
		manager1.Connect2(DevId, False)
		txtMacAddr1 = DevId
		LogBleInfo("connected to:" & txtMacAddr1)
	Else If ActiveDevIdx = 2 Then
		manager2.StopScan()
		manager2.Connect2(DevId, False)
		txtMacAddr2 = DevId
		LogBleInfo("connected to:" & txtMacAddr2)
	End If
End Sub


Private Sub DoPasswordCheck(devNum As Int)
	Dim bc As ByteConverter
	If devNum = 1 Then
		Dim inData() As Byte = bc.StringToBytes(txtSerialNum1, "ASCII")
		Dim param() As Byte = GeneratePassword(inData)
		Dim out2() As Byte = CmdDataWriteParam(BLE_CMD_PASS_CHK, param)
		manager1.WriteData(CMD_SERVICE_UUID, CMD_WRITE_CHAR_UUID, out2)
	Else If devNum = 2 Then
		Dim inData() As Byte = bc.StringToBytes(txtSerialNum2, "ASCII")
		Dim param() As Byte = GeneratePassword(inData)
		Dim out2() As Byte = CmdDataWriteParam(BLE_CMD_PASS_CHK, param)
		manager2.WriteData(CMD_SERVICE_UUID, CMD_WRITE_CHAR_UUID, out2)
	End If
End Sub

Private Sub GetBtVersion(devNum As Int)
	Dim bc As ByteConverter
	Dim out() As Byte
	Dim val As String = "FWS"
	out = bc.StringToBytes(val, "UTF8")
	If devNum = 1 Then
		manager1.WriteData(CMD_SERVICE_UUID, CMD_BT_WRITE_CHAR, out)
	else if devNum = 2 Then
		manager2.WriteData(CMD_SERVICE_UUID, CMD_BT_WRITE_CHAR, out)
	End If
End Sub

Private Sub GetDevInfo(devNum As Int)
	Try
		If devNum = 1 Then
			Dim out() As Byte = CmdDataRead(BLE_CMD_CORE_MODE, 1)
			manager1.WriteData(CMD_SERVICE_UUID, CMD_WRITE_CHAR_UUID, out)
			Sleep(100)
			Dim out2() As Byte = CmdDataRead(BLE_CMD_HW_VN, 2)
			manager1.WriteData(CMD_SERVICE_UUID, CMD_WRITE_CHAR_UUID, out2)
			Sleep(100)
			Dim out3() As Byte = CmdDataRead(BLE_CMD_SW_VN, 2)
			manager1.WriteData(CMD_SERVICE_UUID, CMD_WRITE_CHAR_UUID, out3)
			Sleep(100)
			Dim out3() As Byte = CmdDataRead(BLE_CMD_CORE_SN, 10)
			manager1.WriteData(CMD_SERVICE_UUID, CMD_WRITE_CHAR_UUID, out3)
			Sleep(100)
			GetBtVersion(1)
		Else If devNum = 2 Then
			Dim out() As Byte = CmdDataRead(BLE_CMD_CORE_MODE, 1)
			manager2.WriteData(CMD_SERVICE_UUID, CMD_WRITE_CHAR_UUID, out)
			Sleep(100)
			Dim out2() As Byte = CmdDataRead(BLE_CMD_HW_VN, 2)
			manager2.WriteData(CMD_SERVICE_UUID, CMD_WRITE_CHAR_UUID, out2)
			Sleep(100)
			Dim out3() As Byte = CmdDataRead(BLE_CMD_SW_VN, 2)
			manager2.WriteData(CMD_SERVICE_UUID, CMD_WRITE_CHAR_UUID, out3)
			Sleep(100)
			Dim out3() As Byte = CmdDataRead(BLE_CMD_CORE_SN, 10)
			manager2.WriteData(CMD_SERVICE_UUID, CMD_WRITE_CHAR_UUID, out3)
			Sleep(100)
			GetBtVersion(2)
		End If
	Catch
		LogBleError("CI_CoreInterface, GetDevInfo Exception caught: " & LastException.Message)
	End Try
End Sub

public Sub SetDfuAppState(devNum As Int)
	Try
		If AppStateTryCount < 3 Then
			AppStateTryCount = AppStateTryCount + 1
			Dim out() As Byte = StmData(STM_CMD_DFU_BOOT2APP, 1, CMD_DATA_MODE_WRITE)
			If devNum = 1 Then
				manager1.WriteData(STM_SERVICE_UUID, STM_WRTIE_CHAR, out)
			Else If devNum = 2 Then
				manager2.WriteData(STM_SERVICE_UUID, STM_WRTIE_CHAR, out)
			End If
			Sleep(1000)
			'CallSubDelayed2(B4XPages.MainPage, "CheckDfuState", devNum)
			CheckDfuState(devNum)
		End If
	Catch
		LogBleError("CI_CoreInterface, SetDfuAppState Exception caught: " & LastException.Message)
	End Try
End Sub

'Private Sub SetLogLevel(logLevel As Int, devNum As Int)
'	Dim param(1) As Byte
'	param(0) = logLevel
'	Dim out() As Byte = CmdDataWriteParam(BLE_CMD_LOG_LEVEL, param)
'	If devNum = 1 Then
'		manager1.WriteData(CMD_SERVICE_UUID, CMD_WRITE_CHAR_UUID, out)
'	Else If devNum = 2 Then
'		manager2.WriteData(CMD_SERVICE_UUID, CMD_WRITE_CHAR_UUID, out)
'	End If
'End Sub

Private Sub CheckDfuState(devNum As Int)
	Dim out() As Byte = StmData(STM_CMD_DFU_STATE, 1, CMD_DATA_MODE_READ)
	If devNum = 1 Then
		manager1.WriteData(STM_SERVICE_UUID, STM_WRTIE_CHAR, out)
	Else If devNum = 2 Then
		manager2.WriteData(STM_SERVICE_UUID, STM_WRTIE_CHAR, out)
	End If
End Sub

Private Sub SetNotifyFlags(devNum As Int)
	Try
		If devNum = 1 Then
			manager1.SetNotify(STM_SERVICE_UUID, STM_READ_CHAR, True)
			Sleep(250)
			manager1.SetNotify(CMD_SERVICE_UUID, CMD_BT_READ_CHAR, True)
			Sleep(250)
			manager1.SetNotify(CMD_SERVICE_UUID, CMD_READ_CHAR, True)
			Sleep(250)
			manager1.SetNotify(DATA_SERVICE_UUID, DATA_READ_CHAR, True)
			Sleep(250)
			manager1.SetNotify(CMD_SERVICE_UUID, CMD_LOG_READ_CHAR, True)
			Sleep(250)
		Else If devNum = 2 Then
			manager2.SetNotify(STM_SERVICE_UUID, STM_READ_CHAR, True)
			Sleep(250)
			manager2.SetNotify(CMD_SERVICE_UUID, CMD_BT_READ_CHAR, True)
			Sleep(250)
			manager2.SetNotify(CMD_SERVICE_UUID, CMD_READ_CHAR, True)
			Sleep(250)
			manager2.SetNotify(DATA_SERVICE_UUID, DATA_READ_CHAR, True)
			Sleep(250)
			manager2.SetNotify(CMD_SERVICE_UUID, CMD_LOG_READ_CHAR, True)
			Sleep(250)
		End If
		'CallSubDelayed2(B4XPages.MainPage, "CheckDfuState", devNum)
		CheckDfuState(devNum)
	Catch
		LogBleError("CI_CoreInterface, SetNotifyFlags Exception caught: " & LastException.Message)
	End Try	
End Sub

' Enables streams to run and sets the mode to normalized (0-100)
Public Sub EnableDataStreams(devNum As Int)
	Try	
		Dim param(1) As Byte
		Dim out() As Byte
		LogBleInfo("Enabling data streams for device: " & devNum)
		devComStatus = "Enabling Data Streams"
		Sleep(500)
		
		param(0) = 1
		If devNum = 1 Then
			out = CmdDataWriteParam(BLE_CMD_EMG_RUN, param)
			manager1.WriteData(CMD_SERVICE_UUID, CMD_WRITE_CHAR_UUID, out)
			Sleep(250)
			out = CmdDataWriteParam(BLE_CMD_ECG_RUN, param)
			manager1.WriteData(CMD_SERVICE_UUID, CMD_WRITE_CHAR_UUID, out)
			Sleep(250)
			out = CmdDataWriteParam(BLE_CMD_UPLOAD_DATA, param)
			manager1.WriteData(CMD_SERVICE_UUID, CMD_WRITE_CHAR_UUID, out)
		Else If devNum = 2 Then
			out = CmdDataWriteParam(BLE_CMD_EMG_RUN, param)
			manager2.WriteData(CMD_SERVICE_UUID, CMD_WRITE_CHAR_UUID, out)
			Sleep(250)
			out = CmdDataWriteParam(BLE_CMD_ECG_RUN, param)
			manager2.WriteData(CMD_SERVICE_UUID, CMD_WRITE_CHAR_UUID, out)
			Sleep(250)
			out = CmdDataWriteParam(BLE_CMD_UPLOAD_DATA, param)
			manager2.WriteData(CMD_SERVICE_UUID, CMD_WRITE_CHAR_UUID, out)
		End If

		devComStatus = "Data Streams Enabled"
		LogBleInfo(devComStatus & " dev " & devNum)
	Catch 
		LogBleError("CI_CoreInterface, EnableDataStreams Exception caught: " & LastException.Message)
	End Try
End Sub


public Sub DisableDataStreams(devNum As Int)
	Try	
		devComStatus = "Disabling Data Streams"
		Dim param(1) As Byte
		Dim out() As Byte
		
		param(0) = 0
		If devNum = 1 Then
			out = CmdDataWriteParam(BLE_CMD_UPLOAD_DATA, param)
			manager1.WriteData(CMD_SERVICE_UUID, CMD_WRITE_CHAR_UUID, out)
			Sleep(250)
			out = CmdDataWriteParam(BLE_CMD_EMG_RUN, param)
			manager1.WriteData(CMD_SERVICE_UUID, CMD_WRITE_CHAR_UUID, out)
			Sleep(250)
			out = CmdDataWriteParam(BLE_CMD_ECG_RUN, param)
			manager1.WriteData(CMD_SERVICE_UUID, CMD_WRITE_CHAR_UUID, out)
		Else If devNum = 2 Then
			out = CmdDataWriteParam(BLE_CMD_UPLOAD_DATA, param)
			manager2.WriteData(CMD_SERVICE_UUID, CMD_WRITE_CHAR_UUID, out)
			Sleep(250)
			out = CmdDataWriteParam(BLE_CMD_EMG_RUN, param)
			manager2.WriteData(CMD_SERVICE_UUID, CMD_WRITE_CHAR_UUID, out)
			Sleep(250)
			out = CmdDataWriteParam(BLE_CMD_ECG_RUN, param)
			manager2.WriteData(CMD_SERVICE_UUID, CMD_WRITE_CHAR_UUID, out)
		End If
		devComStatus = "Data Streams Disabled"
		LogBleInfo(devComStatus)
	Catch
		LogBleError("CI_CoreInterface, DisableDataStreams Exception caught: " & LastException.Message)
	End Try
End Sub

Private Sub SetDeviceTime(devNum As Int)
	Dim bc As ByteConverter
	Dim epoch As Long = DateTime.Now
	Dim epochI() As Int = Array As Int(epoch / 1000)
	Dim epochB() As Byte = bc.IntsToBytes(epochI)

	Dim param(8) As Byte
	param(0) = epochB(3)
	param(1) = epochB(2)
	param(2) = epochB(1)
	param(3) = epochB(0)
	param(4) = 0
	param(5) = 0
	param(6) = 0
	param(7) = 0
	
	Dim out() As Byte = CmdDataWriteParam(BLE_CMD_TIME, param)
	If devNum = 1 Then
		manager1.WriteData(CMD_SERVICE_UUID, CMD_WRITE_CHAR_UUID, out)
	Else If devNum = 2 Then
		manager2.WriteData(CMD_SERVICE_UUID, CMD_WRITE_CHAR_UUID, out)
	End If
End Sub

Private Sub GetDeviceTime(devNum As Int)
	
	Sleep(4000)
	Try
		Dim out2() As Byte = CmdDataRead(BLE_CMD_TIME, 8)
		If devNum = 1 Then
			manager1.WriteData(CMD_SERVICE_UUID, CMD_WRITE_CHAR_UUID, out2)
		Else If devNum = 2 Then
			manager2.WriteData(CMD_SERVICE_UUID, CMD_WRITE_CHAR_UUID, out2)
		End If
	Catch
		LogBleError("CI_CoreInterface GetDeviceTime, exception caught: " & LastException.Message)
	End Try
End Sub

Private Sub sendTsFrameResp(devNum As Int)
	Dim out(4) As Byte
	LogBleVerbose("Sending TS Response")
	out(0) = 0xD0
	out(1) = 0xEF
	out(2)  = 0
	out(3) = CI_CRC8.CRC8_Calc(out, 3)
	If devNum = 1 Then
		manager1.WriteData(DATA_SERVICE_UUID, DATA_WRITE_CHAR, out)
	Else If devNum = 2 Then
		manager2.WriteData(DATA_SERVICE_UUID, DATA_WRITE_CHAR, out)
	End If
End Sub

Private Sub sendStateFrameResp(devNum As Int)
	Dim out(4) As Byte
	LogBleVerbose("Sending State Response")
	out(0) = 0xD0
	out(1) = 0xEE
	out(2)  = 0
	out(3) = CI_CRC8.CRC8_Calc(out, 3)
	If devNum = 1 Then
		manager1.WriteData(DATA_SERVICE_UUID, DATA_WRITE_CHAR, out)
	Else If devNum = 2 Then
		manager2.WriteData(DATA_SERVICE_UUID, DATA_WRITE_CHAR, out)
	End If
	
End Sub
	

Public Sub devPair1
	ActiveDevIdx = 1
	foundBattery1 = False
	foundCmd1 = False
	foundData1 = False
	foundStm1 = False
	foundAll1 = False
	discoverOnce1 = False
	battState1 = "0%"
	If connected1 Then
		manager1.Disconnect
	Else
		B4XPages.MainPage.CheckPermissions
		currentState = 0
		StartScan
	End If
End Sub

Public Sub devPair2
	ActiveDevIdx = 2
	foundBattery2 = False
	foundCmd2 = False
	foundData2 = False
	foundStm2 = False
	foundAll2 = False
	discoverOnce2 = False
	battState2 = "0%"
	If connected2 Then
		manager2.Disconnect
	Else
		B4XPages.MainPage.CheckPermissions
		currentState = 0
		StartScan
	End If
End Sub

'Private Sub disableAllStreams
'	If connected1 Then
'		'CallSubDelayed2(B4XPages.MainPage, "DisableDataStreams", 1)
'		DisableDataStreams(1)
'	End If
'	If connected2 Then
'		'CallSubDelayed2(B4XPages.MainPage, "DisableDataStreams", 2)
'		DisableDataStreams(2)
'	End If
'End Sub

'Public Sub disableScan
'	If ActiveDevIdx = 1 Then
'		manager1.StopScan
'	Else If ActiveDevIdx = 2 Then
'		manager2.StopScan
'	End If
'End Sub

Public Sub StartRecordingToFilesInDirs(Dev1DirPath As String, Dev1Filename As String, Dev2DirPath As String, Dev2Filename As String)
	If Not(isRecording) Then
		If connected1 Then
			If devConnType1 = "Shirt" Or devConnType1 = "Pants" Then
				Dim outFilename1 As String
				outFilename1 = Dev1Filename
				Writer1.Initialize(File.OpenOutput(Dev1DirPath, outFilename1, False))
				Writer1.WriteLine("ts,rts,hr,br,e1,e2,e3,e4,e5,e6,e7,e8,e9,e10,e11,e12,e13,e14,e15")
				isWriting1 = True
			Else
				'MsgboxAsync("Device 1 needs to be connected to a garment", "Warning")
				'Wait For Msgbox_Result (Result As Int) 'This line awaits for an event. This cannot be handled in a code module. This is left as reference
			End If
		End If
		If connected2 Then
			If devConnType2 = "Shirt" Or devConnType2 = "Pants" Then
				Dim outFilename2 As String
				outFilename2 = Dev2Filename
				Writer2.Initialize(File.OpenOutput(Dev2DirPath, outFilename2, False))
				Writer2.WriteLine("ts,rts,hr,br,e1,e2,e3,e4,e5,e6,e7,e8,e9,e10,e11,e12,e13,e14,e15")
				isWriting2 = True
			Else
				'MsgboxAsync("Device 2 needs to be connected to a garment", "Warning")
				'Wait For Msgbox_Result (Result As Int) 'This line awaits for an event. This cannot be handled in a code module. This is left as reference
			End If
		End If
		
		If isWriting1 Or isWriting2 Then
			isRecording = True
		End If
	End If
End Sub

Public Sub StopRecordingToFilesInDirs
	If (isRecording) Then
		If isWriting1 Then
			Writer1.Close
			isWriting1 = False
		End If
		If isWriting2 Then
			Writer2.Close
			isWriting2 = False
		End If
		isRecording = False
	End If
End Sub

Public Sub StartRecordingSensorSampleData(Dev1SampList As List, Dev2SampList As List) As Boolean
	If ((Dev1SampList == Null) Or (Not(Dev1SampList.IsInitialized))) Then
		Device1SensorSampleDataList = Null
		Device2SensorSampleDataList = Null
		IsRecordingSensorSampleData = False
		Return False
	End If
	If ((Dev2SampList == Null) Or (Not(Dev2SampList.IsInitialized))) Then
		Device1SensorSampleDataList = Null
		Device2SensorSampleDataList = Null
		IsRecordingSensorSampleData = False
		Return False
	End If
	
	Device1SensorSampleDataList = Dev1SampList
	Device2SensorSampleDataList = Dev2SampList
	IsRecordingSensorSampleData = True
	Return True
End Sub


Public Sub StopRecordingSensorSampleData
	IsRecordingSensorSampleData = False
End Sub




'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''
''''' NPS: Calibration changes
'''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''''

' Parse out the floating point raw device calibration values from the data array
' this function is similar to the FeedEmg(devNum As Int, data() As Byte)
' function in the validation app.  This should only be called after 
' it has already been determined that rw is 17 or 18 in this line:
'     rw As Int = Bit.And(0xFF, data(0))
Private Sub CalibUpdateDevDataValues(DevNum As Int, data() As Byte)
	LogBleVerbose("CalibUpdateDevDataValues Entry DevNum: " & DevNum)

	If (data == Null) Then
		LogBleError("CI_CoreInterface - CalibUpdateDevDataValues data was null")
		Return
	End If

	If data.Length <> 20 Then
		' unexpected data length
		LogBleError("CI_CoreInterface - CalibUpdateDevDataValues unexpected data length")
		Return
	End If

	Dim IsTop As Boolean = IsDevShirt(DevNum)
	Dim IsBottom As Boolean = IsDevPants(DevNum)
	If ( (Not(IsTop)) And (Not(IsBottom)) ) Then
		LogBleWarn("CI_CoreInterface - CalibUpdateDevDataValues device not in top or bottom garment.")
		Return
	End If

	Dim channelIdx As Int = Bit.And(data(1), 0x0F)
	Dim maxChannels As Int = IIf(IsTop, 15, 12)
	If ((channelIdx < 0) Or (channelIdx >= maxChannels)) Then
		LogBleVerbose("CI_CoreInterface - CalibUpdateDevDataValues unexpected channel Index")
		Return
	End If
	
	Dim muscleId As Int = channelIdx + IIf(IsTop, 1, 16)
	
	Dim rms As Float
	If (IsTop) Then
		rms = SlotRms(data, 15)
	Else
		Dim slot0 As Float = SlotRms(data, 7)
		Dim slot1 As Float = SlotRms(data, 11)
		Dim total As Float = 0
		Dim cnt As Int = 0
		If (slot0 == slot0) Then
			' this is only inside the conditional above to prevent NaN values for slot0 to be included
			total = total + slot0
			cnt = cnt + 1
		End If
		If (slot1 == slot1) Then
			' this is only inside the conditional above to prevent NaN values for slot1 to be included
			total = total + slot1
			cnt = cnt + 1
		End If
		If cnt > 0 Then
			rms = total / cnt
		Else
			rms = 0
		End If
	End If
	
	If (rms <> rms) Then 
		' Note, the only time this condition would be true is if rms was NaN or maybe INF for some reason
		'LogColor("For some reason (rms <> rms) setting to zero. rms was " & rms, Colors.Red)
		rms = 0
	End If

	' Here rms has the raw value for the sensor so we can process it accordingly

	If (CalibTrackingOn) Then
		' we are tracking calibration
		Dim CalibSensorIndex As Int = muscleId - 1
		If (DevNum == 1) Then
			' Device 1 sensor
			CalibHandleSample(RawMuscleData1, RawMuscleDataMax1, RawMuscleDataListArr1, CalibSensorIndex, rms)
		Else If (DevNum == 2) Then
			' Device 2 sensor
			CalibHandleSample(RawMuscleData2, RawMuscleDataMax2, RawMuscleDataListArr2, CalibSensorIndex, rms)
		Else
			LogBleError("CI_CoreInterface - CalibUpdateDevDataValues unexpected device number: " & DevNum)
		End If
	End If
End Sub


' handle a single sample while calibration tracking is on.
' RawMuscleDataX should be one of RawMuscleData1 or RawMuscleData2
'                       It will be modified according to the new sample (rms)
' RawMuscleDataMaxX should be one of RawMuscleDataMax1 or RawMuscleDataMax2
'                       It will be modified according to the new sample (rms)
' RawMuscleDataListArrX should be one of RawMuscleDataListArr1 or RawMuscleDataListArrX
'                       It will be modified according to the new sample (rms)
' CalibSensorIndex is the zero based index of the sensor the sample is from (0 to 26) and
'                  it will be used as the index into the arrays passed.
' rms is the sample value for the sensor, a Float
Private Sub CalibHandleSample(RawMuscleDataX() As Float, RawMuscleDataMaxX() As Float, RawMuscleDataListArrX() As List, CalibSensorIndex As Int, rms As Float)
	
	' Save this value as the current value for the sensor
	' in the RawMuscleData1 array
	RawMuscleDataX(CalibSensorIndex) = rms
	
	' Current sample will either be the actual rms value or a moving avg of it
	Dim CurSampleToUse As Float = 0.0
	
	Dim NumSamplesToUse As Int = CalibGetMovingAvgNumSamples
	
	If (RawMuscleDataListArrX(CalibSensorIndex).Size >= NumSamplesToUse) Then
		RawMuscleDataListArrX(CalibSensorIndex).RemoveAt(0)
	End If
	RawMuscleDataListArrX(CalibSensorIndex).Add(rms)

	If (RawMuscleDataListArrX(CalibSensorIndex).Size == NumSamplesToUse) Then
		' get moving average here and that will be the current sample to use
		'CurSampleToUse = GetAvgFloat(RawMuscleDataListArrX(CalibSensorIndex))
		CurSampleToUse = GetSqrtMeanOfSquares(RawMuscleDataListArrX(CalibSensorIndex))
	End If
	
	If (CurSampleToUse > RawMuscleDataMaxX(CalibSensorIndex)) Then
		' This value is larger than the previous max for this sensor
		' so save it in the RawMuscleDataMaxX array
		RawMuscleDataMaxX(CalibSensorIndex) = CurSampleToUse
		LogBleInfo("CI_CoreInterface - New Calibration max, moving avg num samples of " & NumSamplesToUse & ", for sensor " & CalibSensorIndex & " is " & CurSampleToUse)
	End If

End Sub


' Get an average value for a list of floats
' ValList is a list of floats for which an average value will be returned.
' if the list is empty then 0 is returned
'Private Sub GetAvgFloat(ValList As List) As Float 
'	If (ValList.Size == 0.0) Then
'		Return 0.0
'	End If
'	
'	Dim Sum As Float = 0.0
'	For Each OneVal As Float In ValList
'		Sum = Sum + OneVal
'	Next
'	Dim RetVal As Float
'	RetVal = Sum / ValList.Size
'	Return RetVal
'End Sub


' Get the sqrt of the mean of squares of the values in the list
' ValList is a list of Floats to find the sqrt of mean of squares
' returns the square root of the mean of the squares for a list 
'         of floats
Private Sub GetSqrtMeanOfSquares(ValList As List) As Float
	If ValList.size == 0 Then 
		Return 0.0
	End If
	
	Dim SumSquares As Float = 0.0

	For Each OneVal As Float In ValList
		SumSquares = SumSquares + (OneVal * OneVal)
	Next

	Dim RetVal As Float = Power((SumSquares / ValList.size), 0.5)

	If (RetVal < 0.0) Or (RetVal <> RetVal) Then 
		' In case RetVal was somehow NaN or negative
		RetVal = 0.0
	End If
	
	Return RetVal
End Sub

' Create and return a device calibration map that includes both top and bottom calib sensor Ids.
' Note this can only be called after CalibStartTracking and CalibStopTracking have been called
' If either of the core devices have disocnnected then no values for the disconnected devices 
' will be in the map.  the devices need to be connected to determin which device was
' in the top and which in bottom
Public Sub CalibRawTrackingDeviceMap As Map
	Dim CalibDevMap As Map
	CalibDevMap.Initialize
	
	Dim TopDevNum As Int = -1
	Dim BotDevNum As Int = -1
	
	If (IsDev1Shirt) Then
		TopDevNum = 1
	Else If (IsDev1Pants) Then
		BotDevNum = 1
	End If
	If (IsDev2Shirt) Then
		TopDevNum = 2
	Else If (IsDev2Pants) Then
		BotDevNum = 2
	End If
	
	If (TopDevNum <> -1) Then
		' TopDevNum holds the device number for the core device in the shirt/top
		Dim CalibSensorIndex As Int
		For CalibSensorIndex = SENSOR_CALIB_ID_TOP_FIRST To SENSOR_CALIB_ID_TOP_LAST
			Dim OneCalibData As CalibSensorData = CalibRawTrackingGetData(TopDevNum, CalibSensorIndex)
			CalibDevMap.Put(CalibSensorIndex, OneCalibData)
		Next
	End If
	
	If (BotDevNum <> -1) Then
		' BotDevNum holds the device number for the core device in the pants/bottom
		Dim CalibSensorIndex As Int
		For CalibSensorIndex = SENSOR_CALIB_ID_BOTTOM_FIRST To SENSOR_CALIB_ID_BOTTOM_LAST
			Dim OneCalibData As CalibSensorData = CalibRawTrackingGetData(BotDevNum, CalibSensorIndex)
			CalibDevMap.Put(CalibSensorIndex, OneCalibData)
		Next
	End If
	
	Return CalibDevMap
End Sub


' get the min/max calibration data for a device/calib sensor index
' after running CalibRawTrackingStart and CalibRawTrackingStop.
Private Sub CalibRawTrackingGetData(DevNum As Int, CalibSensorIndex As Int) As CalibSensorData
	Dim RetCalibSensorData As CalibSensorData
	RetCalibSensorData.Initialize
	
	RetCalibSensorData.MinVal = 0.0
	RetCalibSensorData.MaxVal = CalibRawTrackingGetMaxVal(DevNum, CalibSensorIndex)
	
	Return RetCalibSensorData
End Sub

' get the max calibration data value for a device/calib sensor index
' after running CalibRawTrackingStart and CalibRawTrackingStop.
Private Sub CalibRawTrackingGetMaxVal(DevNum As Int, CalibSensorIndex As Int) As Float
	If (DevNum == 1) Then
		Return RawMuscleDataMax1(CalibSensorIndex)
	Else If (DevNum == 2) Then
		Return RawMuscleDataMax2(CalibSensorIndex)
	End If
	Return 0.0
End Sub


' Convert four bytes in a byte array that came from the core to a float 
' value that represents an rms (root mean squared?) raw data value used 
' in calibration  
Private Sub SlotRms(data() As Byte, startIdx As Int) As Float
	Return RmsFromBytes(data(startIdx), data(startIdx + 1), data(startIdx + 2), data(startIdx + 3))
End Sub

' Convert four bytes that came from the core device to a float 
' value that represents an rms (root mean squared?) raw data value used 
' in calibration  
Private Sub RmsFromBytes(b0 As Byte, b1 As Byte, b2 As Byte, b3 As Byte) As Float
	Dim bits As Int = Bit.And(0xFF, b0)
	bits = Bit.Or(bits, Bit.ShiftLeft(Bit.And(0xFF, b1), 8))
	bits = Bit.Or(bits, Bit.ShiftLeft(Bit.And(0xFF, b2), 16))
	bits = Bit.Or(bits, Bit.ShiftLeft(Bit.And(0xFF, b3), 24))
	Dim jo As JavaObject
	jo.InitializeStatic("java.lang.Float")
	Return jo.RunMethod("intBitsToFloat", Array(bits))
End Sub

' Calibrate a single sensor for a single device.  Write the new calibration data to the 
' core device
' DevId is the device to calibrate valide values are 1 or 2.
' SensorCalibId is the Sensor calibration ID to calibrate valid values are
'     0 - (SENSOR_CALIB_COUNT-1)
' MinVal is the Minimum value for the calibration
' MaxVal is the Maximum value for the calibration
' ReadBack specifies if a read of the sensor should be performed after the write to 
'          verify the value.  If true the read will be performed and then later if
'          the callback was set during connection (CallBackObj1 or CallBackObj2) 
'          it will be called asynchronously with the value that was read.  If the 
'          callback was not setup then there is no reason to pass true here.
Public Sub CalibSetSensorData(DevId As Int, SensorCalibId As Int, MinVal As Float, MaxVal As Float, ReadBack As Boolean) As Boolean
	
	If ((DevId <> 1) And (DevId <> 2)) Then
		LogBleError("CalibSetSensorData - Invalid Device ID")
		Return False
	End If
	If ((SensorCalibId < 0) Or (SensorCalibId >= SENSOR_CALIB_COUNT)) Then 
		LogBleError("CalibSetSensorData - Invalid Sensor ID")
		Return False
	End If
	
	' Build command and write sensor data 
	Dim FrameByteArr() As Byte = BuildCalibrateMuscleFrame(SensorCalibId, MinVal, MaxVal)
	
	' Send the new calibration data for the sensor to the core device
	SendCmdFrameForDevice(FrameByteArr, DevId)
	
	If (ReadBack) Then
		' read the value back which will cause a call back on the CallBackObjX object 
		' to be called with the sensor calibration data.
		CalibReadForDeviceAndSensor(DevId, SensorCalibId)
	End If
		
	Return True
	
End Sub


' Calibrate all sensors for a single device.  Write the new calibration data to the 
' core device. 
' Note that any sensors that doen't appear as keys in CalibMap will remain unchanged.
' DevId is the device to calibrate valid values are 1 or 2.
' DeviceCalibMap is a Device Calibration Map with keys that are SensorIDs (0-26) and values that are 
'    CalibSensorData instances.  For each sensor ID key in the map the min and
'    max values will be red from the CalibSensorData instance and then written 
'    to the calibration data on the core device.
' ReadBack specifies if a read of the sensors should be performed after the write to 
'          verify the value.  If true the read will be performed and then asynchronously if
'          the callback was set during connection (CallBackObj1 or CallBackObj2) 
'          it will be called with the value that was read.  If the callback was not 
'          setup then there is no reason to pass true here.
Public Sub CalibSetSelectSensorData(DevId As Int, DeviceCalibMap As Map, ReadBack As Boolean) As Boolean

	If ((DevId <> 1) And (DevId <> 2)) Then
		LogBleError("CalibSetAllSensorData - Invalid Device ID")
		Return False
	End If
	
	If (DeviceCalibMap == Null) Then
		LogBleError("CalibSetAllSensorData - Null CalibMap")
		Return False
	End If
	If (Not(DeviceCalibMap.IsInitialized)) Then
		LogBleError("CalibSetAllSensorData - Uninitialized CalibMap")
		Return False
	End If
	
	Dim RetVal As Boolean = True
	Dim SubVal As Boolean
	For Each OneKey As Int In DeviceCalibMap.Keys
		Dim CalibData As CalibSensorData = DeviceCalibMap.Get(OneKey)
		SubVal = CalibSetSensorData(DevId, OneKey, CalibData.MinVal, CalibData.MaxVal, ReadBack)
		RetVal = RetVal And SubVal
	Next

	Return RetVal
End Sub


' Clears the calibration data for a sensor on a device.  
' This is done by setting the min and max to zero
' No usable data will stream for the sensor while the calibration is 
' in this cleared state.  It must be calibrated with reasonable values 
' to get data for the sensor.
' DevId is the device for which we are clearing calibration data
'       valid values are 1 or 2
' SensorCalibId Is the sensor calibration ID for the device to clear 
' valid vals are 0-26.  0-14 are shirt sensors and 15-26 are pants sensors
' ReadBack specifies if a read of the sensor should be performed after the write to 
'          verify the value.  If true the read will be performed and then asynchronously if
'          the callback was set during connection (CallBackObj1 or CallBackObj2) 
'          it will be called with the value that was read.  If the callback was not 
'          setup then there is no reason to pass true here.
' Return True if worked or false if did not.
Public Sub CalibClearSensorData(DevId As Int, SensorCalibId As Int, ReadBack As Boolean) As Boolean
	Return CalibSetSensorData(DevId, SensorCalibId, 0.0, 0.0, ReadBack)
End Sub


' Clear all sensor calibration data for specified device
' DevId is the device for which all sensor calibration data 
'       will be cleared (1 or 2).  Note that regardless of what garments
'       the devices are in calibration data will be cleared for 
'       every single sensor both top and bottom.
' ReadBack specifies if a read of the sensor should be performed after the write to 
'          verify the value.  If true the read will be performed and then asynchronously if
'          the callback was set during connection (CallBackObj1 or CallBackObj2) 
'          it will be called with the value that was read.  If the callback was not 
'          setup then there is no reason to pass true here.
' Return True if worked or false if did not.
Public Sub CalibClearAllSensorData(DevId As Int, ReadBack As Boolean) As Boolean
	If ((DevId <> 1) And (DevId <> 2)) Then
		LogBleError("CalibClearAllSensorData - Invalid Device ID")
		Return False
	End If

	Try 
		Dim SubRetVal As Boolean
		Dim RetVal As Boolean = True
		For SensorCalibId = 0 To SENSOR_CALIB_COUNT - 1
			SubRetVal = CalibClearSensorData(DevId, SensorCalibId, ReadBack)
			RetVal = RetVal And SubRetVal
		Next

	Catch
		Log(LastException)
		LogBleWarn("CI_CoreInterface - CalibClearSensorData - caught exception: " & LastException.Message)
		Return False
	End Try

	Return RetVal
End Sub

' Same as the CalibClearAllSensorData subroutine except the cpu is given up 
' between calls so that the UI doesn't hang.
' ReadBack if true then after writing the data it will be read back
'          and the values read will be available in ObjCallBackX
Public Sub CalibClearAllSensorDataAsync(DevId As Int, ReadBack As Boolean) As ResumableSub
	If ((DevId <> 1) And (DevId <> 2)) Then
		LogBleError("CalibClearAllSensorData - Invalid Device ID")
		Return False
	End If

	Try 
		Dim SubRetVal As Boolean
		Dim RetVal As Boolean = True
		For SensorCalibId = 0 To SENSOR_CALIB_COUNT - 1
			SubRetVal = CalibClearSensorData(DevId, SensorCalibId, ReadBack)
			RetVal = RetVal And SubRetVal
			Sleep(0)
		Next

	Catch
		Log(LastException)
		LogBleWarn("CI_CoreInterface - CalibClearSensorData - caught exception: " & LastException.Message)
		Return False
	End Try

	Return RetVal
End Sub

' Set all sensor calibration data for specified device to specified
' min and max values.  This will result in the cached sensor calibration 
' values being updated
' DevId is the device for which all sensor calibration data 
'       will be cleared.  (1 or 2) Note that regardless of what garments
'       the devices are in calibration data will be cleared for 
'       every single sensor both top and bottom.
' ReadBack specifies if a read of the sensor should be performed after the write to 
'          verify the value.  If true the read will be performed and then asynchronously if
'          the callback was set during connection (CallBackObj1 or CallBackObj2) 
'          it will be called with the value that was read.  If the callback was not 
'          setup then there is no reason to pass true here.
' return true if worked or false if did not.
Public Sub CalibSetAllSensorData(DevId As Int, CalibMin As Float, CalibMax As Float, ReadBack As Boolean) As Boolean
	If ((DevId <> 1) And (DevId <> 2)) Then
		LogBleError("CalibSetAllSensorData - Invalid Device ID")
		Return False
	End If

	Dim SubRetVal As Boolean
	Dim RetVal As Boolean = True
	For SensorCalibId = 0 To SENSOR_CALIB_COUNT - 1 
		SubRetVal = CalibSetSensorData(DevId, SensorCalibId, CalibMin, CalibMax, ReadBack)
		RetVal = RetVal And SubRetVal
	Next
	Return RetVal
End Sub


Private Sub CalibGetMovingAvgNumSamples As Int
	Return CalibMovingAvgNumSamples
End Sub

' Start collecting the raw emg values for both sensors needed to calibrate
' Any existing data collected for the sensors will be discarded.
' Note the raw data streams should already be enabled before calling this
' Returns True if worked or False if didn't work (no devices connected, etc.)
Public Sub CalibRawTrackingStart(MovingAvgNumSamples As Int) As Boolean
	If(Not(IsDev1Connected) And Not(IsDev2Connected)) Then	
		' No devices connected.	
		Return False
	End If
	
	CalibMovingAvgNumSamples = MovingAvgNumSamples
	
	CalibClearRawMuscleData(1)
	CalibClearRawMuscleData(2)
	
	CalibTrackingOn = True
	
	Return True
End Sub


' Stop collecting raw emg values which we previously started
' tracking with CalibStartRawTracking subroutine
' Returns true if works or false if doesn't work.
' note: this does not disable the raw data streams.
Public Sub CalibRawTrackingStop As Boolean
	If(Not(IsDev1Connected) And Not(IsDev2Connected)) Then	
		' No devices connected.	
		Return False
	End If
	

	CalibTrackingOn = False
	Return True
End Sub



' Enable the raw emg streams for the device specified 
' Calling this subroutine will turn on the raw emg data 
' stream for the specified device.  the raw values will be 
' floating point numbers that can be used to calibrate the 
' device/garment.
' Return True if worked or false if did not work.  If the 
'        device isn't connected or isn't in top or bottom then 
'        thiw will return false.
Public Sub CalibRawTrackingEnableDataStreams(DevNum As Int) As Boolean
	Dim selector As Byte = GarmentSelectorForDevice(DevNum)
	If (selector == 0xFF) Then
		' the device must not be in shirt or pants so we 
		' wont enable raw streams, we'll return False instead
		Return False
	End If
	
	'Dim mask As Byte = BuildEmgMask(False, True, False, False)
	Dim StartFrame() As Byte = BuildStartRawEmgFrame
	If ((StartFrame == Null) Or (StartFrame.Length == 0)) Then
		Return False
	End If

	If ((DevNum == 1) And (IsDev1Connected)) Then
		manager1.WriteData(CMD_SERVICE_UUID, CMD_WRITE_CHAR_UUID, StartFrame)
	Else If ((DevNum == 2) And (IsDev2Connected)) Then
		manager2.WriteData(CMD_SERVICE_UUID, CMD_WRITE_CHAR_UUID, StartFrame)
	End If
	
	Return True
End Sub


' Disable the raw data streams for a device
' DevNum is the device number to disable raw streams on (1 or 2 are valid)
Public Sub CalibRawTrackingDisableDataStreams(DevNum As Int) As Boolean
	Dim selector As Byte = GarmentSelectorForDevice(DevNum)
	If (selector == 0xFF) Then
		LogBleWarn("CI_CoreInterface - CalibRawTrackingDisableDataStreams - Could not get device selector")
		Return False
	End If
	
	Dim StopFrame() As Byte = BuildStopRawEmgFrame
	If ((StopFrame == Null) Or (StopFrame.Length == 0)) Then
		LogBleWarn("CI_CoreInterface - CalibRawTrackingDisableDataStreams - Could build stop raw emg frame")
		Return False
	End If

	If ((DevNum == 1) And (IsDev1Connected)) Then
		LogBleInfo("CI_CoreInterface - CalibRawTrackingDisableDataStreams - disabling raw streams for dev 1")
		manager1.WriteData(CMD_SERVICE_UUID, CMD_WRITE_CHAR_UUID, StopFrame)
	Else If ((DevNum == 2) And (IsDev2Connected)) Then
		LogBleInfo("CI_CoreInterface - CalibRawTrackingDisableDataStreams - disabling raw streams for dev 2")
		manager2.WriteData(CMD_SERVICE_UUID, CMD_WRITE_CHAR_UUID, StopFrame)
	End If

	Return True	
End Sub


' Get the garment selector byte for device to be used in the 
' Start Frame for Raw EMG streams.  The byte is different 
' depending on if the device is in the top or bottom garment
' DevNum is the device number for which we want the selector byte
' Returns the selector byte for the device if works or 
'         0xFF if the device is not in shirt or pants
Private Sub GarmentSelectorForDevice(DevNum As Int) As Byte
	If (IsDevShirt(DevNum)) Then
		Return 0x02
	End If
	If (IsDevPants(DevNum)) Then
		Return 0x00
	End If
	Return 0xFF
End Sub



Private Sub BuildStartRawEmgFrame As Byte()
	Dim payload() As Byte = Array As Byte(0x01, 0x02, 0x01, 0x00, 0x00, 0x00, 0x00)
	LogPacket("BuildStartRawEmgFrame", payload)
	Return CmdDataWriteParam(BLE_CMD_UPLOAD_DATA, payload)
End Sub


Private Sub BuildStopRawEmgFrame As Byte()
	Dim payload() As Byte = Array As Byte(0x00, 0x02, 0x01, 0x00, 0x00, 0x00, 0x00)
	Return CmdDataWriteParam(BLE_CMD_UPLOAD_DATA, payload)
End Sub

' Sends command to core device to query the calibration data for 
' the specified sensor ID.  The calibration data is not returned here
' but a callback will be called on the UI thread with the value read if 
' the call back was set. 
' There could be some delay after calling this before the callback is called
' DevId is the device for which the calibraiton data will be refreshed
'       valid values are 1 or 2
' SensorCalibId is the sensor calibration ID on the device for which calib
'               data will be refreshed.  Valid values are 0 - (SENSOR_CALIB_COUNT-1)
Private Sub CalibReadForDeviceAndSensor(DevId As Int, SensorCalibId As Int)
	Dim RetData As CalibSensorData
	RetData.Initialize
	
	Dim FrameData() As Byte = BuildReadMuscleCalibrationFrame(SensorCalibId)
	If (FrameData <> Null) Then
		' Note: this will cause cmdProcess to be called
		' and the calibration data will be parsed out of there
		' and then if set, the call back function will be called
		SendCmdFrameForDevice(FrameData, DevId)
	End If
End Sub


' Read all sensor calibration data for device 1.  The data read will be passed 
' back asynchronously via the CallBackObj1 mechanism when it is available.
' If CallBackObj1 wasn't set during Manager1_Connected then the sensor data
' will be read from the core device but the values will not be available.
' Returns true if sent the read command for all sensor IDs, returns false
' if couldn't send all read commands (device not connected maybe)
Public Sub CalibReadAllSensorDataDev1 As Boolean
	Try
		Dim DevId As Int = 1
		Dim FirstCalibSensorId As Int = SENSOR_CALIB_ID_TOP_FIRST
		Dim LastCalibSensorId As Int = SENSOR_CALIB_ID_TOP_LAST
		
		If (IsDev1Pants) Then
			FirstCalibSensorId = SENSOR_CALIB_ID_BOTTOM_FIRST
			LastCalibSensorId = SENSOR_CALIB_ID_BOTTOM_LAST
		End If
		For SensorId = FirstCalibSensorId To LastCalibSensorId
			CalibReadForDeviceAndSensor(DevId, SensorId)
		Next
	Catch
		Log(LastException)
		LogBleError("CI-CoreInterface - CalibReadAllSensorDataDev1 - Exception caught: " & LastException.Message)
		Return False
	End Try

	Return True
End Sub


' Queries for both top and bottom sensor calibration data for 
' device 1 regardless of if the device is in top or bottom
' Will give up the processor between each sensor read command
' so that the UI won't be held up.  Only the top or bottom 
' calibration values will be queried depending on which the 
' device is in.
Public Sub CalibReadTopAndBotSensorDataDev1Async As ResumableSub
	Try
		Dim DevId As Int = 1

		For SensorId = SENSOR_CALIB_ID_TOP_FIRST To SENSOR_CALIB_ID_TOP_LAST
			CalibReadForDeviceAndSensor(DevId, SensorId)
			Sleep(0)
		Next

		For SensorId = SENSOR_CALIB_ID_BOTTOM_FIRST To SENSOR_CALIB_ID_BOTTOM_LAST
			CalibReadForDeviceAndSensor(DevId, SensorId)
			Sleep(0)
		Next

	Catch
		Log(LastException)
		LogBleError("CI-CoreInterface - CalibReadTopAndBotSensorDataDev1Async - Exception caught: " & LastException.Message)
		Return False
	End Try

	Return True
End Sub


' Same as CalibReadAllSensorDataDev1 but is resumable sub and 
' will give up the processor between each sensor read command
' so that the UI won't be held up.  Only the top or bottom 
' calibration values will be queried depending on which the 
' device is in.
Public Sub CalibReadAllSensorDataDev1Async As ResumableSub
	Try
		Dim DevId As Int = 1
		Dim FirstCalibSensorId As Int = SENSOR_CALIB_ID_TOP_FIRST
		Dim LastCalibSensorId As Int = SENSOR_CALIB_ID_TOP_LAST
		
		If (IsDev1Pants) Then
			FirstCalibSensorId = SENSOR_CALIB_ID_BOTTOM_FIRST
			LastCalibSensorId = SENSOR_CALIB_ID_BOTTOM_LAST
		End If
		For SensorId = FirstCalibSensorId To LastCalibSensorId
			CalibReadForDeviceAndSensor(DevId, SensorId)
			Sleep(0)
		Next
	Catch
		Log(LastException)
		LogBleError("CI-CoreInterface - CalibReadAllSensorDataDev1Async - Exception caught: " & LastException.Message)
		Return False
	End Try

	Return True
End Sub


' Read all sensor calibration data for device 2.  The data read will be passed 
' back asynchronously via the CallBackObj2 mechanism when it is available.
' If CallBackObj2 wasn't set during Manager2_Connected then the sensor data
' will be read from the core device but the values will not be available.
Public Sub CalibReadAllSensorDataDev2 As Boolean
	Try
		Dim DevId As Int = 2
		Dim FirstCalibSensorId As Int = SENSOR_CALIB_ID_TOP_FIRST
		Dim LastCalibSensorId As Int = SENSOR_CALIB_ID_TOP_LAST
		
		If (IsDev2Pants) Then
			FirstCalibSensorId = SENSOR_CALIB_ID_BOTTOM_FIRST
			LastCalibSensorId = SENSOR_CALIB_ID_BOTTOM_LAST
		End If

		For SensorId = FirstCalibSensorId To LastCalibSensorId
			CalibReadForDeviceAndSensor(DevId, SensorId)
		Next
	Catch
		Log(LastException)
		LogBleError("CI-CoreInterface - CalibReadAllSensorDataDev2 - Exception caught: " & LastException.Message)
		Return False
	End Try
	Return True
End Sub


' Same as CalibReadAllSensorDataDev2 but is resumable sub and 
' will give up the processor between each sensor read command
' so that the UI won't be held up
Public Sub CalibReadAllSensorDataDev2Async As ResumableSub
	Try
		Dim DevId As Int = 2
		Dim FirstCalibSensorId As Int = SENSOR_CALIB_ID_TOP_FIRST
		Dim LastCalibSensorId As Int = SENSOR_CALIB_ID_TOP_LAST
		
		If (IsDev2Pants) Then
			FirstCalibSensorId = SENSOR_CALIB_ID_BOTTOM_FIRST
			LastCalibSensorId = SENSOR_CALIB_ID_BOTTOM_LAST
		End If

		For SensorId = FirstCalibSensorId To LastCalibSensorId
			CalibReadForDeviceAndSensor(DevId, SensorId)
			Sleep(0)
		Next
	Catch
		Log(LastException)
		LogBleError("CI-CoreInterface - CalibReadAllSensorDataDev2Async - Exception caught: " & LastException.Message)
		Return False
	End Try
	Return True
End Sub


' Queries for both top and bottom sensor calibration data for 
' device 2 regardless of if the device is in top or bottom
' Will give up the processor between each sensor read command
' so that the UI won't be held up.  Only the top or bottom 
' calibration values will be queried depending on which the 
' device is in.
Public Sub CalibReadTopAndBotSensorDataDev2Async As ResumableSub
	Try
		Dim DevId As Int = 2

		For SensorId = SENSOR_CALIB_ID_TOP_FIRST To SENSOR_CALIB_ID_TOP_LAST
			CalibReadForDeviceAndSensor(DevId, SensorId)
			Sleep(0)
		Next

		For SensorId = SENSOR_CALIB_ID_BOTTOM_FIRST To SENSOR_CALIB_ID_BOTTOM_LAST
			CalibReadForDeviceAndSensor(DevId, SensorId)
			Sleep(0)
		Next

	Catch
		Log(LastException)
		LogBleError("CI-CoreInterface - CalibReadTopAndBotSensorDataDev2Async - Exception caught: " & LastException.Message)
		Return False
	End Try

	Return True
End Sub


' Each core device has two slots, each being a 1 byte flag value that can be written 
' or read.  The device firmware doesn't seem to do anything with this value
' so we are assuming it can be used by the app for app specific purposes.
' This subroutine writes a new flag value to the core device in the specified slot
' DevNum is the device number to set the flag it must be 1 or 2
'        and this device must be connected for the subroutine to work
' SlotNum specifies which slot number (valid values are 1 or 2 only)
' FlagVal is the value to write to the device as the flag value.  This value must be 
'         between 0 and 255 inclusive
Public Sub CalibWriteDeviceFlag(DevNum As Int, SlotNum As Int, FlagVal As Int) As Boolean
	Try
		If (Not(IsDevConnected(DevNum))) Then
			Return False
		End If
		If ((SlotNum <> 1) And (SlotNum <> 2)) Then
			LogBleError("CI_CoreInterface - CalibWriteDeviceFlag Bad Slot")
			Return False
		End If
		If ((FlagVal < 0) Or (FlagVal > 255)) Then
			LogBleError("CI_CoreInterface - CalibWriteDeviceFlag FlagVal out of range")
			Return False
		End If
		
		Dim FrameToWrite() As Byte = BuildWriteCalibrationFlagFrame(SlotNum, FlagVal)
		If (FrameToWrite == Null) Then
			LogBleError("CI_CoreInterface - CalibWriteDeviceFlag Null Frame")
			Return False
		End If
		If (DevNum == 1) Then
			manager1.WriteData(CMD_SERVICE_UUID, CMD_WRITE_CHAR_UUID, FrameToWrite)
		Else If (DevNum == 2) Then
			manager2.WriteData(CMD_SERVICE_UUID, CMD_WRITE_CHAR_UUID, FrameToWrite)
		Else
			LogBleError("CI_CoreInterface - CalibWriteDeviceFlag Invalid device number: " & DevNum)
			Return False
		End If

	Catch
		Log(LastException)
		LogBleError("CI_CoreInterface - CalibWriteDeviceFlag exception caught: " & LastException.Message)
		Return False
	End Try
	Return True
End Sub



' Each core device has two slots, each being a 1 byte flag value that can be written 
' or read.  The device firmware doesn't seem to do anything with this value
' so we are assuming it can be used by the app for app specific purposes.
' This subroutine reads the current flag value from the core device at specified slot
' the value read isn't available here but will be avialable via a 
' callback subroutine on the CallBackObjX object set during connection.
' DevNum is the device number read flag from, it must be 1 or 2
'        and this device must be connected for the subroutine to work
' SlotNum specifies which slot number (valid values are 1 or 2 only) to read
' Returns True if the read command was issued without a problem or
'         False if there was a problem issuing the read command to the core
Public Sub CalibReadDeviceFlag(DevNum As Int, SlotNum As Int) As Boolean
	Try
		If (Not(IsDevConnected(DevNum))) Then
			LogBleWarn("CI_CoreInterface - CalibReadDeviceFlag - device not connected")
			Return False
		End If
		If ((SlotNum) <> 1 And (SlotNum <> 2)) Then
			LogBleError("CI_CoreInterface - CalibReadDeviceFlag - Invalid Slot Number")
			Return False
		End If
		
		' Optionally read back to confirm
		Dim ReadFrame() As Byte = BuildReadCalibrationFlagFrame(SlotNum)
		If ReadFrame <> Null Then
			If (DevNum == 1) Then
				manager1.WriteData(CMD_SERVICE_UUID, CMD_WRITE_CHAR_UUID, ReadFrame)
			Else If (DevNum == 2) Then
				manager2.WriteData(CMD_SERVICE_UUID, CMD_WRITE_CHAR_UUID, ReadFrame)
			Else 
				LogBleError("CI_CoreInterface - CalibReadDeviceFlag Invalid device number: " & DevNum)
				Return False
			End If
		End If

	Catch
		Log(LastException)
		LogBleError("CI_CoreInterface - CalibReadDeviceFlag exception caught: " & LastException.Message)
		Return False
	End Try
	
	Return True
End Sub


' Send a single CMD frame to the specified device
Private Sub SendCmdFrameForDevice(frame() As Byte, devNum As Int)
	If frame = Null Then Return
	If devNum = 1 Then
		manager1.WriteData(CMD_SERVICE_UUID, CMD_WRITE_CHAR_UUID, frame)
	Else If devNum = 2 Then
		manager2.WriteData(CMD_SERVICE_UUID, CMD_WRITE_CHAR_UUID, frame)
	End If
End Sub


' ------------------------------------------------------------------------------
'  Calibration helpers and frames
' ------------------------------------------------------------------------------

' Queries the device for its upload mode normalized(0-100) or raw(for calibration)
' the result will be available via callback on CallBackObjX
' DevNum is the device number to query
' Returns True if issued command or false if an error occured
Public Sub ReadUploadDataMode(DevNum As Int) As Boolean
	Try
		Dim Frame() As Byte = BuildReadUploadDataFrame
		If ((Frame == Null) Or (Frame.Length == 0)) Then
			LogBleError("CI_CoreInterface - ReadUploadDataMode could not build frame")
			Return False
		End If
		If DevNum = 1 Then
			manager1.WriteData(CMD_SERVICE_UUID, CMD_WRITE_CHAR_UUID, Frame)
		Else If DevNum = 2 Then
			manager2.WriteData(CMD_SERVICE_UUID, CMD_WRITE_CHAR_UUID, Frame)
		Else
			' invalid device number
			LogBleError("CI_CoreInterface - ReadUploadDataMode invalid device number: " & DevNum)
			Return False
		End If
  
	Catch
		LogBleError("CI_CoreInterface - ReadUploadDataMode error" & LastException.Message)
		Return False
	End Try
	
	Return True
End Sub



' Build frame that returns a response that includes what the upload data configuration
' is, raw for calibration mode or normalized for 0 - 100 precent mode.
Private Sub BuildReadUploadDataFrame() As Byte()
	' Try to read back the current upload-data configuration (mask + params).
	' The write payload is 7 bytes so we request the same length when reading.
	Return CmdDataRead(BLE_CMD_UPLOAD_DATA, 7)
End Sub

' Build a read calibration flag frame byte array for specified slot number
' SlotNum is the slot number of the calibration data flag to read
'         valid values are 1 and 2 only
' Return the byte array with the calibration read flag frame or Null
Private Sub BuildReadCalibrationFlagFrame(SlotNum As Int) As Byte()
	Dim cmd As Short
	If (SlotNum == 1) Then
		cmd = COREDATA_SLOT_1 'COREDATA_FLAG_SHIRT
	Else If (SlotNum == 2) Then
		cmd = COREDATA_SLOT_2 'COREDATA_FLAG_PANTS
	Else
		LogBleError("CI_CoreInterface - BuildReadCalibrationFlagFrame, bad slot number " & SlotNum)
		Return Null
	End If
	Return CmdDataRead(cmd, 1)
End Sub

' Returns a 4-byte little-endian representation of a Float
Private Sub FloatToLEBytes(f As Float) As Byte()
	Dim bc As ByteConverter
	Dim be() As Byte = bc.FloatsToBytes(Array As Float(f)) ' big-endian by default
	' reverse to little-endian
	Dim le(4) As Byte
	le(0) = be(3)
	le(1) = be(2)
	le(2) = be(1)
	le(3) = be(0)
	Return le
End Sub

' Converts an Int to a 4 byte little-endian representation byte array
' Value is the int to represent in the byte array.
' Returns the Byte array representation of the int
Private Sub IntToLEBytes(Value As Int) As Byte()
	Dim Converter As ByteConverter

	' Get the big endian byte array for the int
	Dim BigEndianArr() As Byte = Converter.IntsToBytes(Array As Int(Value)) ' big-endian default

	' copy the bytes to little endian array in right order and return that
	Dim LittleEndianArr(4) As Byte
	LittleEndianArr(0) = BigEndianArr(3)
	LittleEndianArr(1) = BigEndianArr(2)
	LittleEndianArr(2) = BigEndianArr(1)
	LittleEndianArr(3) = BigEndianArr(0)
	Return LittleEndianArr
End Sub


' Map a sensor calibration ID (0-26) to the command ID used for setting calib min/max
' Return the command ID if worked or -1 if didn't work (invalid param)
Private Sub SensorCalibIdToCmdId(SensorCalibId As Int) As Short
	If SensorCalibId < 0 Or SensorCalibId >= SENSOR_CALIB_COUNT Then 
		Log("SensorCalibIdToCmdId: invalid muscleId " & SensorCalibId)
		Return -1
	End If
	Return 80 + (SensorCalibId) * 8
End Sub


' Build a CMD write frame (A0 ...) to set max/min for a specific muscle.
' Payload layout (8 bytes total): [max float LE (4)] [min float LE (4)]
' SensorCalibId is the sensor calibration ID 0 - SENSOR_CALIB_COUNT - 1
' MinValue is the min calibration value to set
' MaxValue is the max calibtation value to set.
Private Sub BuildCalibrateMuscleFrame(SensorCalibId As Int, minValue As Float, maxValue As Float) As Byte()
	Dim cmd As Short = SensorCalibIdToCmdId(SensorCalibId)

	If cmd = -1 Then Return Null

	Dim maxLE() As Byte = FloatToLEBytes(maxValue)
	Dim minLE() As Byte = FloatToLEBytes(minValue)

	Dim payload(8) As Byte
	payload(0) = maxLE(0)
	payload(1) = maxLE(1)
	payload(2) = maxLE(2)
	payload(3) = maxLE(3)
	payload(4) = minLE(0)
	payload(5) = minLE(1)
	payload(6) = minLE(2)
	payload(7) = minLE(3)

	' Wrap into full A0 frame with CRC using existing builder
	Return CmdDataWriteParam(cmd, payload)
End Sub

' Convenience: build a CMD read (B0 ...) to fetch max/min (8 bytes) for a muscle
' SensorCalibId is the sensor calibration ID valid values: 0 - SENSOR_CALIB_COUNT-1
' Return the byte array with the calibration frame if worked or Null if didn't work.
Private Sub BuildReadMuscleCalibrationFrame(SensorCalibId As Int) As Byte()
	Dim cmd As Short = SensorCalibIdToCmdId(SensorCalibId)
	If cmd = -1 Then Return Null
	Return CmdDataRead(cmd, 8)
End Sub


private Sub LogPacket(label As String, data() As Byte)
	Dim sb As StringBuilder
	sb.Initialize
	For Each b As Byte In data
		If sb.Length > 0 Then sb.Append(" ")
		sb.Append(NumberFormat(Bit.And(b, 0xFF), 0, 0))   ' or use hex helper
	Next
	Log($"${label}: [${sb.ToString}]"$)
End Sub


' Build the frame to write a the calibration flag to a device for a slot
' SlotNum is the slot number for which to write valid slots are only 1 or 2.
' Value is the value to write.  Only the lower 8 bits of the int will 
'       be written to the slot so valid values are 0 - 255 inclusive.
' Returns the byte array with the frame or Null if error.
Private Sub BuildWriteCalibrationFlagFrame(SlotNum As Int, Value As Int) As Byte()
	Dim cmd As Short
	If (SlotNum == 1) Then
		cmd = COREDATA_SLOT_1 'COREDATA_FLAG_SHIRT ' 78
	Else If (SlotNum == 2) Then
		cmd = COREDATA_SLOT_2 'COREDATA_FLAG_PANTS ' 79
	Else 
		LogBleError("CI_CoreInterface - BuildWriteCalibrationFlagFrame - Invalid Slot Number")
		Return Null
	End If
	Dim PayloadInt() As Byte = IntToLEBytes(Value)
	Dim PayloadByte(1) As Byte
	PayloadByte(0) = PayloadInt(0)
	Return CmdDataWriteParam(cmd, PayloadByte)
End Sub


