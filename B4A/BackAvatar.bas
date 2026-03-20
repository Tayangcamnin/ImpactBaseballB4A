B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=12.8
@EndOfDesignText@
Sub Class_Globals
	Private xui As XUI
	Private BackAvatarCanvas As B4XCanvas
	Private LevelNoneBitmapList As List     ' one bitmap for each muscle indexed by consts BK_xxx in BackAvatarHelper
	Private LevelVeryLowBitmapList As List  '
	Private LevelLowBitmapList As List      '
	Private LevelMedBitmapList As List      '
	Private LevelHighBitmapList As List     '
		
	Private BitmapBaseFileNameList As List ' list of base filenames from which to create bitmaps 
	                                       ' indexes match Bitmap list need to add extention 
										   ' and "_red" etc to the base filename to get the real 
										   ' filename
	Private BitmapRectList As List         ' List of rects, one for each bitmap indexed same as BitmapList
	Private MuscleLevelList As List        ' List of ints that represent the state of each muscle 
	                                       ' that should be reflected in the avatar The values 
										   ' should be between MUSCLE_LEVEL_FIRST and 
										   ' MUSCLE_LEVEL_LAST inclusive.  The index in to the 
										   ' list specifies which muscle.  Use the consts in
	                                       ' BackAvatarHelper between BK_FIRST and BK_LAST 
										   ' inclusive to specify the muscle
	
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

'Initializes the object. You can add parameters to this method if needed.
Public Sub Initialize(InOwningPanel As Panel)
	BITMAP_DIR_PATH = File.Combine(File.DirInternal, BackAvatarHelper.GetBackAvatarSubDir)
	
	BackAvatarCanvas.Initialize(InOwningPanel)
	LevelNoneBitmapList.Initialize
	LevelVeryLowBitmapList.Initialize
	LevelLowBitmapList.Initialize
	LevelMedBitmapList.Initialize
	LevelHighBitmapList.Initialize
	
	BitmapRectList.Initialize
	BitmapBaseFileNameList.Initialize
	MuscleLevelList.Initialize

	' bitmap filenames must match the order of the Muscle IDs in BackAvatarHelper
	BitmapBaseFileNameList.AddAll(Array As String("back_left_forearm", "back_left_tricept", "back_left_trap", "back_left_glute", "back_left_thigh", "back_left_calf", _
                                                  "back_right_trap", "back_right_glute", "back_right_thigh", "back_right_calf", "back_right_tricept", "back_right_forearm"))
	Dim Index As Int
	For Index = BackAvatarHelper.BK_FIRST To BackAvatarHelper.BK_LAST
		Dim LevelNone As Int = AppConsts.MUSCLE_LEVEL_NONE
		MuscleLevelList.Add(LevelNone)
	Next

End Sub


' Gets the muscle level for the muscle specified or MUSCLE_LEVEL_INVALID if an error
Public Sub GetMuscleLevel(MuscleId As Int) As Int
	If (MuscleId < BackAvatarHelper.BK_FIRST Or MuscleId > BackAvatarHelper.BK_LAST) Then
		Return AppConsts.MUSCLE_LEVEL_INVALID
	End If
	Return MuscleLevelList.Get(MuscleId)
End Sub


' Set specified muscle to a level
Public Sub SetMuscleLevel(MuscleId As Int, NewMuscleLevel As Int, DoInvalidate As Boolean) As Boolean
	If (MuscleId < BackAvatarHelper.BK_FIRST Or MuscleId > BackAvatarHelper.BK_LAST) Then
		Return False
	End If
	MuscleLevelList.Set(MuscleId, NewMuscleLevel)
	Dim RetVal As Boolean
	RetVal = DrawOneMuscle(MuscleId, DoInvalidate)
	Return RetVal
End Sub

