B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
Sub Class_Globals
	Private Root As B4XView 'ignore
	Private xui As XUI
	Private StackedAreaChart As xChart
	Private StackedMetricChart As xChart
	Private StackedMetricChartPanel As B4XView
	Private Dialog As B4XDialog
	Private SessionList As List
	
	Private Const CHART_MODE_NOT_CONFIGURED As Int = -1
	Private Const CHART_MODE_MUSCLE_ACTIVATION As Int = 0
	Private Const CHART_MODE_HEART_RATE As Int = 1
	Private Const CHART_MODE_RESPITORY_RATE As Int = 2
	Private Const CHART_MODE_SCORE As Int = 3
	
	Private MinAxisY As Float = 0.0     ' min value for Y axis
	Private MaxAxisY As Float = 100.0   ' max value for y axis
	
	Private ChartMode As Int
	Private UniversalMuscleIdsList As List		'List of universal muscle IDs to chart, only applicable to CHART_MODE_MUSCLE_ACTIVATION
	
	Type SessionMetricData(Key As String, MinValue As Int, AvgValue As Int, MaxValue As Int, SessionName As String, DateTimeTicks As Long, fullDateString As String, timeSessionString As String)
	Private SessionMetricsList As List
	
End Sub

'Initializes the object. You can add parameters to this method if needed.
Public Sub Initialize(Root1 As B4XView, chart As xChart)
	Root = Root1
	ChartMode = CHART_MODE_NOT_CONFIGURED
	SessionList.Initialize
	UniversalMuscleIdsList.Initialize
	StackedAreaChart = chart
	Dialog.Initialize(Root) ' Root is your main activity/page panel
	Dialog.BackgroundColor = Colors.White
	SessionMetricsList.Initialize
	Dim ParentWidth As Int = Root.Width
	Dim ParentHeight As Int = Root.Height
	StackedMetricChartPanel = xui.CreatePanel("")
	StackedMetricChartPanel.SetLayoutAnimated(0, 0, 0, ParentWidth - AppConsts.DEFAULT_CONTROL_SPACING * 2, ParentHeight / 2 + AppConsts.DEFAULT_CONTROL_SPACING )
	StackedMetricChartPanel.LoadLayout(PageConsts.STACKED_METRICS_CHART_LAYOUT_NAME)
	StackedMetricChart.Height = ParentHeight/ 2
End Sub

Public Sub DrawChart(DoInvalidate As Boolean)
	If (ChartMode == CHART_MODE_NOT_CONFIGURED) Then
		ImpLog.LogError("SessionMetricChart, DrawChart called before mode configured")
		Return
	End If
	
	If (ChartMode == CHART_MODE_MUSCLE_ACTIVATION) Then
		DrawMuscleMarkersMinMaxAvg
	Else
		DrawNormalChart
	End If
End Sub


Private Sub DrawNormalChart()
	SessionMetricsList.Clear
	Dim TopMaxSensorSample As SensorSampleData
	Dim BotMaxSensorSample As SensorSampleData
	
	Dim HasData As Boolean = False
	
	For Each OneSess As Session In SessionList
		Dim MaxAct As Int = 0
		Dim MinAct As Int = 0
		
		BotMaxSensorSample = GetBotMaxSampleForSession(OneSess)
		TopMaxSensorSample = GetTopMaxSampleForSession(OneSess)
			
		If (ChartMode == CHART_MODE_HEART_RATE) Then
			' Max HR		
			MaxAct = Max(TopMaxSensorSample.HeartRate, BotMaxSensorSample.HeartRate)
			MinAct = Min(TopMaxSensorSample.HeartRate, BotMaxSensorSample.HeartRate)
		Else If (ChartMode == CHART_MODE_SCORE) Then
			' One score
			MaxAct = SessionHelper.CalcSessionScore(OneSess)
			MinAct = MaxAct
		Else If (ChartMode == CHART_MODE_RESPITORY_RATE) Then
			' Max RR
			MaxAct = Max(TopMaxSensorSample.RespitoryRate, BotMaxSensorSample.RespitoryRate)
			MinAct = Min(TopMaxSensorSample.RespitoryRate, BotMaxSensorSample.RespitoryRate)
		End If
			
		HasData = True
		Dim data As SessionMetricData
		data.Initialize
		data.Key = OneSess.GetDateDisplayText
		data.MinValue = MinAct
		data.AvgValue = (MaxAct + MinAct) / 2
		data.MaxValue = MaxAct
		
		data.SessionName = OneSess.GetSessionName
		data.DateTimeTicks = OneSess.GetDateTimeTicks
		data.fullDateString = OneSess.GetFullDateDisplayText
		data.timeSessionString = OneSess.GetTimeDisplayText
		SessionMetricsList.Add(data)
	Next
	If HasData Then
		DrawLineChart
	Else
		StackedAreaChart.Visible = False
	End If
