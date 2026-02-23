B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=12.8
@EndOfDesignText@
Sub Class_Globals

	' Each Session contains 1 SessionData instance
	'   Each SessionData Contains 
	'     General header type info for the session (name/id/motion/session start date/time etc) 
	'     TopSensorList that contains a list of SensorSampleData.  Each sample data contains
	'       SampleDateTimeTick the offset from session start,
	'       HeartRate the athletes HR at the time of sample
	'       RespitoryRate: the ahtletes RR at the time of sample
	'       SensorValList: List of 15 Int values, one for each sensor in top garment the index defines which sensor the value came from
	'     BottomSensorList that contains a list of SensorSampleData.  Each sample data contains
	'       SampleDateTimeTick the offset from session start,
	'       HeartRate the athletes HR at the time of sample
	'       RespitoryRate: the ahtletes RR at the time of sample
	'       SensorValList: List of 15 Int values, one for each sensor in top garment the index defines which sensor the value came from

	Type SessionData (SessionDataVer As Int, SessionId As String, SessionName As String, SessionHanded As Int, SessionMotion As Int, _
	                  AthleteId As String, SessionVideoFileName As String, SessionDateTimeTicks As Long, TopSensorSampleList As List, BottomSensorSampleList As List)
	Private Data As SessionData
	
	Type SensorSampleData (SampleDateTimeTick As Long, HeartRate As Int, RespitoryRate As Int, SensorValList As List)
	
	Private TopConstRateSampleList As List
	Private BottomConstRateSampleList As List
	
	Private TopMovingAvgSampleList As List
	Private BottomMovingAvgSampleList As List
	
	Private TopEnhancedSampleList As List
	Private BottomEnhancedSampleList As List
	
	Private SESSION_MOTION_PITCHING As Int' = AppConsts.MOTION_PITCHING
	Private SESSION_MOTION_HITTING As Int' = AppConsts.MOTION_HITTING
	Private SESSION_MOTION_NOT_SET As Int' = AppConsts.MOTION_UNKNOWN

	Private SESSION_RIGHT_HANDED As Int' = AppConsts.HANDED_RIGHT
	Private SESSION_LEFT_HANDED As Int' = AppConsts.HANDED_LEFT
	Private SESSION_HANDED_NOT_SET As Int '= AppConsts.HANDED_UNKNOWN
	
	Private Const SESSION_DATE_TIME_TICKS_NOT_SET As Long = -1

	
	'''''''  These items are calculated During Analysis
	' Set to true after session has been analyzed
	Private AnalyzeRawDone As Boolean = False
	
	Private AnalyzeEnhancedDone As Boolean = False
	
	' The number of ticks that the session lasted based on the
	' time of the first and last sample.
	Private SessionDurationTicks As Long = -1
	
	' This is a Sensor sample that contains all the max values 
	' for the session.  So the HeartRate value in here will be the max 
	' heart rate reported by the top core during this session.
	Private TopMaxSensorSample As SensorSampleData
	Private BottomMaxSensorSample As SensorSampleData

	Private TopMinSensorSample As SensorSampleData
	Private BottomMinSensorSample As SensorSampleData
	
	Private TopAvgSensorSample As SensorSampleData
	Private BottomAvgSensorSample As SensorSampleData
	
	
	Private TopMaxSensorSampleEnhanced As SensorSampleData
	Private BottomMaxSensorSampleEnhanced As SensorSampleData

	Private TopMinSensorSampleEnhanced As SensorSampleData
	Private BottomMinSensorSampleEnhanced As SensorSampleData
	
	Private TopAvgSensorSampleEnhanced As SensorSampleData
	Private BottomAvgSensorSampleEnhanced As SensorSampleData
	
	' Map of key->val where key is a string and val is simple type depending on 
	' which key it could be an int or string etc.
	' This is intended to hold extra info that wasn't included in the 
	' original SessionData struct but needs to be stored and read with
	' the session
	Private ExtendedDataMap As Map

End Sub

'Initializes the object.
Public Sub Initialize
	
	SESSION_MOTION_PITCHING = AppConsts.MOTION_PITCHING
	SESSION_MOTION_HITTING = AppConsts.MOTION_HITTING
	SESSION_MOTION_NOT_SET  = AppConsts.MOTION_UNKNOWN

	SESSION_RIGHT_HANDED = AppConsts.HANDED_RIGHT
	SESSION_LEFT_HANDED = AppConsts.HANDED_LEFT
	SESSION_HANDED_NOT_SET = AppConsts.HANDED_UNKNOWN

	Data.Initialize
	Data.SessionDataVer = AppConsts.SESSION_DATA_VER_CUR
	Data.SessionId = AppConsts.SESSION_INVALID_ID
	Data.SessionName = ""
	Data.SessionHanded = SESSION_HANDED_NOT_SET
	Data.SessionMotion = SESSION_MOTION_NOT_SET
	Data.AthleteId = AppConsts.ATHLETE_INVALID_ID
	Data.SessionVideoFileName = SessionHelper.SESSION_DEFAULT_VIDEO_FILE_NAME
	Data.SessionDateTimeTicks = SESSION_DATE_TIME_TICKS_NOT_SET
	ExtendedDataMap.Initialize
	'SetSensorConfigVer(AppConsts.SENSOR_CONFIG_VERSION_DEFAULT)
	
	TopConstRateSampleList.Initialize
	BottomConstRateSampleList.Initialize
	TopMovingAvgSampleList.Initialize
	BottomMovingAvgSampleList.Initialize
	TopEnhancedSampleList.Initialize
	BottomEnhancedSampleList.Initialize
	
	Dim BottomList As List
	BottomList.Initialize
	Data.BottomSensorSampleList = BottomList
	
	Dim TopList As List
	TopList.Initialize
	Data.TopSensorSampleList = TopList
	
	
	TopMaxSensorSample = SessionHelper.SensorSampleDataCreateAndInitialize
	BottomMaxSensorSample = SessionHelper.SensorSampleDataCreateAndInitialize
	TopMinSensorSample = SessionHelper.SensorSampleDataCreateAndInitialize
	BottomMinSensorSample = SessionHelper.SensorSampleDataCreateAndInitialize
	TopAvgSensorSample = SessionHelper.SensorSampleDataCreateAndInitialize
	BottomAvgSensorSample = SessionHelper.SensorSampleDataCreateAndInitialize
	
	ClearSensorSample(TopMaxSensorSample, SessionHelper.SESSION_TOP_NUM_SENSORS, False)
	ClearSensorSample(BottomMaxSensorSample, SessionHelper.SESSION_BOTTOM_NUM_SENSORS, False)
	ClearSensorSample(TopMinSensorSample, SessionHelper.SESSION_TOP_NUM_SENSORS, True)
	ClearSensorSample(BottomMinSensorSample, SessionHelper.SESSION_BOTTOM_NUM_SENSORS, True)
	ClearSensorSample(TopAvgSensorSample, SessionHelper.SESSION_TOP_NUM_SENSORS, False)
	ClearSensorSample(BottomAvgSensorSample, SessionHelper.SESSION_BOTTOM_NUM_SENSORS, False)


	TopMaxSensorSampleEnhanced = SessionHelper.SensorSampleDataCreateAndInitialize
	BottomMaxSensorSampleEnhanced = SessionHelper.SensorSampleDataCreateAndInitialize
	TopMinSensorSampleEnhanced = SessionHelper.SensorSampleDataCreateAndInitialize
	BottomMinSensorSampleEnhanced = SessionHelper.SensorSampleDataCreateAndInitialize
	TopAvgSensorSampleEnhanced = SessionHelper.SensorSampleDataCreateAndInitialize
	BottomAvgSensorSampleEnhanced = SessionHelper.SensorSampleDataCreateAndInitialize

	ClearSensorSample(TopMaxSensorSampleEnhanced, SessionHelper.SESSION_TOP_NUM_SENSORS, False)
	ClearSensorSample(BottomMaxSensorSampleEnhanced, SessionHelper.SESSION_BOTTOM_NUM_SENSORS, False)
	ClearSensorSample(TopMinSensorSampleEnhanced, SessionHelper.SESSION_TOP_NUM_SENSORS, True)
	ClearSensorSample(BottomMinSensorSampleEnhanced, SessionHelper.SESSION_BOTTOM_NUM_SENSORS, True)
	ClearSensorSample(TopAvgSensorSampleEnhanced, SessionHelper.SESSION_TOP_NUM_SENSORS, False)
	ClearSensorSample(BottomAvgSensorSampleEnhanced, SessionHelper.SESSION_BOTTOM_NUM_SENSORS, False)
	
