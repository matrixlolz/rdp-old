@echo off
powershell -Command "Invoke-WebRequest https://raw.githubusercontent.com/matrixlolz/rdp-old/main/matrix.jpg -OutFile TranscodedWallpaper"

powershell -Command "Invoke-WebRequest https://raw.githubusercontent.com/matrixlolz/rdp-old/main/matrix.jpg -OutFile matrix.jpg"

set "TranscodedWallpaper=TranscodedWallpaper"

set "destinationDir=C:\Users\runneradmin\AppData\Roaming\Microsoft\Windows\Themes"
set "cachedFileDir=C:\Users\runneradmin\AppData\Roaming\Microsoft\Windows\Themes\CachedFiles"

copy /y "%TranscodedWallpaper%" "%destinationDir%\TranscodedWallpaper"
copy /y "matrix.jpg" "%cachedFileDir%\matrix.jpg"

RUNDLL32.EXE USER32.DLL,UpdatePerUserSystemParameters ,1 ,True