End Sub

' Draw the min, max and average muscle markers in a col
' Col is the column into which the markers should be drawn
Private Sub DrawMuscleMarkersMinMaxAvg()
	If (UniversalMuscleIdsList.Size <= 0) Then
		Return
	End If
	SessionMetricsList.Clear
	Dim TopMaxSensorSample As SensorSampleData
	Dim BotMaxSensorSample As SensorSampleData

	Dim TopMinSensorSample As SensorSampleData
	Dim BotMinSensorSample As SensorSampleData

	Dim TopAvgSensorSample As SensorSampleData
	Dim BotAvgSensorSample As SensorSampleData

	Dim UnivId As Int = UniversalMuscleIdsList.Get(0)
	Dim HasData As Boolean = False
	For Each OneSess As Session In SessionList
	
		BotMaxSensorSample = GetBotMaxSampleForSession(OneSess) ' OneSess.GetCopyOfBottomMaxSensorSampleData
		TopMaxSensorSample = GetTopMaxSampleForSession(OneSess) ' OneSess.GetCopyOfTopMaxSensorSampleData

		BotMinSensorSample = GetBotMinSampleForSession(OneSess) ' OneSess.GetCopyOfBottomMinSensorSampleData
		TopMinSensorSample = GetTopMinSampleForSession(OneSess) ' OneSess.GetCopyOfTopMinSensorSampleData
			
		TopAvgSensorSample = GetTopAvgSampleForSession(OneSess) ' OneSess.GetCopyOfTopAvgSensorSampleData
		BotAvgSensorSample = GetBotAvgSampleForSession(OneSess) ' OneSess.GetCopyOfBottomAvgSensorSampleData
		
		Dim MaxMuscleAct As Int = -1
		Dim MinMuscleAct As Int = 9999
		Dim AvgMuscleAct As Int = 0
		''For Each UnivId As Int In UniversalMuscleIdsList
			
		If (SessionHelper.UniversalMuscleIdIsBottom(UnivId)) Then
			' Its a bottom sensor
			Dim BotSensorId As Int = SessionHelper.UniversalMuscleIdToBottomMuscleId(UnivId)
				
			' Max
			If (BotMaxSensorSample.SensorValList.Get(BotSensorId) > MaxMuscleAct) Then
				MaxMuscleAct = BotMaxSensorSample.SensorValList.Get(BotSensorId)
			End If
				
			' Min
			If (BotMinSensorSample.SensorValList.Get(BotSensorId) < MinMuscleAct) Then
				MinMuscleAct = BotMinSensorSample.SensorValList.Get(BotSensorId)
			End If
				
			'Avg
			AvgMuscleAct = AvgMuscleAct + BotAvgSensorSample.SensorValList.Get(BotSensorId)
		Else
			' must be top sensor
			Dim TopSensorId As Int = SessionHelper.UniversalMuscleIdToTopMuscleId(UnivId)

			' Max
			If (TopMaxSensorSample.SensorValList.Get(TopSensorId) > MaxMuscleAct) Then
				MaxMuscleAct = TopMaxSensorSample.SensorValList.Get(TopSensorId)
			End If
				
			' Min
			If (TopMinSensorSample.SensorValList.Get(TopSensorId) < MinMuscleAct) Then
				MinMuscleAct = TopMinSensorSample.SensorValList.Get(TopSensorId)
			End If
				
			'Avg
			AvgMuscleAct = AvgMuscleAct + TopAvgSensorSample.SensorValList.Get(TopSensorId)
			HasData = True
			Dim data As SessionMetricData
			data.Initialize
			data.Key = OneSess.GetDateDisplayText
			data.MinValue =MinMuscleAct
			data.AvgValue = AvgMuscleAct
			data.MaxValue = MaxMuscleAct
			data.SessionName = OneSess.GetSessionName
			data.DateTimeTicks = OneSess.GetDateTimeTicks
			data.fullDateString = OneSess.GetFullDateDisplayText
			data.timeSessionString = OneSess.GetTimeDisplayText
			SessionMetricsList.Add(data)
		End If
	Next
	If HasData Then
		DrawLineChart
	Else
		StackedAreaChart.Visible = False
	End If
