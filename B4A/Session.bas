B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=12.8
@EndOfDesignText@
Sub Class_Globals
	Type SessionData (SessionDataVer As Int, SessionId As String, SessionName As String, SessionHanded As Int, SessionMotion As Int, _
	                  AthleteId As String, SessionVideoFileName As String, SessionDateTimeTicks As Long, SessSampDataList As List)
	Private Data As SessionData
	
	
	' This is a list of SessionSample objects that wraps the SessionSampleData objects in the Data.SessSampleList.
	' so accessing the Data pointer of any element in this list will be accessing one of the elements in Data.SessSampleDataList
	' they point to the same SessionSampleData instance.
	Private SampleList As List
	
	Public Const SESSION_MOTION_PITCHING As Int = AppConsts.MOTION_PITCHING
	Public Const SESSION_MOTION_HITTING As Int = AppConsts.MOTION_HITTING
	Public Const SESSION_MOTION_NOT_SET As Int = AppConsts.MOTION_UNKNOWN

	Public Const SESSION_RIGHT_HANDED As Int = AppConsts.HANDED_RIGHT
	Public Const SESSION_LEFT_HANDED As Int = AppConsts.HANDED_LEFT
	Public Const SESSION_HANDED_NOT_SET As Int = AppConsts.HANDED_UNKNOWN
	
	Public Const SESSION_DATE_TIME_TICKS_NOT_SET As Long = -1

End Sub

'Initializes the object. You can add parameters to this method if needed.
Public Sub Initialize
	Data.SessionDataVer = AppConsts.SESSION_DATA_VERSION
	Data.SessionId = AppConsts.SESSION_INVALID_ID
	Data.SessionName = ""
	Data.SessionHanded = SESSION_HANDED_NOT_SET
	Data.SessionMotion = SESSION_MOTION_NOT_SET
	Data.AthleteId = AppConsts.ATHLETE_INVALID_ID
	Data.SessionVideoFileName = ""
	Data.SessionDateTimeTicks = SESSION_DATE_TIME_TICKS_NOT_SET
	
	' Allocate a sample data list for this session
	Dim SampDataList As List
	SampDataList.Initialize
	Data.SessSampDataList = SampDataList
	
	SampleList.Initialize
End Sub

Public Sub Clear
	Data.SessionDataVer = AppConsts.SESSION_DATA_VERSION
	Data.SessionId = AppConsts.SESSION_INVALID_ID
	Data.SessionName = ""
	Data.SessionHanded = SESSION_HANDED_NOT_SET
	Data.SessionMotion = SESSION_MOTION_NOT_SET
	Data.AthleteId = AppConsts.ATHLETE_INVALID_ID
	Data.SessionVideoFileName = ""
	Data.SessionDateTimeTicks = SESSION_DATE_TIME_TICKS_NOT_SET
	Data.SessSampDataList.Clear
	SampleList.Clear
End Sub


' Sets entire session to a copy of the values passed in
' Returns True if works or false if doesn't
Public Sub SetAll (InSessionId As String, InSessionName As String, InSessionHanded As Int, InSessionMotion As Int, _
	               InAthleteId As String, InSessionVideoFileName As String, InSessionDateTimeTicks As Long, InSampList As List) As Boolean
	Data.SessionDataVer = AppConsts.SESSION_DATA_VERSION
	Data.SessionId = InSessionId
	Data.SessionName = InSessionName
	Data.SessionHanded = InSessionHanded
	Data.SessionMotion = InSessionMotion
	Data.AthleteId = InAthleteId
	Data.SessionVideoFileName = InSessionVideoFileName
	Data.SessionDateTimeTicks = InSessionDateTimeTicks
	
	SampleList.Clear
	Data.SessSampDataList.Clear
	Return AssignSessionSamplesFrom(InSampList)

End Sub


