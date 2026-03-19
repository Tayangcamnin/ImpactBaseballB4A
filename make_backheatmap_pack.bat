cd ..\..\backheatmap_pack
del new_backheatmap_pack.zip 2>nul
"7z.exe" a -tzip new_backheatmap_pack.zip *.*
cd ..
cd B4A
cd Files
del backheatmap_pack.zip 2>nul
copy ..\..\backheatmap_pack\new_backheatmap_pack.zip .\backheatmap_pack.zip
cd ..\..
exit
