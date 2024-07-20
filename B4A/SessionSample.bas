B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=12.8
@EndOfDesignText@
' One sample from one core.
' The sample is dumb, it doesn't know if it was from a top or bottom or for pitching or hitting
' The Session manages all that.

Sub Class_Globals
	Public Const SAMPLE_NUM_SENSORS As Int = 15
	Type SessionSampleData (SampleDateTimeTick As Long, HeartRate As Int, RespitoryRate As Int, SensorValArr(15) As Int)
	Private Data As SessionSampleData
	
	Public Const SAMPLE_DATE_TIME_NOT_SET As Long = -1

End Sub

'Initializes the object. You can add parameters to this method if needed.
Public Sub Initialize
	
	Data.Initialize
	Data.SampleDateTimeTick = SAMPLE_DATE_TIME_NOT_SET ' The actual date/time the sample was taken in Ticks
	Data.HeartRate = 0								   ' The HR at time sample was taken
	Data.RespitoryRate = 0							   ' The RR at time sample was taken
	
'	Dim IntArr(SAMPLE_NUM_SENSORS) As Int
'	Data.SensorValArr = IntArr
'	Dim Index As Int		
'	For Index = 0 To Data.SensorValArr.Length-1
'		Data.SensorValArr(Index) = 0				   ' The sensor value at time sample was taken
'	Next
End Sub


' Copy the values of the data from source SessionSampleData to destination SessionSampleData
' Return true if works or false if doesn't due to null src or dest or other issue
Public Sub CopySessionSampleData(SrcData As SessionSampleData, DestData As SessionSampleData) As Boolean
	If ((SrcData == Null) Or (DestData == Null)) Then
		ImpLog.LogError("CopySessionSampleData received Null")
		Return False
	End If
	
	If ((SrcData.IsInitialized == False) Or (DestData.IsInitialized == False)) Then
		Return False
	End If
	
	If (Not((SrcData.SensorValArr.Length == SAMPLE_NUM_SENSORS)) Or (Not(DestData.SensorValArr.Length == SAMPLE_NUM_SENSORS))) Then
		ImpLog.LogError("CopySessionSampleData SensorValArr invalid length")
		Return False
	End If
	
	DestData.HeartRate = SrcData.HeartRate
	DestData.RespitoryRate = SrcData.RespitoryRate
	DestData.SampleDateTimeTick = SrcData.SampleDateTimeTick
	Dim Index As Int
	For Index = 0 To SAMPLE_NUM_SENSORS-1
		DestData.SensorValArr(Index) = SrcData.SensorValArr(Index)
	Next
	
	Return True
End Sub


Public Sub AssignSessionSampleDataFrom(SrcSessSampData As SessionSampleData) As Boolean
	Return CopySessionSampleData(SrcSessSampData, Data)
End Sub



' Copy the values from a source SessionSample to a Destination SessionSample
' Return true if works or false if doesn't work due to null or uninitialized parameters
Public Sub CopySessionSample(Src As SessionSample, Dest As SessionSample) As Boolean
	If (((Src == Null) Or (Dest == Null)) Or (Not(Src.IsInitialized) Or (Not(Dest.IsInitialized)))) Then
		Return False
	End If
	
	Return CopySessionSampleData(Src.Data, Dest.Data)
End Sub


' Assing this Session sample to the values from the source SessionSample passed
Public Sub AssignFrom(Src As SessionSample) As Boolean
	Return CopySessionSample(Src, Me)
End Sub


Public Sub GetSessionSampleDataPtr() As SessionSampleData
	Return Data
End Sub


Public Sub SetSessionSampleDataPtr(NewSessSampDataPtr As SessionSampleData)
	Data = NewSessSampDataPtr
End Sub