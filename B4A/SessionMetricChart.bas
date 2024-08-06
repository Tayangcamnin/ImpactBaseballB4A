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
	Private GridNumCols = MAX_NUM_SESSIONS + 1 ' plus one for the labels on the left
	Private MinAxisY As Float = 0.0     ' min value for Y axis
	Private MaxAxisY As Float = 100.0   ' max value for y axis
	Private GridNumRows As Int = 6  ' 0 to 100 by 20 with one row for labels at the bottom
	Private GridRowHeight As Float
	Private GridColWidth As Float 
	Private Const CHART_STROKE_WIDTH As Float = 2.0
	
End Sub

'Initializes the object. You can add parameters to this method if needed.
Public Sub Initialize(InOwningPanel As Panel)
	ChartCanvas.Initialize(InOwningPanel)
	ChartRect.Initialize(ChartCanvas.TargetRect.Left, ChartCanvas.TargetRect.Top, ChartCanvas.TargetRect.Right, ChartCanvas.TargetRect.Bottom)
	GridRect.Initialize(ChartCanvas.TargetRect.Left, ChartCanvas.TargetRect.Top, ChartCanvas.TargetRect.Right, ChartCanvas.TargetRect.Bottom)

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
	ChartCanvas.DrawRect(ChartCanvas.TargetRect, Colors.LightGray, True, 1.0)
	
	' NPS DEBUG draw a rectangle over the Chart Rect part of the canvas
	ChartCanvas.DrawRect(ChartRect, Colors.RGB(180, 180, 230), True, 1.0)

	' NPS DEUB draw circles in upper left and bottom right of the chart rect
	'ChartCanvas.DrawCircle(ChartRect.Left+50, ChartRect.Top+50, 50, Colors.Red, True, 1.0)
	'ChartCanvas.DrawCircle(ChartRect.Right-50, ChartRect.Bottom-50, 50, Colors.Green, True, 1.0)
	
	DrawGrid(False)
	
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


