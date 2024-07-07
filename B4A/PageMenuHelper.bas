B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=12.8
@EndOfDesignText@
Sub Class_Globals
	Private B4XPage As Object
	Private xui As XUI
End Sub

'Initializes the object. You can add parameters to this method if needed.
Public Sub Setup(B4XPageToHelp As Object)
	B4XPage = B4XPageToHelp
	Dim HomeMenuItem As B4AMenuItem = B4XPages.AddMenuItem(B4XPage, Main.MENU_BAR_HOME)
	HomeMenuItem.AddToBar = True
	HomeMenuItem.Bitmap = xui.LoadBitmapResize(File.DirAssets, Main.MENU_BAR_HOME_IMAGE_FILE, 64dip, 64dip, True)
End Sub


Sub HandleClick(Tag As String) As Boolean
	Dim RetVal As Boolean = True
	
	If (Tag == Main.MENU_BAR_HOME) Then
		'xui.MsgboxAsync("Got home message", "Menu Clicked")
		B4XPages.ShowPageAndRemovePreviousPages("mainpage")
	Else
		RetVal = False
	End If
	
	Return RetVal
End Sub
