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


	Private Const LICENSE_DELETE_LICENSE_KEY As String = "Delete License Key"


	Private LicKeyBigPanel As Panel 'ignore
	Private LicKeyFloatTextField As B4XFloatTextField 'ignore
	Private LicKeyInstructionLabel As Label 'ignore
	Private LicKeyStatusLabel As Label 'ignore
	Private LicKeyImpactIdInfoLabel As Label 'ignore
	Private LicKeyEnterLabel As Label 'ignore
	Private LicKeyImpactIdLabel As Label 'ignore
	Private LicKeyRestoreLabel As Label 'ignore
	Private LicKeySaveLabel As Label 'ignore
	Private LicKeyTierLabel As Label 'ignore
	
	Private OrigLicKey As ImpKey

End Sub

'You can add more parameters here.
Public Sub Initialize As Object
	OrigLicKey = AppVars.SettingsGetLicenseKey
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
	
	UiHelper.ScaleTextToFit(LicKeyFloatTextField.TextField, 10, 40dip)
	
End Sub


Sub B4XPage_Appear
	
	Dim MenuItemList As List
	MenuItemList.Initialize
	MenuItemList.Add(MenuHelper.MENU_BAR_HOME)
	MenuItemList.Add(LICENSE_DELETE_LICENSE_KEY)
	MenuItemList.Add(MenuHelper.MENU_ABOUT)
	MenuHelper.ChangeItemsFromList(Root, MenuItemList)
	
	CheckLicKeyStrUpdateUi(LicKeyFloatTextField.Text)
	UpdateLicKeyStatusUi
End Sub


Private Sub LicKeyFloatTextField_TextChanged (Old As String, New As String)
	CheckLicKeyStrUpdateUi(New)
	UiHelper.ScaleTextToFit(LicKeyFloatTextField.TextField, 10, 40dip)
End Sub


Private Sub CheckLicKeyStrValid(LicKeyStr As String) As Boolean
	Dim RegExForGoodLicKey As String = ImpKeyBase32Util.GetLicKeyRegEx(True)

	Dim LicKeyMatcher As Matcher
	LicKeyMatcher = Regex.Matcher(RegExForGoodLicKey, LicKeyStr)
	If (LicKeyMatcher.Find) Then
		' we have a valid license key string
		Return True
	End If
	Return False
End Sub


Private Sub CheckLicKeyStrUpdateUi(LicKeyStr As String)
	If (CheckLicKeyStrValid(LicKeyStr)) Then
		' we have a valid license key string
		Dim ButDraw As ColorDrawable
		ButDraw.Initialize(AppConsts.DEFAULT_BUTTON_BG_ARGB, AppConsts.DEFAULT_BUTTON_RADIUS)
		LicKeyEnterLabel.Background = ButDraw
		LicKeyEnterLabel.TextColor = AppConsts.DEFAULT_BUTTON_TEXT_ARGB
	Else
		' Invalid license key
		Dim ButDraw As ColorDrawable
		ButDraw.Initialize2(Colors.Transparent, AppConsts.DEFAULT_BUTTON_RADIUS, 2, AppConsts.DEFAULT_BUTTON_BG_ARGB)
		LicKeyEnterLabel.Background = ButDraw
		LicKeyEnterLabel.TextColor = AppConsts.DEFAULT_BUTTON_DISABLED_TEXT_ARGB
	End If
End Sub

' Updates the text field on the page to show the current status of the app's license key
Private Sub UpdateLicKeyStatusUi
	LicKeyStatusLabel.Text = ""
	
	Dim CurLicKey As ImpKey = AppVars.SettingsGetLicenseKey
	If ((CurLicKey == Null) Or (Not(CurLicKey.Validate))) Then
		LicKeyStatusLabel.Text = "No valid license key present"
	Else
		LicKeyStatusLabel.Text = CurLicKey.TimeToExpirationForHumans
		LicKeyTierLabel.Text = "Tier: " & AppVars.SettingsGetProductTier
	End If
End Sub


Sub b4xpage_MenuClick(Tag As String)
	If (Not(MenuHelper.HandleClick(Tag))) Then
		If (Tag == LICENSE_DELETE_LICENSE_KEY) Then
			AppVars.SettingsDeleteLicenseKey
			UpdateLicKeyStatusUi
		Else
			ImpLog.LogError("LicensePage, unhandled menu click")
		End If
	End If
End Sub

