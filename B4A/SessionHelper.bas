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
	Public Const TOP_SEN_FIRST As Int  = 0  ' First sensor
	Public Const TOP_SEN_INVALID As Int = -1 ' an invalid Sensor ID
	
	Public Const TOP_SEN_LF_LOW_AB As Int  = TOP_SEN_FIRST + 0 ' 1 in doc, aka oblique.......... Left Lower Ab
	Public Const TOP_SEN_RT_LOW_AB As Int  = TOP_SEN_FIRST + 1 ' 2 in doc, aka oblique.......... Right Lower Ab
	' What is    TOP_SEN_XXXXXXX As Int      TOP_SEN_FIRST + 2 ' 3 in doc?
	Public Const TOP_SEN_RT_UP_AB As Int   = TOP_SEN_FIRST + 3 ' 4 in doc, aka just ab.......... Right Upper Ab
	Public Const TOP_SEN_RT_BICEPT As Int  = TOP_SEN_FIRST + 4 ' 5 in doc, Pitching only........ Right Bicept
	Public Const TOP_SEN_RT_PECK As Int    = TOP_SEN_FIRST + 4 ' 5 in doc, Hitting only......... Right Peck
	Public Const TOP_SEN_RT_FOREARM As Int = TOP_SEN_FIRST + 5 ' 6 in doc....................... Right Forearm
	Public Const TOP_SEN_RT_TRAP As Int    = TOP_SEN_FIRST + 6 ' 7 in doc. Hitting Only......... Right Trap
	Public Const TOP_SEN_RT_TRICEPT As Int = TOP_SEN_FIRST + 6 ' 7 in doc. Pitching Only........ Right Tricept
	Public Const TOP_SEN_RT_DELT As Int    = TOP_SEN_FIRST + 7 ' 8 in doc....................... Right Deltoid
	' What is    TOP_SEN_XXXXXXX As Int      TOP_SEN_FIRST + 8 ' 9 in doc?
	Public Const TOP_SEN_LF_TRAP As Int    = TOP_SEN_FIRST + 9 ' 10 in doc. Hitting Only........ Left Trap
	Public Const TOP_SEN_LF_TRICEPT As Int = TOP_SEN_FIRST + 9 ' 10 in doc. Pitching Only....... Left Tricept
	Public Const TOP_SEN_LF_DELT As Int    = TOP_SEN_FIRST + 10 ' 11 in doc..................... Left Deltoid
	' What is    TOP_SEN_XXXXXXX As Int      TOP_SEN_FIRST + 11 ' 12 in doc?
	Public Const TOP_SEN_LF_FOREARM As Int = TOP_SEN_FIRST + 12 ' 13 in doc..................... Left Forearm
	Public Const TOP_SEN_LF_BICEPT As Int  = TOP_SEN_FIRST + 13 ' 14 in doc, Pitching Only...... Left Bicept
	Public Const TOP_SEN_LF_PECK As Int    = TOP_SEN_FIRST + 13 ' 14 in doc, Hitting Only....... Left Peck
	Public Const TOP_SEN_LF_UP_AB As Int   = TOP_SEN_FIRST + 14 ' 15 in doc, aka just ab ....... Left Upper Ab
	' What is    TOP_SEN_XXXXXXX As Int      TOP_SEN_FIRST + 15 ' 16 in doc?
								   
	Public Const TOP_SEN_LAST As Int  = SESSION_TOP_NUM_SENSORS-1        ' last muscle,  but its unknown
	Public Const TOP_SEN_COUNT As Int = TOP_SEN_LAST - TOP_SEN_FIRST + 1 ' number of muscles


	' Bottom Sensor muscle definitions
	' These can be used as indcies into the data values in the
	' Bottom SensorList in the session.  Note a few of the sensor values
	' only apply to hitting or only to pitching motions
	' so the type of session must be known in order to translate the sensor
	' values to appropriate muscles
	Public Const BOT_SEN_FIRST As Int  = 0  ' First sensor
	Public Const BOT_SEN_INVALID As Int = -1 ' an invalid Sensor ID
	
	' What is    BOT_SEN_XXXXXXX As Int         BOT_SEN_FIRST + 0 ' 1 in doc?
	Public Const BOT_SEN_RT_THIGH As Int      = BOT_SEN_FIRST + 1 ' 2 in doc. AKA Rectus Femoris.. Right Thigh
	Public Const BOT_SEN_LF_BACK_THIGH As Int = BOT_SEN_FIRST + 2 ' 3 in doc. AKA Femoris in doc.. Left Back Thigh
	Public Const BOT_SEN_RT_TIB As Int        = BOT_SEN_FIRST + 3 ' 4 in doc, Pitching only ...... Right Tibialis
	Public Const BOT_SEN_RT_CALF As Int       = BOT_SEN_FIRST + 4 ' 5 in doc, Pitching only ...... Right Calf
	Public Const BOT_SEN_RT_BACK_THIGH As Int = BOT_SEN_FIRST + 5 ' 6 in doc. AKA Femoris in doc.. Right Back thigh
	Public Const BOT_SEN_LF_GLUTE As Int      = BOT_SEN_FIRST + 6 ' 7 in doc...................... Left Glute
	Public Const BOT_SEN_RT_GLUTE As Int      = BOT_SEN_FIRST + 7 ' 8 in doc...................... Right Glute
	Public Const BOT_SEN_LF_TIB As Int        = BOT_SEN_FIRST + 8 ' 9 in doc, Pitching only....... Left Tibialis
	Public Const BOT_SEN_LF_THIGH As Int      = BOT_SEN_FIRST + 9 ' 10 in doc AKA Rectus Femoris.. Left Thigh
	' What is    BOT_SEN_XXXXXXX As Int         BOT_SEN_FIRST + 10 '11 in doc?
	Public Const BOT_SEN_LF_CALF As Int       = BOT_SEN_FIRST + 11 '12 in doc, Pitching only ..... Left Calf
	' What is    BOT_SEN_XXXXXXX As Int         BOT_SEN_FIRST + 12 '13 in doc?
	' What is    BOT_SEN_XXXXXXX As Int         BOT_SEN_FIRST + 13 '14 in doc?
	' What is    BOT_SEN_XXXXXXX As Int         BOT_SEN_FIRST + 14 '15 in doc?
	' What is    BOT_SEN_XXXXXXX As Int         BOT_SEN_FIRST + 15 '16 in doc?
	
	Public Const BOT_SEN_LAST As Int  = SESSION_TOP_NUM_SENSORS-1        ' last muscle, but its known
	Public Const BOT_SEN_COUNT As Int = BOT_SEN_LAST - BOT_SEN_FIRST + 1 ' number of sensors
	
	Private TopSensorToFrontAvatarHittingMap As Map
	Private TopSensorToFrontAvatarPitchingMap As Map
	Private TopSensorToBackAvatarHittingMap As Map
	Private TopSensorToBackAvatarPitchingMap As Map

	Private BottomSensorToFrontAvatarHittingMap As Map
	Private BottomSensorToFrontAvatarPitchingMap As Map
	Private BottomSensorToBackAvatarHittingMap As Map
	Private BottomSensorToBackAvatarPitchingMap As Map
	