End Sub

Private Sub DrawLineChart()
	StackedAreaChart.ClearData
	SetDefaultChartColorScheme(StackedAreaChart, 5dip)
	Dim SessionMetricGroup As Map
	SessionMetricsList.SortType("DateTimeTicks", True)
	SessionMetricGroup = GroupSessionListByDate(SessionMetricsList)
	Dim IsFirstItem As Boolean = True
	For Each Key In SessionMetricGroup.Keys
		Dim MinVal As Int = 9999
		Dim TotalAvgVal As Int
		Dim AvgVal As Int
		Dim MaxVal As Int
		Dim SessionMetrics As List = SessionMetricGroup.Get(Key)
		For Each MetricData As SessionMetricData In SessionMetrics
			If MetricData.MinValue < MinVal Then
				MinVal = MetricData.MinValue
			End If
			If MetricData.MaxValue > MaxVal Then
				MaxVal = MetricData.MaxValue
			End If
			TotalAvgVal = TotalAvgVal + MetricData.AvgValue
		Next
		AvgVal = TotalAvgVal / SessionMetrics.Size
		Dim Label As String = ""
		
		'Adjust first item to avoid cut off text
		If IsFirstItem Then
			IsFirstItem = False
			
			Label = "         "
			If ChartMode == CHART_MODE_RESPITORY_RATE Then
				Label = Label & "    "
			End If
		End If
		
		Label = Label & Key & " (" & SessionMetrics.Size & ")"
		
		StackedAreaChart.AddLineMultiplePoints(Label, Array As Double(AvgVal, MaxVal - AvgVal), True)
	Next
	
	StackedAreaChart.YMinValue = MinAxisY
	StackedAreaChart.YMaxValue = MaxAxisY
	StackedAreaChart.ScaleTextSize = UiHelper.ScaleText(10)
	StackedAreaChart.DrawChart
End Sub

' set default chart theme
Private Sub SetDefaultChartColorScheme(TargetChart As xChart, StrokeWidth As Int)
	TargetChart.Visible = True
	TargetChart.AddLine2("avg", AppConsts.CORE_IMPACT_GREEN_ARGB, StrokeWidth, "CIRCLE", True, AppConsts.CORE_IMPACT_GREEN_ARGB)
	TargetChart.AddLine2("max", AppConsts.CORE_IMPACT_GREEN_ARGB, 0dip, "NONE", False, AppConsts.CORE_IMPACT_GREEN_ARGB)
	TargetChart.ChartBackgroundColor = Colors.White
	TargetChart.XAxisName = ""
	TargetChart.YAxisName = ""
	TargetChart.IncludeLegend = False
	TargetChart.DisplayValues = False
	TargetChart.DisplayValuesOnHover = False
	TargetChart.Title = ""
	TargetChart.ValuesTextColor = xui.Color_Black
	TargetChart.AutomaticScale = False
	TargetChart.GridFrameColor = xui.Color_White
