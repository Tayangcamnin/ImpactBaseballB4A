B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=12.8
@EndOfDesignText@
Sub Class_Globals
	Private xui As XUI
	Private FrontAvatarCanvas As B4XCanvas
	Private LevelNoneBitmapList As List     ' one bitmap for each muscle indexed by consts FT_xxx in FrontAvatarHelper
	Private LevelVeryLowBitmapList As List  ' 
	Private LevelLowBitmapList As List      '
	Private LevelMedBitmapList As List      '
	Private LevelHighBitmapList As List      '
	
	
	
	Private BitmapBaseFileNameList As List ' list of base filenames from which to create bitmaps indexes match Bitmap list
	                                       ' need to add extention and "_red" etc to the base filename to get the real filename
	Private BitmapRectList As List         ' List of rects, one for each bitmap indexed same as BitmapList
	Private MuscleLevelList As List        ' List of ints that represent the state of each muscle that should be reflected in the avatar
										   ' The values should be between MUSCLE_LEVEL_FIRST and MUSCLE_LEVEL_LAST inclusive.
										   ' The index in to the list specifies which muscle.  Use the consts in 
										   ' FrontAvatarHelper between FT_FIRST and FT_LAST inclusive to specify the muscle
	
	Private BITMAP_DIR_PATH As String 
	
	' activation portion of bitmap filenames
	Private Const BITMAP_FILENAME_NONE As String = ""        ' no highlite just the muscle
	Private Const BITMAP_FILENAME_VERY_LOW As String = "_red"
	Private Const BITMAP_FILENAME_LOW As String = "_orange"
	Private Const BITMAP_FILENAME_MED As String = "_yellow"
	Private Const BITMAP_FILENAME_HIGH As String = "_green"
	Private Const BITMAP_FILENAME_LEVEL_ARR() As String = Array As String(BITMAP_FILENAME_NONE, BITMAP_FILENAME_VERY_LOW, BITMAP_FILENAME_LOW, BITMAP_FILENAME_MED, BITMAP_FILENAME_HIGH)

	' filename extension	
	Private Const BITMAP_FILENAME_EXT As String = ".png"
	
	
End Sub

' Initializes the FrontAvatar
' Owning Panel is the panel on which the avitar will be rendered.
' Avatar will be centered on OwningPanel and no other views should be
' in this panel
Public Sub Initialize (InOwningPanel As Panel)
	BITMAP_DIR_PATH = File.Combine(File.DirInternal, FrontAvatarHelper.GetFrontAvatarSubDir)
	
	FrontAvatarCanvas.Initialize(InOwningPanel)
	LevelNoneBitmapList.Initialize
	LevelVeryLowBitmapList.Initialize
	LevelLowBitmapList.Initialize
	LevelMedBitmapList.Initialize
	LevelHighBitmapList.Initialize
	
	BitmapRectList.Initialize
	BitmapBaseFileNameList.Initialize
	MuscleLevelList.Initialize
	
	' bitmap filenames must match the order of the Muscle IDs in FrontAvatarHelper
	BitmapBaseFileNameList.AddAll(Array As String("right_forearm", "right_deltoid", "right_bicept", "right_peck", "right_upper_ab", "right_lower_ab", "right_thigh", "right_tib", _
                                                  "left_peck", "left_upper_ab", "left_lower_ab", "left_thigh", "left_tib", "left_deltoid", "left_bicept", "left_forearm"))
	Dim Index As Int
	For Index = FrontAvatarHelper.FT_FIRST To FrontAvatarHelper.FT_LAST
		Dim LevelNone As Int = AppConsts.MUSCLE_LEVEL_NONE
		MuscleLevelList.Add(LevelNone)
	Next
End Sub


' Gets the muscle level for the muscle specified or MUSCLE_LEVEL_INVALID if an error
Public Sub GetMuscleLevel(MuscleId As Int) As Int
	If (MuscleId < FrontAvatarHelper.FT_FIRST Or MuscleId > FrontAvatarHelper.FT_LAST) Then
		Return AppConsts.MUSCLE_LEVEL_INVALID
	End If
	Return MuscleLevelList.Get(MuscleId)
