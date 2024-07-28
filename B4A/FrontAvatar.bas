B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=12.8
@EndOfDesignText@
Sub Class_Globals
	Private xui As XUI
	Private FrontAvatarCanvas As B4XCanvas
	Private BitmapList As List             ' one bitmap for each muscle indexed by consts FT_xxx in FrontAvatarHelper
	Private BitmapBaseFileNameList As List ' list of base filenames from which to create bitmaps indexes match Bitmap list
	                                       ' need to add extention and "_red" etc to the base filename to get the real filename
	Private BitmapRectList As List         ' List of rects, one for each bitmap indexed same as BitmapList
	
	' NPS TODO: maybe this can be returned by the canvas.TargetView, and TargetRect
	Private OwningPanel As Panel           ' the panel in which the canvas will go and bitmaps will be drawn
										   
	Private Const BITMAP_DIR_PATH As String = File.DirAssets
	
	' activation portion of bitmap filenames
	Private Const BITMAP_FILENAME_NONE As String = ""        ' no highlite just the muscle
	Private Const BITMAP_FILENAME_LOW As String = "_green"
	Private Const BITMAP_FILENAME_MED As String = "_yellow"
	Private Const BITMAP_FILENAME_HIGH As String = "_red"
	Private Const BITMAP_FILENAME_LEVEL_ARR() As String = Array As String(BITMAP_FILENAME_NONE, BITMAP_FILENAME_LOW, BITMAP_FILENAME_MED, BITMAP_FILENAME_HIGH)

	' filename extension	
	Private Const BITMAP_FILENAME_EXT As String = ".png"
	
	' Activation Level for muscles.  these are indexes into BITMAP_FILENAME_ACT_ARR among other things
	Public Const MUSCLE_LEVEL_FIRST As Int = 0
	Public Const MUSCLE_LEVEL_NONE As Int  = MUSCLE_LEVEL_FIRST + 0
	Public Const MUSCLE_LEVEL_LOW As Int   = MUSCLE_LEVEL_FIRST + 1
	Public Const MUSCLE_LEVEL_MED As Int   = MUSCLE_LEVEL_FIRST + 2
	Public Const MUSCLE_LEVEL_HIGH As Int  = MUSCLE_LEVEL_FIRST + 3
	Public Const MUSCLE_LEVEL_LAST As Int  = MUSCLE_LEVEL_HIGH
	Public Const MUSCLE_LEVEL_COUNT As Int = MUSCLE_LEVEL_LAST - MUSCLE_LEVEL_FIRST + 1
	
	
End Sub

' Initializes the FrontAvatar
' Owning Panel is the panel on which the avitar will be rendered.
' Avatar will be centered on OwningPanel and no other views should be
' in this panel
Public Sub Initialize (InOwningPanel As Panel)
	FrontAvatarCanvas.Initialize(InOwningPanel)
	OwningPanel = InOwningPanel ' save pointer to owning panel so 
	BitmapList.Initialize
	BitmapRectList.Initialize
	BitmapBaseFileNameList.Initialize
	
	' bitmap filenames must match the order of the Muscle IDs in FrontAvatarHelper
	BitmapBaseFileNameList.AddAll(Array As String("right_forearm", "right_deltoid", "right_bicept", "right_peck", "right_upper_ab", "right_lower_ab", "right_thigh", "right_tib", _
                                                  "left_peck", "left_upper_ab", "left_lower_ab", "left_thigh", "left_tib", "left_deltoid", "left_bicept", "left_forearm"))
End Sub


