B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Activity
Version=12.8
@EndOfDesignText@
#Region  Activity Attributes 
	#FullScreen: False
	#IncludeTitle: True
#End Region

Sub Process_Globals
	'These global variables will be declared once when the application starts.
	'These variables can be accessed from all modules.

	'Public activityPermPassed As Boolean = False
End Sub

Sub Globals
	'These global variables will be redeclared each time the activity is created.
	'These variables can only be accessed from this module.
	
End Sub


'' Call like this?
'' Wait For (CheckPermissions) Complete (Result As Boolean)
'Sub ActivityCheckPermissions As ResumableSub
'
'	If (activityPermPassed) Then Return True
'	
'	Private MyRuntimePerm As RuntimePermissions
'	
'	Dim PassedCount As Int = 0
'	Dim Permissions As List
'	Dim phone As Phone
'	Permissions.Initialize
'	If phone.SdkVersion >= 31 Then
'		ImpLog.LogVerbose("B4XMainPage CheckPermissions for SDK ver >= 31")
'		Permissions = Array("android.permission.BLUETOOTH_SCAN", "android.permission.BLUETOOTH_CONNECT", MyRuntimePerm.PERMISSION_ACCESS_FINE_LOCATION)
'	Else
'		ImpLog.LogVerbose("B4XMainPage CheckPermissions for SDK ver < 31")
'		Permissions = Array(MyRuntimePerm.PERMISSION_ACCESS_FINE_LOCATION)
'	End If
'
'	For Each per As String In Permissions
'		MyRuntimePerm.CheckAndRequest(per)
'		Wait For B4XPage_PermissionResult(Permission As String, Result As Boolean)
'		If (Result) Then
'			PassedCount = PassedCount + 1
'		End If
'	Next
'	
'	If (PassedCount == Permissions.Size) Then
'		activityPermPassed = True
'	End If
'
'	If (activityPermPassed == True) Then
'		ImpLog.LogInfo("activity permissions check passed")
'		'ImpToast.ShowSuccess(Root, "Passed")
'	Else
'		ImpLog.LogError("activity permissions check failed")
'		'ImpToast.ShowError(Root, "Permissions Check Failed")
'	End If
'
'	Return activityPermPassed
'End Sub


Sub Activity_Create(FirstTime As Boolean)
	'Do not forget to load the layout file created with the visual designer. For example:
	'Activity.LoadLayout("Layout1")
	Dim pm As B4XPagesManager
	pm.Initialize(Activity)
	
	' here we can determine how to create the pages depending on 
	' if there is already a profile created.  for now go right to dashboard
	' which is done in the Main Activity after the splash screen times out.
	' Activity.LoadLayout("Dashboard")
	
	'ActivityCheckPermissions
	
End Sub

'Template version: B4A-1.01
#Region Delegates

Sub Activity_ActionBarHomeClick
	'ActionBarHomeClicked = True
	B4XPages.Delegate.Activity_ActionBarHomeClick
	'ActionBarHomeClicked = False
End Sub

Sub Activity_KeyPress (KeyCode As Int) As Boolean
	Return B4XPages.Delegate.Activity_KeyPress(KeyCode)
End Sub

Sub Activity_Resume
	B4XPages.Delegate.Activity_Resume
End Sub

Sub Activity_Pause (UserClosed As Boolean)
	B4XPages.Delegate.Activity_Pause
End Sub

Sub Activity_PermissionResult (Permission As String, Result As Boolean)
	B4XPages.Delegate.Activity_PermissionResult(Permission, Result)
End Sub

Sub Create_Menu (Menu As Object)
	B4XPages.Delegate.Create_Menu(Menu)
End Sub

#if Java
public boolean _onCreateOptionsMenu(android.view.Menu menu) {
	 processBA.raiseEvent(null, "create_menu", menu);
	 return true;
	
}
#End If
#End Region
