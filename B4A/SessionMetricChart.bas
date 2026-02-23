B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=12.8
@EndOfDesignText@
Sub Class_Globals
	Private xui As XUI
	Private ChartCanvas As B4XCanvas	
	
	Private LeftPad As Float = 0.0
	Private TopPad As Float = 0.0
	Private RightPad As Float = 0.0
	Private BottomPad As Float = 0.0
	
	' This is a rectangle inside the targetrect for the canvas in which the whole chart will be drawn
	Private ChartRect As B4XRect
	Private GridRect As B4XRect
	Private LegendRect As B4XRect

	Private SessionList As List

	Private GridNumCols As Int = AppConsts.MAX_METRICS_SESSIONS + 1 ' plus one for the labels on the left
	Private MinAxisY As Float = 0.0     ' min value for Y axis
	Private MaxAxisY As Float = 100.0   ' max value for y axis
	Private GridNumRows As Int = 6  ' Rows are 0 at top, and GridNumRows-1 at bottom has header text in it
	Private GridRowHeight As Float
	Private GridColWidth As Float 
	Private Const CHART_STROKE_WIDTH As Float = 2.0
	Private Const DEFAULT_CELL_TEXT_SIZE As Float = 22
	Private CellFont As B4XFont
	Private CellFontSize As Float
	
	Private Const DEFAULT_LEGEND_HEIGHT As Float = 100.0
	
	Private Const CELL_VERT_ALIGN_CENTER As Int = 0  'ignore
	Private Const CELL_VERT_ALIGN_TOP As Int = 1	 'ignore
	Private Const CELL_VERT_ALIGN_BOTTOM As Int = 2  'ignore
	
	Private Const CELL_HORZ_ALIGN_CENTER As Int = 0
	Private Const CELL_HORZ_ALIGN_LEFT As Int = 1
	Private Const CELL_HORZ_ALIGN_RIGHT As Int = 2
	
	Private Const DEFAULT_CELL_TEXT_PAD As Float = 6.0
	
	Private Const MAX_BAR_COLOR As Int =  Colors.ARGB(255, 204, 220, 72)
	
	Private Const CHART_MODE_NOT_CONFIGURED As Int = -1
	Private Const CHART_MODE_MUSCLE_ACTIVATION As Int = 0
	Private Const CHART_MODE_HEART_RATE As Int = 1
	Private Const CHART_MODE_RESPITORY_RATE As Int = 2
	Private Const CHART_MODE_SCORE As Int = 3
	
	Private ChartMode As Int
	Private UniversalMuscleIdsList As List		'List of universal muscle IDs to chart, only applicable to CHART_MODE_MUSCLE_ACTIVATION
	
End Sub

'Initializes the object. You can add parameters to this method if needed.
Public Sub Initialize(InOwningPanel As Panel)
	ChartCanvas.Initialize(InOwningPanel)
	ChartRect.Initialize(ChartCanvas.TargetRect.Left, ChartCanvas.TargetRect.Top, ChartCanvas.TargetRect.Right, ChartCanvas.TargetRect.Bottom)
	GridRect.Initialize(ChartCanvas.TargetRect.Left, ChartCanvas.TargetRect.Top, ChartCanvas.TargetRect.Right, ChartCanvas.TargetRect.Bottom - DEFAULT_LEGEND_HEIGHT)
	LegendRect.Initialize(GridRect.Left, GridRect.Bottom, GridRect.Right, ChartCanvas.TargetRect.Bottom)

	CellFontSize = DEFAULT_CELL_TEXT_SIZE
	CellFont = xui.CreateDefaultFont(CellFontSize)
	ChartMode = CHART_MODE_NOT_CONFIGURED
	
	UniversalMuscleIdsList.Initialize
End Sub


' Caclulates the grid rect and chart rect and legend rect based on the padding settings
' and panal size.
Private Sub CalcResize
	
	' Chart Rect is the entire canvas minus some padding on all sides
	ChartRect.Left = LeftPad
	ChartRect.Right = ChartCanvas.TargetRect.Width - RightPad
	ChartRect.Top = TopPad
	ChartRect.Bottom = ChartCanvas.TargetRect.Height - BottomPad
	
	' Grid Rect is the area for the grid be displayed which
	' is the ChartRect minus some room on the bottom that is 
	' saved for the legend
	GridRect.Left = ChartRect.Left
	GridRect.Right = ChartRect.Right
	GridRect.Bottom = ChartRect.Bottom - DEFAULT_LEGEND_HEIGHT
	GridRect.Top = ChartRect.Top
	
	' Size of each Cell
	GridColWidth = (GridRect.Width) / GridNumCols
	GridRowHeight = GridRect.Height / GridNumRows
	
	' Legend area is right below the grid
	LegendRect.Left = GridRect.Left
	LegendRect.Top = GridRect.Bottom
	LegendRect.Bottom = LegendRect.Top + DEFAULT_LEGEND_HEIGHT
	LegendRect.Right = GridRect.Right
	
