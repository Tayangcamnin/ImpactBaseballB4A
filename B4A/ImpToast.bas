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
	Private ViewToToastMap As Map
	
	Private DefaultBackground As Int
	Private WarningBackground As Int
	Private ErrorBackground As Int
	Private SuccessBackground As Int
	
	Private DefaultTextColorForToast As Int
	Private DefaultBorderColorForToast As Int
	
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


End Sub


' Call once in app before calling any other sub in this Module
Public Sub InitImpToast
	ViewToToastMap.Initialize
	DefaultBackground = Colors.ARGB(255, 200, 200, 200)
	WarningBackground = Colors.ARGB(255, 222, 212, 155)
	ErrorBackground = Colors.ARGB(255, 215, 163, 163)
	SuccessBackground = Colors.ARGB(255, 152, 200, 147)
	
	DefaultTextColorForToast = Colors.ARGB(255, 0, 0, 0)
	DefaultBorderColorForToast = Colors.ARGB(255, 0, 0, 0)
End Sub


' Gets a BCToast that is mapped to the passed b4xview, if none is mapped yet then
' creates one and adds it to the map.
' ViewForToast is the B4XView for which the toast will be displayed
'              If its Null or uninitialized then the top page view will be used.
Private Sub GetOrCreateBCToast(ViewForToast As B4XView) As BCToast
	Dim MyToast As BCToast
	
	Dim ViewToUse As B4XView = ViewForToast
	If (ViewForToast == Null) Or (Not(ViewForToast.IsInitialized)) Then
		ViewToUse = B4XPages.GetManager.GetTopPage.Root
	End If
	
	Dim SubViewToToastMap As Map = ViewToToastMap
	Dim MapToast As BCToast = SubViewToToastMap.Get(ViewToUse)
	If (MapToast == Null) Then
		MyToast.Initialize(ViewToUse)
		SetBCToastToDefaults(MyToast)
		SubViewToToastMap.Put(ViewToUse, MyToast)
		MapToast = MyToast
	End If
	
	' At this point MapToast is the toast to use, its either newly created and added to the map
	' or it was in the map already and we are just referencing it.
	MapToast.PaddingTopBottom = DEFAULT_PADDING_TOP_BOTTOM ' MapToast.PaddingTopBottom + DEFAULT_PADDING_TOP_BOTTOM
	MyToast.PaddingSides = DEFAULT_PADDING_SIDES ' MapToast.PaddingSides + DEFAULT_PADDING_SIDES

	Return MapToast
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
	Dim MapToast As BCToast = GetOrCreateBCToast(ViewForToast)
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
	Dim MapToast As BCToast = GetOrCreateBCToast(ViewForToast)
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
	Dim MapToast As BCToast = GetOrCreateBCToast(ViewForToast)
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
	Dim MapToast As BCToast = GetOrCreateBCToast(ViewForToast)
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
Public Sub ShowScore(ViewForToast As B4XView, Score As Int, PrependText As String) As Boolean
	Dim MapToast As BCToast = GetOrCreateBCToast(ViewForToast)
	SetBCToastForSessionScore(MapToast, Score)
	HideKeyboard
	MapToast.PaddingSides = DEFAULT_PADDING_SCORE_SIDES
	MapToast.PaddingTopBottom = DEFAULT_PADDING_SCORE_TOP_BOTTOM
	
	MapToast.Show($"[TextSize=50]${Score}[/TextSize]"$)

'	Dim xui As XUI
'	Dim BackgroundBitmap As Bitmap
'	BackgroundBitmap = xui.LoadBitmapResize(File.DirAssets, "toast_score_background.png", 167*2, 67*2, True)

	Return True
End Sub


' Hide the toast for the passed view if its visible
Public Sub HideToast(ViewForToast As B4XView)
	Dim SubViewToToastMap As Map = ViewToToastMap
	Dim MapToast As BCToast = SubViewToToastMap.Get(ViewForToast)
	If ((MapToast == Null) Or (Not(MapToast.IsInitialized))) Then
		Return
	End If
	MapToast.pnl.Visible = False
End Sub

' Find or create a new toast for a view and set its color and border settings
' ViewForToast is the view for which a toast will be found or created
' BackgroundColor is the background ARGB color for the toast
' BorderWidth is the width of the border for the toast
' BorderColor is the ARGB color for the border
' borderRadius is the radius of the corners for the border of the toast
Public Sub SetToastColorAndBoarder(ViewForToast As B4XView, BackgroundColor As Int, BorderWidth As Int, BorderColor As Int, BorderRadius As Int)
	Dim MapToast As BCToast = GetOrCreateBCToast(ViewForToast)
	MapToast.pnl.SetColorAndBorder(BackgroundColor, BorderWidth, BorderColor, BorderRadius)
End Sub


Private Sub SetBCToastToDefaults(OneToast As BCToast)
	OneToast.pnl.SetColorAndBorder(DefaultBackground, DEFAULT_BORDER_WIDTH, DefaultBorderColorForToast, DEFAULT_TOAST_RADIUS)
	OneToast.DefaultTextColor = DefaultTextColorForToast
	OneToast.VerticalCenterPercentage = DEFAULT_VERT_PERCENT
	OneToast.DurationMs = 3000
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


