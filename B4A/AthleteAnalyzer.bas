B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.3
@EndOfDesignText@
Sub Class_Globals
	Private AthId As String
	Private Ath As Athlete
	Private CompletedInit As Boolean = False
	'Private CompletedAnalysis As Boolean = False
	
	Public DATA_ID_IMPACT_SCORE As Int = 1
	Private ImpactScore As Double = 0.0
	
	Public DATA_ID_PRECISION_SCORE As Int = 2
	Private PrecisionScore As Double = 0.0
	
	Public DATA_ID_BEST_SESS_SCORE As Int = 3
	Private BestSessionScore As Double = 0.0
	
	Public DATA_ID_WORST_SESS_SCORE As Int = 4
	Private WorstSessionScore As Double = 0.0
	
	Public DATA_ID_RANKING As Int = 5
	Private Ranking As Int = 0
	
	Private CallBackObj As Object = Null
	
	Private AnalysisCanceled As Boolean = False
	
	'Private AnalyzingLock As Lock
End Sub

'Initializes the this instance of the class.  
'AthleteId is the identifier of the athlete to analyze
'As the analysis is completes a subroutine on CallBackObj 
'with the following signature will be called:
'    Public Sub AA_AthleteAnalysisDone(AthAnalyzer As AthleteAnalyzer, DataId As Int)
Public Sub Initialize(AthleteId As String, ObjWithCallBack As Object)
	'AnalyzingLock.Initialize(False)
	CallBackObj = ObjWithCallBack
	CompletedInit = False
	AthId = AthleteId
	ClearAnalyzedResults

	Ath = DataFactory.GetDataManager.AthleteGetForId(AthId)
	If (Ath == Null) Then
		ImpLog.LogError("AtheleteAnalyzer could not retrieve athlete")
		Return
	End If

	CompletedInit = True
End Sub

Private Sub ClearAnalyzedResults
	ImpactScore = 0.0
	PrecisionScore = 0.0
	BestSessionScore = 0.0
	WorstSessionScore = 0.0
	Ranking = 0
	AnalysisCanceled = False
End Sub

' Asynchronouslly analyze the athlete specified in the init save results for later retrieval
' via GetXxx subs.  
' In that callback AthAnalyzer can be used to get the results of the analysis but only for 
' the data specified in DataId which will be one of DATA_ID_XXX
' Return True if worked and started analyzing or false if object not initialized 
' or could not start analyzation sucessfully.
Public Sub AnalyzeNowAsync As Boolean
	
	If (Not(CompletedInit)) Then
		ImpLog.LogError("AthleteAnalyzer - AnalyzeNowAsync called before init complete")
		Return False
	End If
	
'	If (Not(AnalyzingLock.WaitFor(2000))) Then
'		ImpLog.LogError("AthleteAnalyzer - AnalyzeNowAsync Could not get lock.")
'		Return False
'	End If
	
	'CompletedAnalysis = False
	ClearAnalyzedResults
	AnalyzeSessionsAsync
	AnalyzeAthletesAsync
	'CompletedAnalysis = True
	
'	AnalyzingLock.Unlock
	Return True
End Sub