End Sub

Public Sub InvalidateChart
	ChartCanvas.Invalidate
End Sub

Public Sub DrawChart(DoInvalidate As Boolean)
	' NPS DEBUG draw a rectangle over the entire canvas 
	'ChartCanvas.DrawRect(ChartCanvas.TargetRect, Colors.LightGray, True, 1.0)
	
	' NPS DEBUG draw a rectangle over the Chart Rect part of the canvas
	'ChartCanvas.DrawRect(ChartRect, Colors.Green, True, 1.0)

	' NPS DEUB draw circles in upper left and bottom right of the chart rect
	'ChartCanvas.DrawCircle(ChartRect.Left+50, ChartRect.Top+50, 50, Colors.Red, True, 1.0)
	'ChartCanvas.DrawCircle(ChartRect.Right-50, ChartRect.Bottom-50, 50, Colors.Green, True, 1.0)
	
	If (ChartMode == CHART_MODE_NOT_CONFIGURED) Then
		ImpLog.LogError("SessionMetricChart, DrawChart called before mode configured")
		Return
	End If
	
	' Clear everything then redraw
	ChartCanvas.DrawRect(GridRect, Colors.White, True, 1.0) ' clear grid
	ChartCanvas.DrawRect(LegendRect, Colors.White, True, 1.0) ' clear ledend
	DrawGrid(False)
	DrawHeadersY(False)
	DrawHeadersX(False)
	'DrawMarkersMinMaxAvg(False)
	DrawMaxBars(False)
	If (DoInvalidate) Then
		InvalidateChart
	End If
End Sub

' Draw the horizontal and veritcal lines for the chart
' Pass DoInvalidate true if you want the chart to redraw
Private Sub DrawGrid(DoInvalidate As Boolean)
	' Draw vertical lines	
	Dim VertLineX As Float = GridRect.Left + GridColWidth
	Dim VertLineIndex As Int
	For VertLineIndex = 1 To GridNumCols - 1
		ChartCanvas.DrawLine(VertLineX, GridRect.Top, VertLineX, GridRect.Bottom, Colors.Black, CHART_STROKE_WIDTH)
		VertLineX = VertLineX + GridColWidth
	Next

'	' Draw horizontal lines
	Dim HorzLineY As Float = GridRect.Top + GridRowHeight
	Dim HorzLineIndex As Int
	For HorzLineIndex = 1 To GridNumRows - 1
		ChartCanvas.DrawLine(GridRect.Left, HorzLineY, GridRect.Right, HorzLineY, Colors.Black, CHART_STROKE_WIDTH)
		HorzLineY = HorzLineY + GridRowHeight
	Next

	If (DoInvalidate) Then
		InvalidateChart
	End If
End Sub


' Draw the headers along the X axis.  For each column along the bottom X a string identifying 
' session will be rendered.
' Pass DoInvalidate true if you want to force redraw
Private Sub DrawHeadersX(DoInvalidate As Boolean)

	If ((SessionList == Null) Or (Not(SessionList.IsInitialized)) Or (SessionList.Size<1)) Then
		ImpToast.ShowError(Null, "No Sessions Selected.")
		ImpLog.LogError("SessionMetricChart has no sessions")
		Return
	End If

	Dim SaveDateFormat As String = DateTime.DateFormat
	Dim SaveTimeFormat As String = DateTime.TimeFormat
	DateTime.DateFormat = "MM/dd/yyyy"
	DateTime.TimeFormat = "hh:mm a"

	Dim NumSessions As Int = Min(SessionList.size,  AppConsts.MAX_METRICS_SESSIONS)
	Dim SessIndex As Int
	For SessIndex = 0 To NumSessions - 1
		Dim OneSess As Session = SessionList.Get(SessIndex)
		Dim SessTickTime As Long = OneSess.GetDateTimeTicks
		Dim HeaderLabel1 As String = DateTime.Date(SessTickTime)
		Dim HeaderLabel2 As String = DateTime.Time(SessTickTime)
		DrawTextInCell(GridNumRows - 1, SessIndex+1, HeaderLabel1, CELL_VERT_ALIGN_TOP, CELL_HORZ_ALIGN_CENTER, True, False)
		DrawTextInCell(GridNumRows - 1, SessIndex+1, HeaderLabel2, CELL_VERT_ALIGN_BOTTOM, CELL_HORZ_ALIGN_CENTER, True, False)
	Next

	DateTime.DateFormat = SaveDateFormat
	DateTime.TimeFormat = SaveTimeFormat

	If (DoInvalidate) Then
		InvalidateChart
	End If
End Sub

