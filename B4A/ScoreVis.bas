B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.1
@EndOfDesignText@
' ScoreVis Class encapsulates a score visualization that can be skinned with different looks.
'          
' Usage: 
'   - A panel is created either via code or by the designer into which the visualization will fit.
'       The panel must be a square size with height == width
'   - An instance of this class is created and Initialize is called passing the panel 
'   - The class consumer can hide or show the whole thing via the panel's Visible property
'   - When the UI has a score to show the user within this ScoreVis instance the SetScore 
'     subroutine should be called with the score to visualize along with a flag indicating
'     if the score will be shown next to (on the immediate right of) a scale from 0 to 100.
' 
' Implementation details:
'   - Each different look for the score is defined by a Score Visualization Variant
'     to completely define a variant the following must be setup.
'     - A variant number must be created in AppConsts and given a variant number between
'       SCOREVIS_VARIANT_FIRST and SCOREVIS_VARIANT_LAST.
'     - The following image files must exist in the File.DirAssets folder (n is the variant number)
'       all these image files must be a square (aspect ratio 1:1)
'         n_score_background_very_low.png : panel background for a very low score
'         n_score_background_low.png      : panel background for a low score
'         n_score_background_med.png      : panel background for a medium score
'         n_score_background_high.png     : panel background for a high score
'         n_score_background_none.png     : panel background for a score of 0 (none)
'     - The following files can optionally be created and placed in the File.DirAssets folder:
'         n_score_background_scale.png    : panel background for all scores when the panel is 
'                                           to be used beside (directly to the right of a scale)
'                                           when not present the background based on score level 
'                                           high, med, low, very low, etc will be used
'     - Other constants for the variant can be set in the different arrays in 
'       AppConsts that are named like this: SCOREVIS_XXX_ARR where XXX describes the thing that
'       differs for each variant and the array has a value for each variant.

Sub Class_Globals
	Private HoldingPanel As Panel

	Private Const SCORE_BBLABEL_INDEX As Int = 0
	
	' Font size of 50 is the "normal" font size for a panel that is 120dip x 120dip
	Private Const SCORE_DEFAULT_FONT_SIZE As Int = 50
	Private Const HOLDING_PANEL_DEFAULT_HEIGHT As Int = 120dip
	Private Const HOLDING_PANEL_DEFAULT_WIDTH As Int = 120dip

	Private FastScoreBitmapHolder As ScoreVisBitmapHolder
	Private FastScoreFontSize As Int
	Private FastScoreColorHexStr As String
	Private FastScoreColor As Int
	Private FastScoreLabelLeft As Int
	Private FastScoreLabelTop As Int
	Private FastScoreLabelWidth As Int
	Private FastScoreLabelHeight As Int

End Sub

' Initializes the instance of a ScoreVis. 
' PanelForVisual is the panel into which the visualization must fit.  The panel needs to be 
' square with an equal height and width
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
Private Sub SetBackgroundForScore(Score As Int, ForUseWithScale As Boolean)
'	Dim Level As Int = SessionHelper.SensorValueToMuscleLevel(SCORE)
'	Dim BitmapToUse As B4XBitmap = LevelToBackBitmapMap.Get(Level)
'	If (BitmapToUse == Null) Then
'		BitmapToUse = xui.LoadBitmapResize(File.DirAssets, AppConsts.ASSETS_SCORE_BACKGROUND_NONE_FILENAME, HoldingPanel.Width, HoldingPanel.Height, True)
'	End If
'	
	Dim BitmapToUse As B4XBitmap = ScoreVisHelper.GetBackgroundBitmapForScore(Score, HoldingPanel.Height, HoldingPanel.Height, ForUseWithScale)
	HoldingPanel.SetBackgroundImage(BitmapToUse)
End Sub


' Get the BBLabel for the layout.
Private Sub GetScoreBBLabel As BBLabel
	Dim TempView As View = HoldingPanel.GetView(SCORE_BBLABEL_INDEX)
	Return TempView.Tag.As(BBLabel)
End Sub


' Sets the internal state for the score visualization for the 
' variant set in app settings
Public Sub SetupFastScore
	Dim CurVisVariant As Int = AppVars.SettingsGetScoreVisualVariant
	SetVariantForFastScore(CurVisVariant)