' Set all muscles in the avatar to the passed level
' If DoInvalidate is true then the canvas is invalidated forcing a redraw, 
Public Sub SetAllMuscleLevels(NewMuscleLevel As Int, DoInvalidate As Boolean) As Boolean
	
	For MuscleIdIndex = BackAvatarHelper.BK_FIRST To BackAvatarHelper.BK_LAST
		If (SetMuscleLevel(MuscleIdIndex, NewMuscleLevel, False) == False) Then
			Return False
		End If
	Next
	If (DoInvalidate) Then
		InvalidateAvatar
	End If
	Return True
End Sub

' Load all our bitmaps in from disk
Public Sub LoadBitmapsAutoScale
	' This is the native resolution of the complete Back avatar from which all muscles bitmaps were sliced
	' NPS TODO, we could get this by reading the whole avatar as a bitmap rather than hardcoding it here.
	'           but other than getting its dimensions there isn't currently a need to have the whole avatar in the apk
	Dim AvaNativeWidth As Int = 370
	Dim AvaNativeHeight As Int = 730
	
	' Use get appropriate height and width scale factors that would make the avatar fit on the canvas
	Dim HeightScale As Double = BackAvatarCanvas.TargetRect.Height / AvaNativeHeight
	Dim WidthScale As Double = BackAvatarCanvas.TargetRect.Width / AvaNativeWidth
	
	' use the smaller scale to make sure the whole avatar fits on the canvas in both dimensions
	' first get the exact scale
	Dim Scale As Float = Min(HeightScale, WidthScale)
	
	' round scale down to nearest tenth because adjustments that are too small end up with
	' bitmaps not lining up quite right since bitmaps are integers rather than floats.
	Scale = Round2(Scale - 0.05, 1)
	ImpLog.LogInfo("BackAvatar Scale is: " & Scale)
	
	' get top left position of the avatar when its centered in the panel and drawn to scale
	Dim AvatarTop As Int = (Round(BackAvatarCanvas.TargetRect.Height / 2.0)) - (Round((AvaNativeHeight * Scale)/2.0))
	Dim AvatarLeft As Int =  (Round(BackAvatarCanvas.TargetRect.Width / 2.0)) - (Round((AvaNativeWidth * Scale)/2.0))


	Dim MuscleIdIndex As Int
	' load all the bitmaps from their files and scale them
	For MuscleIdIndex = BackAvatarHelper.BK_FIRST To BackAvatarHelper.BK_LAST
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
	
	' left forearm rect
	If (BackAvatarHelper.BK_LF_FOREARM > BackAvatarHelper.BK_LAST) Then Return 
	OneBitmap = LevelNoneBitmapList.Get(BackAvatarHelper.BK_LF_FOREARM)
	Dim LeftForearmRect As B4XRect = MakeBitmapRect(OneBitmap, AvatarLeft, AvatarTop)
	BitmapRectList.Add(LeftForearmRect)

	' Left Tricept
	If (BackAvatarHelper.BK_LF_TRICEPT> BackAvatarHelper.BK_LAST) Then Return
	OneBitmap = LevelNoneBitmapList.Get(BackAvatarHelper.BK_LF_TRICEPT)
	Dim LeftTriRect As B4XRect =  MakeBitmapRect(OneBitmap, LeftForearmRect.Right, AvatarTop)
	BitmapRectList.Add(LeftTriRect)
	
	' Left Trap 
	If (BackAvatarHelper.BK_LF_TRAP > BackAvatarHelper.BK_LAST) Then Return
	OneBitmap = LevelNoneBitmapList.Get(BackAvatarHelper.BK_LF_TRAP)
	Dim LeftTrapRect As B4XRect = MakeBitmapRect(OneBitmap, LeftTriRect.Right, AvatarTop)
	BitmapRectList.Add(LeftTrapRect)
	
	' Left Glute
	If (BackAvatarHelper.BK_LF_GLUTE > BackAvatarHelper.BK_LAST) Then Return
	OneBitmap = LevelNoneBitmapList.Get(BackAvatarHelper.BK_LF_GLUTE)
	Dim LeftGluteRect As B4XRect = MakeBitmapRect(OneBitmap, LeftTriRect.Right, LeftTrapRect.Bottom)
	BitmapRectList.Add(LeftGluteRect)
	
	' Left Thigh
	If (BackAvatarHelper.BK_LF_THIGH > BackAvatarHelper.BK_LAST) Then Return
	OneBitmap =  LevelNoneBitmapList.Get(BackAvatarHelper.BK_LF_THIGH)
	Dim LeftThighRect As B4XRect = MakeBitmapRect(OneBitmap, LeftTriRect.Right, LeftGluteRect.Bottom)
	BitmapRectList.Add(LeftThighRect)
	
	' Left Calf
	If (BackAvatarHelper.BK_LF_CALF > BackAvatarHelper.BK_LAST) Then Return
	OneBitmap =  LevelNoneBitmapList.Get(BackAvatarHelper.BK_LF_CALF)
	Dim LeftCalfRect As B4XRect = MakeBitmapRect(OneBitmap, LeftTriRect.Right, LeftThighRect.Bottom)
	BitmapRectList.Add(LeftCalfRect)
	
	' Right Trap
	If (BackAvatarHelper.BK_RT_TRAP > BackAvatarHelper.BK_LAST) Then Return
	OneBitmap =  LevelNoneBitmapList.Get(BackAvatarHelper.BK_RT_TRAP)
	Dim RightTrapRect As B4XRect = MakeBitmapRect(OneBitmap, LeftTrapRect.Right, AvatarTop)
	BitmapRectList.Add(RightTrapRect)
	
	' Right Glute
	If (BackAvatarHelper.BK_RT_GLUTE > BackAvatarHelper.BK_LAST) Then Return
	OneBitmap =  LevelNoneBitmapList.Get(BackAvatarHelper.BK_RT_GLUTE)
	Dim RightGluteRect As B4XRect = MakeBitmapRect(OneBitmap, LeftGluteRect.Right, RightTrapRect.Bottom)
	BitmapRectList.Add(RightGluteRect)

	' Right Thigh
	If (BackAvatarHelper.BK_RT_THIGH > BackAvatarHelper.BK_LAST) Then Return
	OneBitmap =  LevelNoneBitmapList.Get(BackAvatarHelper.BK_RT_THIGH)
	Dim RightThighRect As B4XRect = MakeBitmapRect(OneBitmap, LeftThighRect.Right, RightGluteRect.Bottom)
	BitmapRectList.Add(RightThighRect)

	' Right Calf
	If (BackAvatarHelper.BK_RT_CALF > BackAvatarHelper.BK_LAST) Then Return
	OneBitmap =  LevelNoneBitmapList.Get(BackAvatarHelper.BK_RT_CALF)
	Dim RightCalfRect As B4XRect = MakeBitmapRect(OneBitmap, LeftCalfRect.Right, RightThighRect.Bottom)
	BitmapRectList.Add(RightCalfRect)
	
	' Right Tricept
	If (BackAvatarHelper.BK_RT_TRICEPT > BackAvatarHelper.BK_LAST) Then Return
	OneBitmap =  LevelNoneBitmapList.Get(BackAvatarHelper.BK_RT_TRICEPT)
	Dim RightTriceptRect As B4XRect = MakeBitmapRect(OneBitmap, RightTrapRect.Right, AvatarTop)
	BitmapRectList.Add(RightTriceptRect)
	
	' Right Forearm
	If (BackAvatarHelper.BK_RT_FOREARM > BackAvatarHelper.BK_LAST) Then Return
	OneBitmap =  LevelNoneBitmapList.Get(BackAvatarHelper.BK_RT_FOREARM)
	Dim RightForearmRect As B4XRect = MakeBitmapRect(OneBitmap, RightTriceptRect.Right, AvatarTop)
	BitmapRectList.Add(RightForearmRect)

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
	BackAvatarCanvas.Release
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
	BackAvatarCanvas.DrawBitmap(OneBitmap, OneRect)

	If (DoInvalidate) Then
		InvalidateAvatar
	End If

	Return True