' Draw the headers along the left side of the chart in column 0
' numbers will be displayed in every row of that column to 
' evenly divide the possible values for each column
Private Sub DrawHeadersY(DoInvalidate As Boolean)
	
	' The span of values along the Y axis.  0 to 100 or 
	' possibly differnt depending in the mode of the chart
	Dim SpanY As Int = Round(MaxAxisY - MinAxisY)
	
	' The number of values for each step on the Y axis
	Dim StepY As Int = SpanY/(GridNumRows - 1)
	
	' Starting at the top row the CellValue is the max value
	Dim CellValNum As Int = Round(MaxAxisY)
	
	Dim CurRow As Int
	For CurRow = 0 To (GridNumRows - 1)
		Dim TextToDraw As String = CellValNum
		If (ChartMode == CHART_MODE_MUSCLE_ACTIVATION) Then
			TextToDraw = TextToDraw & "%"
		End If

		DrawTextInCell(CurRow, 0, TextToDraw, CELL_VERT_ALIGN_TOP, CELL_HORZ_ALIGN_CENTER, True, False)
		CellValNum = CellValNum - StepY
	Next

	If (DoInvalidate) Then
		InvalidateChart
	End If
End Sub


' Get the rect for the whole column of the grid.
' the top left cell is row 0 and col 0
Private Sub GetColRect(Col As Int) As B4XRect
	Dim CellRect As B4XRect
	'Dim Top As Float
	Dim Left As Float
	'Top = GridRect.Top 
	Left = GridRect.Left + (Col * GridColWidth)
	CellRect.Initialize(Left, GridRect.Top, Left + GridColWidth, GridRect.Bottom)
	Return CellRect
End Sub

' the top left cell is row 0 and col 0
Private Sub GetCellRect(Row As Int, Col As Int) As B4XRect 
	Dim CellRect As B4XRect
	Dim Top As Float
	Dim Left As Float
	Top = GridRect.Top + (Row * GridRowHeight)
	Left = GridRect.Left + (Col * GridColWidth)
	CellRect.Initialize(Left, Top, Left + GridColWidth, Top + GridRowHeight)
	Return CellRect
End Sub

Private Sub DrawTextInCell(Row As Int, Col As Int, Text As String, VertAlign As Int, HorzAlign As Int, ResizeToFit As Boolean, DoInvalidate As Boolean)
	Dim PosX As Float
	Dim PosY As Float
	Dim FontToUse As B4XFont = CellFont
	Dim TextRect As B4XRect = ChartCanvas.MeasureText(Text, FontToUse)
	Dim TextPadToUse As Float = DEFAULT_CELL_TEXT_PAD
	Dim CellRect As B4XRect = GetCellRect(Row, Col)
	Dim FontSizeToUse As Float = CellFontSize
	If ResizeToFit Then
		Do While ((TextRect.Width > (CellRect.Width - (2*TextPadToUse))) And (FontSizeToUse > 4))
			FontSizeToUse = FontSizeToUse - 0.5
			FontToUse = xui.CreateDefaultFont(FontSizeToUse)
			TextRect = ChartCanvas.MeasureText(Text, FontToUse)
		Loop
	End If
	
	If (HorzAlign == CELL_HORZ_ALIGN_LEFT) Then
		PosX = CellRect.Left + TextPadToUse
	Else If (HorzAlign == CELL_HORZ_ALIGN_RIGHT) Then
		PosX = CellRect.Right - TextRect.Width - TextPadToUse
	Else ' Center
		PosX = CellRect.CenterX - (TextRect.Width/2)
	End If
	
	If (VertAlign == CELL_VERT_ALIGN_TOP) Then
		' Top align
		PosY = CellRect.Top + TextRect.Height + TextPadToUse
	Else If (VertAlign == CELL_VERT_ALIGN_BOTTOM) Then
		' Bottom Align
		PosY = CellRect.Bottom - TextPadToUse
	Else ' Center align
		PosY = CellRect.CenterY + (TextRect.Height/2)
	End If
	
	' PosY is the bottom of the text we are drawing
	ChartCanvas.DrawText(Text, PosX, PosY, FontToUse, Colors.Black, "LEFT")
	If (DoInvalidate) Then
		InvalidateChart
	End If
End Sub


