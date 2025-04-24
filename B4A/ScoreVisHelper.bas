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
	

End Sub

Public Sub InitScoreVisHelper
	LongToBitmapHolderMap.Initialize

End Sub

Public Sub GetBackgroundBitmapForScore(VisualVarient As Int, Score As Int, Height As Int, Width As Int) As B4XBitmap

	Dim Key As Long = Bit.ShiftLeftLong(Height, 16)
	Key = Bit.OrLong(Key, Width)
	
	Dim Holder As ScoreVisBitmapHolder = LongToBitmapHolderMap.Get(Key)
	If ((Holder == Null) Or (Not(Holder.IsInitialized))) Then 
		Dim NewHolder As ScoreVisBitmapHolder
		NewHolder.Initialize(VisualVarient, Width, Height)
		LongToBitmapHolderMap.Put(Key, NewHolder)
		Holder = NewHolder
	End If
	
	Return Holder.GetBackgroundBitmapForScore(Score)
End Sub