End Sub


Public Sub CursorTouch (Action As Int, CursorPointIndex As Int)
	If Action = 1 Then ' Move
		StackedMetricChart.ClearData
		StackedMetricChart.YMinValue = StackedAreaChart.YMinValue
		StackedMetricChart.YMaxValue = StackedAreaChart.YMaxValue
		SetDefaultChartColorScheme(StackedMetricChart, 5dip)
		Dim val As PointData = StackedAreaChart.Points.Get(CursorPointIndex)
		Dim Day As String = val.X
		Dim Title As String
		' Render by day
		Dim IsFirst As Boolean = True
		Dim LastItem As SessionMetricData = Null
		Dim ItemCount As Int = 0
		Dim SpaceCount As Int = 0

		For Each SessionMetricData As SessionMetricData In SessionMetricsList
			If Day.Contains(SessionMetricData.Key) Then
				LastItem = SessionMetricData
				ItemCount = ItemCount + 1
			End If
		Next

		For Each SessionMetricData As SessionMetricData In SessionMetricsList
			If Day.Contains(SessionMetricData.Key) Then
				Title = SessionMetricData.fullDateString
				
				Dim BaseLabel As String = $"${SessionMetricData.timeSessionString} (${SessionMetricData.SessionName})"$
				Dim Label As String = BaseLabel
        
				SpaceCount = BaseLabel.Length
				Dim Padding As String = ""
            
				For i = 1 To SpaceCount
					Padding = Padding & " "
				Next
					
				If ChartMode == CHART_MODE_RESPITORY_RATE Or IsFirst Then
					Padding = Padding & "     "
				End If
		
				If IsFirst Then
					Label = Padding & BaseLabel
					IsFirst = False
				Else If LastItem == SessionMetricData Then
					Label = BaseLabel & Padding
				End If
        
				StackedMetricChart.AddLineMultiplePoints( _
		            Label, _
		            Array As Double( _
		                SessionMetricData.AvgValue, _
		                SessionMetricData.MaxValue - SessionMetricData.AvgValue _
		            ), _
		            True _
		        )
			End If
		Next
		
		StackedMetricChart.Title = "Sessions on " & Title
		StackedMetricChart.TitleTextSize = UiHelper.ScaleText(15)
		StackedMetricChart.ScaleTextSize = UiHelper.ScaleText(10)
		StackedMetricChart.Width = Root.Width + (SpaceCount -1) * 2dip
		StackedMetricChart.DrawChart
		Wait For (Dialog.ShowCustom(StackedMetricChartPanel, "OK", "", "")) Complete (Result As Int)
	End If
End Sub


' Group the metric by Date
Private Sub GroupSessionListByDate(SourceSessionMetricsList As List) As Map
	Dim MetricGroupMap As Map
	MetricGroupMap.Initialize
	For Each SessionMetric As SessionMetricData In SourceSessionMetricsList
		Dim Key As String = SessionMetric.Key
		' 1. Check if the group list already exists in the map
		If MetricGroupMap.ContainsKey(Key) Then
			' 2. Get the existing list and add the current product
			Dim tempList As List = MetricGroupMap.Get(Key)
			tempList.Add(SessionMetric)
		Else
			' 3. Create a new list for this new category
			Dim newList As List
			newList.Initialize
			newList.Add(SessionMetric)
			MetricGroupMap.Put(Key, newList)
		End If
	Next
	Return MetricGroupMap
End Sub



' Set a pointer to the session list to use.
' The sssion list will not be modified or sessions changed other than 
' possibly forcing Analyze to run on them
' This must be called prior to calling DrawChart
Public Sub SetSessionList(NewSessList As List)
	Dialog.Close(xui.DialogResponse_Cancel)
	SessionList = NewSessList
End Sub