' Draw Text in the specified column
' Col is the column into which the text should be drawn
' ValueY is the value that indicate where the text should be drawn, it must be within MinAxisY and MaxAxisY
' Text is the text to draw, HorzAlign is the horizontal alignment for the text, 
' ResizeToFit should be set to true if the text size should be reduced to fit in the column
' DoInvalidate should be true to invalidate the chart.
Private Sub DrawTextInCol(Col As Int, ValueY As Float, Text As String, HorzAlign As Int, ResizeToFit As Boolean, DoInvalidate As Boolean)
	Dim PosX As Float
	Dim PosY As Float
	Dim FontToUse As B4XFont = CellFont
	Dim TextRect As B4XRect = ChartCanvas.MeasureText(Text, FontToUse)
	Dim TextPadToUse As Float = DEFAULT_CELL_TEXT_PAD
	
	' This is a rectangle within the column into which we want to fit the text.  If we wanted it to 
	' fit within a cell, then this would be a cell rect but we aren't limiting it to a cell
	' start it at the top cell for the column and adjust the top and bottom of it according to 
	' ValueY
	Dim RectWithinCol As B4XRect = GetCellRect(0, Col)

	Dim ColRect As B4XRect = GetColRect(Col)
	ColRect.Bottom = ColRect.Bottom - GridRowHeight
	Dim SpanY As Float = MaxAxisY - MinAxisY
	
	' percent ValueY is compared to the span
	Dim ValYToSpan As Float = (ValueY - MinAxisY)/SpanY
	
	' number of pixels from bottom of rect to center of markerY
	Dim MarkerCenterYFromBottom As Float =  ValYToSpan * ColRect.Height 
	
	' This is the Y position of the top of the rect into which we want to draw the text
	Dim MarkerCenterY As Float = ColRect.Bottom - MarkerCenterYFromBottom

	RectWithinCol.Top = MarkerCenterY
	RectWithinCol.Bottom = RectWithinCol.Top + GridRowHeight
	If ((RectWithinCol.Top > ColRect.Bottom) Or (RectWithinCol.Bottom > ColRect.Bottom)) Then
		' The top of the text would be below the bottom value column and into the bottom header text
		' so just draw it on the bottom row above and call it good
		DrawTextInCell(GridNumRows-2, Col, Text, CELL_VERT_ALIGN_BOTTOM, HorzAlign, ResizeToFit, DoInvalidate)
		Return
	End If
	
	If ((RectWithinCol.Top < ColRect.Top) Or (RectWithinCol.Bottom < ColRect.Top)) Then
		' The top of the text would be below the bottom value column and into the bottom header text
		' so just draw it on the bottom row above and call it good
		DrawTextInCell(0, Col, Text, CELL_VERT_ALIGN_TOP, HorzAlign, ResizeToFit, DoInvalidate)
		Return
	End If
	
	
	Dim FontSizeToUse As Float = CellFontSize
	If ResizeToFit Then
		Do While ((TextRect.Width > (RectWithinCol.Width - (2*TextPadToUse))) And (FontSizeToUse > 4))
			FontSizeToUse = FontSizeToUse - 0.5
			FontToUse = xui.CreateDefaultFont(FontSizeToUse)
			TextRect = ChartCanvas.MeasureText(Text, FontToUse)
		Loop
	End If
	
	If (HorzAlign == CELL_HORZ_ALIGN_LEFT) Then
		PosX = RectWithinCol.Left + TextPadToUse
	Else If (HorzAlign == CELL_HORZ_ALIGN_RIGHT) Then
		PosX = RectWithinCol.Right - TextRect.Width - TextPadToUse
	Else ' Center
		PosX = RectWithinCol.CenterX - (TextRect.Width/2)
	End If

	PosY = RectWithinCol.Top + TextRect.Height + TextPadToUse
	
	' PosY is the bottom of the text we are drawing
	ChartCanvas.DrawText(Text, PosX, PosY, FontToUse, Colors.Black, "LEFT")
	If (DoInvalidate) Then
		InvalidateChart
	End If
End Sub



' Draw the a bar for the max values
Private Sub DrawMaxBars(DoInvalidate As Boolean)

	Dim Col As Int = 1
	Dim TopMaxSensorSample As SensorSampleData
	Dim BotMaxSensorSample As SensorSampleData

