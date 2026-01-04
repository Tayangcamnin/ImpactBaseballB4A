B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Activity
Version=13.4
@EndOfDesignText@
#Region  Activity Attributes 
	#FullScreen: False
	#IncludeTitle: True
#End Region


Sub Process_Globals
	'These global variables will be declared once when the application starts.
	'These variables can be accessed from all modules.
	Public Biometric As BiometricManager
End Sub

Sub Globals
	'These global variables will be redeclared each time the activity is created.
	'These variables can only be accessed from this module.

End Sub


#Extends: androidx.appcompat.app.AppCompatActivity

Sub Activity_Create(FirstTime As Boolean)
	'Do not forget to load the layout file created with the visual designer. For example:
	'Activity.LoadLayout("Layout1")
	Biometric.Initialize(Me, "Authenticate")
	CheckUserAuthenticate
End Sub

Sub Activity_Resume
	CheckUserAuthenticate
End Sub

Sub Activity_Pause (UserClosed As Boolean)

End Sub

Private Sub CheckUserAuthenticate
	Dim AuthenticateRequired As Boolean = CanAuthenticate
	If AuthenticateRequired Then
		Authenticate
	End If
	NextActivity	
End Sub

Private Sub NextActivity
	StartActivity(SecondActivity)
End Sub

Private Sub CanAuthenticate As Boolean
	Dim enabledBiometric As Boolean = AppVars.SettingsGetBiometricEnabled
	Return enabledBiometric
End Sub

Private Sub Authenticate
	Biometric.Show("Authenticate")
	Wait For Authenticate_Complete (Success As Boolean, ErrorMessage As String)
End Sub