End Sub

Public Sub InitSessionHelper
	
	' Top sensor to front avatar map for HITTING
	If (Not(TopSensorToFrontAvatarHittingMap.IsInitialized)) Then
		TopSensorToFrontAvatarHittingMap.Initialize
		TopSensorToFrontAvatarHittingMap.Put(TOP_SEN_LF_LOW_AB, FrontAvatarHelper.FT_LF_LOW_AB)
		TopSensorToFrontAvatarHittingMap.Put(TOP_SEN_RT_LOW_AB, FrontAvatarHelper.FT_RT_LOW_AB)
		TopSensorToFrontAvatarHittingMap.Put(TOP_SEN_RT_UP_AB, FrontAvatarHelper.FT_RT_UP_AB)
		TopSensorToFrontAvatarHittingMap.Put(TOP_SEN_RT_PECK, FrontAvatarHelper.FT_RT_PECK)
		TopSensorToFrontAvatarHittingMap.Put(TOP_SEN_RT_FOREARM, FrontAvatarHelper.FT_RT_FOREARM)
		TopSensorToFrontAvatarHittingMap.Put(TOP_SEN_RT_DELT, FrontAvatarHelper.FT_RT_DELT)
		TopSensorToFrontAvatarHittingMap.Put(TOP_SEN_LF_DELT, FrontAvatarHelper.FT_LF_DELT)
		TopSensorToFrontAvatarHittingMap.Put(TOP_SEN_LF_FOREARM, FrontAvatarHelper.FT_LF_FOREARM)
		TopSensorToFrontAvatarHittingMap.Put(TOP_SEN_LF_PECK, FrontAvatarHelper.FT_LF_PECK)
		TopSensorToFrontAvatarHittingMap.Put(TOP_SEN_LF_UP_AB, FrontAvatarHelper.FT_LF_UP_AB)
	End If
	
	' Top Sensor to front avatar map for PITCHING
	If (Not(TopSensorToFrontAvatarPitchingMap.IsInitialized)) Then
		TopSensorToFrontAvatarPitchingMap.Initialize
		TopSensorToFrontAvatarPitchingMap.Put(TOP_SEN_LF_BICEPT, FrontAvatarHelper.FT_LF_BICEPT)
		TopSensorToFrontAvatarPitchingMap.Put(TOP_SEN_RT_BICEPT, FrontAvatarHelper.FT_RT_BICEPT)
		TopSensorToFrontAvatarPitchingMap.Put(TOP_SEN_RT_UP_AB, FrontAvatarHelper.FT_RT_UP_AB)
		TopSensorToFrontAvatarPitchingMap.Put(TOP_SEN_RT_FOREARM, FrontAvatarHelper.FT_RT_FOREARM)
		TopSensorToFrontAvatarPitchingMap.Put(TOP_SEN_RT_DELT, FrontAvatarHelper.FT_RT_DELT)
		TopSensorToFrontAvatarPitchingMap.Put(TOP_SEN_LF_DELT, FrontAvatarHelper.FT_LF_DELT)
		TopSensorToFrontAvatarPitchingMap.Put(TOP_SEN_LF_FOREARM, FrontAvatarHelper.FT_LF_FOREARM)
		TopSensorToFrontAvatarPitchingMap.Put(TOP_SEN_LF_UP_AB, FrontAvatarHelper.FT_LF_UP_AB)
	End If

	' Bottom Sensor to front avatar map for HITTING
	If (Not(BottomSensorToFrontAvatarHittingMap.IsInitialized)) Then
		BottomSensorToFrontAvatarHittingMap.Initialize
		BottomSensorToFrontAvatarHittingMap.Put(BOT_SEN_RT_THIGH, FrontAvatarHelper.FT_RT_THIGH)
		BottomSensorToFrontAvatarHittingMap.Put(BOT_SEN_LF_THIGH, FrontAvatarHelper.FT_LF_THIGH)
	End If

	' Bottom Sensor to front avatar map for PITCHING
	If (Not(BottomSensorToFrontAvatarPitchingMap.IsInitialized)) Then
		BottomSensorToFrontAvatarPitchingMap.Initialize
		BottomSensorToFrontAvatarPitchingMap.Put(BOT_SEN_RT_THIGH, FrontAvatarHelper.FT_RT_THIGH)
		BottomSensorToFrontAvatarPitchingMap.Put(BOT_SEN_LF_THIGH, FrontAvatarHelper.FT_LF_THIGH)
		BottomSensorToFrontAvatarPitchingMap.Put(BOT_SEN_RT_TIB, FrontAvatarHelper.FT_RT_TIB)
		BottomSensorToFrontAvatarPitchingMap.Put(BOT_SEN_LF_TIB, FrontAvatarHelper.FT_LF_TIB)
	End If

	' Top Sensor to back avatar for HITTING
	If (Not(TopSensorToBackAvatarHittingMap.IsInitialized)) Then
		TopSensorToBackAvatarHittingMap.Initialize
		TopSensorToBackAvatarHittingMap.Put(TOP_SEN_RT_TRAP, BackAvatarHelper.BK_RT_TRAP)
		TopSensorToBackAvatarHittingMap.Put(TOP_SEN_LF_TRAP, BackAvatarHelper.BK_LF_TRAP)
	End If
	
	
	'Top Sensor to back avatar for PITCHING
	If (Not(TopSensorToBackAvatarPitchingMap.IsInitialized)) Then
		TopSensorToBackAvatarPitchingMap.Initialize
		TopSensorToBackAvatarPitchingMap.Put(TOP_SEN_RT_TRICEPT, BackAvatarHelper.BK_RT_TRICEPT)
		TopSensorToBackAvatarPitchingMap.Put(TOP_SEN_LF_TRICEPT, BackAvatarHelper.BK_LF_TRICEPT)
	End If
	
	' Bottom Sensor to back avatar HITTING
	If (Not(BottomSensorToBackAvatarHittingMap.IsInitialized)) Then
		BottomSensorToBackAvatarHittingMap.Initialize
		BottomSensorToBackAvatarHittingMap.Put(BOT_SEN_RT_GLUTE, BackAvatarHelper.BK_RT_GLUTE)
		BottomSensorToBackAvatarHittingMap.Put(BOT_SEN_LF_GLUTE, BackAvatarHelper.BK_LF_GLUTE)
		BottomSensorToBackAvatarHittingMap.Put(BOT_SEN_RT_THIGH, BackAvatarHelper.BK_RT_THIGH)
		BottomSensorToBackAvatarHittingMap.Put(BOT_SEN_LF_THIGH, BackAvatarHelper.BK_LF_THIGH)

	End If
	
	' Bottom Sensor to Back Avatar PITCHING
	If (Not(BottomSensorToBackAvatarPitchingMap.IsInitialized)) Then
		BottomSensorToBackAvatarPitchingMap.Initialize
		BottomSensorToBackAvatarPitchingMap.Put(BOT_SEN_RT_GLUTE, BackAvatarHelper.BK_RT_GLUTE)
		BottomSensorToBackAvatarPitchingMap.Put(BOT_SEN_LF_GLUTE, BackAvatarHelper.BK_LF_GLUTE)
		BottomSensorToBackAvatarPitchingMap.Put(BOT_SEN_RT_THIGH, BackAvatarHelper.BK_RT_THIGH)
		BottomSensorToBackAvatarPitchingMap.Put(BOT_SEN_LF_THIGH, BackAvatarHelper.BK_LF_THIGH)
		BottomSensorToBackAvatarPitchingMap.Put(BOT_SEN_RT_CALF, BackAvatarHelper.BK_RT_CALF)
		BottomSensorToBackAvatarPitchingMap.Put(BOT_SEN_LF_CALF, BackAvatarHelper.BK_LF_CALF)
	End If

