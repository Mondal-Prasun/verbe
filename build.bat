
@echo off
setlocal

:: Default to debug if no argument is provided
set BUILD_MODE=%1
if "%BUILD_MODE%"=="" set BUILD_MODE=debug

if /i "%BUILD_MODE%"=="debug" (
    echo [BUILD] Compiling in DEBUG mode...
    odin build . -out:verbe.exe
    goto :end
)

if /i "%BUILD_MODE%"=="release" (
    echo [BUILD] Compiling in RELEASE mode...
    odin build . -o:speed -disable-assert -subsystem:windows -out:verbe.exe
    goto :end
)

echo [ERROR] Invalid build mode: "%BUILD_MODE%"
echo Usage: build.bat [debug^|release]
exit /b 1

:end
if %ERRORLEVEL% equ 0 (
    echo [SUCCESS] Build finished successfully!
    verbe.exe
) else (
    echo [FAILED] Build failed with error code %ERRORLEVEL%.
)

endlocal