'	Dim TopMinSensorSample As SensorSampleData
'	Dim BotMinSensorSample As SensorSampleData
'
'	Dim TopAvgSensorSample As SensorSampleData
'	Dim BotAvgSensorSample As SensorSampleData

	If (ChartMode == CHART_MODE_MUSCLE_ACTIVATION) Then
		' New UI
		DrawMuscleMarkersMinMaxAvg
	Else	
		For Each OneSess As Session In SessionList
			BotMaxSensorSample = GetBotMaxSampleForSession(OneSess) ' OneSess.GetCopyOfBottomMaxSensorSampleData
			TopMaxSensorSample = GetTopMaxSampleForSession(OneSess) ' OneSess.GetCopyOfTopMaxSensorSampleData

	'		BotMinSensorSample = OneSess.GetCopyOfBottomMinSensorSampleData
	'		TopMinSensorSample = OneSess.GetCopyOfTopMinSensorSampleData
	'		
	'		TopAvgSensorSample = OneSess.GetCopyOfTopAvgSensorSampleData
	'		BotAvgSensorSample = OneSess.GetCopyOfBottomAvgSensorSampleData
			
			If (ChartMode == CHART_MODE_HEART_RATE) Then
				
				' Max HR
				Dim MaxHeartRate As Int = BotMaxSensorSample.HeartRate
				If (TopMaxSensorSample.HeartRate > MaxHeartRate) Then
					MaxHeartRate = TopMaxSensorSample.HeartRate
				End If
				DrawBarInCol(Col, MaxHeartRate, MAX_BAR_COLOR, False)
				
				' Avg HR
				'Dim AvgHeartRate As Int = Round((BotAvgSensorSample.HeartRate + TopAvgSensorSample.HeartRate) / 2)
				'DrawMarkerInCol(Col, AvgHeartRate, MARKER_AVG_COLOR, False)

			Else If (ChartMode == CHART_MODE_SCORE) Then
				
				' One score
				Dim SessScore As Int = SessionHelper.CalcSessionScore(OneSess)
				DrawBarInCol(Col, SessScore, MAX_BAR_COLOR, False)

			
			Else If (ChartMode == CHART_MODE_RESPITORY_RATE) Then
				
				' Max RR
				Dim MaxRespRate As Int = BotMaxSensorSample.RespitoryRate
				If (TopMaxSensorSample.RespitoryRate > MaxRespRate) Then
					MaxRespRate = TopMaxSensorSample.RespitoryRate
				End If
				DrawBarInCol(Col, MaxRespRate, MAX_BAR_COLOR, False)
				
				' Avg RR
				'Dim AvgRespRate As Int = Round((BotAvgSensorSample.RespitoryRate + TopAvgSensorSample.RespitoryRate) / 2)
				'DrawMarkerInCol(Col, AvgRespRate, MARKER_AVG_COLOR, False)
				
			'Else if (ChartMode == CHART_MODE_MUSCLE_ACTIVATION) Then
				'DrawMuscleMarkersMinMaxAvg(Col, OneSess)
			'	DrawMuscleBars(Col, OneSess)
			End If
			
			
			Col = Col + 1
		Next
	End If
	If (DoInvalidate) Then
		InvalidateChart
	End If
End Sub



' Draw the markers for all sessions.  one marker for min, one for max, and one for avg
'Private Sub DrawMarkersMinMaxAvg(DoInvalidate As Boolean) 'ignore
'
'	Dim Col As Int = 1
'	Dim TopMaxSensorSample As SensorSampleData
'	Dim BotMaxSensorSample As SensorSampleData
'
'	Dim TopMinSensorSample As SensorSampleData
'	Dim BotMinSensorSample As SensorSampleData
'
'	Dim TopAvgSensorSample As SensorSampleData
'	Dim BotAvgSensorSample As SensorSampleData
'
'	
'	For Each OneSess As Session In SessionList
'		BotMaxSensorSample = GetBotMaxSampleForSession(OneSess) ' OneSess.GetCopyOfBottomMaxSensorSampleData
'		TopMaxSensorSample = GetTopMaxSampleForSession(OneSess) ' OneSess.GetCopyOfTopMaxSensorSampleData
'
'		BotMinSensorSample = GetBotMinSampleForSession(OneSess) ' OneSess.GetCopyOfBottomMinSensorSampleData
'		TopMinSensorSample = GetTopMinSampleForSession(OneSess) ' OneSess.GetCopyOfTopMinSensorSampleData
'		
'		TopAvgSensorSample = GetTopAvgSampleForSession(OneSess) ' OneSess.GetCopyOfTopAvgSensorSampleData
'		BotAvgSensorSample = GetBotAvgSampleForSession(OneSess) ' OneSess.GetCopyOfBottomAvgSensorSampleData
'		
'		If (ChartMode == CHART_MODE_HEART_RATE) Then
'			
'			' Max HR
'			Dim MaxHeartRate As Int = BotMaxSensorSample.HeartRate
'			If (TopMaxSensorSample.HeartRate > MaxHeartRate) Then
'				MaxHeartRate = TopMaxSensorSample.HeartRate
'			End If
'			DrawMarkerInCol(Col, MaxHeartRate, MARKER_MAX_COLOR, False)
'			
'			' Min HR
'			Dim MinHeartRate As Int = BotMinSensorSample.HeartRate
'			If (TopMinSensorSample.HeartRate < MinHeartRate) Then
'				MinHeartRate = TopMinSensorSample.HeartRate
'			End If
'			DrawMarkerInCol(Col, MinHeartRate, MARKER_MIN_COLOR, False)
'			
'			' Avg HR
'			Dim AvgHeartRate As Int = Round((BotAvgSensorSample.HeartRate + TopAvgSensorSample.HeartRate) / 2)
'			DrawMarkerInCol(Col, AvgHeartRate, MARKER_AVG_COLOR, False)
'		
'		Else If (ChartMode == CHART_MODE_SCORE) Then
'			' Score doesn't have min/max/avg within a single session
'			' so nothing to do here.
'			
'			
'		Else If (ChartMode == CHART_MODE_RESPITORY_RATE) Then
'			
'			' Max RR
'			Dim MaxRespRate As Int = BotMaxSensorSample.RespitoryRate
'			If (TopMaxSensorSample.RespitoryRate > MaxRespRate) Then
'				MaxRespRate = TopMaxSensorSample.RespitoryRate
'			End If
'			DrawMarkerInCol(Col, MaxRespRate, MARKER_MAX_COLOR, False)
'			
'			' Min RR
'			Dim MinRespRate As Int = BotMinSensorSample.RespitoryRate
'			If (TopMinSensorSample.RespitoryRate < MinRespRate) Then
'				MinRespRate = TopMinSensorSample.RespitoryRate
'			End If
'			DrawMarkerInCol(Col, MinRespRate, MARKER_MIN_COLOR, False)
'			
'			' Avg RR
'			Dim AvgRespRate As Int = Round((BotAvgSensorSample.RespitoryRate + TopAvgSensorSample.RespitoryRate) / 2)
'			DrawMarkerInCol(Col, AvgRespRate, MARKER_AVG_COLOR, False)
'		Else if (ChartMode == CHART_MODE_MUSCLE_ACTIVATION) Then
'			DrawMuscleMarkersMinMaxAvg(Col, OneSess)
'			
'		End If
'		
'		
'		Col = Col + 1
'	Next
'	
'	If (DoInvalidate) Then
'		InvalidateChart
'	End If
'End Sub

