B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=12.8
@EndOfDesignText@
'Code module
'Subs in this code module will be accessible from all modules.
Sub Process_Globals
	'These global variables will be declared once when the application starts.
	'These variables can be accessed from all modules.

End Sub

' Call once in app before calling any other sub in this Module
Public Sub InitUiHelper
	
End Sub

'Horizontally center a child view inside its parent (usually a panel)
Public Sub HorizCenterInParent(ViewToCenter As B4XView)
	Dim ParWidth As Int = ViewToCenter.Parent.Width
	ViewToCenter.Left = (ParWidth / 2) - (ViewToCenter.Width/2)
End Sub

'Horizontally center two children views inside its parent (usually a panel)
Public Sub HorizCenterTwoInParent(ViewToCenter1 As B4XView, ViewToCenter2 As B4XView)
	Dim ParWidth As Int = ViewToCenter1.Parent.Width
	Dim TotalViewWidth As Int = ViewToCenter1.Width + ViewToCenter2.Width
	ViewToCenter1.Left = (ParWidth / 2) - (TotalViewWidth/2)
	ViewToCenter2.Left = ViewToCenter1.Left + ViewToCenter1.Width
End Sub

' Horizontally center two children views inside its parent (usually a panel) and set
' the width of each 
' ViewToCenter1 is the first view to center will be on the left
' ViewToCenter2 is the second view to center, will be on the right
' NewWidth is the width to set both views to center
' BetweenSpace is how much space should go between the two views to center.
Public Sub HorizCenterAndSetWidthTwoInParent(ViewToCenter1 As B4XView, ViewToCenter2 As B4XView, NewWidth As Int, BetweenSpace As Int)
	ViewToCenter1.Width = NewWidth
	ViewToCenter2.Width = NewWidth
	Dim ParWidth As Int = ViewToCenter1.Parent.Width
	Dim TotalViewWidth As Int = ViewToCenter1.Width + ViewToCenter2.Width + BetweenSpace
	ViewToCenter1.Left = (ParWidth / 2) - (TotalViewWidth/2)
	ViewToCenter2.Left = ViewToCenter1.Left + ViewToCenter1.Width + BetweenSpace
End Sub


'Horizontally center a child view inside its parent (usually a panel)
' ViewToCenter is the view that will be centered in parent
' OffsetPercent is where the horizontal center of the viewtocenter shold be within parent
'               pass 0.5 to have it in the middle
Public Sub HorizPositionInParent(ViewToCenter As B4XView, OffsetPercent As Float)
	Dim ParWidth As Int = ViewToCenter.Parent.Width
	Dim ChildCenter As Int = ParWidth * OffsetPercent
	ViewToCenter.Left = ChildCenter - (ViewToCenter.Width/2) '((ParWidth / 2) - (ViewToCenter.Width/2)) + OffsetToUse
End Sub

'Horizontally center a child view inside its parent (usually a panel)
Public Sub HorizCenterInParentWithOffsetAbsolute(ViewToCenter As B4XView, OffsetAbs As Int)
	Dim ParWidth As Int = ViewToCenter.Parent.Width
	ViewToCenter.Left = ((ParWidth / 2) - (ViewToCenter.Width/2)) + OffsetAbs
End Sub

' if NewWidth is -1 then will set to a width that almost spans the entire 
' parent's width but leaves some room on both sides
Public Sub HorizCenterAndSetWidthInParent(ViewToMove As B4XView, NewWidth As Int)
    Dim WidthToSet As Int = NewWidth
	If (WidthToSet == -1) Then
		WidthToSet = ViewToMove.Parent.Width - (2 * AppConsts.DEFAULT_CONTROL_SPACING)
	End If
	ViewToMove.Width = WidthToSet
	HorizCenterInParent(ViewToMove)
End Sub

' Centers the ViewToCenter with reference to the RefView.
' It works best when both views are children of the same parent or panel
' but as long as when their left edges align when both have same
' value it will work.
Public Sub HorizCenterViews(ViewToCenter As B4XView, RefView As B4XView)
	Dim RefWidth As Int = RefView.Width
	ViewToCenter.Left = (RefWidth / 2) - (ViewToCenter.Width/2)
End Sub

' Centers the ViewToCenter with in the range that starts
' at Left for Width units
Public Sub HorizCenterViewInRange(ViewToCenter As B4XView, Left As Int, Width As Int)
	ViewToCenter.Left = Left + ((Width / 2) - (ViewToCenter.Width/2))