' Configure the chart for HeartRate Values
' One of the ConfigureForXxxx subroutines must be called before DrawChart is called
Public Sub ConfigureForHeartRate
	ChartMode = CHART_MODE_HEART_RATE
	MinAxisY = 0.0
	MaxAxisY = 130.0
End Sub

' Configure the chart for Respitory Rate Values
' One of the ConfigureForXxxx subroutines must be called before DrawChart is called
Public Sub ConfigureForRespitoryRate
	ChartMode = CHART_MODE_RESPITORY_RATE
	MinAxisY = 0.0
	MaxAxisY = 60.0
End Sub

' Configure the chart for Muscle Activation Values
' One of the ConfigureForXxxx subroutines must be called before DrawChart is called
' NewUniversalMuscleIdList is a list of Ints, where each int is a UniversalMuscleId
' That should be considered when drawing the marks for the activation of the session.
Public Sub ConfigureForMuscleActivation(NewUniversalMuscleIdList As List)
	ChartMode = CHART_MODE_MUSCLE_ACTIVATION
	MinAxisY = 0.0
	MaxAxisY = 100.0
	UniversalMuscleIdsList.Clear
	For Each OneUnivId As Int In NewUniversalMuscleIdList
		Dim NewVal As Int = OneUnivId
		UniversalMuscleIdsList.Add(NewVal)
	Next
End Sub

' Configure the chart for session scores
' One of the ConfigureForXxxx subroutines must be called before DrawChart is called
Public Sub ConfigureForScore
	ChartMode = CHART_MODE_SCORE
	MinAxisY = 0.0
	MaxAxisY = 100.0
End Sub

Private Sub GetTopMaxSampleForSession(Sess As Session) As SensorSampleData
	If (AppVars.SettingsGetUseEnhancedSamples) Then
		Return Sess.GetCopyOfTopEnhancedMaxSensorSampleData
	Else
		Return Sess.GetCopyOfTopMaxSensorSampleData
	End If
End Sub


Private Sub GetTopMinSampleForSession(Sess As Session) As SensorSampleData
	If (AppVars.SettingsGetUseEnhancedSamples) Then
		Return Sess.GetCopyOfTopEnhancedMinSensorSampleData
	Else
		Return Sess.GetCopyOfTopMinSensorSampleData
	End If
End Sub

Private Sub GetTopAvgSampleForSession(Sess As Session) As SensorSampleData
	If (AppVars.SettingsGetUseEnhancedSamples) Then
		Return Sess.GetCopyOfTopEnhancedAvgSensorSampleData
	Else
		Return Sess.GetCopyOfTopAvgSensorSampleData
	End If
End Sub


Private Sub GetBotMaxSampleForSession(Sess As Session) As SensorSampleData
	If (AppVars.SettingsGetUseEnhancedSamples) Then
		Return Sess.GetCopyOfBottomEnhancedMaxSensorSampleData
	Else
		Return Sess.GetCopyOfBottomMaxSensorSampleData
	End If
End Sub


Private Sub GetBotMinSampleForSession(Sess As Session) As SensorSampleData
	If (AppVars.SettingsGetUseEnhancedSamples) Then
		Return Sess.GetCopyOfBottomEnhancedMinSensorSampleData
	Else
		Return Sess.GetCopyOfBottomMinSensorSampleData
	End If
End Sub

Private Sub GetBotAvgSampleForSession(Sess As Session) As SensorSampleData
	If (AppVars.SettingsGetUseEnhancedSamples) Then
		Return Sess.GetCopyOfBottomEnhancedAvgSensorSampleData
	Else
		Return Sess.GetCopyOfBottomAvgSensorSampleData
	End If
End Sub

Private Sub StackedMetricChart_CursorTouch (Action As Int, CursorPointIndex As Int)
	If Action = 1 Then ' Move
		Dim val As PointData = StackedMetricChart.Points.Get(CursorPointIndex)
		Dim Day As String = val.X.Trim
		ToastMessageShow(Day, False)
	End If
End Sub