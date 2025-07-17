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

	' A Session Brief is a shortened version of a session that can be used when the whole session with 
	' sample data is not required.  It has enough simple data to display and refer to the actual full session
	' if needed.
	Type SessionBriefData (SessionId As String, AthleteId As String, SessionDateTimeTicks As Long, SessionDurationTicks As Long, _
	                       SessionMotion As Int, SessionHanded As Int, SessionName As String, SessionScoreEnh As Int, SessionScoreRaw As Int, _
						   SessionSensorConfigVer As Int)
	
	' number of fields in the SessionBriefData type
	Private SESS_BRIEF_MIN_NUM_FIELDS As Int = 7
	Private SESS_BRIEF_MAX_NUM_FIELDS As Int = 10
	
	' the index of the enhanced score field
	' This field may not exist in all session brief strings since the score was added
	' after the session brief concept was created.
	Private SESS_BRIEF_INDEX_SCORE_ENH As Int = 7	' The zero based index of the field for the enhanced score
	Private SESS_BRIEF_INDEX_SCORE_RAW As Int = 8   ' The zero based index of the field for the raw score
	
	Private SESS_BRIEF_INDEX_SENSOR_CONFIG_VER As Int = 9 'the zero based index of the field with the sensor config version
	
	Private SESS_BRIEF_SEP As String = ","
	Private SESS_BRIEF_STRING_QUOTE As String = "'"
	
	' the original version of the session brief it included
	' SessionId, AthleteId, SessionDateTimeTicks, SessionsDurationTicks, SessionMotion, SessionHanded, SessionName
	Public Const SESS_BRIEF_VER_ORIG As Int = 1        
	
	
	Public Const SESS_BRIEF_VER_SCORE_ENH As Int = 2 ' 2nd version of session brief, same as original plus session enhanced score
	Public Const SESS_BRIEF_VER_SCORE_RAW As Int = 3 ' 3rd version of session brief, same as 2nd plus session raw score.
	Public Const SESS_BRIEF_VER_SENSOR_CONFIG As Int = 4 ' 4th version of session brief adds the sensor conig version

	' To add something to the session brief do the following:
	' - Inc the SESS_BRIEF_VER_CURRENT by 1
	' - Inc SESS_BRIEF_MAX_NUM_FIELDS to the new max number of fields including the new field/s
	' - Add the field/s to SessionBriefData
	' - Update all the subroutines in this module to include new fields.
	' - Update CreateSessionBriefFromString to work when new fields are in string and not in it.
	' - There is already code in place to reindex sessions for all athletes when 
	'     the SESS_BRIEF_VER_CURRENT is increased.  Note there is a setting in appvars
	'     AppVars.SettingsSetSessionBriefVersion and SettingsGetSessionBriefVersion that 
	'     maintains the version of sessionbrief file for the app's data. when this setting
	'     is less than SESS_BRIEF_VER_CURRENT then all athletes are reindexed and
	'     the setting is updated to be SESS_BRIEF_VER_CURRENT.


	' If the setting for session brief ver in app vars is less that the current 
	' version number then the session briefs for all athletes should be rebuilt and
	' the app vars sess brief setting should be set to the current ver.
	Public Const SESS_BRIEF_VER_CURRENT As Int = 4

End Sub

' Create a new clone of the passed SessionHeaderData instance
' and return the new SessionBriefData
Public Sub CloneSessionBrief(SessBrief As SessionBriefData) As SessionBriefData
	Dim NewSessBrief As SessionBriefData
	NewSessBrief.Initialize
	NewSessBrief.SessionId = SessBrief.SessionId
	NewSessBrief.AthleteId = SessBrief.AthleteId
	NewSessBrief.SessionDateTimeTicks = SessBrief.SessionDateTimeTicks
	NewSessBrief.SessionDurationTicks = SessBrief.SessionDurationTicks
	NewSessBrief.SessionMotion = SessBrief.SessionMotion
	NewSessBrief.SessionHanded = SessBrief.SessionHanded
	NewSessBrief.SessionName = SessBrief.SessionName
	NewSessBrief.SessionScoreEnh = SessBrief.SessionScoreEnh
	NewSessBrief.SessionScoreRaw = SessBrief.SessionScoreRaw
	NewSessBrief.SessionSensorConfigVer = SessBrief.SessionSensorConfigVer
	
	Return NewSessBrief
End Sub