End Sub

'Vertically center a child view inside its parent (usually a panel)
Public Sub VertCenterViewInParent(ViewToCenter As B4XView)
	Dim ParHeight As Int = ViewToCenter.Parent.Height
	ViewToCenter.Top = (ParHeight - ViewToCenter.Height)/2
End Sub

Public Sub VertPositionViewInParent(ViewToPosition As B4XView, VertCenterFactor As Double)
	Dim ParHeight As Int = ViewToPosition.Parent.Height
	Dim CenterY As Int = Round(ParHeight * VertCenterFactor)
	Dim NewTop As Int = CenterY - Round(ViewToPosition.Height/2)
	ViewToPosition.Top = NewTop
End Sub


Public Sub VertPositionViewInRange(ViewToPosition As B4XView, VertCenterFactor As Double, RangeTop As Int, RangeBottom As Int, AllowOutOfRangePostion As Boolean)
	If (RangeBottom < RangeTop) Then
		ImpLog.LogError("UiHelper VertPositionViewInRange, Range top was greater than range bottom")
		Return
	End If
	Dim RangeHeight As Int = RangeBottom - RangeTop
	Dim CenterY As Int = RangeBottom - Round(RangeHeight * VertCenterFactor)
	Dim NewTop As Int = CenterY - Round(ViewToPosition.Height/2.0)
	If (Not(AllowOutOfRangePostion)) Then
		If (NewTop < RangeTop) Then
			NewTop = RangeTop
		End If
		If (NewTop > (RangeBottom - ViewToPosition.Height)) Then
			NewTop = (RangeBottom - ViewToPosition.Height)
		End If
	End If
	ViewToPosition.Top = NewTop
End Sub

' Set the width of all child views of Parent to MaxWidth if its current width
' is greater than MaxWidth
Public Sub LimitAllChildViewWidths(Parent As B4XView, MaxWidth As Int)
	Dim NumViews As Int = Parent.NumberOfViews
	For Index = 0 To (NumViews -1)
		Dim OneView As View = Parent.GetView(Index)
		If (OneView.Width > MaxWidth) Then
			OneView.Width = MaxWidth
		End If
	Next
End Sub



' Removes labels with specified tag
Public Sub RemoveLabelChildViewsWithTag(Parent As B4XView, TagToRemove As String)
	If (Not(Parent.IsInitialized)) Then
		Return
	End If
	
	Dim NumViews As Int = Parent.NumberOfViews
	For Index = (NumViews -1) To 0 Step -1
		Dim OneView As B4XView = Parent.GetView(Index)
		If (OneView Is Label) Then
			If ((OneView.Tag <> Null) And (OneView.Tag == TagToRemove)) Then
				OneView.RemoveViewFromParent
			End If
		End If
	Next
End Sub


' Removes All Child views with specified tag
Public Sub RemoveAllChildViewsWithTag(Parent As B4XView, TagToRemove As String)
	If (Not(Parent.IsInitialized)) Then
		Return
	End If
	
	Dim NumViews As Int = Parent.NumberOfViews
	For Index = (NumViews -1) To 0 Step -1
		Dim OneView As B4XView = Parent.GetView(Index)
		If ((OneView.Tag <> Null) And (OneView.Tag == TagToRemove)) Then
			OneView.RemoveViewFromParent
		End If
	Next
End Sub




' Validates a FloatTextField against a regular expression and a min and max length. 
' This is intended to be called from the TextChanged Event.  In the case that 
' the New value is not valid, the Field is set back to the Old value
' Field is the B4XFloatTextField 
' Old is the old text value for the field.  Its assumed this is valid for min/max/regex
' New is the new text value for the field which it is being changed to 
' MinLen is the min number of chars for the field. Pass 0 if there is no min
' MaxLen is the max number of chars for the field.
' FieldRegEx is the regular expression that the new text must match
' Return True if New is ok, or False if it was not an ok value
Public Sub ValidateFloatTextField(Field As B4XFloatTextField, Old As String, New As String, _
	                              MinLen As Int, MaxLen As Int, FieldRegEx As String) As Boolean

	Dim NewLen As Int = New.Trim.Length
	If (NewLen > MaxLen) Then
		'ImpLog.LogInfo("Field text too long")
		Field.Text = Old
		Field.TextField.SetSelection(Old.Length, 0)
		Return False
	End If
	
	If (NewLen < MinLen) Then
		'ImpLog.LogInfo("Field text too short")
		Field.Text = Old
		Field.TextField.SetSelection(Old.Length, 0)		
		Return False
	End If
	
	Dim InputMatcher As Matcher
	InputMatcher = Regex.Matcher(FieldRegEx, New.Trim)
	If (Not(InputMatcher.Find)) Then
		Field.Text = Old
		Field.TextField.SetSelection(Old.Length, 0)
		Return False
	End If
	Return True