End Sub


' Set specified muscle to a level
' MuscleId must be one of the IDs specified in FrontAvatarHelper between FT_FIRST and FT_LAST inclusive
' NewMuscleLevel must be a muscle leavel as defined in AppConsts.MUSCLE_LEVEL_XXX constants
Public Sub SetMuscleLevel(MuscleId As Int, NewMuscleLevel As Int, DoInvalidate As Boolean) As Boolean
	If (MuscleId < FrontAvatarHelper.FT_FIRST Or MuscleId > FrontAvatarHelper.FT_LAST) Then
		Return False
	End If
	MuscleLevelList.Set(MuscleId, NewMuscleLevel)
	Dim RetVal As Boolean 
	RetVal = DrawOneMuscle(MuscleId, DoInvalidate)
	Return RetVal
End Sub


Public Sub SetAllMuscleLevels(NewMuscleLevel As Int, DoInvalidate As Boolean) As Boolean
	
	For MuscleIdIndex = FrontAvatarHelper.FT_FIRST To FrontAvatarHelper.FT_LAST
		If (SetMuscleLevel(MuscleIdIndex, NewMuscleLevel, False) == False) Then
			Return False
		End If
	Next
	If (DoInvalidate) Then
		InvalidateAvatar
	End If
	Return True
End Sub


' Sets all the hitting muscles for the front avatar to a specific value
' NewMuscleLevel is the level to set the muscles to (AppConsts.MUSCLE_LEVEL_XXX)
' ClearNonHitting can be set to true to set non hitting muscles to AppConsts.MUSCLE_LEVEL_NONE
' DoInvalidate should be true to invalidate the avatar or false not to
Public Sub SetAllHittingMuscleLevels(NewMuscleLevel As Int, ClearNonHitting As Boolean, DoInvalidate As Boolean)
	Dim TopHittingSensorIdList As List = SessionHelper.TopSensorIdGetAllHitting
	Dim BotHittingSensorIdList As List = SessionHelper.BottomSensorIdGetAllHitting
	If (ClearNonHitting) Then
		SetAllMuscleLevels(AppConsts.MUSCLE_LEVEL_NONE, False)
	End If

	For Each TopSensorId As Int In TopHittingSensorIdList
		Dim FrontAvatarMuscleId As Int
		FrontAvatarMuscleId = SessionHelper.MapHitterTopSensorIdToFrontAvatarMuscleId(TopSensorId)
		SetMuscleLevel(FrontAvatarMuscleId, NewMuscleLevel, False)
	Next
	
	For Each BotSensorId As Int In BotHittingSensorIdList
		Dim FrontAvatarMuscleId As Int
		FrontAvatarMuscleId = SessionHelper.MapHitterBottomSensorIdToFrontAvatarMuscleId(BotSensorId)
		SetMuscleLevel(FrontAvatarMuscleId, NewMuscleLevel, False)
	Next

	If (DoInvalidate) Then
		InvalidateAvatar
	End If
End Sub


' Sets all the pitching muscles for the front avatar to a specific value
' NewMuscleLevel is the level to set the muscles to (AppConsts.MUSCLE_LEVEL_XXX)
' ClearNonPitching can be set to true to set non pitching muscles to AppConsts.MUSCLE_LEVEL_NONE
' DoInvalidate should be true to invalidate the avatar or false not to
Public Sub SetAllPitchingMuscleLevels(NewMuscleLevel As Int, ClearNonPitching As Boolean, DoInvalidate As Boolean)
	Dim TopPitchingSensorIdList As List = SessionHelper.TopSensorIdGetAllPitching
	Dim BotPitchingSensorIdList As List = SessionHelper.BottomSensorIdGetAllPitching
	If (ClearNonPitching) Then
		SetAllMuscleLevels(AppConsts.MUSCLE_LEVEL_NONE, False)
	End If

	For Each TopSensorId As Int In TopPitchingSensorIdList
		Dim FrontAvatarMuscleId As Int
		FrontAvatarMuscleId = SessionHelper.MapPitcherTopSensorIdToFrontAvatarMuscleId(TopSensorId)
		SetMuscleLevel(FrontAvatarMuscleId, NewMuscleLevel, False)
	Next
	
	For Each BotSensorId As Int In BotPitchingSensorIdList
		Dim FrontAvatarMuscleId As Int
		FrontAvatarMuscleId = SessionHelper.MapPitcherBottomSensorIdToFrontAvatarMuscleId(BotSensorId)
		SetMuscleLevel(FrontAvatarMuscleId, NewMuscleLevel, False)
	Next

	If (DoInvalidate) Then
		InvalidateAvatar
	End If
