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

	Private Const MAX_NUM_SESSIONS As Int = 5
	Private GridNumCols As Int = MAX_NUM_SESSIONS + 1 ' plus one for the labels on the left
	Private MinAxisY As Float = 0.0     ' min value for Y axis
	Private MaxAxisY As Float = 100.0   ' max value for y axis
	Private GridNumRows As Int = 6  ' 0 to 100 by 20 with one row for labels at the bottom
	Private GridRowHeight As Float
	Private GridColWidth As Float 
	Private Const CHART_STROKE_WIDTH As Float = 2.0
	Private Const DEFAULT_CELL_TEXT_SIZE As Float = 22
	Private CellFont As B4XFont
	Private CellFontSize As Float
	
	Private CELL_VERT_ALIGN_CENTER As Int = 0
	Private CELL_VERT_ALIGN_TOP As Int = 1
	Private CELL_VERT_ALIGN_BOTTOM As Int = 2
	
	Private CELL_HORZ_ALIGN_CENTER As Int = 0
	Private CELL_HORZ_ALIGN_LEFT As Int = 1
	Private CELL_HORZ_ALIGN_RIGHT As Int = 2
	
	Private DEFAULT_CELL_TEXT_PAD As Float = 6.0
	
	Private MARKER_MIN_COLOR As Int = Colors.ARGB(255, 102, 110, 36)
	Private MARKER_MAX_COLOR As Int = Colors.ARGB(255, 204, 220, 72)
	Private MARKER_AVG_COLOR As Int = Colors.ARGB(255, 153, 165, 54)
	
End Sub

'Initializes the object. You can add parameters to this method if needed.
Public Sub Initialize(InOwningPanel As Panel)
	ChartCanvas.Initialize(InOwningPanel)
	ChartRect.Initialize(ChartCanvas.TargetRect.Left, ChartCanvas.TargetRect.Top, ChartCanvas.TargetRect.Right, ChartCanvas.TargetRect.Bottom)
	GridRect.Initialize(ChartCanvas.TargetRect.Left, ChartCanvas.TargetRect.Top, ChartCanvas.TargetRect.Right, ChartCanvas.TargetRect.Bottom)
	CellFontSize = DEFAULT_CELL_TEXT_SIZE
	CellFont = xui.CreateDefaultFont(CellFontSize)
End Sub

Private Sub CalcResize
	ChartRect.Left = LeftPad
	ChartRect.Right = ChartCanvas.TargetRect.Width - RightPad
	ChartRect.Top = TopPad
	ChartRect.Bottom = ChartCanvas.TargetRect.Height - BottomPad
	
	GridRect.Left = ChartRect.Left
	GridRect.Right = ChartRect.Right
	GridRect.Bottom = ChartRect.Bottom - 100
	GridRect.Top = ChartRect.Top
	
	GridColWidth = (GridRect.Width) / GridNumCols
	GridRowHeight = GridRect.Height / GridNumRows
End Sub

Public Sub InvalidateChart
	ChartCanvas.Invalidate
End Sub

Public Sub DrawChart(DoInvalidate As Boolean)
	' NPS DEBUG draw a rectangle over the entire canvas 
	'ChartCanvas.DrawRect(ChartCanvas.TargetRect, Colors.LightGray, True, 1.0)
	
	' NPS DEBUG draw a rectangle over the Chart Rect part of the canvas
	'ChartCanvas.DrawRect(ChartRect, Colors.RGB(180, 180, 230), True, 1.0)

	' NPS DEUB draw circles in upper left and bottom right of the chart rect
	'ChartCanvas.DrawCircle(ChartRect.Left+50, ChartRect.Top+50, 50, Colors.Red, True, 1.0)
	'ChartCanvas.DrawCircle(ChartRect.Right-50, ChartRect.Bottom-50, 50, Colors.Green, True, 1.0)
	
	DrawGrid(False)
	DrawHeaders(False)
	DrawMarkers(False)
	
	If (DoInvalidate) Then
		InvalidateChart
	End If
End Sub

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

