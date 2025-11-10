B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=13.3
@EndOfDesignText@
'Code module
'Subs in this code module will be accessible from all modules.
Sub Process_Globals
	'These global variables will be declared once when the application starts.
	'These variables can be accessed from all modules.

	Private Const CSV_SEP As String = ","
	Private Const CSV_STRING_QUOTE As String = "'"
	

End Sub


Public Sub TestReturnNullStr As JavaObject
	Return Null
End Sub


' Adds a string field to a string builder.
' StrBuild is a StringBuilder that contains a CSV line.  If it hasn't been
' initialized it will be in here.
' StrToAdd is the new string field to add to the CSV line (StrBuild)
' when its added it will get leading and trailing quotes
Public Sub AddStringField(StrBuild As StringBuilder, StrToAdd As String)
	If (Not(StrBuild.IsInitialized)) Then
		StrBuild.Initialize
	End If
	
	If (StrBuild.ToString.Length > 0) Then
		' already some values in the string so add a separator
		StrBuild.Append(CSV_SEP)
	End If
	
	' add the new string value with quotes
	StrBuild.Append(CSV_STRING_QUOTE)
	StrBuild.Append(StrToAdd)
	StrBuild.Append(CSV_STRING_QUOTE)
End Sub


' Adds a Double field to a string builder.
' strBuild is a StringBuilder that contains a CSV line.  If it hasn't been
' initialized it will be in here.
' DoubleToAdd is the new Double field to add to the CSV line (StrBuild)
Public Sub AddDoubleField(StrBuild As StringBuilder, DoubleToAdd As Double)
	If (Not(StrBuild.IsInitialized)) Then
		StrBuild.Initialize
	End If
	
	If (StrBuild.ToString.Length > 0) Then
		' already some values in the string so add a separator
		StrBuild.Append(CSV_SEP)
	End If
	
	StrBuild.Append(NumberFormat2(DoubleToAdd, 1, 4, 1, False))
End Sub

' Adds an int field to a string builder.
' strBuild is a StringBuilder that contains a CSV line.  If it hasn't been
' initialized it will be in here.
' IntToAdd is the new Int field to add to the CSV line (StrBuild)
Public Sub AddIntField(StrBuild As StringBuilder, IntToAdd As Long)
	If (Not(StrBuild.IsInitialized)) Then
		StrBuild.Initialize
	End If
	
	If (StrBuild.ToString.Length > 0) Then
		' already some values in the string so add a separator
		StrBuild.Append(CSV_SEP)
	End If
	
	StrBuild.Append(IntToAdd)
End Sub


' Determines if a field is a string field.
' returns true if it is or false if it isn't
Private Sub IsStringField(OneField As String) As Boolean
	Dim StrFieldToUse As String = OneField.Trim
	If ((StrFieldToUse == Null) Or (StrFieldToUse.Length < 2)) Then
		' not long enough to be a string field
		Return False
	End If
	
	If ( (Not(StrFieldToUse.StartsWith(CSV_STRING_QUOTE))) Or (Not(StrFieldToUse.EndsWith(CSV_STRING_QUOTE))) ) Then
		' no quotes or missing a quote
		Return False
	End If
	
	Return True
End Sub

' Remove quotes from a string field if it has quotes.
' If the field doesn't have quotes or only has a leading
' or trailing quote then the passed string will be returned
' StrField is the string field from which quotes should be removed
'         If there are leading or trailing spaces they will be removed
'         before looking for and removing quotes.
Public Sub RemoveQuotesFromStringField(StrField As String) As String
	If (Not(IsStringField(StrField))) Then
		Return StrField
	End If

	Dim StrFieldToUse As String = StrField.Trim
	Return StrFieldToUse.SubString2(1, StrFieldToUse.Length-1)
End Sub