' make copies of samples in the passed list and store the copies in the internal sample list.
' If the internal sample list is not empty it will be cleared before populated from the input list
' Return True if works or false if does't work
Public Sub AssignSessionSamplesFrom(InSampleList As List) As Boolean
	If (InSampleList.IsInitialized == False) Then
		Return False
	End If
	
	SampleList.Clear
	Data.SessSampDataList.Clear
	
	For Each Samp As SessionSample In InSampleList
		Dim NewSample As SessionSample
		NewSample.Initialize
		NewSample.AssignFrom(Samp)
		SampleList.Add(NewSample)
		Data.SessSampDataList.Add(NewSample.GetSessionSampleDataPtr)
	Next
	Return True
End Sub


' Copy values in SrcData to the DestData
' The SessionSampleData in the source will be duplicated into new 
' SessionSampleData Objects and the new object will be added to dest data
' Note that the Session objects in which the DestData may live has a 
' SampleList that should have Sample instances that have Data pointers to 
' the SampleData in DestData.SessSampleDataList. 
' So if DestData lives in a Session Object then the session Object's SampleList 
' Will need to be adjusted to match the dest data after calling this method.
' Return True if worked or false if did not work.
' does not set the data version
Private Sub CopySessionData (SrcData As SessionData, DestData As SessionData) As Boolean
	If ((SrcData == Null) Or (DestData == Null)) Then
		Return False
	End If

	Dim TempSess As SessionSample
	TempSess.Initialize

	DestData.SessionId = SrcData.SessionId
	DestData.SessionName = SrcData.SessionName
	DestData.SessionHanded = SrcData.SessionHanded
	DestData.SessionMotion = SrcData.SessionMotion
	DestData.AthleteId = SrcData.AthleteId
	DestData.SessionVideoFileName = SrcData.SessionVideoFileName
	DestData.SessionDateTimeTicks = SrcData.SessionDateTimeTicks

	DestData.SessSampDataList.Clear
	For Each SampData As SessionSampleData In SrcData.SessSampDataList
		Dim NewSampData As SessionSampleData
		TempSess.CopySessionSampleData(SampData, NewSampData)
		DestData.SessSampDataList.Add(NewSampData)
	Next
	Return True
End Sub

' Copy values from SrcSess to DestSess. 
' Return true if worked or false if did not work
Private Sub CopySession(SrcSess As Session, DestSess As Session) As Boolean
	If ((SrcSess == Null) Or (SrcSess.IsInitialized == False) Or (DestSess == Null) Or (DestSess.IsInitialized == False)) Then
		Return False
	End If
	
	If (CopySessionData(SrcSess.Data, DestSess.Data)) Then
		' copied the session data to the DestSess.Data, but now need to update the Samplelist
		DestSess.UpdateSampleListFromData
	Else
		Return False
	End If
	
	Return True
End Sub


' Update the internal SampleList to have instances that Point to the SessionSampleData in the SessionData
' Only call this function if the Data.SessSampDataList is correct and out of sync with the 
' SampleList
Private Sub UpdateSampleListFromData
	SampleList.Clear
	For Each SampData As SessionSampleData In Data.SessSampDataList
		Dim NewSamp As SessionSample
		NewSamp.Initialize
		' Set The new sample's data pointer to the data we already copied and are looping through
		NewSamp.SetSessionSampleDataPtr(SampData)
		SampleList.Add(NewSamp)
	Next
End Sub

' Copy the passed SessionData to this instance's Session data
' also updates the SampleList to match
Public Sub AssignSessionDataFrom(SrcSessData As SessionData) As Boolean
	If (SrcSessData == Null Or Data == Null) Then
		Return False
	End If
	
	If (CopySessionData(SrcSessData, Data) == False) Then
		Return False
	Else 
		UpdateSampleListFromData
	End If
	
	Return True
End Sub

' Copy all values of the passed source session to this instance
Public Sub AssignFrom(Src As Session)
	CopySession(Src, Me)
End Sub

Private Sub CreateNewInitializedSessionData As SessionData
	Dim RetData As SessionData
	RetData.Initialize
	RetData.SessSampDataList.Initialize
	Return RetData
End Sub


' Create a copy of this session's SessionData instance and return it
Public Sub GetSessionData() As SessionData
	Dim RetData As SessionData = CreateNewInitializedSessionData
	If (CopySessionData(Data, RetData) == False) Then
		Return Null
	End If
	Return RetData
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