End Sub


' Sets all the default motion (pitching or hitting) muscles for the front avatar to a specific value
' NewMuscleLevel is the level to set the muscles to (AppConsts.MUSCLE_LEVEL_XXX)
' ClearNonDefault can be set to true to set non default muscles to AppConsts.MUSCLE_LEVEL_NONE
' DoInvalidate should be true to invalidate the avatar or false not to
Public Sub SetAllDefaultMuscleLevels(NewMuscleLevel As Int, ClearNonDefault As Boolean, DoInvalidate As Boolean)
	Dim TopDefaultSensorIdList As List = SessionHelper.TopSensorIdGetAllDefault
	Dim BotDefaultSensorIdList As List = SessionHelper.BottomSensorIdGetAllDefault
	If (ClearNonDefault) Then
		SetAllMuscleLevels(AppConsts.MUSCLE_LEVEL_NONE, False)
	End If

	For Each TopSensorId As Int In TopDefaultSensorIdList
		Dim FrontAvatarMuscleId As Int
		FrontAvatarMuscleId = SessionHelper.MapDefaultTopSensorIdToFrontAvatarMuscleId(TopSensorId)
		SetMuscleLevel(FrontAvatarMuscleId, NewMuscleLevel, False)
	Next
	
	For Each BotSensorId As Int In BotDefaultSensorIdList
		Dim FrontAvatarMuscleId As Int
		FrontAvatarMuscleId = SessionHelper.MapDefaultBottomSensorIdToFrontAvatarMuscleId(BotSensorId)
		SetMuscleLevel(FrontAvatarMuscleId, NewMuscleLevel, False)
	Next

	If (DoInvalidate) Then
		InvalidateAvatar
	End If
End Sub



