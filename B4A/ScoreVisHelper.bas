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
	
	Private LongToBitmapHolderMap As Map
	Private ScoreVisualVariant As Int

End Sub

Public Sub InitScoreVisHelper
	LongToBitmapHolderMap.Initialize
	ScoreVisualVariant = AppVars.SettingsGetScoreVisualVariant
	
	PopulateScoreVisSubDir
End Sub


' Get the full path of the subdirectory in which the scorevis pack has been populated
' The DirInternal will be at the beginning of the returned string
Public Sub GetScoreVisSubDir As String
	Return File.Combine(File.DirInternal, AppConsts.SCOREVIS_PACK_SUBDIR)
End Sub


Private Sub PopulateScoreVisSubDir As Boolean
	Dim RetVal As Boolean = True
	Dim AlreadyInstalled As Boolean = AppVars.SettingsGetScoreVisPackInstalled
	RetVal = FileHelper.PopulateDirWithZip(AppConsts.SCOREVIS_PACK_ZIP_FILE_NAME, AppConsts.SCOREVIS_PACK_SUBDIR, AlreadyInstalled)

	If (RetVal) Then
		AppVars.SettingsSetScoreVisPackInstalled(True)
	End If
	
	Return RetVal
End Sub

Public Sub GetBackgroundBitmapForScore(Score As Int, Height As Int, Width As Int, ForUseWithScale As Boolean) As B4XBitmap

	Dim Key As Long = Bit.ShiftLeftLong(Height, 16)
	Key = Bit.OrLong(Key, Width)
	
	Dim Holder As ScoreVisBitmapHolder = LongToBitmapHolderMap.Get(Key)
	If ((Holder == Null) Or (Not(Holder.IsInitialized))) Then 
		ImpLog.LogInfo("Creating New bitmap holder")
		Dim NewHolder As ScoreVisBitmapHolder
		NewHolder.Initialize
		NewHolder.SetupForVariant(ScoreVisualVariant, Width, Height)
		LongToBitmapHolderMap.Put(Key, NewHolder)
		Holder = NewHolder
	End If
	
	Return Holder.GetBackgroundBitmapForScore(Score, ForUseWithScale)
End Sub


Public Sub SetVisualVariant(NewVal As Int)
	ScoreVisualVariant = NewVal
	LongToBitmapHolderMap.Clear
End Sub