'	
'	TopMaxSensorSample.Initialize
'	Dim TopEmptyValList As List
'	TopEmptyValList.Initialize
'	TopMaxSensorSample.SensorValList = TopEmptyValList
'	TopMaxSensorSample.HeartRate = 0
'	TopMaxSensorSample.RespitoryRate = 0
'	TopMaxSensorSample.SampleDateTimeTick = 0
'	
'	BottomMaxSensorSample.Initialize
'	Dim BottomEmptyValList As List
'	BottomEmptyValList.Initialize
'	BottomMaxSensorSample.SensorValList = BottomEmptyValList
'	BottomMaxSensorSample.HeartRate = 0
'	BottomMaxSensorSample.RespitoryRate = 0
'	BottomMaxSensorSample.SampleDateTimeTick = 0
'	
'	
'	TopMinSensorSample.Initialize
'	Dim TopMinEmptyValList As List
'	TopMinEmptyValList.Initialize
'	TopMinSensorSample.SensorValList = TopMinEmptyValList
'	TopMinSensorSample.HeartRate = 9999 		' start at arbitrary large number 
'	TopMinSensorSample.RespitoryRate = 9999     ' start at arbitrary large number
'	TopMinSensorSample.SampleDateTimeTick = 0
'	
'	BottomMinSensorSample.Initialize
'	Dim BotMinEmptyValList As List
'	BotMinEmptyValList.Initialize
'	BottomMinSensorSample.SensorValList = BotMinEmptyValList
'	BottomMinSensorSample.HeartRate = 9999 		' start at arbitrary large number
'	BottomMinSensorSample.RespitoryRate = 9999     ' start at arbitrary large number
'	BottomMinSensorSample.SampleDateTimeTick = 0
'
'
'	TopAvgSensorSample.Initialize
'	Dim TopAvgEmptyValList As List
'	TopAvgEmptyValList.Initialize
'	TopAvgSensorSample.SensorValList = TopAvgEmptyValList
'	TopAvgSensorSample.HeartRate = 0 		' start at arbitrary large number
'	TopAvgSensorSample.RespitoryRate = 0     ' start at arbitrary large number
'	TopAvgSensorSample.SampleDateTimeTick = 0
'
'	BottomAvgSensorSample.Initialize
'	Dim BotAvgEmptyValList As List
'	BotAvgEmptyValList.Initialize
'	BottomAvgSensorSample.SensorValList = BotAvgEmptyValList
'	BottomAvgSensorSample.HeartRate = 0 		' start at arbitrary large number
'	BottomAvgSensorSample.RespitoryRate = 0     ' start at arbitrary large number
'	BottomAvgSensorSample.SampleDateTimeTick = 0

	
End Sub

' Clear the entire session including all samples
Public Sub Clear
	Data.SessionDataVer = AppConsts.SESSION_DATA_VER_CUR
	Data.SessionId = AppConsts.SESSION_INVALID_ID
	Data.SessionName = ""
	Data.SessionHanded = SESSION_HANDED_NOT_SET
	Data.SessionMotion = SESSION_MOTION_NOT_SET
	Data.AthleteId = AppConsts.ATHLETE_INVALID_ID
	Data.SessionVideoFileName = SessionHelper.SESSION_DEFAULT_VIDEO_FILE_NAME
	Data.SessionDateTimeTicks = SESSION_DATE_TIME_TICKS_NOT_SET
	Data.BottomSensorSampleList.Clear
	Data.TopSensorSampleList.Clear
	TopConstRateSampleList.Clear
	BottomConstRateSampleList.Clear
	TopMovingAvgSampleList.Clear
	BottomMovingAvgSampleList.Clear
	TopEnhancedSampleList.Clear
	BottomEnhancedSampleList.Clear
	
	'ClearMaxSensorSamples
	'ClearMinSensorSamples
	'ClearAvgSensorSamples
	ClearSensorSample(TopMaxSensorSample, SessionHelper.SESSION_TOP_NUM_SENSORS, False)
	ClearSensorSample(BottomMaxSensorSample, SessionHelper.SESSION_BOTTOM_NUM_SENSORS, False)
	ClearSensorSample(TopMinSensorSample, SessionHelper.SESSION_TOP_NUM_SENSORS, True)
	ClearSensorSample(BottomMinSensorSample, SessionHelper.SESSION_BOTTOM_NUM_SENSORS, True)
	ClearSensorSample(TopAvgSensorSample, SessionHelper.SESSION_TOP_NUM_SENSORS, False)
	ClearSensorSample(BottomAvgSensorSample, SessionHelper.SESSION_BOTTOM_NUM_SENSORS, False)
	
	ClearSensorSample(TopMaxSensorSampleEnhanced, SessionHelper.SESSION_TOP_NUM_SENSORS, False)
	ClearSensorSample(BottomMaxSensorSampleEnhanced, SessionHelper.SESSION_BOTTOM_NUM_SENSORS, False)
	ClearSensorSample(TopMinSensorSampleEnhanced, SessionHelper.SESSION_TOP_NUM_SENSORS, True)
	ClearSensorSample(BottomMinSensorSampleEnhanced, SessionHelper.SESSION_BOTTOM_NUM_SENSORS, True)
	ClearSensorSample(TopAvgSensorSampleEnhanced, SessionHelper.SESSION_TOP_NUM_SENSORS, False)
	ClearSensorSample(BottomAvgSensorSampleEnhanced, SessionHelper.SESSION_BOTTOM_NUM_SENSORS, False)
	
	AnalyzeRawDone = False
	AnalyzeEnhancedDone = False
	
End Sub


'Private Sub ClearMaxSensorSamples
'	TopMaxSensorSample = SessionHelper.SensorSampleDataCreateAndInitialize
'	ClearSensorSample(TopMaxSensorSample, SessionHelper.SESSION_TOP_NUM_SENSORS, False)
'	
'	BottomMaxSensorSample = SessionHelper.SensorSampleDataCreateAndInitialize
'	ClearSensorSample(BottomMaxSensorSample, SessionHelper.SESSION_BOTTOM_NUM_SENSORS, False)
'	
'	AnalyzeDone = False
'End Sub
'
'Private Sub ClearMinSensorSamples
'	TopMinSensorSample = SessionHelper.SensorSampleDataCreateAndInitialize
'	ClearSensorSample(TopMinSensorSample, SessionHelper.SESSION_TOP_NUM_SENSORS, True)
'	
'	BottomMinSensorSample = SessionHelper.SensorSampleDataCreateAndInitialize
'	ClearSensorSample(BottomMinSensorSample, SessionHelper.SESSION_BOTTOM_NUM_SENSORS, True)
'	
'	AnalyzeDone = False
'End Sub
'	
'Private Sub ClearAvgSensorSamples
'	TopAvgSensorSample = SessionHelper.SensorSampleDataCreateAndInitialize
'	ClearSensorSample(TopAvgSensorSample, SessionHelper.SESSION_TOP_NUM_SENSORS, False)
'	
'	BottomAvgSensorSample = SessionHelper.SensorSampleDataCreateAndInitialize
'	ClearSensorSample(BottomAvgSensorSample, SessionHelper.SESSION_BOTTOM_NUM_SENSORS, False)
'	
'	AnalyzeDone = False
'End Sub



' Sets entire session except the Top and Bottom sensor sample lists to a copy of the values passed in
' Top and Bottom sensor sample lists will remain unchanged.
' Returns True if works or false if doesn't
Public Sub SetAllExceptSamples (InSessionId As String, InSessionName As String, InSessionHanded As Int, InSessionMotion As Int, _
	               				InAthleteId As String, InSessionDateTimeTicks As Long, InSessSensorConfigVer As Int) As Boolean
	Data.SessionDataVer = AppConsts.SESSION_DATA_VER_CUR
	Data.SessionId = InSessionId
	Data.SessionName = InSessionName
	Data.SessionHanded = InSessionHanded
	Data.SessionMotion = InSessionMotion
	Data.AthleteId = InAthleteId
	Data.SessionVideoFileName = SessionHelper.SESSION_DEFAULT_VIDEO_FILE_NAME
	Data.SessionDateTimeTicks = InSessionDateTimeTicks
	AnalyzeRawDone = False
	AnalyzeEnhancedDone = False
	SetSensorConfigVer(InSessSensorConfigVer)
	Return True
End Sub


Public Sub SetSensorConfigVer(SensorConfigVer As Int) As Boolean
	If ((SensorConfigVer < AppConsts.SENSOR_CONFIG_VER_FIRST) Or (SensorConfigVer > AppConsts.SENSOR_CONFIG_VER_LAST)) Then
		Return False
	End If
	
	If (Data.SessionDataVer <= AppConsts.SESSION_DATA_VER_ORIG) Then
		' no extended data in the original session data, we will convert it to the version with extended data
		Data.SessionDataVer = AppConsts.SESSION_DATA_VER_EXT
		If (Not(ExtendedDataMap.IsInitialized)) Then
			ExtendedDataMap.Initialize
		End If
	End If
	
	ExtendedDataMap.Put(SessionHelper.EXT_KEY_SESS_SENSOR_CONFIG_VER, SensorConfigVer)
	Return True
End Sub


Public Sub GetSensorConfigVer As Int
	If (Data.SessionDataVer <= AppConsts.SESSION_DATA_VER_ORIG) Then
		' no extended data here but we know sensor config for this was the dual garment
		Return AppConsts.SENSOR_CONFIG_VER_DUAL_GARMENT
	End If
	Dim SensorConfigVer As Int = AppConsts.SENSOR_CONFIG_VER_DUAL_GARMENT
	If (ExtendedDataMap.ContainsKey(SessionHelper.EXT_KEY_SESS_SENSOR_CONFIG_VER)) Then
		SensorConfigVer = ExtendedDataMap.Get(SessionHelper.EXT_KEY_SESS_SENSOR_CONFIG_VER)
	End If
	Return SensorConfigVer
End Sub