Public Sub LoadBitmapsAutoScale
	' This is the native resolution of the complete front avatar from which all muscles bitmaps were sliced
	' NPS TODO, we could get this by reading the whole avatar as a bitmap rather than hardcoding it here.
	'           but other than getting its dimensions there isn't currently a need to have the whole avatar in the apk
	Dim AvaNativeWidth As Int = 370
	Dim AvaNativeHeight As Int = 730
	
	' Use get appropriate height and width scale factors that would make the avatar fit on the canvas
	Dim HeightScale As Double = FrontAvatarCanvas.TargetRect.Height / AvaNativeHeight
	Dim WidthScale As Double = FrontAvatarCanvas.TargetRect.Width / AvaNativeWidth
	
	' use the smaller scale to make sure the whole avatar fits on the canvas in both dimensions
	' get the actual scale
	Dim Scale As Float = Min(HeightScale, WidthScale)
	
	' round scale down to nearest tenth because adjustments that are too small end up with 
	' bitmaps not lining up quite right since bitmaps are integers rater than floats
	Scale = Round2(Scale - 0.05, 1)
	ImpLog.LogInfo("FrontAvatar Scale is: " & Scale)
	
	Dim AvatarTop As Int = (Round(FrontAvatarCanvas.TargetRect.Height / 2.0)) - (Round((AvaNativeHeight * Scale)/2.0))
	Dim AvatarLeft As Int =  (Round(FrontAvatarCanvas.TargetRect.Width / 2.0)) - (Round((AvaNativeWidth * Scale)/2.0))


	Dim MuscleIdIndex As Int
	' load all the bitmaps from their files and scale them 
	For MuscleIdIndex = FrontAvatarHelper.FT_FIRST To FrontAvatarHelper.FT_LAST
		Dim NormBitmap As Bitmap = LoadAndScaleBitmap(MuscleIdIndex, AppConsts.MUSCLE_LEVEL_NONE, Scale)
		Dim VeryLowBitmap As Bitmap = LoadAndScaleBitmap(MuscleIdIndex, AppConsts.MUSCLE_LEVEL_VERY_LOW, Scale)
		Dim LowBitmap As Bitmap = LoadAndScaleBitmap(MuscleIdIndex, AppConsts.MUSCLE_LEVEL_LOW, Scale)
		Dim MedBitmap As Bitmap = LoadAndScaleBitmap(MuscleIdIndex, AppConsts.MUSCLE_LEVEL_MED, Scale)
		Dim HighBitmap As Bitmap = LoadAndScaleBitmap(MuscleIdIndex, AppConsts.MUSCLE_LEVEL_HIGH, Scale)
		
		LevelNoneBitmapList.Add(NormBitmap)
		LevelVeryLowBitmapList.Add(VeryLowBitmap)
		LevelLowBitmapList.Add(LowBitmap)
		LevelMedBitmapList.Add(MedBitmap)
		LevelHighBitmapList.Add(HighBitmap)
	Next

	
	' create and add a rect for each bitmap such that the list is indexed to match the bitmaps (via muscle Ids)
	' It would be nice to do this in a loop but each rectangle requires knowledge of previous rectangles os its
	' easier to just set each one individually and add it to the rect list.

	' a general bitmap pointer that we can use for the differnt bitmaps for readability
	Dim OneBitmap As B4XBitmap
	
	' right forearm rect
	If (FrontAvatarHelper.FT_RT_FOREARM > FrontAvatarHelper.FT_LAST) Then Return
	OneBitmap = LevelNoneBitmapList.Get(FrontAvatarHelper.FT_RT_FOREARM)
	Dim RightForearmRect As B4XRect = MakeBitmapRect(OneBitmap, AvatarLeft, AvatarTop)
	BitmapRectList.Add(RightForearmRect)

	' Right Deltoid
	If (FrontAvatarHelper.FT_RT_DELT > FrontAvatarHelper.FT_LAST) Then Return
	OneBitmap = LevelNoneBitmapList.Get(FrontAvatarHelper.FT_RT_DELT)
	Dim RightDeltRect As B4XRect =  MakeBitmapRect(OneBitmap, RightForearmRect.Right, AvatarTop)
	BitmapRectList.Add(RightDeltRect)

	
	' Right Bicept
	If (FrontAvatarHelper.FT_RT_BICEPT > FrontAvatarHelper.FT_LAST) Then Return
	OneBitmap = LevelNoneBitmapList.Get(FrontAvatarHelper.FT_RT_BICEPT)
	Dim RightBiceptRect As B4XRect = MakeBitmapRect(OneBitmap, RightForearmRect.Right, RightDeltRect.Bottom)
	BitmapRectList.Add(RightBiceptRect)
	
	' Right Peck
	If (FrontAvatarHelper.FT_RT_PECK > FrontAvatarHelper.FT_LAST) Then Return
	OneBitmap = LevelNoneBitmapList.Get(FrontAvatarHelper.FT_RT_PECK)
	Dim RightPeckRect As B4XRect = MakeBitmapRect(OneBitmap, RightDeltRect.Right, AvatarTop)
	BitmapRectList.Add(RightPeckRect)
	
	' Right Upper Ab
	If (FrontAvatarHelper.FT_RT_UP_AB > FrontAvatarHelper.FT_LAST) Then Return
	OneBitmap =  LevelNoneBitmapList.Get(FrontAvatarHelper.FT_RT_UP_AB)
	Dim UpAbRect As B4XRect = MakeBitmapRect(OneBitmap, RightBiceptRect.Right, RightPeckRect.Bottom)
	BitmapRectList.Add(UpAbRect)
	
	' Right Lower Ab
	If (FrontAvatarHelper.FT_RT_LOW_AB > FrontAvatarHelper.FT_LAST) Then Return
	OneBitmap =  LevelNoneBitmapList.Get(FrontAvatarHelper.FT_RT_LOW_AB)
	Dim LowAbRect As B4XRect = MakeBitmapRect(OneBitmap, RightBiceptRect.Right, UpAbRect.Bottom)
	BitmapRectList.Add(LowAbRect)
	
	' Right Thigh
	If (FrontAvatarHelper.FT_RT_THIGH > FrontAvatarHelper.FT_LAST) Then Return
	OneBitmap =  LevelNoneBitmapList.Get(FrontAvatarHelper.FT_RT_THIGH)
	Dim ThighRect As B4XRect = MakeBitmapRect(OneBitmap, RightBiceptRect.Right, LowAbRect.Bottom)
	BitmapRectList.Add(ThighRect)
	
	' Right Tib
	If (FrontAvatarHelper.FT_RT_TIB > FrontAvatarHelper.FT_LAST) Then Return
	OneBitmap =  LevelNoneBitmapList.Get(FrontAvatarHelper.FT_RT_TIB)
	Dim TibRect As B4XRect = MakeBitmapRect(OneBitmap, RightBiceptRect.Right, ThighRect.Bottom)
	BitmapRectList.Add(TibRect)

	' Left Peck
	If (FrontAvatarHelper.FT_LF_PECK > FrontAvatarHelper.FT_LAST) Then Return
	OneBitmap =  LevelNoneBitmapList.Get(FrontAvatarHelper.FT_LF_PECK)
	Dim LfPeckRect As B4XRect = MakeBitmapRect(OneBitmap, RightPeckRect.Right, AvatarTop)
	BitmapRectList.Add(LfPeckRect)

	' Left Upper ab
	If (FrontAvatarHelper.FT_LF_UP_AB > FrontAvatarHelper.FT_LAST) Then Return
	OneBitmap =  LevelNoneBitmapList.Get(FrontAvatarHelper.FT_LF_UP_AB)
	Dim LfUpAbRect As B4XRect = MakeBitmapRect(OneBitmap, UpAbRect.Right, LfPeckRect.Bottom)
	BitmapRectList.Add(LfUpAbRect)
	
	' Left Lower ab
	If (FrontAvatarHelper.FT_LF_LOW_AB > FrontAvatarHelper.FT_LAST) Then Return
	OneBitmap =  LevelNoneBitmapList.Get(FrontAvatarHelper.FT_LF_LOW_AB)
	Dim LfLowAbRect As B4XRect = MakeBitmapRect(OneBitmap, LowAbRect.Right, LfUpAbRect.Bottom)
	BitmapRectList.Add(LfLowAbRect)
	
	' Left thigh
	If (FrontAvatarHelper.FT_LF_THIGH > FrontAvatarHelper.FT_LAST) Then Return
	OneBitmap =  LevelNoneBitmapList.Get(FrontAvatarHelper.FT_LF_THIGH)
	Dim LfThighRect As B4XRect = MakeBitmapRect(OneBitmap, ThighRect.Right, LfLowAbRect.Bottom)
	BitmapRectList.Add(LfThighRect)

	' Left Tib
	If (FrontAvatarHelper.FT_LF_TIB > FrontAvatarHelper.FT_LAST) Then Return
	OneBitmap =  LevelNoneBitmapList.Get(FrontAvatarHelper.FT_LF_TIB)
	Dim LfTibRect As B4XRect = MakeBitmapRect(OneBitmap, TibRect.Right, LfThighRect.Bottom)
	BitmapRectList.Add(LfTibRect)

	' Left Delt
	If (FrontAvatarHelper.FT_LF_DELT > FrontAvatarHelper.FT_LAST) Then Return
	OneBitmap =  LevelNoneBitmapList.Get(FrontAvatarHelper.FT_LF_DELT)
	Dim LfDeltRect As B4XRect = MakeBitmapRect(OneBitmap, LfPeckRect.Right, AvatarTop)
	BitmapRectList.Add(LfDeltRect)
	
	' Left Bicept
	If (FrontAvatarHelper.FT_LF_BICEPT > FrontAvatarHelper.FT_LAST) Then Return
	OneBitmap =  LevelNoneBitmapList.Get(FrontAvatarHelper.FT_LF_BICEPT)
	Dim LfBiRect As B4XRect = MakeBitmapRect(OneBitmap, LfPeckRect.Right, LfDeltRect.Bottom)
	BitmapRectList.Add(LfBiRect)

	' Left Forearm
	If (FrontAvatarHelper.FT_LF_FOREARM > FrontAvatarHelper.FT_LAST) Then Return
	OneBitmap =  LevelNoneBitmapList.Get(FrontAvatarHelper.FT_LF_FOREARM)
	Dim LfForeRect As B4XRect = MakeBitmapRect(OneBitmap, LfBiRect.Right, AvatarTop)
	BitmapRectList.Add(LfForeRect)