End Sub


' Translates the Top Sensor Id to a front avatar muscle Id if possible.
' if there is no corresponding front avatar muscle Id then FT_INVALID
' is returned
Public Sub MapHitterTopSensorIdToFrontAvatarMuscleId (TopSensorId As Int) As Int
	If (Not(TopSensorToFrontAvatarHittingMap.ContainsKey(TopSensorId))) Then
		Return FrontAvatarHelper.FT_INVALID
	End If
	Return TopSensorToFrontAvatarHittingMap.Get(TopSensorId)
End Sub

' Translates the Top Sensor Id to a front avatar muscle Id if possible.
' if there is no corresponding front avatar muscle Id then FT_INVALID
' is returned
Public Sub MapPitcherTopSensorIdToFrontAvatarMuscleId (TopSensorId As Int) As Int
	If (Not(TopSensorToFrontAvatarPitchingMap.ContainsKey(TopSensorId))) Then
		Return FrontAvatarHelper.FT_INVALID
	End If
	Return TopSensorToFrontAvatarPitchingMap.Get(TopSensorId)
End Sub

' Translates the Bottom Sensor Id to a front avatar muscle Id if possible.
' if there is no corresponding front avatar muscle Id then FT_INVALID
' is returned
Public Sub MapHitterBottomSensorIdToFrontAvatarMuscleId (BottomSensorId As Int) As Int
	If (Not(BottomSensorToFrontAvatarHittingMap.ContainsKey(BottomSensorId))) Then
		Return FrontAvatarHelper.FT_INVALID
	End If
	Return BottomSensorToFrontAvatarHittingMap.Get(BottomSensorId)
