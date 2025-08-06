cd ..\..\scorevis_pack
del new_scorevis_pack.zip 2>nul
"7z.exe" a -tzip new_scorevis_pack.zip *.*
cd ..
cd B4A
cd Files
del scorevis_pack.zip 2>nul
copy ..\..\scorevis_pack\new_scorevis_pack.zip .\scorevis_pack.zip
cd ..\..
exit