End Sub

' Sets internal state for passed variant
Public Sub SetVariantForFastScore(VariantToUse As Int)

	Dim NewHolder As ScoreVisBitmapHolder
	NewHolder.Initialize
	NewHolder.SetupForVariant(VariantToUse, HoldingPanel.Width, HoldingPanel.Height)
	FastScoreBitmapHolder = NewHolder
	
	Dim SizeFactorH As Double =  HoldingPanel.Height/HOLDING_PANEL_DEFAULT_HEIGHT
	Dim SizeFactorW As Double =  HoldingPanel.Width/HOLDING_PANEL_DEFAULT_WIDTH
	Dim SizeFactorToUse As Double = Min(SizeFactorH, SizeFactorW)
	SizeFactorToUse = SizeFactorToUse * AppConsts.SCOREVIS_FONT_SIZE_FACTOR_ARR(VariantToUse)

	' adjust for differences in page/screen size
	SizeFactorToUse = SizeFactorToUse * AppVars.GetMinFactorPages
	FastScoreFontSize = Round(SizeFactorToUse * SCORE_DEFAULT_FONT_SIZE)


	Dim LabelView As B4XView = GetScoreBBLabel.mBase
	LabelView.Height = HoldingPanel.Height
	LabelView.Width = 100%x    ' Round(100%x * LABEL_WIDTH_FACTOR)

	'UiHelper.HorizCenterInParent(LabelView)
	UiHelper.HorizPositionInParent(LabelView, AppConsts.SCOREVIS_HORIZ_FACTOR_ARR(VariantToUse))
	
	Dim LABEL_VERT_CENTER_FACTOR As Double = AppConsts.SCOREVIS_VERT_FACTOR_ARR(VariantToUse)
	UiHelper.VertPositionViewInParent(LabelView, LABEL_VERT_CENTER_FACTOR)

	FastScoreLabelLeft = LabelView.Left
	FastScoreLabelTop  = LabelView.Top
	FastScoreLabelWidth = LabelView.Width
	FastScoreLabelHeight = LabelView.Height

	FastScoreColor = AppConsts.SCOREVIS_FONT_COLOR_ARR(VariantToUse)
	Dim ByteConv As ByteConverter
	
	Dim ColorHexStr As String = ByteConv.HexFromBytes(ByteConv.IntsToBytes(Array As Int(FastScoreColor)))
	' add the # and remove the alpha value from the hex string
	If (ColorHexStr.Length > 6) Then
		ColorHexStr = ColorHexStr.SubString(2)
	End If
	ColorHexStr = "#" & ColorHexStr
	FastScoreColorHexStr = ColorHexStr
	
End Sub

' Sets the score fast.  It must have been setup via 
' SetVariantForFastScore prior to calling.  Also its assumed that 
' it is not to be used with a Score Scale, just the score badge by itself
' NewScore is the new score to display
Public Sub SetScoreFast(NewScore As Int)
	HoldingPanel.SetBackgroundImage(FastScoreBitmapHolder.GetBackgroundBitmapForScore(NewScore, False))

	Dim LabelView As B4XView = GetScoreBBLabel.mBase
	LabelView.Left = FastScoreLabelLeft
	LabelView.Top = FastScoreLabelTop
	LabelView.Width = FastScoreLabelWidth
	LabelView.Height = FastScoreLabelHeight
	
	GetScoreBBLabel.Text = $"[B][Color=${FastScoreColorHexStr}][TextSize=${FastScoreFontSize}]${NewScore}[/TextSize][/Color][/B]"$
    'GetScoreBBLabel.Text = "NPS"
	
End Sub

' copy the fast score settings from a source score visualization instance
' this should be faster than recacluating the settings.
Public Sub CopyFastScoreSetupFrom(SrcScoreVis As ScoreVis)
	FastScoreBitmapHolder = SrcScoreVis.FastScoreBitmapHolder.ShallowClone
	FastScoreColor = SrcScoreVis.FastScoreColor
	FastScoreColorHexStr = SrcScoreVis.FastScoreColorHexStr
	FastScoreFontSize = SrcScoreVis.FastScoreFontSize
	
	FastScoreLabelLeft = SrcScoreVis.FastScoreLabelLeft
	FastScoreLabelTop = SrcScoreVis.FastScoreLabelTop
	FastScoreLabelWidth = SrcScoreVis.FastScoreLabelWidth
	FastScoreLabelHeight = SrcScoreVis.FastScoreLabelHeight