' Copies internal values from source to destination session brief instances
' both instances must already be initialized
Public Sub SessionBriefCopy(SrcSessBrief As SessionBriefData, DestSessBrief As SessionBriefData)
	DestSessBrief.SessionId = SrcSessBrief.SessionId
	DestSessBrief.AthleteId = SrcSessBrief.AthleteId
	DestSessBrief.SessionDateTimeTicks = SrcSessBrief.SessionDateTimeTicks
	DestSessBrief.SessionDurationTicks = SrcSessBrief.SessionDurationTicks
	DestSessBrief.SessionMotion = SrcSessBrief.SessionMotion
	DestSessBrief.SessionHanded = SrcSessBrief.SessionHanded
	DestSessBrief.SessionName = SrcSessBrief.SessionName
	DestSessBrief.SessionScoreEnh = SrcSessBrief.SessionScoreEnh
	DestSessBrief.SessionScoreRaw = SrcSessBrief.SessionScoreRaw
	DestSessBrief.SessionSensorConfigVer = SrcSessBrief.SessionSensorConfigVer

End Sub


' Copies values from source Session to destination SessionBriefData instances
' both instances must already be initialized
Public Sub SessionBriefCopyFromSession(SrcSess As Session, DestSessBrief As SessionBriefData)
	DestSessBrief.SessionId = SrcSess.GetSessionId
	DestSessBrief.AthleteId = SrcSess.GetSessionAthleteId
	DestSessBrief.SessionDateTimeTicks = SrcSess.GetDateTimeTicks
	DestSessBrief.SessionDurationTicks = SrcSess.GetSessionDurationTicks
	DestSessBrief.SessionMotion = SrcSess.GetMotion
	DestSessBrief.SessionHanded = SrcSess.GetHanded
	DestSessBrief.SessionName = SrcSess.GetName
	DestSessBrief.SessionScoreEnh = SrcSess.GetSessionScoreEnhanced
	DestSessBrief.SessionScoreRaw = SrcSess.GetSessionScore
	DestSessBrief.SessionSensorConfigVer = SrcSess.GetSensorConfigVer
End Sub

' Creates and returns a string that has all the info in the sesson brief encoded
' into it.  The string can be used to create a session brief via the
' SessionBriefCreateFromString subroutine
' SessBrief is the SessionBriefData for which a strin will be created.
Public Sub SessionBriefToString(SessBrief As SessionBriefData) As String
	Dim BriefBuild As StringBuilder
	BriefBuild.Initialize
	
	BriefBuild.Append(SessBrief.SessionId)
	BriefBuild.Append(SESS_BRIEF_SEP)
	
	BriefBuild.Append(SessBrief.AthleteId)
	BriefBuild.Append(SESS_BRIEF_SEP)
	
	BriefBuild.Append(SessBrief.SessionDateTimeTicks)
	BriefBuild.Append(SESS_BRIEF_SEP)
	
	BriefBuild.Append(SessBrief.SessionDurationTicks)
	BriefBuild.Append(SESS_BRIEF_SEP)
	
	BriefBuild.Append(SessBrief.SessionMotion)
	BriefBuild.Append(SESS_BRIEF_SEP)

	BriefBuild.Append(SessBrief.SessionHanded)
	BriefBuild.Append(SESS_BRIEF_SEP)

	
	BriefBuild.Append(SESS_BRIEF_STRING_QUOTE)
	BriefBuild.Append(SessBrief.SessionName)
	BriefBuild.Append(SESS_BRIEF_STRING_QUOTE)
	BriefBuild.Append(SESS_BRIEF_SEP)

	BriefBuild.Append(SessBrief.SessionScoreEnh)
	BriefBuild.Append(SESS_BRIEF_SEP)
	BriefBuild.Append(SessBrief.SessionScoreRaw)
	BriefBuild.Append(SESS_BRIEF_SEP)

	BriefBuild.Append(SessBrief.SessionSensorConfigVer)
	
	Return BriefBuild.ToString

End Sub