End Sub


Public Sub SetupRadioButton(radBut As B4XRadioButton)
	' Note these color settings don't seem to actually work. 
	' the colors from the designer are what are getting shown
	radBut.OffColor = Colors.LightGray
	radBut.OnColor = AppConsts.CORE_IMPACT_GREEN_RGB
End Sub


' Enable or Disable a label that is masquerading as a button
' TheLabel is the label to affect
' NewVal specifies to enable (True) or disable (False) the label/button
Public Sub LabelButtonEnable(TheLabel As Label, NewVal As Boolean)
	If (NewVal) Then
		' Setting to Enabled
		Dim LabelDraw As ColorDrawable
		LabelDraw.Initialize2(AppConsts.DEFAULT_BUTTON_BG_ARGB, AppConsts.DEFAULT_BUTTON_RADIUS, 0, AppConsts.DEFAULT_BUTTON_BG_ARGB)
		TheLabel.Background = LabelDraw
		TheLabel.TextColor = AppConsts.DEFAULT_BUTTON_TEXT_ARGB
	Else
		' Setting to disabled
		Dim LabelDraw As ColorDrawable
		LabelDraw.Initialize2(Colors.Transparent, AppConsts.DEFAULT_BUTTON_RADIUS, 2, AppConsts.DEFAULT_BUTTON_BG_ARGB)
		TheLabel.Background = LabelDraw
		TheLabel.TextColor = AppConsts.DEFAULT_BUTTON_DISABLED_TEXT_ARGB
	End If
	TheLabel.Enabled = NewVal
End Sub



' Completely exits the app
Public Sub ExitThisApp
	ImpLog.LogInfo("UiHelper, Exiting the app")
	Dim jo As JavaObject
	jo.InitializeContext
	jo.RunMethod("finishAndRemoveTask", Null)
End Sub

' Vertically centers a BBCodeView within its parent based on its rendered content height.
' The method recalculates the view height from the paragraph content and padding,
' then adjusts the Top position so the BBCodeView is centered vertically.
'
' View - The BBCodeView instance to be resized and vertically centered.
Public Sub SetBBCodeCenterVerticalPosition(View As BBCodeView)
	If View.Paragraph.IsInitialized Then
		Dim ContentHeight As Int = Min(View.Paragraph.Height / View.TextEngine.mScale + View.Padding.Top + View.Padding.Bottom, View.mBase.Height)
		Dim mParent As B4XView = View.mBase.Parent
		View.mBase.Height = ContentHeight
		If mParent.IsInitialized Then
			View.mBase.Top = mParent.Height / 2 - ContentHeight / 2
		End If
	End If
End Sub

' Scales a base text size according to the device's approximate screen size.
' Designed to provide consistent text readability across phones and tablets.
'
' BaseSize - The original text size (in sp) used as the baseline.
' Returns  - The scaled text size adjusted for the current device.
Public Sub ScaleText(BaseSize As Float) As Float
	Dim ScreenSize As Float = GetDeviceLayoutValues.ApproximateScreenSize

	Select True
		Case ScreenSize < 4.5        ' very small phone
			Return BaseSize * 0.7
		Case ScreenSize < 5.2        ' small phone
			Return BaseSize * 0.75
		Case ScreenSize < 6.0        ' normal phone
			Return BaseSize * 0.8
		Case ScreenSize < 7.0        ' large phone
			Return BaseSize * 0.85
		Case ScreenSize < 9.0        ' tablet (baseline)
			Return BaseSize
		Case Else           ' large tablet
			Return BaseSize * 1.05
	End Select
End Sub


' Get the current activity
Private Sub GetCurrentActivity As Activity
	Dim Reflect As Reflector
	Reflect.Target = Reflect.GetActivityBA
	Return Reflect.GetField("vg")
End Sub


