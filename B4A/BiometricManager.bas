B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.4
@EndOfDesignText@
'version: 1.00
#Event: Complete (Success As Boolean, ErrorMessage As String)

Sub Class_Globals
	Private ctxt As JavaObject
	Private Manager As JavaObject
	Private Handler As JavaObject
	Private Executor As Object
	Private mTarget As Object
	Private mEventName As String
	' https://developer.android.com/reference/androidx/biometric/BiometricManager.Authenticators
	' 255 - Any biometric (e.g. fingerprint, iris, or face) on the device that meets or exceeds the requirements for Class 2 (formerly Weak), as defined by the Android CDD.
	' 32768 - The non-biometric credential used to secure the device (i.e. PIN, pattern, or password).
	' 255 | 32768 = 33023 : both above
	Private AuthenticatorMethods As Int = 33023
	Private Const BIOMETRIC_SUCCESS As Int = 0
	Private Const BIOMETRIC_ERROR_UNAVAILABLE As Int = 1
	Private Const BIOMETRIC_ERROR_NONE_ENROLLED As Int = 11
	Private Const BIOMETRIC_ERROR_NO_HARDWARE As Int = 12
End Sub

'********************************************************************************
' Description: Initializes the BiometricManager with the specified target object
'              and event name. Sets up the Android context, BiometricManager,
'              Handler, and Executor required for biometric authentication.
'
' Parameters:
'   Target (Object) - The object that will receive the biometric callback events
'   EventName (String) - The prefix name for the callback events that will be raised
'
' Example:
'   BiometricManager.Initialize(Me, "Biometric")
'********************************************************************************
Public Sub Initialize (Target As Object, EventName As String)
	mTarget = Target
	mEventName = EventName
	ctxt.InitializeContext
	Manager = Manager.InitializeStatic("androidx.biometric.BiometricManager").RunMethod("from", Array(ctxt))
	Handler.InitializeNewInstance("android.os.Handler", Null)
	Executor = Handler.CreateEvent("java.util.concurrent.Executor", "Executor", Null)
End Sub

' ============================================================
' Description: Handles events from an Executor object by processing
'              method calls. When the "execute" method is invoked,
'              it posts the first argument to a Handler for
'              asynchronous processing on the main thread.
' Parameters:
'   MethodName (String) - The name of the method being called by the Executor
'   Args() (Object) - An array of arguments passed to the method
' Returns:
'   Object - Always returns Null after processing
' ============================================================
Private Sub Executor_Event (MethodName As String, Args() As Object) As Object
	If MethodName = "execute" Then
		Handler.RunMethod("post", Array(Args(0)))
	End If
	Return Null
End Sub

' ============================================================================
' Description: Checks if the user can authenticate with an authenticator that meets the given requirements.
'			   This requires at least one of the specified authenticators to be present, enrolled, and available on the device.
' Returns: String - A status string indicating the biometric authentication state:
'          - "SUCCESS" (0): Biometric authentication is available and ready
'          - "UNAVAILABLE" (1): Biometric authentication is not available
'          - "NONE_ENROLLED" (11): No biometric credentials are enrolled on device
'          - "NO_HARDWARE" (12): Device has no biometric hardware
'          - "UNKNOWN": An unrecognized status code was returned
' Ref: https://developer.android.com/reference/androidx/biometric/BiometricManager#constants_1
' ============================================================================
Public Sub CanAuthenticate As String
	Dim resultCode As Int = Manager.RunMethod("canAuthenticate", Array(AuthenticatorMethods))
	Select resultCode	
		Case BIOMETRIC_SUCCESS
			Return "SUCCESS"
		Case BIOMETRIC_ERROR_UNAVAILABLE
			Return "UNAVAILABLE"
		Case BIOMETRIC_ERROR_NONE_ENROLLED
			Return "NONE_ENROLLED"
		Case BIOMETRIC_ERROR_NO_HARDWARE
			Return "NO_HARDWARE"
		Case Else
			Return "UNKNOWN"
	End Select
End Sub

'==============================================================================
' Description: Displays a message to the user using the biometric manager interface.
' Parameters:
'   Msg (String) - The message text to be displayed to the user.
' Example:
'   Biometric.Show("Please authenticate to proceed.")
'==============================================================================
Public Sub Show (Msg As String)
	Dim PromptInfoBuilder As JavaObject
	PromptInfoBuilder.InitializeNewInstance("androidx.biometric.BiometricPrompt$PromptInfo$Builder", Null)
	PromptInfoBuilder.RunMethod("setTitle", Array(Msg))
	PromptInfoBuilder.RunMethod("setAllowedAuthenticators",Array(AuthenticatorMethods))
	Dim EventObject As JavaObject
	EventObject.InitializeNewInstance(Application.PackageName & ".biometricmanager.BiometricPromptAuthentication", Array(Me))
	Dim Prompt As JavaObject
	Prompt.InitializeNewInstance("androidx.biometric.BiometricPrompt", Array(ctxt, Executor, EventObject))
	Prompt.RunMethod("authenticate", Array(PromptInfoBuilder.RunMethod("build", Null)))
	
End Sub

'*******************************************************************************
' Description: Callback subroutine that is triggered when biometric authentication
'              completes. It forwards the authentication result to the target
'              module by raising a completion event.
'
' Parameters:
'   Success      - Boolean indicating whether the authentication was successful
'   ErrorCode    - Integer containing the error code if authentication failed
'   ErrorMessage - String containing a descriptive error message if authentication failed
'
' Remarks:
'   This subroutine uses CallSubDelayed3 to asynchronously notify the target
'   module (mTarget) with the event name pattern: [mEventName]_complete
'*******************************************************************************
Private Sub Auth_Complete (Success As Boolean, ErrorCode As Int, ErrorMessage As String)
	
	CallSubDelayed3(mTarget, mEventName & "_complete", Success, ErrorMessage)
End Sub


#if java

import androidx.biometric.*;
public static class BiometricPromptAuthentication extends BiometricPrompt.AuthenticationCallback {
	private BA ba;
	public BiometricPromptAuthentication(B4AClass parent) {
		ba = parent.getBA();
	}
	@Override
	public void onAuthenticationError(int errorCode, CharSequence errString) {
		super.onAuthenticationError(errorCode, errString);
		 ba.raiseEventFromUI(this, "auth_complete", false, errorCode, errString);
	}

	@Override
	public void onAuthenticationSucceeded(BiometricPrompt.AuthenticationResult result) {
		super.onAuthenticationSucceeded(result);
		 ba.raiseEventFromUI(this, "auth_complete", true, 0, "");
	}

	@Override
	public void onAuthenticationFailed() {
		super.onAuthenticationFailed();
	}
}
#end if