End Sub

' Translates the Top Sensor Id to a front avatar muscle Id if possible.
' if there is no corresponding front avatar muscle Id then FT_INVALID
' is returned
Public Sub MapPitcherBottomSensorIdToFrontAvatarMuscleId (BottomSensorId As Int) As Int
	If (Not(BottomSensorToFrontAvatarPitchingMap.ContainsKey(BottomSensorId))) Then
		Return FrontAvatarHelper.FT_INVALID
	End If
	Return BottomSensorToFrontAvatarPitchingMap.Get(BottomSensorId)
End Sub



' Translates the Top Sensor Id to a Back avatar muscle Id if possible.
' if there is no corresponding avatar muscle Id then FT_INVALID
' is returned
Public Sub MapHitterTopSensorIdToBackAvatarMuscleId (TopSensorId As Int) As Int
	If (Not(TopSensorToBackAvatarHittingMap.ContainsKey(TopSensorId))) Then
		Return BackAvatarHelper.BK_INVALID
	End If
	Return TopSensorToBackAvatarHittingMap.Get(TopSensorId)
End Sub

' Translates the Top Sensor Id to a back avatar muscle Id if possible.
' if there is no corresponding avatar muscle Id then FT_INVALID
' is returned
Public Sub MapPitcherTopSensorIdToBackAvatarMuscleId (TopSensorId As Int) As Int
	If (Not(TopSensorToBackAvatarPitchingMap.ContainsKey(TopSensorId))) Then
		Return BackAvatarHelper.BK_INVALID
	End If
	Return TopSensorToBackAvatarPitchingMap.Get(TopSensorId)