Public Sub LoadBitmapsAutoScale
	' This is the native resolution of the complete front avatar from which all muscles bitmaps were sliced
	' NPS TODO, we could get this by reading the whole avatar as a bitmap rather than hardcoding it here.
	'           but other than getting its dimensions there isn't currently a need to have the whole avatar in the apk
	Dim AvaNativeWidth As Int = 370
	Dim AvaNativeHeight As Int = 730
	
	' Use get appropriate height and width scale factors that would make the avatar fit on the canvas
	Dim HeightScale As Double = OwningPanel.Height / AvaNativeHeight
	Dim WidthScale As Double = OwningPanel.Width / AvaNativeWidth
	
	' use the smaller scale to make sure the whole avatar fits on the canvas in both dimensions
	Dim Scale As Float = Min(HeightScale, WidthScale)
	
	Dim AvatarTop As Int = (OwningPanel.Height / 2.0) - ((AvaNativeHeight * Scale)/2.0)
	Dim AvatarLeft As Int =  (OwningPanel.Width / 2.0) - ((AvaNativeWidth * Scale)/2.0)

	Dim MuscleIdIndex As Int
	
	' load all the bitmaps from their files and scale them 
	For MuscleIdIndex = FrontAvatarHelper.FT_FIRST To FrontAvatarHelper.FT_LAST
		Dim NormBitmap As Bitmap = LoadAndScaleBitmap(MuscleIdIndex, Scale)
		BitmapList.Add(NormBitmap)
	Next

	
	' create and add a rect for each bitmap such that the list is indexed to match the bitmaps (via muscle Ids)
	' It would be nice to do this in a loop but each rectangle requires knowledge of previous rectangles os its
	' easier to just set each one individually and add it to the rect list.

	' a general bitmap pointer that we can use for the differnt bitmaps for readability
	Dim OneBitmap As B4XBitmap
	
	' right forearm rect
	If (FrontAvatarHelper.FT_RT_FOREARM > FrontAvatarHelper.FT_LAST) Then Return
	OneBitmap = BitmapList.Get(FrontAvatarHelper.FT_RT_FOREARM)
	Dim RightForearmRect As B4XRect = MakeBitmapRect(OneBitmap, AvatarLeft, AvatarTop)
	BitmapRectList.Add(RightForearmRect)

	' Right Deltoid
	If (FrontAvatarHelper.FT_RT_DELT > FrontAvatarHelper.FT_LAST) Then Return
	OneBitmap = BitmapList.Get(FrontAvatarHelper.FT_RT_DELT)
	Dim RightDeltRect As B4XRect =  MakeBitmapRect(OneBitmap, RightForearmRect.Right, AvatarTop)
	BitmapRectList.Add(RightDeltRect)
	
	' Right Bicept
	If (FrontAvatarHelper.FT_RT_BICEPT > FrontAvatarHelper.FT_LAST) Then Return
	OneBitmap = BitmapList.Get(FrontAvatarHelper.FT_RT_BICEPT)
	Dim RightBiceptRect As B4XRect = MakeBitmapRect(OneBitmap, RightForearmRect.Right, RightDeltRect.Bottom)
	BitmapRectList.Add(RightBiceptRect)
	
	' Right Peck
	If (FrontAvatarHelper.FT_RT_PECK > FrontAvatarHelper.FT_LAST) Then Return
	OneBitmap = BitmapList.Get(FrontAvatarHelper.FT_RT_PECK)
	Dim RightPeckRect As B4XRect = MakeBitmapRect(OneBitmap, RightDeltRect.Right, AvatarTop)
	BitmapRectList.Add(RightPeckRect)
	
	' Right Upper Ab
	If (FrontAvatarHelper.FT_RT_UP_AB > FrontAvatarHelper.FT_LAST) Then Return
	OneBitmap =  BitmapList.Get(FrontAvatarHelper.FT_RT_UP_AB)
	Dim UpAbRect As B4XRect = MakeBitmapRect(OneBitmap, RightBiceptRect.Right, RightPeckRect.Bottom)
	BitmapRectList.Add(UpAbRect)
	
	' Right Lower Ab
	If (FrontAvatarHelper.FT_RT_LOW_AB > FrontAvatarHelper.FT_LAST) Then Return
	OneBitmap =  BitmapList.Get(FrontAvatarHelper.FT_RT_LOW_AB)
	Dim LowAbRect As B4XRect = MakeBitmapRect(OneBitmap, RightBiceptRect.Right, UpAbRect.Bottom)
	BitmapRectList.Add(LowAbRect)
	
	' Right Thigh
	If (FrontAvatarHelper.FT_RT_THIGH > FrontAvatarHelper.FT_LAST) Then Return
	OneBitmap =  BitmapList.Get(FrontAvatarHelper.FT_RT_THIGH)
	Dim ThighRect As B4XRect = MakeBitmapRect(OneBitmap, RightBiceptRect.Right, LowAbRect.Bottom)
	BitmapRectList.Add(ThighRect)
	
	' Right Tib
	If (FrontAvatarHelper.FT_RT_TIB > FrontAvatarHelper.FT_LAST) Then Return
	OneBitmap =  BitmapList.Get(FrontAvatarHelper.FT_RT_TIB)
	Dim TibRect As B4XRect = MakeBitmapRect(OneBitmap, RightBiceptRect.Right, ThighRect.Bottom)
	BitmapRectList.Add(TibRect)

	' Left Peck
	If (FrontAvatarHelper.FT_LF_PECK > FrontAvatarHelper.FT_LAST) Then Return
	OneBitmap =  BitmapList.Get(FrontAvatarHelper.FT_LF_PECK)
	Dim LfPeckRect As B4XRect = MakeBitmapRect(OneBitmap, RightPeckRect.Right, AvatarTop)
	BitmapRectList.Add(LfPeckRect)

	' Left Upper ab
	If (FrontAvatarHelper.FT_LF_UP_AB > FrontAvatarHelper.FT_LAST) Then Return
	OneBitmap =  BitmapList.Get(FrontAvatarHelper.FT_LF_UP_AB)
	Dim LfUpAbRect As B4XRect = MakeBitmapRect(OneBitmap, UpAbRect.Right, LfPeckRect.Bottom)
	BitmapRectList.Add(LfUpAbRect)
	
	' Left Lower ab
	If (FrontAvatarHelper.FT_LF_LOW_AB > FrontAvatarHelper.FT_LAST) Then Return
	OneBitmap =  BitmapList.Get(FrontAvatarHelper.FT_LF_LOW_AB)
	Dim LfLowAbRect As B4XRect = MakeBitmapRect(OneBitmap, LowAbRect.Right, LfUpAbRect.Bottom)
	BitmapRectList.Add(LfLowAbRect)
	
	' Left thigh
	If (FrontAvatarHelper.FT_LF_THIGH > FrontAvatarHelper.FT_LAST) Then Return
	OneBitmap =  BitmapList.Get(FrontAvatarHelper.FT_LF_THIGH)
	Dim LfThighRect As B4XRect = MakeBitmapRect(OneBitmap, ThighRect.Right, LfLowAbRect.Bottom)
	BitmapRectList.Add(LfThighRect)

	' Left Tib
	If (FrontAvatarHelper.FT_LF_TIB > FrontAvatarHelper.FT_LAST) Then Return
	OneBitmap =  BitmapList.Get(FrontAvatarHelper.FT_LF_TIB)
	Dim LfTibRect As B4XRect = MakeBitmapRect(OneBitmap, TibRect.Right, LfThighRect.Bottom)
	BitmapRectList.Add(LfTibRect)

	' Left Delt
	If (FrontAvatarHelper.FT_LF_DELT > FrontAvatarHelper.FT_LAST) Then Return
	OneBitmap =  BitmapList.Get(FrontAvatarHelper.FT_LF_DELT)
	Dim LfDeltRect As B4XRect = MakeBitmapRect(OneBitmap, LfPeckRect.Right, AvatarTop)
	BitmapRectList.Add(LfDeltRect)
	
	' Left Bicept
	If (FrontAvatarHelper.FT_LF_BICEPT > FrontAvatarHelper.FT_LAST) Then Return
	OneBitmap =  BitmapList.Get(FrontAvatarHelper.FT_LF_BICEPT)
	Dim LfBiRect As B4XRect = MakeBitmapRect(OneBitmap, LfPeckRect.Right, LfDeltRect.Bottom)
	BitmapRectList.Add(LfBiRect)

	' Left Forearm
	If (FrontAvatarHelper.FT_LF_FOREARM > FrontAvatarHelper.FT_LAST) Then Return
	OneBitmap =  BitmapList.Get(FrontAvatarHelper.FT_LF_FOREARM)
	Dim LfForeRect As B4XRect = MakeBitmapRect(OneBitmap, LfBiRect.Right, AvatarTop)
	BitmapRectList.Add(LfForeRect)

