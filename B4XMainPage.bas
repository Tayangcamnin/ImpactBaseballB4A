B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=9.85
@EndOfDesignText@
#Region Shared Files
#CustomBuildAction: folders ready, %WINDIR%\System32\Robocopy.exe,"..\..\Shared Files" "..\Files"
'Ctrl + click to sync files: ide://run?file=%WINDIR%\System32\Robocopy.exe&args=..\..\Shared+Files&args=..\Files&FilesSync=True
#End Region

'Ctrl + click to export as zip: ide://run?File=%B4X%\Zipper.jar&Args=Project.zip

Sub Class_Globals
	Private Root As B4XView
	Private xui As XUI
	
	Dim dashPage As DashboardPage
	
	Private SplashImageView As ImageView
End Sub

Public Sub Initialize
'	B4XPages.GetManager.LogEvents = True
End Sub

'This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Root.LoadLayout("SplashLayout")
	B4XPages.SetTitle(Me, "Impact Baseball v1.0.15")
	
	'Get the Splash image view width
	Dim imgViewWidth As Int
	imgViewWidth = SplashImageView.Width
	
	'Get the splash logo image actual width
	Dim logo As Bitmap
	logo = LoadBitmap(File.DirAssets, "SplashLogo.png")
	
	'If the actual image is wider than the image view then 
	'create a scale factor to make it fit
	Dim scaleFactor As Float
	scaleFactor = 1.0
	If (logo.Width > imgViewWidth) Then
		scaleFactor = imgViewWidth / logo.Width
	End If

	'reload the bitmap into the image view and resize it with the 
	'scale factor created above
	SplashImageView.Bitmap = LoadBitmapResize(File.DirAssets, "SplashLogo.png", logo.Width*scaleFactor, logo.Height*scaleFactor, True)
	SplashImageView.Gravity = Gravity.CENTER
	
	Sleep(2500)
	
	dashPage.Initialize
	B4XPages.AddPage("DashboardPage", dashPage)
	B4XPages.ShowPageAndRemovePreviousPages("DashboardPage")

End Sub

'You can see the list of page related events in the B4XPagesManager object. The event name is B4XPage.
