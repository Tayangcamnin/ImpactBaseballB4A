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
	
	Public Const SESSION_MOTION_PITCHING As Int = AppConsts.MOTION_PITCHING
	Public Const SESSION_MOTION_HITTING As Int = AppConsts.MOTION_HITTING
	Public Const SESSION_MOTION_NOT_SET As Int = AppConsts.MOTION_UNKNOWN

	Public Const SESSION_RIGHT_HANDED As Int = AppConsts.HANDED_RIGHT
	Public Const SESSION_LEFT_HANDED As Int = AppConsts.HANDED_LEFT
	Public Const SESSION_HANDED_NOT_SET As Int = AppConsts.HANDED_UNKNOWN
	
	Public Const SESSION_DATE_TIME_TICKS_NOT_SET As Long = -1
	Public Const SESSION_TOP_NUM_SENSORS As Int = 15
	Public Const SESSION_BOTTOM_NUM_SENSORS As Int = 15

End Sub

'Initializes the object.
Public Sub Initialize

	Data.Initialize
	Data.SessionDataVer = AppConsts.SESSION_DATA_VERSION
	Data.SessionId = AppConsts.SESSION_INVALID_ID
	Data.SessionName = ""
	Data.SessionHanded = SESSION_HANDED_NOT_SET
	Data.SessionMotion = SESSION_MOTION_NOT_SET
	Data.AthleteId = AppConsts.ATHLETE_INVALID_ID
	Data.SessionVideoFileName = ""
	Data.SessionDateTimeTicks = SESSION_DATE_TIME_TICKS_NOT_SET
	
	Dim BottomList As List
	BottomList.Initialize
	Data.BottomSensorSampleList = BottomList
	
	Dim TopList As List
	TopList.Initialize
	Data.TopSensorSampleList = TopList

End Sub

' Clear the entire session including all samples
Public Sub Clear
	Data.SessionDataVer = AppConsts.SESSION_DATA_VERSION
	Data.SessionId = AppConsts.SESSION_INVALID_ID
	Data.SessionName = ""
	Data.SessionHanded = SESSION_HANDED_NOT_SET
	Data.SessionMotion = SESSION_MOTION_NOT_SET
	Data.AthleteId = AppConsts.ATHLETE_INVALID_ID
	Data.SessionVideoFileName = ""
	Data.SessionDateTimeTicks = SESSION_DATE_TIME_TICKS_NOT_SET
	Data.BottomSensorSampleList.Clear
	Data.TopSensorSampleList.Clear
End Sub


	

' Sets entire session except the Top and Bottom sensor sample lists to a copy of the values passed in
' Top and Bottom sensor sample lists will remain unchanged.
' Returns True if works or false if doesn't
Public Sub SetAllExceptSamples (InSessionId As String, InSessionName As String, InSessionHanded As Int, InSessionMotion As Int, _
	               				InAthleteId As String, InSessionVideoFileName As String, InSessionDateTimeTicks As Long) As Boolean
	Data.SessionDataVer = AppConsts.SESSION_DATA_VERSION
	Data.SessionId = InSessionId
	Data.SessionName = InSessionName
	Data.SessionHanded = InSessionHanded
	Data.SessionMotion = InSessionMotion
	Data.AthleteId = InAthleteId
	Data.SessionVideoFileName = InSessionVideoFileName
	Data.SessionDateTimeTicks = InSessionDateTimeTicks
	Return True

End Sub

' Set the internal TopSensorSampleList to the list passed in.  
' Note: this does not make a copy of the list it just sets the internal 
'      list pointer to point to the one passed in
Public Sub SetTopSensorSampleList(NewList As List) 
	Data.TopSensorSampleList = NewList
End Sub


' Gets a pointer to the internal TopSensorSampleList.
' Note: this does not make a copy of the list, it returns a pointer to 
'       the internal List.  For this reason the list that is returned shouldn't 
'       be modified, just read from
Public Sub GetTopSensorSampleList() As List
	Return Data.TopSensorSampleList
End Sub

' Set the internal BottomSensorSampleList to the list passed in.  
' Note: this does not make a copy of the list it just sets the internal 
'      list pointer to point to the one passed in
Public Sub SetBottomSensorSampleList(NewList As List) 
	Data.BottomSensorSampleList = NewList
End Sub

' Gets a pointer to the internal BottomSensorSampleList.
' Note: this does not make a copy of the list, it returns a pointer to 
'       the internal List.  For this reason the list that is returned shouldn't 
'       be modified, just read from
Public Sub GetBottomSensorSampleList() As List
	Return Data.BottomSensorSampleList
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
Private Sub CopySessionData (SrcData As SessionData, DestData As SessionData) As Boolean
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

' Copy values from SrcSess to DestSess. 
' Return true if worked or false if did not work
Private Sub CopySession(SrcSess As Session, DestSess As Session) As Boolean
	If ((SrcSess == Null) Or (SrcSess.IsInitialized == False) Or (DestSess == Null) Or (DestSess.IsInitialized == False)) Then
		Return False
	End If
	
	If (Not(CopySessionData(SrcSess.Data, DestSess.Data))) Then
		' could not copy the session data to the DestSess.Data, but now need to update the Samplelist
		Return False
	End If
	
	Return True
End Sub


' Copy the passed SessionData to this instance's Session data
' also updates the SampleList to match
Public Sub AssignSessionDataFrom(SrcSessData As SessionData) As Boolean
	If (CopySessionData(SrcSessData, Data) == False) Then
		Return False
	End If
	
	Return True
End Sub

' Copy all values of the passed source session to this instance
Public Sub AssignFrom(Src As Session)
	CopySession(Src, Me)
End Sub


' Create a copy of this session's SessionData instance and return it
Public Sub GetSessionData() As SessionData
	Dim RetData As SessionData
	RetData.Initialize
	If (CopySessionData(Data, RetData) == False) Then
		Return Null
	End If
	Return RetData
End Sub


Public Sub SetSessionDataPtr(DataPtr As SessionData)
	Data = DataPtr
End Sub

Public Sub GetSessionDataPtr() As SessionData
	Return Data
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
Public Sub GetSessionDataVersion() As Int
	Return Data.SessionDataVer
End Sub