End Sub


Public Sub DrawWholeAvatar(DoInvalidate As Boolean)
	For MuscleIdIndex = BackAvatarHelper.BK_FIRST To BackAvatarHelper.BK_LAST
		DrawOneMuscle(MuscleIdIndex, False)
	Next
	
	If (DoInvalidate) Then
		InvalidateAvatar
	End If
	
End Sub

Public Sub InvalidateAvatar
	BackAvatarCanvas.Invalidate
End Sub

Public Sub EraseAvatar
	BackAvatarCanvas.ClearRect(BackAvatarCanvas.TargetRect)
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


' Sets all the hitting muscles for the avatar to a specific value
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
		Dim BackAvatarMuscleId As Int
		BackAvatarMuscleId = SessionHelper.MapHitterTopSensorIdToBackAvatarMuscleId(TopSensorId)
		SetMuscleLevel(BackAvatarMuscleId, NewMuscleLevel, False)
	Next
	
	For Each BotSensorId As Int In BotHittingSensorIdList
		Dim BackAvatarMuscleId As Int
		BackAvatarMuscleId = SessionHelper.MapHitterBottomSensorIdToBackAvatarMuscleId(BotSensorId)
		SetMuscleLevel(BackAvatarMuscleId, NewMuscleLevel, False)
	Next

	If (DoInvalidate) Then
		InvalidateAvatar
	End If