' Parse a line from a csv file and return an array of strings 
' with a value for each field.
' CsvLine is a line from a csv file
' TrimFields specifies if all fields should be trimmed to remove leading and trailing spaces
' RemoveQuotes specifies if quotes should be removed from fields that have them 
Public Sub GetAllFieldsFromLine(CsvLine As String, TrimFields As Boolean, RemoveQuotes As Boolean) As String()
	Dim FieldArr() As String = Regex.Split(CSV_SEP, CsvLine)
	If (TrimFields) Then
		Dim Index As Int = 0
		For Index = 0 To FieldArr.Length-1
			FieldArr(Index) = FieldArr(Index).Trim
		Next
	End If
	
	If (RemoveQuotes) Then
		For Index = 0 To FieldArr.Length-1
			FieldArr(Index) = RemoveQuotesFromStringField(FieldArr(Index))
		Next
	End If
	
	Return FieldArr
End Sub


' Remove lines considered comments (Start with #) and also remove blank
' lines from the passed list which is assumed to be read from a CVS file.
Public Sub RemoveExtraLines(LineList As List)
	
	' Remove all comment lines and blank lines from the configuration lines
	Dim Index As Int = 0
	Do While (Index < LineList.Size)
		Dim CurLine As String = LineList.Get(Index).As(String).Trim
		If ((CurLine.StartsWith("#")) Or (CurLine.Length < 1)) Then
			LineList.RemoveAt(Index)
		Else
			Index = Index + 1
		End If
	Loop
	
End Sub


' Get the file version from the first line of the list.
' LineList is a list of strings read from a csv file.
' This list must have at least one item in it (version line)
' The first line of the file is assumed to be of the format
' XXX=1 where XXX can be anything and everything after the equal
' sign must be an int that specifies the version number of the file.
' The second line of the list is assumed to be a header line that 
' describes the values for the following lines.
' Returns the fileversion if worked or -1 if didn't work 
' If the sub works LineList will only have the csv data with 
' no version and no header row upon return.
Public Sub GetFileVersionAndRemoveHeader(LineList As List) As Int
	
	If ((LineList == Null) Or (LineList.Size<1)) Then
		Return -1
	End If
	
	Dim VerLine As String = LineList.Get(0)
	If (VerLine.Length<3) Then
		Return -1
	End If
	Dim TempStrArr() As String = Regex.Split("=", VerLine)
	If (TempStrArr.Length <> 2) Then
		' Version line was not a valid format
		Return -1
	End If
	Dim FileFormatVersion As Int
	Try
		FileFormatVersion = TempStrArr(1).Trim
	Catch
		' couldn't get the file format version as an int.
		Return -1
	End Try
	
	' Remove the version line
	LineList.RemoveAt(0)
	
	' remove the column header line if it exists.
	If (LineList.Size >= 1) Then
		LineList.RemoveAt(0)
	End If
	
	Return FileFormatVersion
	
End Sub

' Gets a single string field value from a line out of a csv file.
' Will Throw an exception if Index is less than zero or
' greater than the number of fields in the line -1
' CsvLine is a line from a csv file.
' Index is the zero based index of the string field to get.
' will return empty string if the field at Index is not a string field
' The returned string value will not have the quotes around it.
Public Sub GetStringFieldFromLine(CsvLine As String, Index As Int) As String
	Dim FieldArr() As String = GetAllFieldsFromLine(CsvLine, True, False)
	If (Not(IsStringField(FieldArr(Index)))) Then
		' not a string field
		Return ""
	End If
	Return FieldArr(Index)
End Sub


' Get a string value out of one of the fields in an array
' If the field at Index has quotes they will be removed
' If the field at index does not have quotes it will be trimmed and returned
' FieldArr is an array of strings that was created by 
'          splitting a CSV Line via GetAllFieldsFromLine subroutine
' Index is the index into the field array for the string field
' Return the string value of the field at the index
' Throws exception if Index is out of range for passed array
Public Sub GetStringField(FieldArr() As String, Index As Int) As String
	Return RemoveQuotesFromStringField(FieldArr(Index))
End Sub