' Draw the min, max and average muscle markers in a col
' Col is the column into which the markers should be drawn
Private Sub DrawMuscleMarkersMinMaxAvg()
	
	If (UniversalMuscleIdsList.Size <= 0) Then
		Return
	End If
	
	Dim TopMaxSensorSample As SensorSampleData
	Dim BotMaxSensorSample As SensorSampleData

	Dim TopMinSensorSample As SensorSampleData
	Dim BotMinSensorSample As SensorSampleData

	Dim TopAvgSensorSample As SensorSampleData
	Dim BotAvgSensorSample As SensorSampleData
	
	Dim Points As List
	Points.Initialize
	
	Dim UnivId As Int = UniversalMuscleIdsList.Get(0)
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
		For Each UnivId As Int In UniversalMuscleIdsList
			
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
				Points.Add(Array(OneSess.GetDateTimeTicks, MinMuscleAct, AvgMuscleAct, MaxMuscleAct))
			End If
		Next
		'Avg from the sum in the Loop
		''AvgMuscleAct = AvgMuscleAct / UniversalMuscleIdsList.Size
	
	Next
End Sub

' Draw a marker in the center of a specified cell.  The DrawMarkerInCol is probably 
' a better function to call.
Private Sub DrawMarkerInCell(Row As Int, Col As Int, MarkerColor As Int, DoInvalidate As Boolean) 'ignore
	Dim CellRect As B4XRect = GetCellRect(Row, Col)
	Dim MarkerHeight As Float = Max(CellRect.Height / 10, 5)
	ImpLog.LogInfo("Marker Height: " & MarkerHeight)
	Dim MarkerRect As B4XRect
	MarkerRect.Initialize(CellRect.Left + 10,  CellRect.CenterY - (MarkerHeight/2), CellRect.Right - 10, CellRect.CenterY + ((MarkerHeight/2)))
	ChartCanvas.DrawRect(MarkerRect, MarkerColor, True, 1.0)

	If (DoInvalidate) Then
		InvalidateChart
	End If
End Sub


' Draw a marker within a column.  the Y location of the marker will be proportionate to ValueY's value
' Col is the column to draw in
' ValueY is the value for the marker and must be within MinAxisY and MaxAxisY
' MarkerColor can be any color ARGB value but should probably be one of MARKER_XXX_COLOR values  
' Pass True to DoInvalidate if you want to froce invalidation.
'Private Sub DrawMarkerInCol(Col As Int, ValueY As Float, MarkerColor As Int, DoInvalidate As Boolean)
'	Dim ColRect As B4XRect = GetColRect(Col)
'	ColRect.Bottom = ColRect.Bottom - GridRowHeight
'	Dim SpanY As Float = MaxAxisY - MinAxisY
'	
'	' percent ValueY is compared to the span
'	Dim ValYToSpan As Float = (ValueY - MinAxisY)/SpanY
'	
'	' number of pixels from bottom of rect to center of markerY
'	Dim MarkerCenterYFromBottom As Float =  ValYToSpan * ColRect.Height ' ColRect.Height - MarkerCenterYToRectY
'	Dim MarkerCenterY As Float = ColRect.Bottom - MarkerCenterYFromBottom
'	
'	Dim MarkerHeight As Float = Max(GridRowHeight / 10, 5)
'	Dim MarkerRect As B4XRect
'	
'	MarkerRect.Initialize(ColRect.Left + 10,  MarkerCenterY - (MarkerHeight/2), ColRect.Right - 10, MarkerCenterY + ((MarkerHeight/2)))
'	If (MarkerRect.Bottom > ColRect.Bottom) Then
'		MarkerRect.Bottom = ColRect.Bottom 
'		MarkerRect.Top = MarkerRect.Bottom - MarkerHeight
'	End If
'	If (MarkerRect.Top < ColRect.Top) Then
'		MarkerRect.Top = ColRect.Top
'		MarkerRect.Bottom = MarkerRect.Top + MarkerHeight
'	End If
'	ChartCanvas.DrawRect(MarkerRect, MarkerColor, True, 1.0)
'
'	If (DoInvalidate) Then
'		InvalidateChart
'	End If
'End Sub


