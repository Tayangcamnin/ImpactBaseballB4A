cd ..\..\exer_pack
del new_exer_pack.zip 2>nul
"7z.exe" a -tzip new_exer_pack.zip *.*
cd ..
cd B4A
cd Files
del exer_pack.zip 2>nul
copy ..\..\exer_pack\new_exer_pack.zip .\exer_pack.zip
cd ..\..
exit