' Set the internal TopSensorSampleList to the list passed in.  
' Note: this does not make a copy of the list it just sets the internal 
'      list pointer to point to the one passed in
Public Sub SetTopSensorSampleList(NewList As List) 
	Data.TopSensorSampleList = NewList
	AnalyzeRawDone = False
	AnalyzeEnhancedDone = False
End Sub


' Gets a pointer to the internal TopSensorSampleList.
' Note: this does not make a copy of the list, it returns a pointer to 
'       the internal List.  For this reason the list that is returned shouldn't 
'       be modified, just read from
Public Sub GetTopSensorSampleList As List
	Return Data.TopSensorSampleList
End Sub

' Set the internal BottomSensorSampleList to the list passed in.  
' Note: this does not make a copy of the list it just sets the internal 
'      list pointer to point to the one passed in
Public Sub SetBottomSensorSampleList(NewList As List) 
	Data.BottomSensorSampleList = NewList
	AnalyzeRawDone = False
	AnalyzeEnhancedDone = False
End Sub

' Gets a pointer to the internal BottomSensorSampleList.
' Note: this does not make a copy of the list, it returns a pointer to 
'       the internal List.  For this reason the list that is returned shouldn't 
'       be modified, just read from
Public Sub GetBottomSensorSampleList As List
	Return Data.BottomSensorSampleList
End Sub


' Gets a pointer to the internal TopEnhancedSampleList.
' Note: this does not make a copy of the list, it returns a pointer to 
'       the internal List.  For this reason the list that is returned shouldn't 
'       be modified, just read from.
'       If the session hasn't been analyzed before it will be in order to enhance the samples
Public Sub GetTopEnhancedSampleList As List
	If (Not(AnalyzeEnhancedDone)) Then
		AnalyzeEnhanced
	End If
	'Return TopConstRateSampleList
	'Return TopMovingAvgSampleList
	Return TopEnhancedSampleList
End Sub


' Gets a pointer to the internal BottomEnhancedSampleList.
' Note: this does not make a copy of the list, it returns a pointer to 
'       the internal List.  For this reason the list that is returned shouldn't 
'       be modified, just read from.
'       If the session hasn't been analyzed before it will be in order to enhance the samples
Public Sub GetBottomEnhancedSampleList As List
	If (Not(AnalyzeEnhancedDone)) Then
		AnalyzeEnhanced
	End If
	'Return BottomConstRateSampleList
	'Return BottomMovingAvgSampleList
	Return BottomEnhancedSampleList
End Sub

' Copy values from SrcSess to DestSess. 
' Return true if worked or false if did not work
Private Sub CopySession(SrcSess As Session, DestSess As Session) As Boolean
	If ((SrcSess == Null) Or (SrcSess.IsInitialized == False) Or (DestSess == Null) Or (DestSess.IsInitialized == False)) Then
		Return False
	End If
	
	If (Not(SessionHelper.CopySessionData(SrcSess.Data, DestSess.Data))) Then
		' could not copy the session data to the DestSess.Data
		Return False
	End If
	
	DestSess.TopMaxSensorSample = SessionHelper.CloneSensorSampleData(SrcSess.TopMaxSensorSample)
	DestSess.BottomMaxSensorSample = SessionHelper.CloneSensorSampleData(SrcSess.BottomMaxSensorSample)

	DestSess.TopMinSensorSample = SessionHelper.CloneSensorSampleData(SrcSess.TopMinSensorSample)
	DestSess.BottomMinSensorSample = SessionHelper.CloneSensorSampleData(SrcSess.BottomMinSensorSample)

	DestSess.TopAvgSensorSample = SessionHelper.CloneSensorSampleData(SrcSess.TopAvgSensorSample)
	DestSess.BottomAvgSensorSample = SessionHelper.CloneSensorSampleData(SrcSess.BottomAvgSensorSample)


	DestSess.TopMaxSensorSampleEnhanced = SessionHelper.CloneSensorSampleData(SrcSess.TopMaxSensorSampleEnhanced)
	DestSess.BottomMaxSensorSampleEnhanced = SessionHelper.CloneSensorSampleData(SrcSess.BottomMaxSensorSampleEnhanced)

	DestSess.TopMinSensorSampleEnhanced = SessionHelper.CloneSensorSampleData(SrcSess.TopMinSensorSampleEnhanced)
	DestSess.BottomMinSensorSampleEnhanced = SessionHelper.CloneSensorSampleData(SrcSess.BottomMinSensorSampleEnhanced)

	DestSess.TopAvgSensorSampleEnhanced = SessionHelper.CloneSensorSampleData(SrcSess.TopAvgSensorSampleEnhanced)
	DestSess.BottomAvgSensorSampleEnhanced = SessionHelper.CloneSensorSampleData(SrcSess.BottomAvgSensorSampleEnhanced)

	DestSess.AnalyzeRawDone = SrcSess.AnalyzeRawDone
	DestSess.AnalyzeEnhancedDone = SrcSess.AnalyzeEnhancedDone
	
	DestSess.ExtendedDataMap.Clear
	For Each OneKey As String In SrcSess.ExtendedDataMap.Keys
		Dim OneValObj As Object = SrcSess.ExtendedDataMap.Get(OneKey)
		If (OneValObj <> Null) Then
			DestSess.ExtendedDataMap.Put(OneKey, OneValObj)
		End If
	Next
	
	Return True
End Sub


' Copy the passed SessionData to this instance's Session data
' also updates the SampleList to match
'Private Sub AssignSessionDataFrom(SrcSessData As SessionData) As Boolean
'	If (SessionHelper.CopySessionData(SrcSessData, Data) == False) Then
'		Return False
'	End If
'	
'	Return True
'End Sub

' Copy all values of the passed source session to this instance
Public Sub AssignFrom(Src As Session) As Boolean
	Return CopySession(Src, Me)
End Sub


' Create a copy of this session's SessionData instance and return it
'Private Sub GetSessionData() As SessionData
'	Dim RetData As SessionData
'	RetData.Initialize
'	If (SessionHelper.CopySessionData(Data, RetData) == False) Then
'		Return Null
'	End If
'	Return RetData
'End Sub

' Only public for setting after reading from file
Public Sub SetSessionDataPtr(DataPtr As SessionData)
	Data = DataPtr
End Sub

' Only public for saving to file.
Public Sub GetSessionDataPtr As SessionData
	Return Data
End Sub

' Only public for saving to file.
Public Sub GetExtendedDataMap As Map
	Return ExtendedDataMap
End Sub

' Only public for setting after reading from file
Public Sub SetExtendedDataMap(ExtMap As Map)
	ExtendedDataMap = ExtMap
End Sub


' Get the text to display to identify this session.  
' It could be the session name and or date etc It will be 
' suitable for displaying in a list.
' if error getting value or nothing has been set in this session 
' then will return null
Public Sub GetDisplayText() As String
	Dim RetStr As String = ""
	
	If (Not(ImpStr.StrNullOrEmpty(Data.SessionName))) Then
		RetStr = RetStr & Data.SessionName	
	End If
	
	' NPS TODO fix date
	If (Not(Data.SessionDateTimeTicks == SESSION_DATE_TIME_TICKS_NOT_SET)) Then
		RetStr = RetStr & " " & "2024-07-18 07:35:20" & " NPS TODO fix date"
	End If
	
	If (RetStr.Length = 0) Then
		Return Null
	End If
	
	Return RetStr
End Sub


Public Sub GetDateDisplayText() As String		
	DateTime.DateFormat = "EEE M/dd"
	Dim monthDay As String = $"$Date{GetDateTimeTicks}"$
	Return monthDay
End Sub

Public Sub GetFullDateDisplayText() As String		
	DateTime.DateFormat = "EEE MM/dd/yyyy"
	Dim monthDayYear As String = $"$Date{GetDateTimeTicks}"$
	Return monthDayYear
End Sub

Public Sub GetTimeDisplayText() As String		
	DateTime.DateFormat = "hh:mm a"
	Dim time As String = $"$Date{GetDateTimeTicks}"$
	Return time
End Sub

' Session ID get/set. Calling set with null results in empty string
' The ID is a unique ID for the athlete within the Org
Public Sub SetSessionId (NewValue As String)
	Data.SessionId = NewValue
End Sub

Public Sub GetSessionId() As String
	Return Data.SessionId
End Sub


' Athlete ID get/set. Calling set with null results in empty string
' The ID is the id of the athlete that recorded the sesion
Public Sub SetSessionAthleteId (NewValue As String)
	Data.AthleteId = NewValue
End Sub

Public Sub GetSessionAthleteId() As String
	Return Data.AthleteId
End Sub

' Sets the session name.  if null passed then it will be set to empty string
Public Sub SetName(NewValue As String)
	Data.SessionName = ImpStr.StrNoNull(NewValue)
End Sub

Public Sub GetName() As String
	Return Data.SessionName
End Sub


Public Sub  GetHanded As Int
	Return Data.SessionHanded
End Sub

Public Sub SetHanded(NewHanded As Int)
	Data.SessionHanded = NewHanded
End Sub


' Right handednes get/set.  An athlete can only be right handed or left handed
' not both for now.
Public Sub SetRightHanded()
	Data.SessionHanded = SESSION_RIGHT_HANDED
End Sub
public Sub IsRightHanded() As Boolean
	Return (Bit.And(Data.SessionHanded, SESSION_RIGHT_HANDED) == SESSION_RIGHT_HANDED)
End Sub