End Sub

' Call to release resources used for this instance.
' Will need to initialize again before using
Public Sub Release
	BitmapList.Clear
	BitmapRectList.Clear
	FrontAvatarCanvas.Release
End Sub


Public Sub DrawWholeAvatar(DoInvalidate As Boolean)
	For MuscleIdIndex = FrontAvatarHelper.FT_FIRST To FrontAvatarHelper.FT_LAST
		Dim OneBitmap As Bitmap = BitmapList.Get(MuscleIdIndex)
		Dim OneRect As B4XRect = BitmapRectList.Get(MuscleIdIndex)
		FrontAvatarCanvas.DrawBitmap(OneBitmap, OneRect)
	Next
	
	If (DoInvalidate) Then
		InvalidateAvatar
	End If
	
End Sub

Public Sub InvalidateAvatar
	FrontAvatarCanvas.Invalidate
End Sub

' Returns the filename for a bitmap based on the muscle and the muscle level
Private Sub GetBitmapFilename(MuscleId As Int, MuscleLevel As Int) As String
	Return BitmapBaseFileNameList.Get(MuscleId) & BITMAP_FILENAME_LEVEL_ARR(MuscleLevel) & BITMAP_FILENAME_EXT
End Sub


Private Sub LoadAndScaleBitmap(MuscleId As Int, Scale As Float) As B4XBitmap
	Dim TempBitmap As B4XBitmap
	TempBitmap = xui.LoadBitmap(BITMAP_DIR_PATH, GetBitmapFilename(MuscleId, MUSCLE_LEVEL_NONE))
	Return TempBitmap.Resize(TempBitmap.Width * Scale, TempBitmap.Height * Scale, True)
End Sub

Private Sub MakeBitmapRect(TheBitmap As B4XBitmap, Left As Float, Top As Float) As B4XRect
	Dim BmWidth As Float = TheBitmap.Width
	Dim BmHeight As Float = TheBitmap.Height
	Dim RetRect As B4XRect
	RetRect.Initialize(Left, Top, Left + BmWidth, Top + BmHeight)
	Return RetRect
End Sub
