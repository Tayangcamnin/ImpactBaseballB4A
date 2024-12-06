B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=12.8
@EndOfDesignText@
Sub Class_Globals
	
End Sub

'Initializes the object. You can add parameters to this method if needed.
Public Sub Initialize
	
End Sub

' Bring up a save as type screen where the user can select the location and name of the 
' file to create.
' SrcStream is an open input stream for the bytes to save
' MimeType is the MIME type of the file to create
' Title is the default name of the file to create.  the user may change this name but we'll never know if they do
Public Sub SaveAs (SrcStream As InputStream, MimeType As String, Title As String) As ResumableSub
	Dim CreateDocIntent As Intent
	CreateDocIntent.Initialize("android.intent.action.CREATE_DOCUMENT", "")
	CreateDocIntent.AddCategory("android.intent.category.OPENABLE")
	CreateDocIntent.PutExtra("android.intent.extra.TITLE", Title)
	CreateDocIntent.SetType(MimeType)
	StartActivityForResult(CreateDocIntent)
	Wait For ion_Event (MethodName As String, Args() As Object)
	If -1 = Args(0) Then 'resultCode = RESULT_OK
		Dim result As Intent = Args(1)
		Dim jo As JavaObject = result
		Dim ctxt As JavaObject
		Dim ContentResolver As JavaObject = ctxt.InitializeContext.RunMethodJO("getContentResolver", Null)
		Dim out As OutputStream = ContentResolver.RunMethod("openOutputStream", Array(jo.RunMethod("getData", Null), "wt")) 'wt = Write+Trim
		File.Copy2(SrcStream, out)
		out.Close
		Return True
	End If
	Return False
End Sub


' Start activity for passed Intent
Private Sub StartActivityForResult(TheIntent As Intent)
	Dim JavaObj As JavaObject = GetBA
	Dim ion As Object = JavaObj.CreateEvent("anywheresoftware.b4a.IOnActivityResult", "ion", Null)
	JavaObj.RunMethod("startActivityForResult", Array(ion, TheIntent))
End Sub

' Returns the BasicAndroid object from this class instance
Private Sub GetBA As Object
	Dim jo As JavaObject = Me
	Return jo.RunMethod("getBA", Null)
End Sub

