B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=12.8
@EndOfDesignText@
'Code module
'Subs in this code module will be accessible from all modules.
Sub Process_Globals
	'These global variables will be declared once when the application starts.
	'These variables can be accessed from all modules.
	Public DeveloperMode As Boolean
	
	' a scale factor to multiply any dimension to get the proportional width dimension for the current screen size
	Private WidthFactorPages As Double
	
	' a scale factor to multiply any dimension to get the proportional height dimension for the current screen size
	Private HeightFactorPages As Double
	
	' the smaller of Hight and width factors
	Private MinFactorPages As Double
	
End Sub

' Call once from starter
Public Sub InitAppVars
	DeveloperMode = False
	
End Sub

' Call once from B4XMainPage in the B4XPage_Created subroutine
Public Sub InitAppVarsPages
	WidthFactorPages = 100%x / AppConsts.APP_DESIGNED_WIDTH
	HeightFactorPages = 100%y / AppConsts.APP_DESIGNED_HEIGHT
	
	MinFactorPages = Min(WidthFactorPages, HeightFactorPages)
End Sub

' The width factor for typical pages (Not splash screen)
Public Sub GetWidthFactorPages As Double
	Return WidthFactorPages
End Sub


' The height factor for typical pages (not splash screen)
Public Sub GetHeightFactorPages As Double
	Return HeightFactorPages
End Sub

' The smaller of heightfactorpages and widthfactorpages
Public Sub GetMinFactorPages As Double
	Return MinFactorPages
End Sub