' Create and return a new SessionBriefData from a string.
' The string must be of the format that SessionBriefToString creates
' BriefStr is the string that should be turned into a SessionBriefData
' Returns the newly created SessionBriefData instance if worked
' or Null if did not work.
Public Sub CreateSessionBriefFromString(BriefStr As String) As SessionBriefData
	Try
		Dim FieldArr() As String
		FieldArr = Regex.Split(SESS_BRIEF_SEP, BriefStr)
	
		If (FieldArr.Length < SESS_BRIEF_MIN_NUM_FIELDS) Then
			ImpLog.LogError("SessionBriefHelper- Not enough fields in brief string")
			Return Null
		End If

		If (FieldArr.Length > SESS_BRIEF_MAX_NUM_FIELDS) Then
			ImpLog.LogError("SessionBriefHelper- Too many fields in brief string")
			Return Null
		End If


		Dim NewSessBrief As SessionBriefData
		NewSessBrief.Initialize
		
		NewSessBrief.SessionId = FieldArr(0).Trim
		NewSessBrief.AthleteId = FieldArr(1).Trim
		NewSessBrief.SessionDateTimeTicks = FieldArr(2).Trim
		NewSessBrief.SessionDurationTicks = FieldArr(3).Trim
		NewSessBrief.SessionMotion = FieldArr(4).Trim
		NewSessBrief.SessionHanded = FieldArr(5).Trim
		
		Dim NameField As String = FieldArr(6).Trim
		If (Not(NameField.StartsWith(SESS_BRIEF_STRING_QUOTE))) Then
			ImpLog.LogError("SessionBriefHelper- Session Name no start quote in brief string")
			Return Null
		End If
		If (Not(NameField.EndsWith(SESS_BRIEF_STRING_QUOTE))) Then
			ImpLog.LogError("SessionBriefHelper- Session Name no end quote in brief string")
			Return Null
		End If
		If (NameField.Length < ((SESS_BRIEF_STRING_QUOTE.Length*2) + 1)) Then
			ImpLog.LogError("SessionBriefHelper- Session Name empty in brief string")
			Return Null
		End If
		NewSessBrief.SessionName = NameField.SubString2(1, NameField.Length-1)
		
		If ((FieldArr.Length - 1) >= SESS_BRIEF_INDEX_SCORE_ENH) Then
			' we have an enhanced score to add to the brief
			NewSessBrief.SessionScoreEnh = FieldArr(SESS_BRIEF_INDEX_SCORE_ENH).Trim
		Else 
			' There was no session enhanced score field in the previous session brief
			' set the enhanced score to 0 
			NewSessBrief.SessionScoreEnh = 0
		End If
		
		
		If ((FieldArr.Length - 1) >= SESS_BRIEF_INDEX_SCORE_RAW) Then
			' we have a raw score to add to the brief
			NewSessBrief.SessionScoreRaw = FieldArr(SESS_BRIEF_INDEX_SCORE_RAW).Trim
		Else
			' There was no session raw score field in the previous session brief
			' set the raw score to 0
			NewSessBrief.SessionScoreRaw = 0
		End If
		
		If ((FieldArr.Length - 1) >= SESS_BRIEF_INDEX_SENSOR_CONFIG_VER) Then
			' there should be a sensor config version for the session so set it
			NewSessBrief.SessionSensorConfigVer = FieldArr(SESS_BRIEF_INDEX_SENSOR_CONFIG_VER).Trim
		Else
			' if there was no sensor config version saved with the session it must have been recorded with dual
			' garment config
			NewSessBrief.SessionSensorConfigVer = AppConsts.SENSOR_CONFIG_VER_DUAL_GARMENT
		End If
		
		Return NewSessBrief
	Catch
		ImpLog.LogError("SessionBriefHelper- Invalid Brief string")
		Return Null
	End Try	
End Sub


' Creates a new SessionBriefData instance that represents a Session and returns it.
' Sess is the session for which a SessionBriefData will be created
' Returns the newly created SessionBriefData that represents the passed session
Public Sub CreateSessionBriefForSession(Sess As Session) As SessionBriefData
	Dim NewBrief As SessionBriefData
	NewBrief.Initialize
	
	If (Sess.GetSensorConfigVer <> AppVars.SettingsGetSensorConfigVer) Then
		' This session not recorded with current sensor config
		' set the sensor config to the version from the session so score calculated correctly
		SessionHelper.SetSensorConfigVersion(Sess.GetSensorConfigVer)
		
		SessionBriefCopyFromSession(Sess, NewBrief)
		
		' reset sensor config to the version in app settings
		SessionHelper.SetSensorConfigForCurrentVersion
	Else
		' this session sensor config same as app settings
		SessionBriefCopyFromSession(Sess, NewBrief)
	End If
	
	Return NewBrief
End Sub

Public Sub SessionBriefIsMotionPitching(SessBrief As SessionBriefData) As Boolean
	Return (Bit.And(SessBrief.SessionMotion, AppConsts.MOTION_PITCHING) == AppConsts.MOTION_PITCHING)

End Sub

Public Sub SessionBriefIsMotionHitting(SessBrief As SessionBriefData) As Boolean
	Return (Bit.And(SessBrief.SessionMotion, AppConsts.MOTION_HITTING) == AppConsts.MOTION_HITTING)
End Sub
	

Public Sub SessionBriefIsRightHanded(SessBrief As SessionBriefData) As Boolean
	Return (Bit.And(SessBrief.SessionHanded, AppConsts.HANDED_RIGHT) == AppConsts.HANDED_RIGHT)

End Sub

Public Sub SessionBriefIsLeftHanded(SessBrief As SessionBriefData) As Boolean
	Return (Bit.And(SessBrief.SessionHanded, AppConsts.HANDED_LEFT) == AppConsts.HANDED_LEFT)
End Sub

Public Sub SessionBriefGetDurationDisplayText(SessBrief As SessionBriefData) As String
	
	Dim SessMin As Int = SessBrief.SessionDurationTicks / DateTime.TicksPerMinute
	Dim SessSec As Int = (SessBrief.SessionDurationTicks / DateTime.TicksPerSecond) - (SessMin * 60)
	
	Return NumberFormat(SessMin, 2, 0) & ":" & NumberFormat(SessSec, 2, 0)
End Sub