End Sub

' Translates the Bottom Sensor Id to a back avatar muscle Id if possible.
' if there is no corresponding avatar muscle Id then FT_INVALID
' is returned
Public Sub MapHitterBottomSensorIdToBackAvatarMuscleId (BottomSensorId As Int) As Int
	If (Not(BottomSensorToBackAvatarHittingMap.ContainsKey(BottomSensorId))) Then
		Return BackAvatarHelper.BK_INVALID
	End If
	Return BottomSensorToBackAvatarHittingMap.Get(BottomSensorId)
End Sub

' Translates the Top Sensor Id to a front avatar muscle Id if possible.
' if there is no corresponding avatar muscle Id then FT_INVALID
' is returned
Public Sub MapPitcherBottomSensorIdToBackAvatarMuscleId (BottomSensorId As Int) As Int
	If (Not(BottomSensorToBackAvatarPitchingMap.ContainsKey(BottomSensorId))) Then
		Return BackAvatarHelper.BK_INVALID
	End If
	Return BottomSensorToBackAvatarPitchingMap.Get(BottomSensorId)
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


' Create and return a single Sensor Sample Data
' filled with semi random values
' NumSensors is the number of sensor values for to add to the SensorValList 
' Returns the new instance or Null if error occured
Public Sub SensorSampleDataCreateRandom2(NumSensors As Int, PeakValueList As List, PercentToPeakList As List) As SensorSampleData
	If ((PeakValueList.Size <> NumSensors) Or (PercentToPeakList.Size <> NumSensors)) Then
		Return Null
	End If
	
	Dim SensorSamp As SensorSampleData = SensorSampleDataCreateAndInitialize
	SensorSamp.HeartRate = Rnd(50, 80)
	SensorSamp.RespitoryRate = Rnd(10, 30)
	SensorSamp.SampleDateTimeTick = DateTime.Now
	Dim Index As Int
	For Index = 0 To NumSensors - 1
		Dim Peak As Int = PeakValueList.Get(Index)
		Dim PercentToPeak As Float = PercentToPeakList.Get(Index)
		Dim OneVal As Int = Round(PercentToPeak * Peak)
		If (PercentToPeak > 1.0) Then
			OneVal = Max(0, Round(Peak - ((PercentToPeak - 1.0) * Peak)))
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
	
	Dim SessId As String = AppConsts.SESSION_INVALID_ID
	Dim SessName As String = "My Session " & Rnd(0, 1000)
	Dim SessHanded As Int = Rnd(AppConsts.HANDED_FIRST_VALUE, AppConsts.HANDED_LAST_VALUE+1)
	Dim SessMotion As Int
	If (Ath.IsMotionPitching) Then
		SessMotion = AppConsts.MOTION_PITCHING
	Else
		SessMotion = AppConsts.MOTION_HITTING
	End If
	
	Dim SessVideoFileName As String = SESSION_DEFAULT_VIDEO_FILE_NAME
	Dim SessDateTimeTicks As Long = DateTime.Now
	Sess.SetAllExceptSamples(SessId, SessName, SessHanded, SessMotion, Ath.GetAthleteId, SessVideoFileName, SessDateTimeTicks)
	
	Dim SampleCount As Int
	Dim AvgTicksBetweenSamples As Long = DateTime.TicksPerSecond / SamplesPerSec
	Dim GiveOrTakeTicks As Int = 5
	
	
	Dim PeakTopValueList As List
	Dim PeakTopTimePercent As List
	Dim PeakBotValueList As List
	Dim PeakBotTimePercent As List
	PeakTopValueList.Initialize
	PeakTopTimePercent.Initialize
	PeakBotValueList.Initialize
	PeakBotTimePercent.Initialize
	For TopSensorCounter = 0 To SESSION_TOP_NUM_SENSORS - 1
		
		' Set a peak value for this sensor 
		Dim OneTopPeakVal As Int = Rnd(50, 96)
		PeakTopValueList.Add(OneTopPeakVal)
		
		' Set a percentage through the session at which the peak should be hit.
		PeakTopTimePercent.Add((Rnd(35, 75)/100))
	Next

	For BotSensorCounter = 0 To SESSION_BOTTOM_NUM_SENSORS - 1
		
		' Set a peak value for this sensor
		Dim OneBotPeakVal As Int = Rnd(50, 96)
		PeakBotValueList.Add(OneBotPeakVal)
		
		' Set a percentage through the session at which the peak should be hit.
		PeakBotTimePercent.Add((Rnd(35, 75)/100))
	Next


	
	For SampleCount = 0 To NumSamples - 1
			
		Dim PercentOfSession As Float = SampleCount / NumSamples
		
		Dim TopPercentOfPeakList As List
		TopPercentOfPeakList.Initialize
		Dim TopSensorIndex As Int
		For TopSensorIndex = 0 To SESSION_TOP_NUM_SENSORS - 1
			Dim PercentOfOnePeakTop As Float = PercentOfSession / PeakTopTimePercent.Get(TopSensorIndex)
			TopPercentOfPeakList.Add(PercentOfOnePeakTop)
		Next
		
		Dim SensorSampTop As SensorSampleData = SensorSampleDataCreateRandom2(SESSION_TOP_NUM_SENSORS, PeakTopValueList, TopPercentOfPeakList)
		
		' Update the time stamp to look like there is time between samples.
		SensorSampTop.SampleDateTimeTick = (SessDateTimeTicks + (AvgTicksBetweenSamples * (SampleCount+1))) + Rnd(0-GiveOrTakeTicks, GiveOrTakeTicks+1)
		
		' Add to the list
		TopSampleList.Add(SensorSampTop)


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

		BottomSampleList.Add(SensorSampBottom)

	' NPS DEBUG.  keep the array of time offets just to examine
		'TopOffsetTickArr(SampleCount) = SensorSampTop.SampleDateTimeTick - SessDateTimeTicks
		'BottomOffsetTickArr(SampleCount) = SensorSampBottom.SampleDateTimeTick - SessDateTimeTicks
	Next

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
	
	Dim SessVideoFileName As String = SESSION_DEFAULT_VIDEO_FILE_NAME
	Dim SessDateTimeTicks As Long = DateTime.Now
	Sess.SetAllExceptSamples(SessId, SessName, SessHanded, SessMotion, Ath.GetAthleteId, SessVideoFileName, SessDateTimeTicks) 
	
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
		
		' NPS DEBUG.  keep the array of time offets just to examine
		'TopOffsetTickArr(SampleCount) = SensorSampTop.SampleDateTimeTick - SessDateTimeTicks
		'BottomOffsetTickArr(SampleCount) = SensorSampBottom.SampleDateTimeTick - SessDateTimeTicks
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