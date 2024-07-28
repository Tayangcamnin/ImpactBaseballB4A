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
	For Each OneSensorSample As SensorSampleData In DestData.TopSensorSampleList
		DestData.TopSensorSampleList.Add(CloneSensorSampleData(OneSensorSample))
	Next

	DestData.BottomSensorSampleList.Clear
	For Each OneSensorSample As SensorSampleData In DestData.BottomSensorSampleList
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
	
	'SessMotion = Rnd(AppConsts.MOTION_FIRST_VALUE, AppConsts.MOTION_LAST_VALUE+1)
	Dim SessVideoFileName As String = SESSION_DEFAULT_VIDEO_FILE_NAME
	Dim SessDateTimeTicks As Long = DateTime.Now
	Sess.SetAllExceptSamples(SessId, SessName, SessHanded, SessMotion, Ath.GetAthleteId, SessVideoFileName, SessDateTimeTicks) 
	
	
	
	'Dim TopOffsetTickArr(NumSamples) As Int
	'Dim BottomOffsetTickArr(NumSamples) As Int
	
	Dim SampleCount As Int
	Dim AvgTicksBetweenSamples As Long = DateTime.TicksPerSecond / SamplesPerSec
	Dim GiveOrTakeTicks As Int = 5
	
	For SampleCount = 0 To NumSamples - 1
		Dim SensorSampTop As SensorSampleData = SensorSampleDataCreateRandom(Sess.SESSION_TOP_NUM_SENSORS)
		
		' Update the time stamp to look like there is time between samples.
		SensorSampTop.SampleDateTimeTick = (SessDateTimeTicks + (AvgTicksBetweenSamples * (SampleCount+1))) + Rnd(0-GiveOrTakeTicks, GiveOrTakeTicks+1)
		
		' Add to the list
		TopSampleList.Add(SensorSampTop)

		Dim SensorSampBottom As SensorSampleData = SensorSampleDataCreateRandom(Sess.SESSION_BOTTOM_NUM_SENSORS)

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