End Sub

' Call to release resources used for this instance.
' Will need to initialize again before using
Public Sub Release
	LevelNoneBitmapList.Clear
	LevelVeryLowBitmapList.Clear
	LevelLowBitmapList.Clear
	LevelMedBitmapList.Clear
	LevelHighBitmapList.Clear
	BitmapRectList.Clear
	FrontAvatarCanvas.Release
End Sub


Public Sub DrawOneMuscle(MuscleId As Int, DoInvalidate As Boolean) As Boolean
	
	Dim OneBitmap As Bitmap
	Dim Level As Int = GetMuscleLevel(MuscleId)
	If (Level == AppConsts.MUSCLE_LEVEL_NONE) Then
		OneBitmap = LevelNoneBitmapList.Get(MuscleId)
	Else if (Level = AppConsts.MUSCLE_LEVEL_VERY_LOW) Then
		OneBitmap = LevelVeryLowBitmapList.Get(MuscleId)
	Else if (Level = AppConsts.MUSCLE_LEVEL_LOW) Then
		OneBitmap = LevelLowBitmapList.Get(MuscleId)
	Else if (Level = AppConsts.MUSCLE_LEVEL_MED) Then
		OneBitmap = LevelMedBitmapList.Get(MuscleId)
	Else if (Level = AppConsts.MUSCLE_LEVEL_HIGH) Then
		OneBitmap = LevelHighBitmapList.Get(MuscleId)
	Else
		Return False
	End If
	
	Dim OneRect As B4XRect = BitmapRectList.Get(MuscleId)
	FrontAvatarCanvas.DrawBitmap(OneBitmap, OneRect)

	If (DoInvalidate) Then
		InvalidateAvatar
	End If

	Return True