' Right handednes get/set.  A Session can only be done right handed or left handed
' not both.  It will probably which ever the athlete is but in future if support 
' for athletes that switch handedness then each session needs to know how it was recorded.
Public Sub SetLeftHanded()
	Data.SessionHanded = SESSION_LEFT_HANDED
End Sub
Public Sub IsLeftHanded() As Boolean
	Return (Bit.And(Data.SessionHanded, SESSION_LEFT_HANDED) == SESSION_LEFT_HANDED)
End Sub
Public Sub ClearHandedNess()
	Data.SessionHanded = SESSION_HANDED_NOT_SET
End Sub


Public Sub GetMotion As Int
	Return Data.SessionMotion
End Sub

Public Sub SetMotion(NewMotion As Int)
	Data.SessionMotion = NewMotion
End Sub

' Motion Pitching get/set.  A session is either for pitching or hitting, not both 
' not both.
Public Sub SetMotionPitching()
	Data.SessionMotion = SESSION_MOTION_PITCHING
End Sub
Public Sub IsMotionPitching() As Boolean
	Return (Bit.And(Data.SessionMotion, SESSION_MOTION_PITCHING) == SESSION_MOTION_PITCHING)
End Sub
Public Sub ClearMotion()
	Data.SessionMotion = SESSION_MOTION_NOT_SET
End Sub


' Motion Hitting get/set.  A Session can only be for pitching or hitting motion, 
' not both
Public Sub SetMotionHitting()
	Data.SessionMotion = SESSION_MOTION_HITTING
End Sub
public Sub IsMotionHitting() As Boolean
	Return (Bit.And(Data.SessionMotion, SESSION_MOTION_HITTING) == SESSION_MOTION_HITTING)
End Sub


' Sets the video file name for the session name.  If null passed then it will be set to empty string
Public Sub SetVideoFileName(NewValue As String)
	Data.SessionVideoFileName = ImpStr.StrNoNull(NewValue)
End Sub

Public Sub GetVideoFileName() As String
	Return Data.SessionVideoFileName
End Sub

' Sets the video date/time in ticks.  
Public Sub SetDateTimeTicks(NewValue As Long)
	Data.SessionDateTimeTicks = NewValue
End Sub

Public Sub GetDateTimeTicks() As Long
	Return Data.SessionDateTimeTicks
End Sub


' Data Version Get
Public Sub GetSessionName() As String
	Return Data.SessionName
End Sub

' Data Version Get
Public Sub GetSessionDataVersion() As Int
	Return Data.SessionDataVer
End Sub


' Clear one SensorSampleData instance.  This may be preferable to creating a new cleared one.
' Samp is the SensorSampleData instance to clear.  It must not be null.  If its not been initialized it will be.
' NumSensorValues is the number of sensor values to expect in the Samp.SensorValList.  Caller should probably pass
'                  one of SessionHelper.SESSION_TOP_NUM_SENSORS or SessionHelper.SESSION_BOTTOM_NUM_SENSORS depending
'                  on if Samp is for a top or bottom sensor.
' ClearForMinCheck can be set to True to set all the values to a high value such that all valid values would be less 
'                  Than the value set here.  Applies to all sensor values as well as HR and RR
' Return True if worked or false if didn't
Private Sub ClearSensorSample(Samp As SensorSampleData, NumSensorValues As Int, ClearForMinCheck As Boolean) As Boolean
	If (Samp == Null) Then
		ImpLog.LogError("Session ClearSensorSample had null sample")
		Return False
	End If

	If (Not(Samp.IsInitialized)) Then
		Samp.Initialize
	End If

	If ((Samp.SensorValList == Null)) Then
		Dim ValList As List 
		ValList.Initialize
		Samp.SensorValList = ValList
	End If
	
	If (Not(Samp.SensorValList.IsInitialized)) Then
		Samp.SensorValList.Initialize
	End If
	
	Dim InitVal As Int = 0 
	If (ClearForMinCheck) Then
		InitVal = 9999
	End If

	Samp.HeartRate = InitVal
	Samp.RespitoryRate = InitVal
	Samp.SampleDateTimeTick = 0

	Samp.SensorValList.Clear
	Dim SensorIndex As Int
	For SensorIndex = 0 To NumSensorValues - 1
		Dim ZeroVal As Int = InitVal
		Samp.SensorValList.Add(ZeroVal)
	Next

	Return True
End Sub


' Analyze a sample list to find Min, Max, and Average samples
' SampList is the list of SensorSampleData instances to analyze
' NumSensorValues is the number of sensor values to expect in each sample's SensorValList.  Caller should probably pass
'                  one of SessionHelper.SESSION_TOP_NUM_SENSORS or SessionHelper.SESSION_BOTTOM_NUM_SENSORS depending
'                  on if Samp is for a top or bottom sensor.
' MaxSamp is a SensorSampleData instance that will be set to the max values found in SampList
' MinSamp is a SensorSampleData instance that will be set to the min values found in SampList
' AvgSamp is a SensorSampleData instance that will be set to the average values found in SampList
Private Sub AnalyzeForMinMaxAvg(SampList As List, NumSensorValues As Int, MaxSamp As SensorSampleData, MinSamp As SensorSampleData, AvgSamp As SensorSampleData) As Boolean
	Dim RetVal As Boolean = True

	RetVal = ClearSensorSample(MaxSamp, NumSensorValues, False)
	RetVal = RetVal And ClearSensorSample(MinSamp, NumSensorValues, True)
	RetVal = RetVal And ClearSensorSample(AvgSamp, NumSensorValues, False)
	
	If (Not(RetVal)) Then
		Return False
	End If

	' loop through all samples and save data like max values for the session
	' get a new max sensor sample data
	Dim SampleCounter As Int = 0
	For Each SampData As SensorSampleData In SampList
		
		' Max samples HR and RR
		If (SampData.HeartRate > MaxSamp.HeartRate) Then
			' found a new max heart rate
			MaxSamp.HeartRate = SampData.HeartRate
		End If
		If (SampData.RespitoryRate > MaxSamp.RespitoryRate) Then
			' found a new max respitory rate
			MaxSamp.RespitoryRate = SampData.RespitoryRate
		End If

		' Min Samples HH and RR
		If (SampData.HeartRate < MinSamp.HeartRate) Then
			' found a new min heart rate
			MinSamp.HeartRate = SampData.HeartRate
		End If
		If (SampData.RespitoryRate < MinSamp.RespitoryRate) Then
			' found a new min respitory rate
			MinSamp.RespitoryRate = SampData.RespitoryRate
		End If

		AvgSamp.HeartRate = AvgSamp.HeartRate + SampData.HeartRate
		AvgSamp.RespitoryRate = AvgSamp.RespitoryRate + SampData.RespitoryRate

		' Now go through the EMG sensor activation values and check for min / max values
		Dim ValIndex As Int = 0
		For Each SensorVal As Int In SampData.SensorValList
			
			If (SensorVal > MaxSamp.SensorValList.Get(ValIndex)) Then
				MaxSamp.SensorValList.Set(ValIndex, SensorVal)
			End If
			If (SensorVal < MinSamp.SensorValList.Get(ValIndex)) Then
				MinSamp.SensorValList.Set(ValIndex, SensorVal)
			End If
			Dim CurSum As Int = AvgSamp.SensorValList.Get(ValIndex)
			AvgSamp.SensorValList.Set(ValIndex, (SensorVal + CurSum))
			ValIndex = ValIndex + 1
		Next
		SampleCounter = SampleCounter + 1
	Next

	'swap out the sum's for averages
	AvgSamp.HeartRate = AvgSamp.HeartRate / SampleCounter
	AvgSamp.RespitoryRate = AvgSamp.RespitoryRate / SampleCounter
	Dim TempIndex As Int = 0
	For Each SensorVal As Int In AvgSamp.SensorValList
		Dim Sum As Int = AvgSamp.SensorValList.Get(TempIndex)
		AvgSamp.SensorValList.Set(TempIndex, Sum / SampleCounter)
		TempIndex = TempIndex + 1
	Next
	
	Return True
End Sub


' Analyze two lists of SensorSampleData instances for the duration using the earliest and
' latest time stamps in each list.
' SampList1 is one list of SessionSampleData instances it must be in order earliest to latest
' SampList2 is another list of SessionSampleData instances it must be in order earliest to latest
' Returns the duration in ticks
Private Sub AnalyzeForSessionDurationTicks(SampList1 As List, SampList2 As List) As Long
	Dim RetDuration As Long = 0
	Dim EarliestTick As Long = AppConsts.MAX_TICKS
	Dim LatestTick As Long = AppConsts.MIN_TICKS
	
	If (SampList1.Size > 0) Then 
		EarliestTick = SampList1.Get(0).As(SensorSampleData).SampleDateTimeTick
		LatestTick = SampList1.Get(SampList1.Size - 1).As(SensorSampleData).SampleDateTimeTick
	End If
	
	If (SampList2.Size > 0) Then
		If (SampList2.Get(0).As(SensorSampleData).SampleDateTimeTick < EarliestTick) Then
			EarliestTick = SampList2.Get(0).As(SensorSampleData).SampleDateTimeTick
		End If
		
		If (SampList2.Get(SampList2.Size - 1).As(SensorSampleData).SampleDateTimeTick > LatestTick) Then
			LatestTick = SampList2.Get(SampList2.Size - 1).As(SensorSampleData).SampleDateTimeTick
		End If
	End If
	
	If ((Not(LatestTick == AppConsts.MIN_TICKS)) And (Not(EarliestTick == AppConsts.MAX_TICKS))) Then
		RetDuration = LatestTick - EarliestTick
	End If
	
	Return RetDuration
