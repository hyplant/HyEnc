@echo off
setlocal EnableDelayedExpansion
chcp 65001 1>NUL 2>NUL

set "WORKDIR=%~dp0"
set "WORKDIR=%WORKDIR:~0,-1%"
set "ROOT=/"
set "HOME=/home"
set "USERNAME=root"
set "USER=root"
set "HOSTNAME=localhost"
set "MSYS2_HOME=%WORKDIR%\runtime"
set "WD=%MSYS2_HOME%\usr\bin\"
::set "MSYS=winsymlinks:nativestrict"
::set "MSYS=error_start:%WD%../../mingw64/bin/qtcreator.exe^|-debug^|^<process-id^>"
set "LOGINSHELL=bash"
set "MSYSTEM=UCRT64"
set "MSYSCON=defterm"
set "MSYS2_PATH_TYPE=inherit"
set "CHERE_INVOKING=enabled_from_arguments"
set "MSYS2_NOSTART=yes"
set "CONTITLE=HyEncSK mintty"
set "CONICON=%WORKDIR%\assets\icon_menu.ico"
set "CONICON=%CONICON:~0,1%%CONICON:~2%"
set "CONICON=/%CONICON:\=/%"
set "MINGW_PREFIX=%MSYS2_HOME%\ucrt64\"
set "runtime="%WD%mintty" -c "/home/.minttyrc" -i "%CONICON%" -t "%CONTITLE%" "/usr/bin/%LOGINSHELL%" -l"

set "arg1=%~1"
if "%arg1%" NEQ "" goto :run
title HyEncSK 加解密 - Windows 包装程序
echo HyEncSK 加解密 Windows 包装版，版本 3
echo.by Hyplant
echo.
echo.为 Windows 打开方式进行包装，调用 app\main.sh 进行实际操作。
echo.
pause

:run
set "script=%WORKDIR%\app\main.sh"
set "script=%script:~0,1%%script:~2%"
set "script=/%script:\=/%"
start "" /HIGH !runtime! "%script%" %*
goto :END

:END
exit /B