End Sub


' Sets all the pitching muscles for the  avatar to a specific value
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
		Dim BackAvatarMuscleId As Int
		BackAvatarMuscleId = SessionHelper.MapPitcherTopSensorIdToBackAvatarMuscleId(TopSensorId)
		SetMuscleLevel(BackAvatarMuscleId, NewMuscleLevel, False)
	Next
	
	For Each BotSensorId As Int In BotPitchingSensorIdList
		Dim BackAvatarMuscleId As Int
		BackAvatarMuscleId = SessionHelper.MapPitcherBottomSensorIdToBackAvatarMuscleId(BotSensorId)
		SetMuscleLevel(BackAvatarMuscleId, NewMuscleLevel, False)
	Next

	If (DoInvalidate) Then
		InvalidateAvatar
	End If
End Sub


' Sets all the default motion (pitching or hitting) muscles for the  avatar to a specific value
' NewMuscleLevel is the level to set the muscles to (AppConsts.MUSCLE_LEVEL_XXX)
' ClearNonDefault can be set to true to set non default motion muscles to AppConsts.MUSCLE_LEVEL_NONE
' DoInvalidate should be true to invalidate the avatar or false not to
Public Sub SetAllDefaultMuscleLevels(NewMuscleLevel As Int, ClearNonDefault As Boolean, DoInvalidate As Boolean)
	Dim TopDefaultSensorIdList As List = SessionHelper.TopSensorIdGetAllDefault
	Dim BotDefaultSensorIdList As List = SessionHelper.BottomSensorIdGetAllDefault
	If (ClearNonDefault) Then
		SetAllMuscleLevels(AppConsts.MUSCLE_LEVEL_NONE, False)
	End If

	For Each TopSensorId As Int In TopDefaultSensorIdList
		Dim BackAvatarMuscleId As Int
		BackAvatarMuscleId = SessionHelper.MapDefaultTopSensorIdToBackAvatarMuscleId(TopSensorId)
		SetMuscleLevel(BackAvatarMuscleId, NewMuscleLevel, False)
	Next
	
	For Each BotSensorId As Int In BotDefaultSensorIdList
		Dim BackAvatarMuscleId As Int
		BackAvatarMuscleId = SessionHelper.MapDefaultBottomSensorIdToBackAvatarMuscleId(BotSensorId)
		SetMuscleLevel(BackAvatarMuscleId, NewMuscleLevel, False)
	Next

	If (DoInvalidate) Then
		InvalidateAvatar
	End If
End Sub