End Sub


' Analyze the Raw Session data and save analysis results such as
' Minimum, maximum and average values for samples of each muscle and HR,RR, session duration
Private Sub AnalyzeRaw
	ImpLog.LogInfo("Session - Analyzing Raw Data")
	
	AnalyzeForMinMaxAvg(GetTopSensorSampleList, SessionHelper.SESSION_TOP_NUM_SENSORS, TopMaxSensorSample, TopMinSensorSample, TopAvgSensorSample)
	AnalyzeForMinMaxAvg(GetBottomSensorSampleList, SessionHelper.SESSION_BOTTOM_NUM_SENSORS, BottomMaxSensorSample, BottomMinSensorSample, BottomAvgSensorSample)

	SessionDurationTicks = AnalyzeForSessionDurationTicks(GetTopSensorSampleList, GetBottomSensorSampleList)	

	AnalyzeRawDone = True
	ImpLog.LogInfo("Session - Finished Analyzing Raw Data")

End Sub


' Analyze the Enhanced Session data and save analysis results such as
' Minimum, maximum and average values for samples of each muscle and HR,RR, session duration
Private Sub AnalyzeEnhanced
	ImpLog.LogInfo("Session - AnalyzeEnhanced")

	ImpLog.LogInfo("Session - Const Rate Samples")
	FillConstRateSampleList(GetTopSensorSampleList, TopConstRateSampleList)
	FillConstRateSampleList(GetBottomSensorSampleList, BottomConstRateSampleList)
	
	Dim UseMovingAvg As Boolean = AppVars.SettingsGetUseMovingAvgForEnhancedSamples
	
	If (UseMovingAvg) Then
		ImpLog.LogInfo("Session - Moving Avg Samples")
		FillMovingAvgSampleList(TopConstRateSampleList, TopMovingAvgSampleList)
		FillMovingAvgSampleList(BottomConstRateSampleList, BottomMovingAvgSampleList)

		ImpLog.LogInfo("Session - Declipped Samples")
		FillDeclippedSampleList(TopMovingAvgSampleList, TopEnhancedSampleList)
		FillDeclippedSampleList(BottomMovingAvgSampleList, BottomEnhancedSampleList)
	Else
		ImpLog.LogInfo("Session - Declipped Samples")
		FillDeclippedSampleList(TopConstRateSampleList, TopEnhancedSampleList)
		FillDeclippedSampleList(BottomConstRateSampleList, BottomEnhancedSampleList)
	End If

	AnalyzeForMinMaxAvg(TopEnhancedSampleList, SessionHelper.SESSION_TOP_NUM_SENSORS, TopMaxSensorSampleEnhanced, TopMinSensorSampleEnhanced, TopAvgSensorSampleEnhanced)
	AnalyzeForMinMaxAvg(BottomEnhancedSampleList, SessionHelper.SESSION_BOTTOM_NUM_SENSORS, BottomMaxSensorSampleEnhanced, BottomMinSensorSampleEnhanced, BottomAvgSensorSampleEnhanced)

	AnalyzeEnhancedDone = True
	ImpLog.LogInfo("Session - Finished AnalyzeEnhanced")

End Sub



' Populate a list of SensorSampleData type instances such that each item in the list is a 
' declipped. There are two steps to declipping.
'  1. Reconstructing the clipped samples.  This is done by identifying multiple samples
'     in a row that are the max value and making a guess as to what the values might have 
'     been if not clipped.  The guess is based on how many clipped samples exist in a row.
'     The more samples in a row at the max the higher the guessed peak is.  This will 
'     result in samples above the max value
'  2. Scaling all samples down so that the new reconstructed samples are not above the 
'     max value
' SampList is a List of SensorSampleData types to for which the declipped data will be created
' DeclippedSampList will be contain the declipped samples upon successful return.  It will
'                   be cleared and any existing items in the list will be lost
'                   Upon successful return this list will have the same number of samples as
'                   SampList had
' Return True if worked or False if did not.
Private Sub FillDeclippedSampleList(SampList As List, DeclippedSampList As List) As Boolean
	If (Not(DeclippedSampList.IsInitialized)) Or (Not(SampList.IsInitialized)) Then
		ImpLog.LogError("Session FillDeclippedSampleList List not initialized")
		Return False
	End If

	DeclippedSampList.Clear
	If (SampList.Size < 1) Then
		' no items to declip, so return true and leave DeclippedSampList empty.
		Return True
	End If
	
	Dim ClipMax As Int = 100
	
	' List of Sample indexes for each sensor to mark the start of a run of clipped values
	Dim FirstIndexList As List
	FirstIndexList.Initialize
	
	' List of Sample indexes for each sensor to mark the end of a run of clipped values
	Dim LastIndexList As List
	LastIndexList.Initialize

	Dim NumValsClippedList As List
	NumValsClippedList.Initialize
	Dim ValIndex As Int
	For ValIndex = 0 To SampList.Get(0).As(SensorSampleData).SensorValList.Size - 1
		NumValsClippedList.Add(0)
		FirstIndexList.Add(-1)
		LastIndexList.Add(-1)
	Next
	
	Dim SampIndex As Int
	For SampIndex = 0 To SampList.Size - 1
		Dim OneSamp As SensorSampleData = SampList.Get(SampIndex)
		
		' clone the sample and put it in the declipped list, we'll adjust if needed below
		DeclippedSampList.Add(SessionHelper.CloneSensorSampleData(OneSamp))
		
		Dim SensorValIndex As Int
		For SensorValIndex = 0 To OneSamp.SensorValList.Size -1 
			Dim OneVal As Int = OneSamp.SensorValList.Get(SensorValIndex)
			
			If (OneVal >= ClipMax) Then
				' Found a clipped value if its the first then set the first index
				' also set the last index as this is so far the last in the run of clipped values
				If (FirstIndexList.Get(SensorValIndex).As(Int) < 0) Then
					' first index wasn't set so this is the first clipped in the run
					FirstIndexList.Set(SensorValIndex, SampIndex)
				End If
				' always set the last index for the clipped run of values as this is 
				' currently the last index we know of
				LastIndexList.Set(SensorValIndex, SampIndex)
			Else
				' not a clipped value, if first and last are set then declip that run 
				' if first and last are not set then just copy the value.
				Dim FirstIndex As Int = FirstIndexList.Get(SensorValIndex)
				If (FirstIndex >= 0) Then
					' we have a run of clipped values that just ended.
					Dim LastIndex As Int = LastIndexList.Get(SensorValIndex)
					ReconstructClippedSamples(DeclippedSampList, FirstIndex, LastIndex, SensorValIndex, ClipMax)
					FirstIndexList.Set(SensorValIndex, -1)
					LastIndexList.Set(SensorValIndex, -1)
				End If
			End If
		Next
	Next
	
	Dim SensorIdx As Int 
	For SensorIdx = 0 To FirstIndexList.Size - 1
		Dim FirstSampleIdx As Int = FirstIndexList.Get(SensorIdx)
		If (FirstSampleIdx >= 0) Then
			' the samples ended with a run of clipped data for this sensor index
			Dim LastSampleIdx As Int = LastIndexList.Get(SensorIdx)
			ReconstructClippedSamples(DeclippedSampList, FirstSampleIdx, LastSampleIdx, SensorIdx, ClipMax)
			FirstIndexList.Set(SensorIdx, -1)
			LastIndexList.Set(SensorIdx, -1)
		End If
		
	Next
	
	' now we need to scale the declipped sample because we reconstructed them to values above the clip max. 
	' If we would have saved the return value from AdjustClippedSamples then we wouldn't need to calculate 
	' the max, that could be a future optimization, but for now we'll just calc the max samples by running
	' through all samples'
	
	ScaleSensorSamples(DeclippedSampList, ClipMax, Null)
	
	
	Return True
End Sub