Private Sub LicKeySaveLabel_Click
	OrigLicKey = AppVars.SettingsGetLicenseKey
	B4XPages.ClosePage(Me)
End Sub

Private Sub LicKeyRestoreLabel_Click
	If( (OrigLicKey <> Null) And (OrigLicKey.IsInitialized) And (OrigLicKey.Validate)) Then
		AppVars.SettingsSetLicenseKey(OrigLicKey)
	Else 
		AppVars.SettingsDeleteLicenseKey
	End If
	
	UpdateLicKeyStatusUi
	ImpToast.ShowSuccess(Root, "License Key Restored")
End Sub

Private Sub LicKeyEnterLabel_Click
	Dim EnteredLicKeyStr As String = LicKeyFloatTextField.Text

	If Not((CheckLicKeyStrValid(EnteredLicKeyStr))) Then
		ImpToast.ShowError(Root, "Invalid License Key")
		Return
	End If
	
	' we now have a valid license key string in EnteredLicKeyStr at least the format
	Dim ImpactIdStr As String = ImpKeyConUtil.GetLocalImpactId
	
	ImpLog.LogInfo("LicensePage, Key Entered was: " & EnteredLicKeyStr)

	Dim LicKey As ImpKey
	LicKey.Initialize(EnteredLicKeyStr, ImpactIdStr, AppConsts.APP_MAJOR_VERSION_NUM)
	If (Not(LicKey.Validate)) Then
		ImpLog.LogError("LicensePage, key not valid: " & EnteredLicKeyStr)
		ImpToast.ShowError(Root, "Invalid License Key, please try again")
	Else
		' we have a new valid license key check the number of athletes and sessions
		' if they are within the boundries of this lic key then save it.
		Dim NotOkMsg As String = ""
		Dim KeyIsOk As Boolean = True
		Dim LicMaxAth As Int = AppVars.ProdMaxAthletesForProdId(LicKey.GetProductId) 
		Dim LicSessPerAth As Int = AppVars.ProdMaxSessPerAthleteForProdId(LicKey.GetProductId)
		Dim DataMgr As DataManager = DataFactory.GetDataManager
		Dim AthIdList As List 
		AthIdList.Initialize
		DataMgr.AthleteGetAllIds(AthIdList)
		If (AthIdList.Size > LicMaxAth) Then
			' too many athletes for this license key
			NotOkMsg = "The license key entered allows for " & LicMaxAth & " athlete/s. To use this key, delete athletes so that the total number is less than or equal to " & LicMaxAth & ", and try again."
			KeyIsOk = False
		End If
		
		If (KeyIsOk) Then
			For Each AthId As String In AthIdList
				Dim SessBriefList As List
				SessBriefList.Initialize
				DataMgr.SessionBriefGetForAthleteIdAndSensorConfig(AthId, AppVars.SettingsGetSensorConfigVer, SessBriefList)
				If (SessBriefList.Size > LicSessPerAth) Then
					' too many sessions for this license key
					KeyIsOk = False
					NotOkMsg = "The license key entered allows for " & LicSessPerAth & " sessions per athlete.  To use this key make sure no athletes have more than that many sessions and try again."
					Exit
				End If
			Next		
		End If
		
		If (KeyIsOk) Then
			AppVars.SettingsSetLicenseKey(LicKey)
			ImpToast.ShowSuccess(Root, "License Key updated!")
		Else
			' key not ok, display a message
			Wait For (ShowCurrentLicKeyNotOkMsg(NotOkMsg)) Complete (Result As Boolean)
		End If
				
		UpdateLicKeyStatusUi
	End If
End Sub

' Call like this: 
'    Wait For (ShowCurrentLicKeyNotOkMsg(Msg)) Complete (Result As Boolean)
' If Result is Always True there is nothing to cancel
Private Sub ShowCurrentLicKeyNotOkMsg(Msg As String) As ResumableSub
	Dim IssueMsgbox As Object = xui.Msgbox2Async(Msg, "Resolve License Key Issue", "OK", "", "", Null)
	Wait For (IssueMsgbox) Msgbox_Result(Result As Int)
	Return True
End Sub

' impact Id was long clicked, copy it to clipboard
Private Sub LicKeyImpactIdLabel_LongClick
	Dim Clippy As BClipboard
	Dim ImpId As String = ImpKeyConUtil.GetLocalImpactId
	Clippy.setText(ImpId)
	ImpToast.Show(Root, "Impact ID copied: " & ImpId)
End Sub