Private Sub DrawHeaders(DoInvalidate As Boolean)
	Dim SpanY As Int = Round(MaxAxisY - MinAxisY)
	Dim StepY As Int = SpanY/(GridNumRows - 1)
	Dim CellValNum As Int = Round(MaxAxisY)
	

	Dim CurRow As Int
	For CurRow = 0 To (GridNumRows - 1 - 1)
		DrawTextInCell(CurRow, 0, CellValNum, CELL_VERT_ALIGN_TOP, CELL_HORZ_ALIGN_CENTER, False)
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

Private Sub DrawTextInCell(Row As Int, Col As Int, Text As String, VertAlign As Int, HorzAlign As Int, DoInvalidate As Boolean)
	Dim PosX As Float
	Dim PosY As Float
	Dim TextRect As B4XRect = ChartCanvas.MeasureText(Text, CellFont)
	Dim TextPadToUse As Float = DEFAULT_CELL_TEXT_PAD
	Dim CellRect As B4XRect = GetCellRect(Row, Col)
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
	ChartCanvas.DrawText(Text, PosX, PosY, CellFont, Colors.Black, "LEFT")
	If (DoInvalidate) Then
		InvalidateChart
	End If
End Sub


Private Sub DrawMarkers(DoInvalidate As Boolean)
	DrawMarkerInCell(1, 1, MARKER_MAX_COLOR, DoInvalidate)
	DrawMarkerInCell(2, 1, MARKER_AVG_COLOR, DoInvalidate)
	DrawMarkerInCell(3, 1, MARKER_MIN_COLOR, DoInvalidate)
	
	DrawMarkerInCol(2, 40, MARKER_AVG_COLOR, DoInvalidate)
	DrawMarkerInCol(2, 50, MARKER_MAX_COLOR, DoInvalidate)
	DrawMarkerInCol(2, 35, MARKER_MIN_COLOR, DoInvalidate)
	
	DrawMarkerInCol(3, 50, MARKER_AVG_COLOR, DoInvalidate)
	DrawMarkerInCol(3, 55, MARKER_MAX_COLOR, DoInvalidate)
	DrawMarkerInCol(3, 43, MARKER_MIN_COLOR, DoInvalidate)
End Sub


Private Sub DrawMarkerInCell(Row As Int, Col As Int, MarkerColor As Int, DoInvalidate As Boolean)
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

Private Sub DrawMarkerInCol(Col As Int, ValueY As Float, MarkerColor As Int, DoInvalidate As Boolean)
	Dim ColRect As B4XRect = GetColRect(Col)
	ColRect.Bottom = ColRect.Bottom - GridRowHeight
	Dim SpanY As Float = MaxAxisY - MinAxisY
	
	' percent ValueY is compared to the span
	Dim ValYToSpan As Float = (ValueY - MinAxisY)/SpanY
	
	' number of pixels from bottom of rect to center of markerY
	Dim MarkerCenterYFromBottom As Float =  ValYToSpan * ColRect.Height ' ColRect.Height - MarkerCenterYToRectY
	Dim MarkerCenterY As Float = ColRect.Bottom - MarkerCenterYFromBottom
	
	Dim MarkerHeight As Float = Max(GridRowHeight / 10, 5)
	ImpLog.LogInfo("Marker Height: " & MarkerHeight)
	Dim MarkerRect As B4XRect
	
	MarkerRect.Initialize(ColRect.Left + 10,  MarkerCenterY - (MarkerHeight/2), ColRect.Right - 10, MarkerCenterY + ((MarkerHeight/2)))
	If (MarkerRect.Bottom > ColRect.Bottom) Then
		MarkerRect.Bottom = ColRect.Bottom 
		MarkerRect.Top = MarkerRect.Bottom - MarkerHeight
	End If
	If (MarkerRect.Top < ColRect.Top) Then
		MarkerRect.Top = ColRect.Top
		MarkerRect.Bottom = MarkerRect.Top + MarkerHeight
	End If
	ChartCanvas.DrawRect(MarkerRect, MarkerColor, True, 1.0)

	If (DoInvalidate) Then
		InvalidateChart
	End If
End Sub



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