' Draw a bar within a column.  the top of the bar will be proportionate to ValueY's value
' Col is the column to draw in
' ValueY is the value for the marker and must be within MinAxisY and MaxAxisY
' BarColor can be any color ARGB value but should probably be one of MAX_BAR_COLOR values  
' Pass True to DoInvalidate if you want to froce invalidation.
Private Sub DrawBarInCol(Col As Int, ValueY As Float, MarkerColor As Int, DoInvalidate As Boolean)
	Dim ColRect As B4XRect = GetColRect(Col)
	ColRect.Bottom = ColRect.Bottom - GridRowHeight
	Dim SpanY As Float = MaxAxisY - MinAxisY
	
	' percent ValueY is compared to the span
	Dim ValYToSpan As Float = (ValueY - MinAxisY)/SpanY
	
	' number of pixels from bottom of rect to center of markerY
	Dim MarkerCenterYFromBottom As Float =  ValYToSpan * ColRect.Height ' ColRect.Height - MarkerCenterYToRectY
	Dim MarkerCenterY As Float = ColRect.Bottom - MarkerCenterYFromBottom
	
	'Dim MarkerHeight As Float = Max(GridRowHeight / 10, 5)
	Dim MarkerRect As B4XRect
	
	MarkerRect.Initialize(ColRect.Left + 10,  MarkerCenterY, ColRect.Right - 10, ColRect.Bottom) 'MarkerCenterY + ((MarkerHeight/2)))
	If (MarkerRect.Bottom > ColRect.Bottom) Then
		MarkerRect.Bottom = ColRect.Bottom 
		'MarkerRect.Top = MarkerRect.Bottom - MarkerHeight
	End If
	If (MarkerRect.Top < ColRect.Top) Then
		MarkerRect.Top = ColRect.Top
		'MarkerRect.Bottom = MarkerRect.Top + MarkerHeight
	End If

	If (MarkerRect.Top > ColRect.Bottom) Then
		MarkerRect.Top = ColRect.Bottom
		'MarkerRect.Bottom = MarkerRect.Top + MarkerHeight
	End If

	ChartCanvas.DrawRect(MarkerRect, MarkerColor, True, 1.0)
	'DrawTextInCell(0, Col, ValueY, CELL_VERT_ALIGN_CENTER, CELL_HORZ_ALIGN_CENTER, True, False)
	Dim TextToDraw As String = ValueY
	If (ChartMode == CHART_MODE_MUSCLE_ACTIVATION) Then
		TextToDraw = TextToDraw & "%"
	End If
	DrawTextInCol(Col, ValueY, TextToDraw, CELL_HORZ_ALIGN_CENTER, True, False)

	If (DoInvalidate) Then
		InvalidateChart
	End If
End Sub