End Sub

Public Sub DrawWholeAvatar(DoInvalidate As Boolean)
	For MuscleIdIndex = FrontAvatarHelper.FT_FIRST To FrontAvatarHelper.FT_LAST
		DrawOneMuscle(MuscleIdIndex, False)
	Next
	
	If (DoInvalidate) Then
		InvalidateAvatar
	End If
	
End Sub

Public Sub InvalidateAvatar
	FrontAvatarCanvas.Invalidate
End Sub

Public Sub EraseAvatar
	FrontAvatarCanvas.ClearRect(FrontAvatarCanvas.TargetRect)
End Sub

' Returns the filename for a bitmap based on the muscle and the muscle level
Private Sub GetBitmapFilename(MuscleId As Int, MuscleLevel As Int) As String
	Return BitmapBaseFileNameList.Get(MuscleId) & BITMAP_FILENAME_LEVEL_ARR(MuscleLevel) & BITMAP_FILENAME_EXT
End Sub


Private Sub LoadAndScaleBitmap(MuscleId As Int, MuscleLevel As Int, Scale As Float) As B4XBitmap
	Dim TempBitmap As B4XBitmap
	TempBitmap = xui.LoadBitmap(BITMAP_DIR_PATH, GetBitmapFilename(MuscleId, MuscleLevel))
	Return TempBitmap.Resize(Round(TempBitmap.Width * Scale), Round(TempBitmap.Height * Scale), True)

End Sub

Private Sub MakeBitmapRect(TheBitmap As B4XBitmap, Left As Float, Top As Float) As B4XRect
	Dim BmWidth As Float = TheBitmap.Width
	Dim BmHeight As Float = TheBitmap.Height
	Dim RetRect As B4XRect
	RetRect.Initialize(Left, Top, Left + BmWidth, Top + BmHeight)
	Return RetRect
End Sub
