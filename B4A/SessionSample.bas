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
	
	Data.SampleDateTimeTick = SAMPLE_DATE_TIME_NOT_SET ' The actual date/time the sample was taken in Ticks
	Data.HeartRate = 0								   ' The HR at time sample was taken
	Data.RespitoryRate = 0							   ' The RR at time sample was taken
	Dim Index As Int		
	For Index = 0 To Data.SensorValArr.Length
		Data.SensorValArr(Index) = 0				   ' The sensor value at time sample was taken
	Next
End Sub