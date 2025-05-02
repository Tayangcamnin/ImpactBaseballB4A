B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=13.1
@EndOfDesignText@
'Code module
'Subs in this code module will be accessible from all modules.
Sub Process_Globals
	'These global variables will be declared once when the application starts.
	'These variables can be accessed from all modules.
	Private ViewToTextToastMap As Map
	Private ViewToScoreToastMap As Map
	
	Private DefaultBackground As Int
	Private WarningBackground As Int
	Private ErrorBackground As Int
	Private SuccessBackground As Int
	
	Private DefaultTextColorForToast As Int
	Private DefaultBorderColorForToast As Int
	
	' Text Toast messages have an icon on the left side.
	' this is the dimensions to use for the icon.
	Private Const ICON_WIDTH As Int = 24dip 'ignore
	Private Const ICON_HEIGHT As Int = 24dip 'ignore
	
	' how far down the page the toast should appear by default
	' 100 is all the way at the bottom, 0 is at the  top
	Private Const DEFAULT_VERT_PERCENT As Int = 85
	
	
	Private Const DEFAULT_PADDING_TOP_BOTTOM As Int = 9dip
	Private Const DEFAULT_PADDING_SIDES As Int = 11dip
	Private Const DEFAULT_BORDER_WIDTH As Int = 2dip
	
	Private DEFAULT_TOAST_RADIUS As Int = 15dip

	
	Private Const DEFAULT_PADDING_SCORE_TOP_BOTTOM As Int = 28dip
	Private Const DEFAULT_PADDING_SCORE_SIDES As Int = 22dip
	
	Private Const SCORE_TOAST_PANEL_HEIGHT As Int = 120dip
	Private Const SCORE_TOAST_PANEL_WIDTH As Int = 120dip

End Sub


' Call once in app before calling any other sub in this Module
Public Sub InitImpToast
	ViewToTextToastMap.Initialize
	ViewToScoreToastMap.Initialize
	
	DefaultBackground = Colors.ARGB(255, 200, 200, 200)
	WarningBackground = Colors.ARGB(255, 222, 212, 155)
	ErrorBackground = Colors.ARGB(255, 215, 163, 163)
	SuccessBackground = Colors.ARGB(255, 152, 200, 147)
	
	DefaultTextColorForToast = Colors.ARGB(255, 0, 0, 0)
	DefaultBorderColorForToast = Colors.ARGB(255, 0, 0, 0)
End Sub


' Gets a BCToast from a passed view-to-BCToast map. If none is in the map for that view
' then creates one and adds it to the map.
' ViewForToast is the B4XView for which the toast will be displayed
'              If its Null or uninitialized then the top page view will be used.
' ViewToBCToastMap is a map with B4XViews as the keys and BCToasts as the values
Private Sub GetOrCreateBCToastFromMap(ViewForToast As B4XView, ViewToBCToastMap As Map) As BCToast
	Dim MyToast As BCToast
	
	Dim ViewToUse As B4XView = ViewForToast
	If (ViewForToast == Null) Or (Not(ViewForToast.IsInitialized)) Then
		ViewToUse = B4XPages.GetManager.GetTopPage.Root
	End If
	
	Dim MapToast As BCToast = ViewToBCToastMap.Get(ViewToUse)
	If (MapToast == Null) Then
		' toast not in the map, so create one and add it to map
		MyToast.Initialize(ViewToUse)
		SetBCToastToDefaults(MyToast)
		ViewToBCToastMap.Put(ViewToUse, MyToast)
		MapToast = MyToast
	End If

	' At this point MapToast is the toast to use, its either newly created and added to the map
	' or it was in the map already and we are just referencing it.  Either way that is what is returned

	Return MapToast
End Sub


' Creates a new BCToast and puts it in the passed map with ViewForToast as the key.
' If there was already a BCToast in the map for that view then it is hidden and removed from
' the map. 
' ViewForToast is the view for which the toast should be created.
' ViewToBCToastMap is the map that maintains the view to toast mapping
' Returns the newly created BCToast.  This can be used for a text toast or score toast.
Private Sub CreateBCToastForMap(ViewForToast As B4XView, ViewToBCToastMap As Map) As BCToast
	Dim ViewToUse As B4XView = ViewForToast
	If (ViewForToast == Null) Or (Not(ViewForToast.IsInitialized)) Then
		ViewToUse = B4XPages.GetManager.GetTopPage.Root
	End If
	
	Dim MapToast As BCToast = ViewToBCToastMap.Get(ViewToUse)
	If (MapToast <> Null) Then
		MapToast.pnl.Visible = False
		ViewToBCToastMap.Remove(ViewToUse)
		MapToast = Null
	End If
	
	Dim MyToast As BCToast
	MyToast.Initialize(ViewToUse)
	SetBCToastToDefaults(MyToast)
	ViewToBCToastMap.Put(ViewToUse, MyToast)
	
	' At this point MyToast is the newly created toast for the view, it has been added to the 
	' map and it can be returned.

	Return MyToast