End Sub

Public Sub GetFastScoreBitmapHolder As ScoreVisBitmapHolder
	Return FastScoreBitmapHolder
End Sub

Public Sub GetFastScoreFontSize As Int
	Return FastScoreFontSize
End Sub

Public Sub GetFastScoreFontColorHexStr As String
	Return FastScoreColorHexStr
End Sub

PUblic Sub GetFastScoreLabelLeft As Int
	Return FastScoreLabelLeft
End Sub

Public Sub GetFastScoreLabelTop As Int
	Return FastScoreLabelTop
End Sub

Public Sub GetFastScoreLabelHeight As Int
	Return FastScoreLabelHeight
End Sub


Public Sub GetFastScoreLabelWidth As Int
	Return FastScoreLabelWidth
End Sub


Public Sub SetViewToMatchFastScore(ViewToSet As B4XView)
	ViewToSet.Color = FastScoreColor
	ViewToSet.TextSize = FastScoreFontSize
	ViewToSet.Left = FastScoreLabelLeft
	ViewToSet.Top = FastScoreLabelTop
	ViewToSet.Width = FastScoreLabelWidth
	ViewToSet.Height = FastScoreLabelHeight
End Sub

' Set the score for this instance.  This includes changing the background 
' and the text appropriately
' NewScore is the score to which this instance will be set.
Public Sub SetScore(NewScore As Int, ForUseWithScale As Boolean)
	SetBackgroundForScore(NewScore, ForUseWithScale)
	Dim CurVisVariant As Int = AppVars.SettingsGetScoreVisualVariant

	Dim SizeFactorH As Double =  HoldingPanel.Height/HOLDING_PANEL_DEFAULT_HEIGHT
	Dim SizeFactorW As Double =  HoldingPanel.Width/HOLDING_PANEL_DEFAULT_WIDTH
	Dim SizeFactorToUse As Double = Min(SizeFactorH, SizeFactorW)
	SizeFactorToUse = SizeFactorToUse * AppConsts.SCOREVIS_FONT_SIZE_FACTOR_ARR(CurVisVariant)

	' adjust for differences in page/screen size
	SizeFactorToUse = SizeFactorToUse * AppVars.GetMinFactorPages

	Dim LabelView As B4XView = GetScoreBBLabel.mBase
	LabelView.Height = HoldingPanel.Height
	LabelView.Width = HoldingPanel.Width '100%x    ' Round(100%x * LABEL_WIDTH_FACTOR)
	
	

	UiHelper.HorizCenterInParent(LabelView)
	UiHelper.HorizPositionInParent(LabelView, AppConsts.SCOREVIS_HORIZ_FACTOR_ARR(CurVisVariant))
	
	Dim LABEL_VERT_CENTER_FACTOR As Double = AppConsts.SCOREVIS_VERT_FACTOR_ARR(CurVisVariant)
	UiHelper.VertPositionViewInParent(LabelView, LABEL_VERT_CENTER_FACTOR)
	
	Dim FontSizeToUse As Int
	FontSizeToUse = Round(SizeFactorToUse * SCORE_DEFAULT_FONT_SIZE)
	
	Dim ColorToUse As Int = AppConsts.SCOREVIS_FONT_COLOR_ARR(CurVisVariant)
	Dim ByteConv As ByteConverter
	
	Dim ColorHexStr As String = ByteConv.HexFromBytes(ByteConv.IntsToBytes(Array As Int(ColorToUse)))
	' add the # and remove the alpha value from the hex string
	If (ColorHexStr.Length > 6) Then 
		ColorHexStr = ColorHexStr.SubString(2)
	End If
	ColorHexStr = "#" & ColorHexStr
	GetScoreBBLabel.Text = $"[B][Color=${ColorHexStr}][TextSize=${FontSizeToUse}]${NewScore}[/TextSize][/Color][/B]"$

	'GetScoreBBLabel.Redraw
End Sub