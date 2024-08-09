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

'Horizontally center a child view inside its parent (usually a panel)
Public Sub HorizCenterInParent(ViewToCenter As B4XView)
	Dim ParWidth As Int = ViewToCenter.Parent.Width
	ViewToCenter.Left = (ParWidth / 2) - (ViewToCenter.Width/2)
	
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