' analyze the session info for the athlete
Private Sub AnalyzeSessionsAsync
	
	Dim SessionScoreSum As Int = 0
	Dim AthleteImpactScore As Double = 0.0
	Dim AthletePrecisionScore As Double = 0.0
	Dim AthleteBestSessionScore As Double = 0.0
	Dim SessBriefList As List
	SessBriefList.Initialize
	DataFactory.GetDataManager.SessionBriefGetForAthleteIdAndSensorConfig(AthId, AppVars.SettingsGetSensorConfigVer, SessBriefList)

	If (SessBriefList.Size > 0) Then
		' we have sessions so calculate the overall impact score for all sessions
		If (AppVars.SettingsGetUseEnhancedSamples) Then
			' using enhanced scores
			For Each OneBrief As SessionBriefData In SessBriefList
				SessionScoreSum = SessionScoreSum + OneBrief.SessionScoreEnh
				If (OneBrief.SessionScoreEnh > AthleteBestSessionScore) Then
					AthleteBestSessionScore = OneBrief.SessionScoreEnh
				End If
				Sleep(0)
			Next
		Else
			' using raw scores
			For Each OneBrief As SessionBriefData In SessBriefList
				SessionScoreSum = SessionScoreSum + OneBrief.SessionScoreRaw
				If (OneBrief.SessionScoreRaw > AthleteBestSessionScore) Then
					AthleteBestSessionScore = OneBrief.SessionScoreRaw
				End If
				Sleep(0)
			Next
		End If
		AthleteImpactScore = SessionScoreSum / SessBriefList.Size
	End If

	ImpactScore = AthleteImpactScore
	'CallSub3(CallBackObj, "AA_AthleteAnalysisDone", Me, DATA_ID_IMPACT_SCORE)
	DoCallBack(DATA_ID_IMPACT_SCORE)

	
	BestSessionScore = AthleteBestSessionScore
	'CallSub3(CallBackObj, "AA_AthleteAnalysisDone", Me, DATA_ID_BEST_SESS_SCORE)
	DoCallBack(DATA_ID_BEST_SESS_SCORE)
	
	Dim DevSqrSum As Double = 0.0
	
	If (AppVars.SettingsGetUseEnhancedSamples) Then
		' using enhanced scores
		For Each OneBrief As SessionBriefData In SessBriefList
			Dim OneDeviation As Double = OneBrief.SessionScoreEnh - AthleteImpactScore
			DevSqrSum = DevSqrSum + (OneDeviation * OneDeviation)
			Sleep(0)
		Next
	Else
		' using raw scores
		For Each OneBrief As SessionBriefData In SessBriefList
			For Each OneBrief As SessionBriefData In SessBriefList
				Dim OneDeviation As Double = OneBrief.SessionScoreRaw - AthleteImpactScore
				DevSqrSum = DevSqrSum + (OneDeviation * OneDeviation)
				Sleep(0)
			Next
		Next
	End If
	
	Dim Variance As Double = 0.0
	If (SessBriefList.Size > 0) Then
		If (SessBriefList.Size > 1) Then
			Variance = DevSqrSum / (SessBriefList.Size - 1)
		Else
			Variance = DevSqrSum / SessBriefList.Size
		End If
		Dim StdDev As Double = Sqrt(Variance)  ' the standard deviation for all sessions
		AthletePrecisionScore = 100.0 - StdDev
	End If
	
	PrecisionScore = AthletePrecisionScore
	'CallSub3(CallBackObj, "AA_AthleteAnalysisDone", Me, DATA_ID_PRECISION_SCORE)
	DoCallBack(DATA_ID_PRECISION_SCORE)
	
End Sub


Private Sub DoCallBack(DataId As Int)
	If (AnalysisCanceled) Then
		Return
	End If
	
	CallSub3(CallBackObj, "AA_AthleteAnalysisDone", Me, DataId)
End Sub

Public Sub CancelAnalysis
	AnalysisCanceled = True
End Sub

' Call back for Utilities.GetAthleteRankingListAsync
Public Sub U_AthleteRankListDone(RankingList As List)
	Dim AthRank As Int
	Dim AthCount As Int = 0
	'For Each AthId As String In RankingList
	For Each AthIdObj As Object In RankingList
		Dim AthId As String = AthIdObj.As(String)
		AthCount = AthCount + 1
		If (AthId == Ath.GetAthleteId) Then
			' found the ranking for current athlete
			AthRank = AthCount
			Exit
		End If
	Next
	Ranking = AthRank
	'CallSub3(CallBackObj, "AA_AthleteAnalysisDone", Me, DATA_ID_RANKING)
	DoCallBack(DATA_ID_RANKING)
End Sub


'Analyze this athlete with respect to the other athletes.
Private Sub AnalyzeAthletesAsync
	Utilities.GetAthleteRankingListAsync(Me)
End Sub

Public Sub GetImpactScore As Double
	Return ImpactScore
End Sub

Public Sub GetPrecisionScore As Double
	Return PrecisionScore
End Sub

Public Sub GetBestScore As Double 
	Return BestSessionScore
End Sub

Public Sub GetWorstScore As Double 
	Return WorstSessionScore
End Sub

Public Sub GetRanking As Int
	Return Ranking
End Sub


