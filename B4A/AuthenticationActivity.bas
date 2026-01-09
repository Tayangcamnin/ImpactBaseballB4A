B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Activity
Version=13.4
@EndOfDesignText@
#Region  Activity Attributes 
	#FullScreen: True
	#IncludeTitle: false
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

End Sub

Sub Activity_Pause (UserClosed As Boolean)

End Sub

' If user has enabled the authentication (biometric or non-biometric) -> will show the authentication prompt
' otherwise, calling next activity as usual
Private Sub CheckUserAuthenticate
	Dim AuthenticateRequired As Boolean =  AppVars.SettingsGetBiometricEnabled
	If AuthenticateRequired Then
		Authenticate
	Else
		NextActivity
	End If
End Sub

' Transition to next activity page , in this case is the Dashboard page
Private Sub NextActivity
	StartActivity(SecondActivity)
	Activity.Finish
End Sub

' Challenge user to authenticate by biometric prompt
' If success -> will let user to the Dashboard page.
' Otherwise, terminate the app
Private Sub Authenticate
	Biometric.Show("Authenticate")
	Wait For Authenticate_Complete (Success As Boolean, ErrorMessage As String)
	If Success Then
		NextActivity
	Else
		UiHelper.ExitThisApp
	End If
End Sub