' Scale all sensor samples in a list so that there are no sensor values greater than
' ClipMax
' SampList is a list of SensorSampleData instances will be scaled
' ClipMax is the max value that all sensor values will be scaled to 
' MaxSample is the max sample for all samples in SampList.  Pass Null if this is not known
'           and it will figured out within the subroutine.
' Return true if works or false if not
Private Sub ScaleSensorSamples(SampList As List, ClipMax As Int, MaxSample As SensorSampleData) As Boolean
	Dim NumSensorValues As Int = SampList.Get(0).As(SensorSampleData).SensorValList.Size
	Dim AdjustedMaxSamp As SensorSampleData
	
	If (MaxSample == Null) Then
		ImpLog.LogInfo("Session ScaleSensorSamples- Searching for max sensor values")
		AdjustedMaxSamp.Initialize
		ClearSensorSample(AdjustedMaxSamp, NumSensorValues, False)
		
		Dim AdjustedMinSamp As SensorSampleData
		AdjustedMinSamp.Initialize
		ClearSensorSample(AdjustedMinSamp, NumSensorValues, True)

		Dim AdjustedAvgSamp As SensorSampleData
		AdjustedAvgSamp.Initialize
		ClearSensorSample(AdjustedAvgSamp, NumSensorValues, False)
		
		AnalyzeForMinMaxAvg(SampList, NumSensorValues, AdjustedMaxSamp, AdjustedMinSamp, AdjustedAvgSamp)
	Else
		ImpLog.LogInfo("Session ScaleSensorSamples- using passed max sensor values")
		AdjustedMaxSamp = MaxSample
	End If

	' List of Doubles to multiply each value by so that nothing is greater than ClipMax
	Dim SensorMultList As List
	SensorMultList.Initialize

	Dim UseOneMax As Boolean = AppVars.SettingsGetUseEnhancedSingleMax
	If (UseOneMax) Then
		' use a single max value for all sensors when we scale
		ImpLog.LogInfo("Session ScaleSensorSamples- using one max value for all muscles to scale")
		Dim MaxOfMaxes As Int = 0
		For Each OneMaxVal As Int In AdjustedMaxSamp.SensorValList
			If (OneMaxVal > MaxOfMaxes) Then
				MaxOfMaxes = OneMaxVal
			End If
		Next
		If (MaxOfMaxes < ClipMax) Then
			MaxOfMaxes = 1.0
		End If
		ImpLog.LogInfo("Session ScaleSensorSamples- Max of Maxes is: " & MaxOfMaxes)
		ImpLog.LogInfo("Session ScaleSensorSamples- Scale value is: " & ((ClipMax -1) / MaxOfMaxes))
		Dim SensorIndex As Int
		For SensorIndex = 0 To AdjustedMaxSamp.SensorValList.Size - 1
			If (MaxOfMaxes < ClipMax) Then
				SensorMultList.Add(1.0)
			Else
				SensorMultList.Add((ClipMax -1) / MaxOfMaxes)
			End If
		Next
	Else
		ImpLog.LogInfo("Session ScaleSensorSamples- using indivual max values for muscles to scale")

		For Each OneMaxSensorVal As Int In AdjustedMaxSamp.SensorValList
			If (OneMaxSensorVal < ClipMax) Then
				SensorMultList.Add(1.0)
			Else
				SensorMultList.Add((ClipMax -1) / OneMaxSensorVal)
			End If
		Next
	End If

	Dim UseAdaptiveScaling As Boolean = AppVars.SettingsGetUseEnhancedAdaptiveScale

	If (UseAdaptiveScaling) Then
		' use adaptive scaling so the larger the current value is the more its scaled
		' the lower the current value is the less its scaled
		ImpLog.LogInfo("Session ScaleSensorSamples- Using Adaptive Scaling")
		For Each OneSamp As SensorSampleData In SampList
			Dim ValIndex As Int
			For ValIndex = 0 To OneSamp.SensorValList.Size - 1
				Dim CurVal As Int = OneSamp.SensorValList.Get(ValIndex)
				Dim RegularScale As Double = SensorMultList.Get(ValIndex)
				Dim AdaptiveScale As Double = (1.0 - RegularScale) * (1.0 - (Min(CurVal, ClipMax) / ClipMax))
				Dim ScaleToUse As Double = RegularScale + AdaptiveScale
'				If (ValIndex == 3) Then
'					ImpLog.LogInfo("CurVal: " & CurVal & " RegularScale: " & RegularScale & "  ScaleToUse: " & ScaleToUse & "  ScaledValue: " & (Round(CurVal * ScaleToUse)))
'				End If
				OneSamp.SensorValList.Set(ValIndex, Round(CurVal * ScaleToUse))
			Next
		Next
	Else
		' Don't use adaptive scaling, scale every value the same regarless of its current value.
		ImpLog.LogInfo("Session ScaleSensorSamples- Using Constant Scaling")
		For Each OneSamp As SensorSampleData In SampList
			Dim ValIndex As Int
			For ValIndex = 0 To OneSamp.SensorValList.Size - 1
				Dim CurVal As Int = OneSamp.SensorValList.Get(ValIndex)
				OneSamp.SensorValList.Set(ValIndex, Round(CurVal * SensorMultList.Get(ValIndex)))
			Next
		Next
	End If

	Return True
End Sub


' Reconstruct the clipped samples by adjusting them to values above the clipping max such that they 
' peak at the middle of the clipped values and the rest of the values 
' are interpolated up to the max value.  When we return the values will be above the clipping threshold
' Returns the adjusted max value for the set of samples
Private Sub ReconstructClippedSamples(SampList As List, FirstIndex As Int, LastIndex As Int, SensorValIndex As Int, ClippingMax As Int) As Int
	Dim NumClippedValues As Int = LastIndex - FirstIndex + 1
	Dim MidIndex As Int = FirstIndex + Round((LastIndex - FirstIndex)/2)
	
	Dim SamplesPerSecond As Double = AppVars.SettingsGetEnhancedSamplesPerSecond
	Dim ClippedSeconds As Double = NumClippedValues / SamplesPerSecond
	
	' This is somewhat arbitrary.  For each second of clipped values we'll adjust to 
	' add half of the clipping max at the peak.  
	Dim PeakValue As Double = ClippingMax + (ClippedSeconds * (ClippingMax/2))  
	
	Dim AdjustDelta As Double = (PeakValue - ClippingMax) / NumClippedValues
	Dim Adjustment As Double = 0.0
	Dim SampIndex As Int
	For SampIndex = FirstIndex To LastIndex
		If (SampIndex < MidIndex) Then
			Adjustment = Adjustment + AdjustDelta
		Else
			Adjustment = Adjustment - AdjustDelta
		End If
		Dim OneSamp As SensorSampleData = SampList.Get(SampIndex)
		Dim CurSensorVal As Int = OneSamp.SensorValList.Get(SensorValIndex)
		Dim NewSensorVal As Int = Round(CurSensorVal + Adjustment)
		OneSamp.SensorValList.Set(SensorValIndex, NewSensorVal)
	Next
	
	Return Round(PeakValue)
End Sub

' Populate a list of SensorSampleData type instances such that each item in the list is a 
' moving average.
' SampList is a List of SensorSampleData types to for which the moving average will be calculated
' MovingAvgSampList will be contain the moving average samples upon successful return.  It will
'                   be cleared and any existing items in the list will be lost
'                   Upon successful return this list will have the same number of samples as
'                   SampList had
' Return True if worked or False if did not.
Private Sub FillMovingAvgSampleList(SampList As List, MovingAvgSampList As List) As Boolean
	If (Not(MovingAvgSampList.IsInitialized)) Or (Not(SampList.IsInitialized)) Then
		ImpLog.LogError("Session FillMovingAvgSampleList List not initialized")
		Return False
	End If
	
	MovingAvgSampList.Clear
	If (SampList.Size < 1) Then
		' no items to average, so return true and leave MovingAvgSampList empty.
		Return True
	End If
	
	' in seconds the amount of time that should be averaged for each value in the moving avg
	'AppVars.SettingsSetEnhancedSamplesMovingAvgSecs(0.1)
	Dim SecondsToAvg As Double = AppVars.SettingsGetEnhancedSamplesMovingAvgSecs
	
	' The number of Samples to use for the moving average.
	' we assume the samples in Sample list are already at a constant interval
	' And that interval is AppVars.SettingsGetEnhancedSamplesPerSecond
	Dim NumSamplesToAvg As Int = Round(AppVars.SettingsGetEnhancedSamplesPerSecond * SecondsToAvg)
	Dim NumBackward As Int = Round((NumSamplesToAvg-1) / 2)
	Dim NumForward As Int = Round((NumSamplesToAvg-1) / 2)
'	If (NumBackward + NumForward + 1) > Round(NumSamplesToAvg) Then
'		NumBackward = NumBackward -1 
'	End If

	ImpLog.LogInfo("Finding Moving Avg for " & SecondsToAvg & " seconds which is " & NumSamplesToAvg & " samples")
	ImpLog.LogInfo("Num samples backwards is: " & NumBackward & " Num Samples Forward is: " & NumForward)

	
	Dim Index As Int
	For Index = 0 To SampList.Size - 1
		Dim StartAvgIndex As Int = Index - NumBackward
		Dim EndAvgIndex As Int = Index + NumForward - 1
		If (StartAvgIndex < 0) Then StartAvgIndex = 0
		If (EndAvgIndex > (SampList.Size - 1)) Then EndAvgIndex = SampList.Size - 1
		
		' StartAvgIndex is the first index included in the average.
		' EndAvgIndex is the last index included in the average
		
		Dim AvgSamp As SensorSampleData = CreateAvgSample(SampList, StartAvgIndex, EndAvgIndex, SampList.Get(Index).As(SensorSampleData).SampleDateTimeTick)
		MovingAvgSampList.Add(AvgSamp)
	Next
	
	Return True
End Sub


