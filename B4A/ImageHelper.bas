B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=13.4
@EndOfDesignText@
'Code module
'Subs in this code module will be accessible from all modules.
Sub Process_Globals
	'These global variables will be declared once when the application starts.
	'These variables can be accessed from all modules.

End Sub

'-----------------------------------------------------------------
' Fixes bitmap rotation for camera images that do not contain
' reliable EXIF orientation data.
' Rotates the image 90 degrees if it is a large landscape photo.
'-----------------------------------------------------------------
Public Sub FixRotationWithoutExif(bmp As Bitmap) As Bitmap
	' Camera → very large (3000–5000 px)
	If bmp.Width > bmp.Height And bmp.Width > 3000 Then
		Return bmp.Rotate(90)
	End If
	Return bmp
End Sub

'-----------------------------------------------------------------
' Checks whether a temporary profile picture file exists
' (e.g. newly captured or selected image).
' Returns True if the temporary image file exists; otherwise False.
'-----------------------------------------------------------------
Public Sub CheckTempProfilePicExistsForMediaChooserResult(TempProfilePic As MediaChooserResult) As Boolean
	Return File.Exists(TempProfilePic.MediaDir, TempProfilePic.MediaFile)
End Sub

'-----------------------------------------------------------------
' Loads and returns the temporary profile picture bitmap
' (e.g. from camera or gallery selection).
' Returns Null if the temporary image file does not exist.
'-----------------------------------------------------------------
Public Sub GetTempProfilePicDataForMediaChooserResult(TempProfilePic As MediaChooserResult) As Bitmap
	If CheckTempProfilePicExistsForMediaChooserResult(TempProfilePic) Then
		Return LoadBitmap(TempProfilePic.MediaDir, TempProfilePic.MediaFile)
	Else
		Return Null
	End If
End Sub