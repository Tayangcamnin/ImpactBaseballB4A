B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=9.85
@EndOfDesignText@
' Main Page is the Dashboard


#Region Shared Files
#CustomBuildAction: folders ready, %WINDIR%\System32\Robocopy.exe,"..\..\Shared Files" "..\Files"
'Ctrl + click to sync files: ide://run?file=%WINDIR%\System32\Robocopy.exe&args=..\..\Shared+Files&args=..\Files&FilesSync=True
#End Region

'Ctrl + click to export as zip: ide://run?File=%B4X%\Zipper.jar&Args=Project.zip

Sub Class_Globals
	Private Root As B4XView
	Private xui As XUI

	Private MainDashboardVersionLabel As Label
	Private MainDashboardGreetingLabel As Label
	Private MainDashboardProfileB4XImageView As B4XImageView
	
	Private LastRecordedSessionButton As Button
	Private RecordSessionButton As Button
	Private ViewSessionsButton As Button
	Private MetricsButton As Button
End Sub

Public Sub Initialize
'	B4XPages.GetManager.LogEvents = True
	'MainSplashVersionLabel.Text = Main.AppVerDisplayStr

End Sub

'This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Root.LoadLayout(Main.DASHBOARD_PAGE_LAYOUT_NAME)
	MainDashboardVersionLabel.Text = Main.AppVerDisplayStr
	B4XPages.SetTitle(Me, Main.DASHBOARD_PAGE_TITLE)
	
	' Set the page background color
	Root.Color = Main.DEFAULT_PAGE_BG_RGB
	
	' resize the profile image to these dimensions
	' NPS TODO: Come up with a better way to size the image than hardcoding to 100
	Dim imgViewWidth As Int = 100
	Dim imgViewHeight As Int = 100
	MainDashboardProfileB4XImageView.Bitmap = xui.LoadBitmapResize(File.DirAssets, "profiledefaultpic.png", imgViewWidth, imgViewHeight, True)
	
	' setup the Record Last session Button, its a "spotlight" button
	Dim LastSessDraw As ColorDrawable
	LastSessDraw.Initialize(Main.SPOTLIGHT_BUTTON_BG_ARGB, Main.DEFAULT_BUTTON_RADIUS)
	LastRecordedSessionButton.Background = LastSessDraw
	LastRecordedSessionButton.TextColor = Main.SPOTLIGHT_BUTTON_TEXT_ARGB
	
	' Setup the rest of the buttons
	Dim OtherDraw As ColorDrawable
	OtherDraw.Initialize(Main.DEFAULT_BUTTON_BG_ARGB, Main.DEFAULT_BUTTON_RADIUS)
	RecordSessionButton.Background = OtherDraw
	ViewSessionsButton.Background = OtherDraw
	MetricsButton.Background = OtherDraw
	
	
End Sub

'You can see the list of page related events in the B4XPagesManager object. The event name is B4XPage.
