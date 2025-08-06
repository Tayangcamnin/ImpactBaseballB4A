cd ..\..\frontavatar_pack
del new_frontavatar_pack.zip 2>nul
"7z.exe" a -tzip new_frontavatar_pack.zip *.*
cd ..
cd B4A
cd Files
del frontavatar_pack.zip 2>nul
copy ..\..\frontavatar_pack\new_frontavatar_pack.zip .\frontavatar_pack.zip
cd ..\..
exit
