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

	Private Const SCORE_VIS_LABEL_INDEX As Int = 0
	
	' Font size of 50 is the "normal" font size for a panel that is 120dip x 120dip
	Private Const SCORE_DEFAULT_FONT_SIZE As Int = 50
	Private Const HOLDING_PANEL_DEFAULT_HEIGHT As Int = 120dip
	Private Const HOLDING_PANEL_DEFAULT_WIDTH As Int = 120dip

	Private FastScoreBitmapHolder As ScoreVisBitmapHolder
	Private FastScoreFontSize As Int
	Private FastScoreFontColorHexStr As String
	Private FastScoreFontColor As Int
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
	
	GetScoreVisLabel.Text = ""
End Sub


' Set the background image for a passed score. the image will be based on the level of the score
' very low, low, med, high, or none.
Private Sub SetBackgroundForScore(Score As Int, ForUseWithScale As Boolean)
	Dim BitmapToUse As B4XBitmap = ScoreVisHelper.GetBackgroundBitmapForScore(Score, HoldingPanel.Height, HoldingPanel.Height, ForUseWithScale)
	HoldingPanel.SetBackgroundImage(BitmapToUse)
End Sub


' Get the BBLabel for the layout.
'Private Sub GetScoreBBLabel As BBLabel
'	Dim TempView As View = HoldingPanel.GetView(SCORE_BBLABEL_INDEX)
'	Return TempView.Tag.As(BBLabel)
'End Sub

Private Sub GetScoreVisLabel As Label
	Dim TempView As View = HoldingPanel.GetView(SCORE_VIS_LABEL_INDEX)
	Return TempView	
End Sub


' Sets the internal state for the score visualization for the 
' variant set in app settings
Public Sub SetupFastScore
	Dim CurVisVariant As Int = AppVars.SettingsGetScoreVisualVariant
	SetFastScoreVariant(CurVisVariant)
End Sub

' Sets internal state for passed variant.  
Public Sub SetFastScoreVariant(VariantToUse As Int)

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


	Dim LabelView As B4XView = GetScoreVisLabel
	LabelView.Height = HoldingPanel.Height
	LabelView.Width = HoldingPanel.Width 

	UiHelper.HorizPositionInParent(LabelView, AppConsts.SCOREVIS_HORIZ_FACTOR_ARR(VariantToUse))
	
	Dim LABEL_VERT_CENTER_FACTOR As Double = AppConsts.SCOREVIS_VERT_FACTOR_ARR(VariantToUse)
	UiHelper.VertPositionViewInParent(LabelView, LABEL_VERT_CENTER_FACTOR)

	FastScoreLabelLeft = LabelView.Left
	FastScoreLabelTop  = LabelView.Top
	FastScoreLabelWidth = LabelView.Width
	FastScoreLabelHeight = LabelView.Height

	FastScoreFontColor = AppConsts.SCOREVIS_FONT_COLOR_ARR(VariantToUse)
	Dim ByteConv As ByteConverter
	
	Dim ColorHexStr As String = ByteConv.HexFromBytes(ByteConv.IntsToBytes(Array As Int(FastScoreFontColor)))
	' add the # and remove the alpha value from the hex string
	If (ColorHexStr.Length > 6) Then
		ColorHexStr = ColorHexStr.SubString(2)
	End If
	ColorHexStr = "#" & ColorHexStr
	FastScoreFontColorHexStr = ColorHexStr
	
End Sub


' Sets the score fast.  It must have been setup via 
' SetVariantForFastScore prior to calling.  Only the text and background will change
' to match the score.  the size and position and all variant variables like
' font size and color will match how they were set in SetVariantForFastScore.  
' Also its assumed that it is not to be used with a Score Scale, just the score badge 
' by itself so if there is a separate background image for use with scale it won't be
' used.
' NewScore is the new score to display
Public Sub SetScoreFast(NewScore As Int)
	HoldingPanel.SetBackgroundImage(FastScoreBitmapHolder.GetBackgroundBitmapForScore(NewScore, False))
	Dim ScoreLabel As Label = GetScoreVisLabel
	ScoreLabel.Left = FastScoreLabelLeft
	ScoreLabel.Top = FastScoreLabelTop
	ScoreLabel.Width = FastScoreLabelWidth
	ScoreLabel.Height = FastScoreLabelHeight
	ScoreLabel.TextColor = FastScoreFontColor
	ScoreLabel.TextSize = FastScoreFontSize
	
	' Typeface and gravity are set in the designer
	' so not setting here
	'ScoreLabel.Typeface = Typeface.DEFAULT_BOLD
	'ScoreLabel.Gravity = Gravity.CENTER
	
	ScoreLabel.Text = NewScore
End Sub


' copy the fast score settings from a source score visualization instance
' this should be faster than recacluating the settings.
Public Sub CopyFastScoreSetupFrom(SrcScoreVis As ScoreVis)
	FastScoreBitmapHolder = SrcScoreVis.FastScoreBitmapHolder.ShallowClone
	FastScoreFontColor = SrcScoreVis.FastScoreFontColor
	FastScoreFontColorHexStr = SrcScoreVis.FastScoreFontColorHexStr
	FastScoreFontSize = SrcScoreVis.FastScoreFontSize
	
	FastScoreLabelLeft = SrcScoreVis.FastScoreLabelLeft
	FastScoreLabelTop = SrcScoreVis.FastScoreLabelTop
	FastScoreLabelWidth = SrcScoreVis.FastScoreLabelWidth
	FastScoreLabelHeight = SrcScoreVis.FastScoreLabelHeight
End Sub


' Sets a label control to match position size and other characteristics
' of the score visualization that was saved previously in SetFastScoreVariant
Public Sub SetLabelToMatchFastScore(LabelToSet As Label)
	LabelToSet.TextColor = FastScoreFontColor
	LabelToSet.TextSize = FastScoreFontSize
	LabelToSet.Left = FastScoreLabelLeft
	LabelToSet.Top = FastScoreLabelTop
	LabelToSet.Width = FastScoreLabelWidth
	LabelToSet.Height = FastScoreLabelHeight
	LabelToSet.Typeface = Typeface.DEFAULT_BOLD
	LabelToSet.Gravity = Gravity.CENTER
End Sub

' Returns the bitmap holder for the fast score that was previsously set via
' calling the SetFastScoreVariant subroutine.
Public Sub GetFastScoreBitmapHolder As ScoreVisBitmapHolder
	Return FastScoreBitmapHolder
End Sub

' Set the score for this instance.  This includes changing the background 
' and the text appropriately
' NewScore is the score to which this instance will be set.
Public Sub SetScore(NewScore As Int, ForUseWithScale As Boolean)
	SetBackgroundForScore(NewScore, ForUseWithScale)
	'GetScoreVisLabel.Gravity = Gravity.CENTER
	SetupFastScore
	SetScoreFast(NewScore)
	'GetScoreVisLabel.Text = NewScore
	'GetScoreBBLabel.Text = $"[B][Color=${FastScoreFontColorHexStr}][TextSize=${FastScoreFontSize}]${NewScore}[/TextSize][/Color][/B]"$
End Sub