B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.1
@EndOfDesignText@
Sub Class_Globals
	Private Root As B4XView 'ignore
	Private xui As XUI 'ignore
	
	Private MenuHelper As PageMenuHelper

	Private LicKeyBigPanel As Panel 'ignore
	Private LicKeyFloatTextField As B4XFloatTextField 'ignore
	Private LicKeyInstructionLabel As Label 'ignore
	Private LicKeyStatusLabel As Label 'ignore
	Private LicKeyCopyImpactIdLabel As Label 'ignore
	Private LicKeyImpactIdInfoLabel As Label 'ignore
	Private LicKeyEnterLabel As Label 'ignore
	Private LicKeyImpactIdLabel As Label 'ignore
	Private LicKeyRestoreLabel As Label 'ignore
	Private LicKeySaveLabel As Label 'ignore
End Sub

'You can add more parameters here.
Public Sub Initialize As Object
	Return Me
End Sub

'This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	
	'load the layout to Root
	Root.LoadLayout(PageConsts.LICENSE_LAYOUT_NAME)

	' Set the page background color
	Root.Color = AppConsts.DEFAULT_PAGE_BG_RGB
	B4XPages.SetTitle(Me, PageConsts.LICENSE_PAGE_TITLE)


	MenuHelper.Initialize(Me)
	MenuHelper.SetItems(MenuHelper.MENU_HOME_AND_ABOUT_ARR)
	
	Dim ImpactIdStr As String = ImpKeyConUtil.GetLocalImpactId
	LicKeyImpactIdLabel.Text = ImpactIdStr
	
	'LicKeyImpactIdInfoLabel.Text = "Impact ID (hold to copy)"
	
End Sub


Sub B4XPage_Appear
	Dim RegExForGoodLicKey As String = ImpKeyBase32Util.GetLicKeyRegEx(True)

	Dim Matcher1 As Matcher
	Matcher1 = Regex.Matcher(RegExForGoodLicKey, LicKeyFloatTextField.Text)
	If (Matcher1.Find) Then
		LicKeyEnterLabel.Visible = True
	Else
		LicKeyEnterLabel.Visible = False
	End If

End Sub


Sub b4xpage_MenuClick(Tag As String)
	If (Not(MenuHelper.HandleClick(Tag))) Then
		ImpToast.Show(Me, "LicensePage, unhandled menu click")
	End If
End Sub

Private Sub LicKeySaveLabel_Click
	
End Sub

Private Sub LicKeyRestoreLabel_Click
	
End Sub

Private Sub LicKeyEnterLabel_Click
	
End Sub

Private Sub LicKeyImpactIdLabel_LongClick
	Dim Clippy As BClipboard
	Dim ImpId As String = ImpKeyConUtil.GetLocalImpactId
	Clippy.setText(ImpId)
	ImpToast.Show(Root, "Impact ID copied: " & ImpId)
End Sub

Private Sub LicKeyFloatTextField_TextChanged (Old As String, New As String)
	Dim RegExForGoodLicKey As String = ImpKeyBase32Util.GetLicKeyRegEx(True)

    Dim Matcher1 As Matcher
	Matcher1 = Regex.Matcher(RegExForGoodLicKey, New)
	If (Matcher1.Find) Then
		LicKeyEnterLabel.Visible = True
	Else
		LicKeyEnterLabel.Visible = False
	End If


End Sub