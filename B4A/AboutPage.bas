B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=12.8
@EndOfDesignText@
Sub Class_Globals
	Private Root As B4XView 'ignore
	Private xui As XUI 'ignore
	
	Private MenuHelper As PageMenuHelper
	
	Private LogoB4XImageView As B4XImageView 'ignore
	Private AboutVersionLabel As Label 'ignore
	Private AboutAppNameLabel As Label 'ignore
	
	Private Const DEV_MODE_CLICKS As Int = 5
	Private DevModeCounter As Int = 0

	Private AboutUrlLabel As Label 'ignore
End Sub

'You can add more parameters here.
Public Sub Initialize As Object
	Return Me
End Sub

'This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	'load the layout to Root
	Root.LoadLayout(PageConsts.ABOUT_PAGE_LAYOUT_NAME)
	
	' Setup menu helper for this page
	MenuHelper.Initialize(Me)
	MenuHelper.SetItems(MenuHelper.MENU_HOME_ONLY_ARR)
	'MenuHelper.SetItems(MenuHelper.MENU_HOME_AND_ABOUT_ARR)
	
	B4XPages.SetTitle(Me, PageConsts.ABOUT_PAGE_TITLE)
	
	' Set the page background color
	Root.Color = AppConsts.CORE_IMPACT_GREEN_ARGB
	
	Dim imgViewWidth As Int = LogoB4XImageView.mBase.Width
	Dim imgViewHeight As Int = LogoB4XImageView.mBase.Height
	LogoB4XImageView.Bitmap = xui.LoadBitmapResize(File.DirAssets, AppConsts.ASSETS_ABOUT_LOGO_FILENAME, imgViewWidth, imgViewHeight, True)

	SetVersion
	SetAppName
	SetUrl
	
End Sub

Private Sub SetUrl()
	Dim csb As CSBuilder
	csb.Initialize
	csb = csb.TypeFace(Typeface.CreateNew(Typeface.SANS_SERIF, Typeface.STYLE_NORMAL)).Color(Colors.Black).RelativeSize(1.5).Append(AppConsts.CORE_IMPACT_URL).PopAll
	AboutUrlLabel.Text = csb
	
End Sub

Private Sub SetAppName()
	Dim csb As CSBuilder
	csb.Initialize
	csb = csb.TypeFace(Typeface.CreateNew(Typeface.SANS_SERIF, Typeface.STYLE_ITALIC)).Color(Colors.Black).RelativeSize(2.0).Append(AppConsts.APP_NAME & CRLF) _
	                   .RelativeSize(0.5).Typeface(Typeface.DEFAULT).Color(Colors.DarkGray).Append(AppConsts.APP_VERSION).PopAll
	AboutAppNameLabel.Text = csb
End Sub

Private Sub SetVersion()
	Dim csb As CSBuilder
	csb.Initialize
	csb = csb.Typeface(Typeface.DEFAULT_BOLD).Size(20).Color(Colors.Gray).Append(AppConsts.APP_VER_DISPLAY_STR).PopAll
	AboutVersionLabel.Text = csb
	

End Sub

'You can see the list of page related events in the B4XPagesManager object. The event name is B4XPage.

Sub b4xpage_MenuClick(Tag As String)
	MenuHelper.HandleClick(Tag)
End Sub


' When this label is clicked DEV_MODE_CLICKS times we turn on "Developer Mode"
' Devoper Mode gives some extra menu items
Private Sub AboutVersionLabel_Click
	DevModeCounter = DevModeCounter + 1
	
	If (DevModeCounter == 2 And DevModeCounter < DEV_MODE_CLICKS) Then
		ToastMessageShow("Tap " & (DEV_MODE_CLICKS - DevModeCounter) & " more times for Dev Mode", False)
	End If
	
	If (DevModeCounter = DEV_MODE_CLICKS) Then
		MenuHelper.SetDevMode(True)
		MenuHelper.ChangeItems(Root, MenuHelper.MENU_HOME_ONLY_ARR)
		ToastMessageShow("Dev Mode ON", False)
	End If
	
	
End Sub