' Create a single Sample that is the average of the samples in a subset of a list of SensorSampleData instances
' Sample list the list with the samples to average
' StartIndex the index of the first sample in the list to average
' EndIndex the index of the last sample in the list to average
' AvgSampTick is the datetimetick to use for the returned sample
' Returns the average sample
Private Sub CreateAvgSample(SampList As List, StartIndex As Int, EndIndex As Int, AvgSampTick As Long) As SensorSampleData
	Dim Index As Int
	
	Dim SumHeartRate As Double = 0.0
	Dim SumRespRate As Double = 0.0
	Dim SumSensorVals As List 
	SumSensorVals.Initialize
	Dim ValIndex As Int
	For ValIndex = 0 To SampList.Get(0).As(SensorSampleData).SensorValList.Size - 1
		SumSensorVals.Add(0.0)
	Next
	For Index = StartIndex To EndIndex
		Dim OneSamp As SensorSampleData = SampList.Get(Index)
		SumHeartRate = SumHeartRate + OneSamp.HeartRate
		SumRespRate = SumRespRate + OneSamp.RespitoryRate
		Dim SensorValIndex As Int
		For SensorValIndex = 0 To OneSamp.SensorValList.Size - 1
			Dim CurSum As Double = SumSensorVals.Get(SensorValIndex)
			CurSum = CurSum + OneSamp.SensorValList.Get(SensorValIndex)
			SumSensorVals.Set(SensorValIndex, CurSum)
		Next
	Next
	
	Dim AvgSamp As SensorSampleData = SessionHelper.SensorSampleDataCreateAndInitialize
	Dim NumSamples As Int = EndIndex - StartIndex + 1
	AvgSamp.HeartRate = Round(SumHeartRate / NumSamples)
	AvgSamp.RespitoryRate = Round(SumRespRate / NumSamples)
	For Each OneVal As Double In SumSensorVals
		AvgSamp.SensorValList.Add(Round(OneVal / NumSamples))
	Next
	AvgSamp.SampleDateTimeTick = AvgSampTick
	Return AvgSamp
End Sub




' Populate a list of SensorSampleData type instances such that there is an interpolated
' value at regular intervals as well as the original data.  
' SampList is a List of SensorSampleData types that will be interpolated for regular intervals
' ConstRateSampList will be contain the constant rate samples upon successful return.  It will
'                   be cleared and any existing items in the list will be lost
' Return True if worked or False if did not.
Private Sub FillConstRateSampleList(SampList As List, ConstRateSampList As List) As Boolean

	If (Not(ConstRateSampList.IsInitialized)) Or (Not(SampList.IsInitialized)) Then
		ImpLog.LogError("Session FillConstRateSampleList List not initialized")
		Return False
	End If

	ConstRateSampList.Clear

	If (SampList.Size < 2) Then
		' zero or 1 sample in the list, just copy all values from SampList to EnhSampList
		For Each SampData As SensorSampleData In SampList
			Dim NewSampData As SensorSampleData = SessionHelper.CloneSensorSampleData(SampData)
			ConstRateSampList.Add(NewSampData)
		Next
		Return True
	End If
	
	' we know there are at least 2 samples in the list if we get here.
	
	' how many ticks between enhanced samples do we want
	Dim EnhancedSamplesPerSecond As Double = AppVars.SettingsGetEnhancedSamplesPerSecond
	Dim TickFreqDbl As Double = Round(DateTime.TicksPerSecond / EnhancedSamplesPerSecond)
	
	ImpLog.LogInfo("Session enhancing samples at " & EnhancedSamplesPerSecond & " samples per second. Tick frequency of " & TickFreqDbl)
	
	Dim FirstSamp As SensorSampleData = SampList.Get(0)
	Dim LastSamp As SensorSampleData = SampList.Get(SampList.Size - 1)
	Dim EnhSampTickDbl As Double
	'ImpLog.LogDebug("------ Enhanced Samples Start First Samp: " & FirstSamp.SampleDateTimeTick & " -------")
	Dim PrevSampIndex As Int = 0
	Dim NextSampIndex As Int = 1
	For EnhSampTickDbl = (FirstSamp.SampleDateTimeTick + TickFreqDbl) To LastSamp.SampleDateTimeTick Step TickFreqDbl
		'ImpLog.LogDebug("Enhanced tick here: " & EnhSampTick)
		' Find the next sample index that occurs after EnhSampTick
		Do While (True)
			If (NextSampIndex == (SampList.Size - 1)) Then
				' Already at the last sample
				Exit
			End If
			Dim TempSamp As SensorSampleData = SampList.Get(NextSampIndex)
			If (TempSamp.SampleDateTimeTick >= EnhSampTickDbl) Then
				Exit
			End If

			' Still not at a sample >= this enhnaced sample tick
			NextSampIndex = NextSampIndex + 1
		Loop
		
		' Now we know NextSampIndex is the index of the sample after EnhSampTick
		' set the previous index and then we can interpolate to get the values at 
		' EnhSampTick
		PrevSampIndex = NextSampIndex - 1
		
		Dim PrevSamp As SensorSampleData = SampList.Get(PrevSampIndex)
		Dim NextSamp As SensorSampleData = SampList.Get(NextSampIndex)
		
		Dim NewSamp As SensorSampleData = CreateInterpolatedSampleAtTick(PrevSamp, NextSamp, Round(EnhSampTickDbl))
		ConstRateSampList.Add(NewSamp)

		'ImpLog.LogDebug("Enhanced tick here: " & EnhSampTick & " HR: " &  NewSamp.HeartRate & " Prev Index: " & PrevSampIndex & " Next Index: " & NextSampIndex)
		'ImpLog.LogDebug("Enhanced tick: " & EnhSampTick & " HR: " &  NewSamp.HeartRate & "    Prev HR: " & PrevSamp.HeartRate & " Next HR: " & NextSamp.HeartRate)
		'ImpLog.LogDebug("Enhanced tick: " & EnhSampTick & " BR: " &  NewSamp.RespitoryRate & "    Prev BR: " & PrevSamp.RespitoryRate & " Next BR: " & NextSamp.RespitoryRate)
		'ImpLog.LogDebug("Enhanced tick: " & EnhSampTick & "  R Ab: " &  NewSamp.SensorValList.Get(3) & "    R Ab: " & PrevSamp.SensorValList.Get(3) & " R Ab: " & NextSamp.SensorValList.Get(3))
	
	Next
	'ImpLog.LogDebug("------ Enhanced Samples End Last Samp: " & LastSamp.SampleDateTimeTick & " -------")
	
	Return True
End Sub


Private Sub InterpolateLong(Val1 As Long, Val2 As Long, Percent1To2 As Double) As Long
	Dim RetVal As Long = Val1 + Round((Val2 - Val1) * Percent1To2)
	Return RetVal
End Sub


Private Sub InterpolateInt(Val1 As Int, Val2 As Int, Percent1To2 As Double) As Int
	Dim RetVal As Int = Val1 + Round((Val2 - Val1) * Percent1To2)
	Return RetVal
End Sub



Private Sub CreateInterpolatedSampleAtPercent(Samp1 As SensorSampleData, Samp2 As SensorSampleData, Percent1To2 As Double) As SensorSampleData
	Dim NewSamp As SensorSampleData = SessionHelper.SensorSampleDataCreateAndInitialize
	NewSamp.SampleDateTimeTick = InterpolateLong(Samp1.SampleDateTimeTick, Samp2.SampleDateTimeTick, Percent1To2)
	NewSamp.HeartRate = InterpolateInt(Samp1.HeartRate, Samp2.HeartRate, Percent1To2)
	NewSamp.RespitoryRate = InterpolateInt(Samp1.RespitoryRate, Samp2.RespitoryRate, Percent1To2)
	
	If (Not(Samp1.SensorValList.Size == Samp2.SensorValList.Size)) Then
		ImpLog.LogError("Session CreateInterpolatedSample - diff sensor value list lengths")
		Return Null
	End If
	
	Dim SensorValIndex As Int
	For SensorValIndex = 0 To Samp1.SensorValList.Size - 1
		Dim NewSensorVal As Int = InterpolateInt(Samp1.SensorValList.Get(SensorValIndex), Samp2.SensorValList.Get(SensorValIndex), Percent1To2)
		NewSamp.SensorValList.Add(NewSensorVal)
	Next
	Return NewSamp
End Sub


Private Sub CreateInterpolatedSampleAtTick(Samp1 As SensorSampleData, Samp2 As SensorSampleData, NewSampleTick As Long) As SensorSampleData
	If ((NewSampleTick < Samp1.SampleDateTimeTick) Or (NewSampleTick > Samp2.SampleDateTimeTick)) Then
		Return Null
	End If
	
	Dim Percent1To2 As Double
	Dim TickSpan As Long = Samp2.SampleDateTimeTick - Samp1.SampleDateTimeTick
	If (TickSpan == 0) Then
		' both samp1 and samp2 are from the same tick which is unlikely, but in this case we'll just use 50 percent
		' even though it should be impossible to have two different sample values at the same instant
		Percent1To2 = 0.5
	Else
		Percent1To2 = (NewSampleTick - Samp1.SampleDateTimeTick) / (Samp2.SampleDateTimeTick - Samp1.SampleDateTimeTick)
	End If
	
	Dim NewSamp As SensorSampleData = CreateInterpolatedSampleAtPercent(Samp1, Samp2, Percent1To2)
	NewSamp.SampleDateTimeTick = NewSampleTick
	
	Return NewSamp
End Sub


' Makes a copy of the TopMaxSensorSampleData which Contains the Max values for 
' for each sensor during the session.
' This method will call Analyze if the session has not been analyzed yet which 
' could be a lenghty operation depending on the duration of the session
Public Sub GetCopyOfTopMaxSensorSampleData As SensorSampleData
	If (Not(AnalyzeRawDone)) Then
		AnalyzeRaw
	End If
	
	Return SessionHelper.CloneSensorSampleData(TopMaxSensorSample)
