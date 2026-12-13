@echo off
fasm stage1.asm boot.bin
if errorlevel 1 goto fail

fasm stage2.asm stage2.bin
if errorlevel 1 goto fail

fasm kernel.asm kernel.bin
if errorlevel 1 goto fail

copy /b boot.bin+stage2.bin+kernel.bin os.img
powershell "$fs=[System.IO.File]::Open('os.img','Append'); $fs.SetLength(32768); $fs.Close()"

echo Build Complete
dir boot.bin stage2.bin kernel.bin os.img
goto end

:fail
echo Assembly FAILED !
:end
pause
