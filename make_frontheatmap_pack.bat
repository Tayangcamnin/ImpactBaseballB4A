cd ..\..\frontheatmap_pack
del new_frontheatmap_pack.zip 2>nul
"7z.exe" a -tzip new_frontheatmap_pack.zip *.*
cd ..
cd B4A
cd Files
del frontheatmap_pack.zip 2>nul
copy ..\..\frontheatmap_pack\new_frontheatmap_pack.zip .\frontheatmap_pack.zip
cd ..\..
exit