' Get the width of the current activity
Public Sub ActivityWidth As Int
	Return GetCurrentActivity.Width
End Sub


' Get the Height of the current Activity
Public Sub ActivityHeight As Int
	Return GetCurrentActivity.Height
End Sub


' Determine if the phone is currently in landscape
' Return true if currently in landscape or false if not
Public Sub PhoneIsLandscape As Boolean
	Dim RetVal As Boolean
	RetVal = (GetCurrentActivity.Width > GetCurrentActivity.Height)
	Return RetVal
End Sub


' Determine if the phone is currently in portrait
' Return true if currently in portrait or false if not
Public Sub PhoneIsPortrait As Boolean
	Dim RetVal As Boolean
	RetVal = (GetCurrentActivity.Width <= GetCurrentActivity.Height)
	Return RetVal
End Sub


' Set current phone screen orientation to Landscape
Public Sub PhoneSetToLandscape
	Dim CurPhone As Phone
	CurPhone.SetScreenOrientation(0)
End Sub


' Set current phone screen orientation to Portrait
Public Sub PhoneSetToPortrait
	Dim CurPhone As Phone
	CurPhone.SetScreenOrientation(1)
End Sub


' Gets phone current orientation
' Returns 1 = Portrait, 2 = Landscape
Private Sub PhoneGetOrientation As Int 'ignore
	Dim Reflect As Reflector
	Reflect.Target = Reflect.GetContext
	Reflect.Target = Reflect.RunMethod("getResources")
	Reflect.Target = Reflect.RunMethod("getConfiguration")
	Dim Result As Int = Reflect.GetField("orientation")
	Return Result
End Sub

' Enabler/Disabler to set Android Keyboard to automatically capitalize
Public Sub SetKeyboardAutoCapitalize(Fields() As B4XFloatTextField, Enabled As Boolean)
    For Each Field As B4XFloatTextField In Fields
        Dim et As EditText = Field.TextField
        
		' the 16384 flag enables android keyboard to auto-capitalize
        If Enabled = True Then
            et.InputType = Bit.Or(et.InputType, 16384) 
        Else
            et.InputType = Bit.And(et.InputType, Bit.Not(16384))
        End If
    Next
End Sub

' Enable text that is generated (via initialization, page creation, etc.) to fit appropriately to screen size
Public Sub ScaleTextToFit(TargetView As B4XView, MinSize As Float, PaddingDip As Int)
	If TargetView.Text.Length = 0 Or TargetView.Width = 0 Then Return
	If TargetView.Tag = Null Or TargetView.Tag = "" Then
		TargetView.Tag = TargetView.TextSize
	Else
		TargetView.TextSize = TargetView.Tag
	End If
	' canvas to measure the physical pixels
	Dim cvs As B4XCanvas
	cvs.Initialize(TargetView.Parent)
	Dim maxWidth As Float = TargetView.Width - PaddingDip
	Do While cvs.MeasureText(TargetView.Text, TargetView.Font).Width > maxWidth And TargetView.TextSize > MinSize
		TargetView.TextSize = TargetView.TextSize - 1
	Loop
	' if text reaches lower bound (max shrink size), add elipsis
	If cvs.MeasureText(TargetView.Text, TargetView.Font).Width > maxWidth Then
		Dim currentText As String = TargetView.Text
		Do While cvs.MeasureText(currentText & "...", TargetView.Font).Width > maxWidth And currentText.Length > 0
			currentText = currentText.SubString2(0, currentText.Length - 1)
		Loop
		If currentText.Length > 0 Then
			TargetView.Text = currentText & "..."
		Else
			TargetView.Text = "..."
		End If
	End If
End Sub

'------------------------------
' Scale Length Based on Screen Size
' Input:
'   BaseLength - The original length (Int) to be scaled
'                (e.g. width, height, padding, or font size)
'------------------------------
Sub ScaleLengthByScreen(BaseLength As Int) As Int
	Dim ScreenSize As Float = GetDeviceLayoutValues.ApproximateScreenSize
    
	Select True
		Case ScreenSize < 4.5        ' very small phone
			Return BaseLength * 0.6
		Case ScreenSize < 5.5        ' small phone
			Return BaseLength * 0.7
		Case ScreenSize < 6.5        ' normal phone
			Return BaseLength * 0.8
		Case Else                   ' large tablet
			Return BaseLength
	End Select
End Sub