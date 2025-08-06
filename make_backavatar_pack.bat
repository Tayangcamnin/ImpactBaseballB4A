cd ..\..\backavatar_pack
del new_backavatar_pack.zip 2>nul
"7z.exe" a -tzip new_backavatar_pack.zip *.*
cd ..
cd B4A
cd Files
del backavatar_pack.zip 2>nul
copy ..\..\backavatar_pack\new_backavatar_pack.zip .\backavatar_pack.zip
cd ..\..
exit
