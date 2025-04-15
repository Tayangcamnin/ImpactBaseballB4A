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

End Sub


' Call once in app before calling any other sub in this Module
Public Sub InitImpToast
	ViewToToastMap.Initialize
	
End Sub

Private Sub GetOrCreateBCToast(ViewForToast As B4XView) As BCToast
	Dim MyToast As BCToast
	Dim SubViewToToastMap As Map = ViewToToastMap
	Dim MapToast As BCToast = SubViewToToastMap.Get(ViewForToast)
	If (MapToast == Null) Then
		MyToast.Initialize(ViewForToast)
		SetBCToastToDefaults(MyToast)
		SubViewToToastMap.Put(ViewForToast, MyToast)
		MapToast = MyToast
	End If
	
	' At this point MapToast is the toast to use, its either newly created and added to the map
	' or it was in the map already and we are just referencing it.
	Return MapToast
End Sub


' Application specific Toast message utilizing BCToast
' There is one BCToast instance for each B4XView that gets reused. if there is already a
' Toast message visible for the same B4XView then its overwritten with this toast message
' and the user may not get to see the previous message if it happens fast enough.
Public Sub Show(ViewForToast As B4XView, Text As String) As Boolean
	Dim MapToast As BCToast = GetOrCreateBCToast(ViewForToast)
	SetBCToastToDefaults(MapToast)
	MapToast.Show(Text)
	Return True
End Sub


' Application specific Toast message utilizing BCToast
' There is one BCToast instance for each B4XView that gets reused. if there is already a
' Toast message visible for the same B4XView then its overwritten with this toast message
' and the user may not get to see the previous message if it happens fast enough.
Public Sub ShowScoreToast(ViewForToast As B4XView, Text As String) As Boolean
	Dim MapToast As BCToast = GetOrCreateBCToast(ViewForToast)
	SetBCToastForSessionScore(MapToast)
	MapToast.DurationMs = 5000
	MapToast.Show(Text)
	Return True
End Sub


Public Sub SetToastColorAndBoarder(ViewForToast As B4XView, BackgroundColor As Int, BorderWidth As Int, BorderColor As Int, BorderRadius As Int)
	Dim MapToast As BCToast = GetOrCreateBCToast(ViewForToast)
	MapToast.pnl.SetColorAndBorder(BackgroundColor, BorderWidth, BorderColor, BorderRadius)
End Sub


Private Sub SetBCToastToDefaults(OneToast As BCToast)
	OneToast.pnl.SetColorAndBorder(AppConsts.DEFAULT_BUTTON_DISABLED_TEXT_ARGB, 2dip, Colors.ARGB(255, 0, 0, 0), AppConsts.DEFAULT_BUTTON_RADIUS)
	OneToast.VerticalCenterPercentage = 85
	OneToast.DurationMs = 3000
End Sub


Private Sub SetBCToastForSessionScore(OneToast As BCToast)
	OneToast.pnl.SetColorAndBorder(Colors.ARGB(255, 0, 255, 0), 2dip, Colors.ARGB(255, 0, 0, 0), AppConsts.DEFAULT_BUTTON_RADIUS)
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