End Sub

' Makes a copy of the BottomMaxSensorSampleData which Contains the Max values for 
' for each sensor during the session.
' This method will call Analyze if the session has not been analyzed yet which 
' could be a lenghty operation depending on the duration of the session
Public Sub GetCopyOfBottomMaxSensorSampleData As SensorSampleData
	If (Not(AnalyzeRawDone)) Then
		AnalyzeRaw
	End If
	
	Return SessionHelper.CloneSensorSampleData(BottomMaxSensorSample)
End Sub

' Makes a copy of the TopMinSensorSampleData which Contains the Min values for 
' for each sensor during the session.
' This method will call Analyze if the session has not been analyzed yet which 
' could be a lenghty operation depending on the duration of the session
Public Sub GetCopyOfTopMinSensorSampleData As SensorSampleData
	If (Not(AnalyzeRawDone)) Then
		AnalyzeRaw
	End If
	
	Return SessionHelper.CloneSensorSampleData(TopMinSensorSample)
End Sub

' Makes a copy of the BottomMinSensorSampleData which Contains the Min values for 
' for each sensor during the session.
' This method will call Analyze if the session has not been analyzed yet which 
' could be a lenghty operation depending on the duration of the session
Public Sub GetCopyOfBottomMinSensorSampleData As SensorSampleData
	If (Not(AnalyzeRawDone)) Then
		AnalyzeRaw
	End If
	
	Return SessionHelper.CloneSensorSampleData(BottomMinSensorSample)
End Sub

' Makes a copy of the TopAvgSensorSampleData which Contains the average values for 
' for each sensor during the session.
' This method will call Analyze if the session has not been analyzed yet which 
' could be a lenghty operation depending on the duration of the session
Public Sub GetCopyOfTopAvgSensorSampleData As SensorSampleData
	If (Not(AnalyzeRawDone)) Then
		AnalyzeRaw
	End If
	
	Return SessionHelper.CloneSensorSampleData(TopAvgSensorSample)
End Sub

' Makes a copy of the BottomAvgSensorSampleData which Contains the average values for 
' for each sensor during the session.
' This method will call Analyze if the session has not been analyzed yet which 
' could be a lenghty operation depending on the duration of the session
Public Sub GetCopyOfBottomAvgSensorSampleData As SensorSampleData
	If (Not(AnalyzeRawDone)) Then
		AnalyzeRaw
	End If
	
	Return SessionHelper.CloneSensorSampleData(BottomAvgSensorSample)
End Sub


' Makes a copy of the TopMaxSensorSampleData which Contains the Max values for 
' for each sensor during the session.
' This method will call Analyze if the session has not been analyzed yet which 
' could be a lenghty operation depending on the duration of the session
Public Sub GetCopyOfTopEnhancedMaxSensorSampleData As SensorSampleData
	If (Not(AnalyzeEnhancedDone)) Then
		AnalyzeEnhanced
	End If
	
	Return SessionHelper.CloneSensorSampleData(TopMaxSensorSampleEnhanced)
End Sub

' Makes a copy of the BottomMaxSensorSampleData which Contains the Max values for 
' for each sensor during the session.
' This method will call Analyze if the session has not been analyzed yet which 
' could be a lenghty operation depending on the duration of the session
Public Sub GetCopyOfBottomEnhancedMaxSensorSampleData As SensorSampleData
	If (Not(AnalyzeEnhancedDone)) Then
		AnalyzeEnhanced
	End If
	
	Return SessionHelper.CloneSensorSampleData(BottomMaxSensorSampleEnhanced)
End Sub

' Makes a copy of the TopMinSensorSampleData which Contains the Min values for 
' for each sensor during the session.
' This method will call Analyze if the session has not been analyzed yet which 
' could be a lenghty operation depending on the duration of the session
Public Sub GetCopyOfTopEnhancedMinSensorSampleData As SensorSampleData
	If (Not(AnalyzeEnhancedDone)) Then
		AnalyzeEnhanced
	End If
	
	Return SessionHelper.CloneSensorSampleData(TopMinSensorSampleEnhanced)
End Sub

' Makes a copy of the BottomMinSensorSampleData which Contains the Min values for 
' for each sensor during the session.
' This method will call Analyze if the session has not been analyzed yet which 
' could be a lenghty operation depending on the duration of the session
Public Sub GetCopyOfBottomEnhancedMinSensorSampleData As SensorSampleData
	If (Not(AnalyzeEnhancedDone)) Then
		AnalyzeEnhanced
	End If
	
	Return SessionHelper.CloneSensorSampleData(BottomMinSensorSampleEnhanced)
End Sub

' Makes a copy of the TopAvgSensorSampleData which Contains the average values for 
' for each sensor during the session.
' This method will call Analyze if the session has not been analyzed yet which 
' could be a lenghty operation depending on the duration of the session
Public Sub GetCopyOfTopEnhancedAvgSensorSampleData As SensorSampleData
	If (Not(AnalyzeEnhancedDone)) Then
		AnalyzeEnhanced
	End If
	
	Return SessionHelper.CloneSensorSampleData(TopAvgSensorSampleEnhanced)
End Sub

' Makes a copy of the BottomAvgSensorSampleData which Contains the average values for 
' for each sensor during the session.
' This method will call Analyze if the session has not been analyzed yet which 
' could be a lenghty operation depending on the duration of the session
Public Sub GetCopyOfBottomEnhancedAvgSensorSampleData As SensorSampleData
	If (Not(AnalyzeEnhancedDone)) Then
		AnalyzeEnhanced
	End If
	
	Return SessionHelper.CloneSensorSampleData(BottomAvgSensorSampleEnhanced)
End Sub


' Gets the overall score for the session.
' The score is an Int from 0 to 100 that indicates how "good" the session was.
' Calling this sub could cause the session to be analyzed if it hasn't been already.
' This subroutine will always use the raw data, call GetSessionScoreEnhanced if 
' the score for the enhanced data is needed.
' Returns the session score or -1 if an error occurs.
Public Sub GetSessionScore As Int
	If (Not(AnalyzeRawDone)) Then
		AnalyzeRaw
	End If
	
	Return GetSessionScoreForMaxSamples(TopMaxSensorSample, BottomMaxSensorSample)
End Sub


' Gets the overall score for the session.
' The score is an Int from 0 to 100 that indicates how "good" the session was.
' Calling this sub could cause the session to be analyzed if it hasn't been already.
' This subroutine will always use the enhance data, call GetSessionScore if 
' the score for the raw data is needed.
' Returns the session score or -1 if an error occurs.
Public Sub GetSessionScoreEnhanced As Int
	If (Not(AnalyzeEnhancedDone)) Then
		AnalyzeEnhanced
	End If
	
	Return GetSessionScoreForMaxSamples(TopMaxSensorSampleEnhanced, BottomMaxSensorSampleEnhanced)
End Sub



' works for enhanced or raw, just pass the appropriate sensor sample datas
' TopMax is the max values for each top sensor
' BotMax is the max values for the bottom sensor
Private Sub GetSessionScoreForMaxSamples(TopMax As SensorSampleData, BotMax As SensorSampleData) As Int
	
	Dim IsPitching As Boolean = IsMotionPitching
	Dim IsHitting As Boolean = IsMotionHitting
	If (Not(IsPitching Or IsHitting)) Then
		ImpLog.LogError("Session GetSessionScoreAny - neither pitching or hitting session")
		Return -1
	End If
	If (IsPitching And IsHitting) Then
		ImpLog.LogError("Session GetSessionScoreAny - both pitching and hitting session")
		Return -1
	End If

	Dim UniMuscleIdList As List
	
	If (IsHitting) Then
		UniMuscleIdList = SessionHelper.UniversalMuscleIdGetAllHitting
	Else
		UniMuscleIdList = SessionHelper.UniversalMuscleIdGetAllPitching
	End If

	Dim UniMaxSum As Double
	Dim UniMaxAvg As Double
	Dim UniMaxCount As Int = 0
	For Each UniId As Int In UniMuscleIdList
		Dim OneUniVal As Int = SessionHelper.UniversalMuscleIdValue(UniId, TopMax, BotMax)
		If (OneUniVal > 0) Then
			UniMaxSum = UniMaxSum + OneUniVal
			UniMaxCount = UniMaxCount + 1
		End If
	Next
	If (UniMaxCount == 0) Then
		Return 0
	End If
	UniMaxAvg = UniMaxSum / UniMaxCount
	Return Round(UniMaxAvg)
End Sub


Public Sub GetSessionDurationTicks As Long
	If ((SessionDurationTicks < 1) Or (Not(AnalyzeRawDone))) Then 
		AnalyzeRaw
	End If
	
	Return SessionDurationTicks
End Sub

Public Sub GetSessionDurationMinutes As Int
	Return GetSessionDurationTicks / DateTime.TicksPerMinute
End Sub

Public Sub GetSessionDurationSeconds As Int
	Return GetSessionDurationTicks / DateTime.TicksPerSecond
End Sub

Public Sub GetSessionDurationDisplayText As String
	Dim SessMin As Int = GetSessionDurationMinutes
	Dim SessSec As Int = GetSessionDurationSeconds - (SessMin * 60)
	
	Return NumberFormat(SessMin, 2, 0) & ":" & NumberFormat(SessSec, 2, 0)
End Sub