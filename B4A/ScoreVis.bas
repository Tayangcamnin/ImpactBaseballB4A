B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.1
@EndOfDesignText@
Sub Class_Globals
	Private HoldingPanel As Panel
	Private BackBitmapNone As B4XBitmap
	Private BackBitmapVeryLow As B4XBitmap
	Private BackBitmapLow As B4XBitmap
	Private BackBitmapMed As B4XBitmap
	Private BackBitmapHigh As B4XBitmap
	
	Dim LevelToBackBitmapMap As Map	
	
	Private Const SCORE_BBLABEL_INDEX As Int = 0
	
	Private Const LABEL_WIDTH_FACTOR As Double = 0.8
	Private Const LABEL_VERT_CENTER_FACTOR As Double = 0.55
	
	Private Const SCORE_DEFAULT_FONT_SIZE As Int = 50
	Private Const HOLDING_PANEL_DEFAULT_HEIGHT As Int = 120dip
	Private Const HOLDING_PANEL_DEFAULT_WIDTH As Int = 120dip

	
	Dim xui As XUI

End Sub

'Initializes the object. You can add parameters to this method if needed.
Public Sub Initialize (PanelForVisual As Panel)
	HoldingPanel = PanelForVisual
	HoldingPanel.LoadLayout("ScoreVisLayout")
	
	Dim TextEng As BCTextEngine
	TextEng.Initialize(PanelForVisual)
	
	LevelToBackBitmapMap.Initialize
	
	BackBitmapNone = xui.LoadBitmapResize(File.DirAssets, AppConsts.ASSETS_SCORE_BACKGROUND_NONE_FILENAME, HoldingPanel.Width, HoldingPanel.Height, True)
	BackBitmapVeryLow = xui.LoadBitmapResize(File.DirAssets, AppConsts.ASSETS_SCORE_BACKGROUND_VERY_LOW_FILENAME, HoldingPanel.Width, HoldingPanel.Height, True)
	BackBitmapLow = xui.LoadBitmapResize(File.DirAssets, AppConsts.ASSETS_SCORE_BACKGROUND_LOW_FILENAME, HoldingPanel.Width, HoldingPanel.Height, True)
	BackBitmapMed = xui.LoadBitmapResize(File.DirAssets, AppConsts.ASSETS_SCORE_BACKGROUND_MED_FILENAME, HoldingPanel.Width, HoldingPanel.Height, True)
	BackBitmapHigh = xui.LoadBitmapResize(File.DirAssets, AppConsts.ASSETS_SCORE_BACKGROUND_HIGH_FILENAME, HoldingPanel.Width, HoldingPanel.Height, True)

	LevelToBackBitmapMap.Put(AppConsts.MUSCLE_LEVEL_NONE, BackBitmapNone)
	LevelToBackBitmapMap.Put(AppConsts.MUSCLE_LEVEL_VERY_LOW, BackBitmapVeryLow)
	LevelToBackBitmapMap.Put(AppConsts.MUSCLE_LEVEL_LOW, BackBitmapLow)
	LevelToBackBitmapMap.Put(AppConsts.MUSCLE_LEVEL_MED, BackBitmapMed)
	LevelToBackBitmapMap.Put(AppConsts.MUSCLE_LEVEL_HIGH, BackBitmapHigh)
	
	GetScoreBBLabel.Text = $"[B][TextSize=50] [/TextSize][/B]"$

End Sub


' Set the background image for a passed score. the image will be based on the level of the score
' very low, low, med, high, or none.
Private Sub SetBackgroundForScore(SCORE As Int)
	Dim Level As Int = SessionHelper.SensorValueToMuscleLevel(SCORE)
	Dim BitmapToUse As B4XBitmap = LevelToBackBitmapMap.Get(Level)
	If (BitmapToUse == Null) Then
		BitmapToUse = xui.LoadBitmapResize(File.DirAssets, AppConsts.ASSETS_SCORE_BACKGROUND_NONE_FILENAME, HoldingPanel.Width, HoldingPanel.Height, True)
	End If
	
	HoldingPanel.SetBackgroundImage(BitmapToUse)
End Sub


' Get the BBLabel for the layout.
Private Sub GetScoreBBLabel As BBLabel
	Dim TempView As View = HoldingPanel.GetView(SCORE_BBLABEL_INDEX)
	Return TempView.Tag.As(BBLabel)
End Sub


' Set the score for this instance.  This includes changing the background 
' and the text appropriately
' NewScore is the score to which this instance will be set.
Public Sub SetScore(NewScore As Int)
	SetBackgroundForScore(NewScore)

	Dim SizeFactorH As Double =  HoldingPanel.Height/HOLDING_PANEL_DEFAULT_HEIGHT
	Dim SizeFactorW As Double =  HoldingPanel.Width/HOLDING_PANEL_DEFAULT_WIDTH
	Dim SizeFactorToUse As Double = Min(SizeFactorH, SizeFactorW)

	Dim LabelView As B4XView = GetScoreBBLabel.mBase
	LabelView.Height = HoldingPanel.Height
	LabelView.Width = Round(100%x * LABEL_WIDTH_FACTOR)

	UiHelper.HorizCenterInParent(LabelView)
	UiHelper.VertPositionViewInParent(LabelView, LABEL_VERT_CENTER_FACTOR)
	
	
	Dim FontSizeToUse As Int
	FontSizeToUse = Round(SizeFactorToUse * SCORE_DEFAULT_FONT_SIZE)
	
	GetScoreBBLabel.Text = $"[B][TextSize=${FontSizeToUse}]${NewScore}[/TextSize][/B]"$
	GetScoreBBLabel.Redraw
End Sub