End Sub


' Gets a BCToast that is mapped to the passed b4xview, if none is mapped yet then
' creates one and adds it to the map.  This is for a Text based toast message.
' score based toast messages should use GetOrCreateScoreBCToast instead.
' ViewForToast is the B4XView for which the toast will be displayed
'              If its Null or uninitialized then the top page view will be used.
Private Sub GetOrCreateTextBCToast(ViewForToast As B4XView) As BCToast
	Dim MapToast As BCToast = GetOrCreateBCToastFromMap(ViewForToast, ViewToTextToastMap)
	Return MapToast
End Sub


' Gets a BCToast for the passed b4xview. A new BCToast object will always be 
' created and any previous BCToast object for the view will be removed.
' This is for a Score based toast message, not text toast messages.
' Text based toast messages should use GetOrCreateTextBCToast instead.
' ViewForToast is the B4XView for which the toast will be displayed
'              If its Null or uninitialized then the top page view will be used.
Private Sub CreateScoreBCToast(ViewForToast As B4XView) As BCToast
	Dim RetToast As BCToast = CreateBCToastForMap(ViewForToast, ViewToScoreToastMap)
	Return RetToast
End Sub


' Show a BCToast with the passed text.  Include the toast icon in the message
' ToastToShow is a BC Toast instance that should have properties set 
' Text is the text for the message
Private Sub ShowBCToast(ToastToShow As BCToast, Text As String)

	' This is just an estimate, shouldn't be hardcoded but its hard to find font height
	Dim Const HalfFontHeight As Int = 6  
	
	' Vertical adjustment of text to make it appear centered with the icon image
	Dim VertAdj As Int = 0 - ((ICON_HEIGHT) / 2) + HalfFontHeight
	
	Dim StrToShow As String = "[img FileName="""& AppConsts.ASSETS_TOAST_ICON_FILENAME &""" width=" & ICON_WIDTH & " height=" & ICON_HEIGHT & " /]" & "[Vertical="& VertAdj &"]" & "   " & Text & "[/Vertical]"
	ToastToShow.Show(StrToShow)
End Sub




' Application specific Toast message utilizing BCToast.  This should be used to 
' convey general informatin to the user.
' There is one BCToast instance for each B4XView that gets reused. if there is already a
' Toast message visible for the same B4XView then its overwritten with this toast message
' and the user may not get to see the previous message if it happens fast enough.
' ViewForToast is the view for which a toast message will be displayed.
'              If its Null Or uninitialized Then the top page view will be used.
' Text is the text to display
' Returns True if works or false if doesn't
Public Sub Show(ViewForToast As B4XView, Text As String) As Boolean
	Dim MapToast As BCToast = GetOrCreateTextBCToast(ViewForToast)
	SetBCToastToDefaults(MapToast)
	HideKeyboard
	ShowBCToast(MapToast, Text)
	Return True
End Sub


' Application specific Toast message utilizing BCToast
' This should be used to convey success of an operation to the user
' There is one BCToast instance for each B4XView that gets reused. if there is already a
' Toast message visible for the same B4XView then its overwritten with this toast message
' and the user may not get to see the previous message if it happens fast enough.
' ViewForToast is the view for which a toast message will be displayed.
'              If its Null Or uninitialized Then the top page view will be used.
' Text is the text to display
' Returns True if works or false if doesn't
Public Sub ShowSuccess(ViewForToast As B4XView, Text As String) As Boolean
	Dim MapToast As BCToast = GetOrCreateTextBCToast(ViewForToast)
	SetBCToastToSuccess(MapToast)
	HideKeyboard
	ShowBCToast(MapToast, Text)
	Return True
End Sub


' Application specific Toast message utilizing BCToast
' This should be used to convey an error to the user.
' There is one BCToast instance for each B4XView that gets reused. if there is already a
' Toast message visible for the same B4XView then its overwritten with this toast message
' and the user may not get to see the previous message if it happens fast enough.
' ViewForToast is the view for which a toast message will be displayed.
'              If its Null Or uninitialized Then the top page view will be used.
' Text is the text to display
' Returns True if works or false if doesn't
Public Sub ShowError(ViewForToast As B4XView, Text As String) As Boolean
	Dim MapToast As BCToast = GetOrCreateTextBCToast(ViewForToast)
	SetBCToastToError(MapToast)
	HideKeyboard
	ShowBCToast(MapToast, Text)
	Return True
End Sub


' Application specific Toast message utilizing BCToast
' This should be used to convey an error to the user.
' There is one BCToast instance for each B4XView that gets reused. if there is already a
' Toast message visible for the same B4XView then its overwritten with this toast message
' and the user may not get to see the previous message if it happens fast enough.
' ViewForToast is the view for which a toast message will be displayed.
'              If its Null Or uninitialized Then the top page view will be used.
' Text is the text to display
' Returns True if works or false if doesn't
Public Sub ShowWarning(ViewForToast As B4XView, Text As String) As Boolean
	Dim MapToast As BCToast = GetOrCreateTextBCToast(ViewForToast)
	SetBCToastToWarning(MapToast)
	HideKeyboard
	ShowBCToast(MapToast, Text)
	Return True
End Sub

' Application specific Toast message utilizing BCToast
' This should be used to show a score to the user.  the background
' will be color coded to match the score's level.
' There is one BCToast instance for each B4XView that gets reused. if there is already a
' Toast message visible for the same B4XView then its overwritten with this toast message
' and the user may not get to see the previous message if it happens fast enough.
' ViewForToast is the view for which a toast message will be displayed.
'              If its Null Or uninitialized Then the top page view will be used.
' Score is the score to display. it should be between 0 and 100 inclusive
' PrepandText is text to display before the score.
' Returns True if works or false if doesn't
Public Sub ShowScoreAsText(ViewForToast As B4XView, Score As Int, PrependText As String) As Boolean
	Dim MapToast As BCToast = GetOrCreateTextBCToast(ViewForToast)
	SetBCToastForSessionScore(MapToast, Score)
	HideKeyboard
	MapToast.PaddingSides = DEFAULT_PADDING_SCORE_SIDES
	MapToast.PaddingTopBottom = DEFAULT_PADDING_SCORE_TOP_BOTTOM
	MapToast.Show($"[TextSize=50]${Score}[/TextSize]"$)
	Return True
End Sub


' Show's a score toast message using BCToast.  this uses a background bitmap
' rather than just color and text.  This should be preferred over ShowScoreAsText.
' ViewForToast is the View for which the toast will be displayed
' Score is the score to show should be a number between 0 and 100
Public Sub ShowScore(ViewForToast As B4XView, Score As Int) As Boolean
	Dim MapToast As BCToast = CreateScoreBCToast(ViewForToast)
	SetBCToastToDefaults(MapToast)
	
	MapToast.VerticalCenterPercentage = 80
	HideKeyboard
	MapToast.DurationMs = 5000
	
	MapToast.Show("")
	MapToast.pnl.Width = SCORE_TOAST_PANEL_WIDTH
	MapToast.pnl.Height = SCORE_TOAST_PANEL_HEIGHT
	MapToast.pnl.SetColorAndBorder(Colors.ARGB(0, 0, 0, 0), 0dip, Colors.ARGB(0, 0, 0, 0), 0)
	UiHelper.HorizCenterInParent(MapToast.pnl)
	Dim ScoreDisplay As ScoreVis
	Dim TempPanel As Panel
	TempPanel.Initialize("")
	TempPanel.Width = SCORE_TOAST_PANEL_WIDTH
	TempPanel.Height = SCORE_TOAST_PANEL_HEIGHT
	ScoreDisplay.Initialize(TempPanel)
	MapToast.pnl.RemoveAllViews
	MapToast.pnl.AddView(TempPanel, 0, 0, TempPanel.Width, TempPanel.Height)	
	ScoreDisplay.SetScore(Score, False)

	Return True
End Sub


' Hide the text toast for the passed view if its visible
Public Sub HideTextToast(ViewForToast As B4XView)
	Dim SubViewToToastMap As Map = ViewToTextToastMap
	Dim MapToast As BCToast = SubViewToToastMap.Get(ViewForToast)
	If ((MapToast == Null) Or (Not(MapToast.IsInitialized))) Then
		Return
	End If
	
	MapToast.pnl.Visible = False
End Sub


' Hide the score toast for the passed view if its visible
Public Sub HideScoreToast(ViewForToast As B4XView)
	Dim SubViewToToastMap As Map = ViewToScoreToastMap
	Dim MapToast As BCToast = SubViewToToastMap.Get(ViewForToast)
	If ((MapToast == Null) Or (Not(MapToast.IsInitialized))) Then
		Return
	End If
	
	MapToast.pnl.Visible = False
End Sub


' Hide all toasts for the passed view if its visible
Public Sub HideAllToasts(ViewForToast As B4XView)
	HideTextToast(ViewForToast)
	HideScoreToast(ViewForToast)
End Sub


' Find or create a new text toast for a view and set its color and border settings
' ViewForToast is the view for which a toast will be found or created
' BackgroundColor is the background ARGB color for the toast
' BorderWidth is the width of the border for the toast
' BorderColor is the ARGB color for the border
' borderRadius is the radius of the corners for the border of the toast
Public Sub SetTextToastColorAndBoarder(ViewForToast As B4XView, BackgroundColor As Int, BorderWidth As Int, BorderColor As Int, BorderRadius As Int)
	Dim MapToast As BCToast = GetOrCreateTextBCToast(ViewForToast)
	MapToast.pnl.SetColorAndBorder(BackgroundColor, BorderWidth, BorderColor, BorderRadius)
End Sub


Private Sub SetBCToastToDefaults(OneToast As BCToast)
	OneToast.pnl.SetColorAndBorder(DefaultBackground, DEFAULT_BORDER_WIDTH, DefaultBorderColorForToast, DEFAULT_TOAST_RADIUS)
	OneToast.DefaultTextColor = DefaultTextColorForToast
	OneToast.VerticalCenterPercentage = DEFAULT_VERT_PERCENT
	OneToast.DurationMs = 3000
	OneToast.PaddingTopBottom = DEFAULT_PADDING_TOP_BOTTOM ' MapToast.PaddingTopBottom + DEFAULT_PADDING_TOP_BOTTOM
	OneToast.PaddingSides = DEFAULT_PADDING_SIDES ' MapToast.PaddingSides + DEFAULT_PADDING_SIDES

End Sub

Private Sub SetBCToastToSuccess(OneToast As BCToast)
	OneToast.pnl.SetColorAndBorder(SuccessBackground, DEFAULT_BORDER_WIDTH, DefaultBorderColorForToast, DEFAULT_TOAST_RADIUS)
	OneToast.DefaultTextColor = DefaultTextColorForToast
	OneToast.VerticalCenterPercentage = DEFAULT_VERT_PERCENT
	OneToast.DurationMs = 3000
End Sub

Private Sub SetBCToastToError(OneToast As BCToast)
	OneToast.pnl.SetColorAndBorder(ErrorBackground, DEFAULT_BORDER_WIDTH, DefaultBorderColorForToast, DEFAULT_TOAST_RADIUS)
	OneToast.DefaultTextColor = DefaultTextColorForToast
	OneToast.VerticalCenterPercentage = DEFAULT_VERT_PERCENT
	OneToast.DurationMs = 3800
End Sub


Private Sub SetBCToastToWarning(OneToast As BCToast)
	OneToast.pnl.SetColorAndBorder(WarningBackground, DEFAULT_BORDER_WIDTH, DefaultBorderColorForToast, DEFAULT_TOAST_RADIUS)
	OneToast.DefaultTextColor = DefaultTextColorForToast
	OneToast.VerticalCenterPercentage = DEFAULT_VERT_PERCENT
	OneToast.DurationMs = 3000
End Sub


Private Sub SetBCToastForSessionScore(OneToast As BCToast, Score As Int)

	Dim ScoreColor As Int = SessionHelper.MuscleLevelToARGB(SessionHelper.SensorValueToMuscleLevel(Score), AppConsts.MUSCLE_LEVEL_VERY_LOW)
	OneToast.DefaultTextColor = DefaultTextColorForToast
	OneToast.pnl.SetColorAndBorder(ScoreColor, DEFAULT_BORDER_WIDTH, DefaultBorderColorForToast, 120dip)
	OneToast.VerticalCenterPercentage = DEFAULT_VERT_PERCENT
	OneToast.DurationMs = 5000

End Sub

Private Sub HideKeyboard
	
	Dim Keyboard As IME
	Keyboard.Initialize("")
	Keyboard.HideKeyboard
	
End Sub

'Private Sub SetToastForSessionScore(ViewForToast As B4XView)
'	Dim MapToast As BCToast = GetOrCreateBCToast(ViewForToast)
'	SetBCToastForSessionScore(MapToast)
'End Sub
'
'
'
'Private Sub SetToastForDefaultValues(ViewForToast As B4XView)
'	SetToastColorAndBoarder(ViewForToast, AppConsts.DEFAULT_BUTTON_DISABLED_TEXT_ARGB, 2dip, Colors.ARGB(255, 0, 0, 0), AppConsts.DEFAULT_BUTTON_RADIUS)
'End Sub


