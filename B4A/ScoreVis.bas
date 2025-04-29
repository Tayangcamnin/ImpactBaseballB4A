B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.1
@EndOfDesignText@
Sub Class_Globals
	Private HoldingPanel As Panel


	'Private CurVisualVarient As Int
	
	Private Const SCORE_BBLABEL_INDEX As Int = 0
	
	Private Const LABEL_WIDTH_FACTOR As Double = 0.8
	'Private LABEL_VERT_CENTER_FACTOR As Double = 0.55
	
	' Font size of 50 is the "normal" font size for a panel that is 120dip x 120dip
	Private Const SCORE_DEFAULT_FONT_SIZE As Int = 50
	Private Const HOLDING_PANEL_DEFAULT_HEIGHT As Int = 120dip
	Private Const HOLDING_PANEL_DEFAULT_WIDTH As Int = 120dip

End Sub

'Initializes the object. You can add parameters to this method if needed.
Public Sub Initialize (PanelForVisual As Panel)
	HoldingPanel = PanelForVisual
	HoldingPanel.LoadLayout("ScoreVisLayout")
	
	'CurVisualVarient = AppVars.SettingsGetScoreVisualVariant
	If (AppConsts.SCOREVIS_VERT_FACTOR_ARR.Length <> (AppConsts.SCOREVIS_VARIANT_LAST + 1)) Then
		ImpLog.LogError("ScoreVis Initialize VertCenterFactorForVisVarArr is wrong size")
		'LABEL_VERT_CENTER_FACTOR = AppConsts.SCOREVIS_VARIANT_FIRST
	Else 
		'LABEL_VERT_CENTER_FACTOR = AppConsts.SCOREVIS_VERT_FACTOR_ARR(CurVisualVarient)
	End If

	Dim TextEng As BCTextEngine
	TextEng.Initialize(PanelForVisual)
	
	GetScoreBBLabel.Text = $"[B][TextSize=50] [/TextSize][/B]"$

End Sub


' Set the background image for a passed score. the image will be based on the level of the score
' very low, low, med, high, or none.
Private Sub SetBackgroundForScore(Score As Int)
'	Dim Level As Int = SessionHelper.SensorValueToMuscleLevel(SCORE)
'	Dim BitmapToUse As B4XBitmap = LevelToBackBitmapMap.Get(Level)
'	If (BitmapToUse == Null) Then
'		BitmapToUse = xui.LoadBitmapResize(File.DirAssets, AppConsts.ASSETS_SCORE_BACKGROUND_NONE_FILENAME, HoldingPanel.Width, HoldingPanel.Height, True)
'	End If
'	
	Dim BitmapToUse As B4XBitmap = ScoreVisHelper.GetBackgroundBitmapForScore(Score, HoldingPanel.Height, HoldingPanel.Height)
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
	Dim CurVisVariant As Int = AppVars.SettingsGetScoreVisualVariant

	Dim SizeFactorH As Double =  HoldingPanel.Height/HOLDING_PANEL_DEFAULT_HEIGHT
	Dim SizeFactorW As Double =  HoldingPanel.Width/HOLDING_PANEL_DEFAULT_WIDTH
	Dim SizeFactorToUse As Double = Min(SizeFactorH, SizeFactorW)
	SizeFactorToUse = SizeFactorToUse * AppConsts.SCOREVIS_FONT_SIZE_FACTOR_ARR(CurVisVariant)

	Dim LabelView As B4XView = GetScoreBBLabel.mBase
	LabelView.Height = HoldingPanel.Height
	LabelView.Width = 100%x    ' Round(100%x * LABEL_WIDTH_FACTOR)
	
	

	UiHelper.HorizCenterInParent(LabelView)
	UiHelper.HorizPositionInParent(LabelView, AppConsts.SCOREVIS_HORIZ_FACTOR_ARR(CurVisVariant))
	
	Dim LABEL_VERT_CENTER_FACTOR As Double = AppConsts.SCOREVIS_VERT_FACTOR_ARR(CurVisVariant)
	UiHelper.VertPositionViewInParent(LabelView, LABEL_VERT_CENTER_FACTOR)
	
	Dim FontSizeToUse As Int
	FontSizeToUse = Round(SizeFactorToUse * SCORE_DEFAULT_FONT_SIZE)
	
	'GetScoreBBLabel.mBase.TextColor = Colors.Red 'AppConsts.SCOREVIS_FONT_COLOR_ARR(CurVisVariant)
	Dim ColorToUse As Int = AppConsts.SCOREVIS_FONT_COLOR_ARR(CurVisVariant)
	Dim ByteConv As ByteConverter
	
	Dim ColorHexStr As String = ByteConv.HexFromBytes(ByteConv.IntsToBytes(Array As Int(ColorToUse)))
	' add the # and remove the alpha value from the hex string
	If (ColorHexStr.Length > 6) Then 
		ColorHexStr = ColorHexStr.SubString(2)
	End If
	ColorHexStr = "#" & ColorHexStr
	GetScoreBBLabel.Text = $"[B][Color=${ColorHexStr}][TextSize=${FontSizeToUse}]${NewScore}[/TextSize][/Color][/B]"$

	GetScoreBBLabel.Redraw
End Sub