' Draw the max muscle bar in a col.  All the muscles that are in the UniversalMuscleIdsList
' will be considered and the bar will use the maximum value of all those muscles.
' Col is the column into which the markers should be drawn
'Private Sub DrawMuscleBars(Col As Int, OneSess As Session)
'	
'	If (UniversalMuscleIdsList.Size <= 0) Then
'		Return
'	End If
'	
'	Dim TopMaxSensorSample As SensorSampleData
'	Dim BotMaxSensorSample As SensorSampleData
'
'	Dim TopMinSensorSample As SensorSampleData
'	Dim BotMinSensorSample As SensorSampleData
'
'	Dim TopAvgSensorSample As SensorSampleData
'	Dim BotAvgSensorSample As SensorSampleData
'	
'	
'	BotMaxSensorSample = GetBotMaxSampleForSession(OneSess) ' OneSess.GetCopyOfBottomMaxSensorSampleData
'	TopMaxSensorSample = GetTopMaxSampleForSession(OneSess) ' OneSess.GetCopyOfTopMaxSensorSampleData
'
'	BotMinSensorSample = GetBotMinSampleForSession(OneSess) ' OneSess.GetCopyOfBottomMinSensorSampleData
'	TopMinSensorSample = GetTopMinSampleForSession(OneSess) ' OneSess.GetCopyOfTopMinSensorSampleData
'		
'	TopAvgSensorSample = GetTopAvgSampleForSession(OneSess) ' OneSess.GetCopyOfTopAvgSensorSampleData
'	BotAvgSensorSample = GetBotAvgSampleForSession(OneSess) ' OneSess.GetCopyOfBottomAvgSensorSampleData
'	
'	Dim MaxMuscleAct As Int = -1
'	Dim MinMuscleAct As Int = 9999
'	Dim AvgMuscleAct As Int = 0
'	For Each UnivId As Int In UniversalMuscleIdsList
'		
'		If (SessionHelper.UniversalMuscleIdIsBottom(UnivId)) Then
'			' Its a bottom sensor
'			Dim BotSensorId As Int = SessionHelper.UniversalMuscleIdToBottomMuscleId(UnivId)
'			
'			' Max
'			If (BotMaxSensorSample.SensorValList.Get(BotSensorId) > MaxMuscleAct) Then
'				MaxMuscleAct = BotMaxSensorSample.SensorValList.Get(BotSensorId)
'			End If
'			
'			' Min
'			If (BotMinSensorSample.SensorValList.Get(BotSensorId) < MinMuscleAct) Then
'				MinMuscleAct = BotMinSensorSample.SensorValList.Get(BotSensorId)
'			End If
'			
'			'Avg
'			AvgMuscleAct = AvgMuscleAct + BotAvgSensorSample.SensorValList.Get(BotSensorId)
'		Else
'			' must be top sensor
'			Dim TopSensorId As Int = SessionHelper.UniversalMuscleIdToTopMuscleId(UnivId)
'
'			' Max
'			If (TopMaxSensorSample.SensorValList.Get(TopSensorId) > MaxMuscleAct) Then
'				MaxMuscleAct = TopMaxSensorSample.SensorValList.Get(TopSensorId)
'			End If
'			
'			' Min
'			If (TopMinSensorSample.SensorValList.Get(TopSensorId) < MinMuscleAct) Then
'				MinMuscleAct = TopMinSensorSample.SensorValList.Get(TopSensorId)
'			End If
'			
'			'Avg
'			AvgMuscleAct = AvgMuscleAct + TopAvgSensorSample.SensorValList.Get(TopSensorId)
'			
'		End If
'	Next
'	' Avg from the sum in the loop
'	AvgMuscleAct = AvgMuscleAct / UniversalMuscleIdsList.Size
'	
''	DrawMarkerInCol(Col, MaxMuscleAct, MARKER_MAX_COLOR, False)
''	DrawMarkerInCol(Col, MinMuscleAct, MARKER_MIN_COLOR, False)
''	DrawMarkerInCol(Col, AvgMuscleAct, MARKER_AVG_COLOR, False)
'	DrawBarInCol(Col, MaxMuscleAct, MAX_BAR_COLOR, False)
'	
'End Sub



Public Sub SetLeftPad(Val As Float, Redraw As Boolean)
	LeftPad = Val
	CalcResize
	If (Redraw) Then
		DrawChart(True)
	End If
End Sub

Public Sub SetTopPad(Val As Float, Redraw As Boolean)
	TopPad = Val
	CalcResize
	If (Redraw) Then
		DrawChart(True)
	End If
End Sub

Public Sub SetRightPad(Val As Float, Redraw As Boolean)
	RightPad = Val
	CalcResize
	If (Redraw) Then
		DrawChart(True)
	End If
End Sub

Public Sub SetBottomPad(Val As Float, Redraw As Boolean)
	BottomPad = Val
	CalcResize
	If (Redraw) Then
		DrawChart(True)
	End If
End Sub


'''''' These subroutines below must be called prior to calling DrawChart.


' Set a pointer to the session list to use.
' The sssion list will not be modified or sessions changed other than 
' possibly forcing Analyze to run on them
' This must be called prior to calling DrawChart
Public Sub SetSessionList(NewSessList As List)
	SessionList = NewSessList
	GridNumCols = Min(AppConsts.MAX_METRICS_SESSIONS, NewSessList.Size) + 1
	CalcResize
	DrawChart(True)
End Sub


' Configure the chart for HeartRate Values
' One of the ConfigureForXxxx subroutines must be called before DrawChart is called
Public Sub ConfigureForHeartRate
	ChartMode = CHART_MODE_HEART_RATE
	MinAxisY = 30.0
	MaxAxisY = 130.0
End Sub

' Configure the chart for Respitory Rate Values
' One of the ConfigureForXxxx subroutines must be called before DrawChart is called
Public Sub ConfigureForRespitoryRate
	ChartMode = CHART_MODE_RESPITORY_RATE
	MinAxisY = 10.0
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
