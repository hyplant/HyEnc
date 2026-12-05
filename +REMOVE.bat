@echo off
setlocal EnableDelayedExpansion
cd /D "%~dp0"
set "workdir=%~dp0"
title HyEncSK 加解密 - Windows 卸载程序
echo HyEncSK 加解密 Windows 包装版，版本 3
echo.by Hyplant
echo.
echo.卸载程序

net session >NUL 2>&1
if "%errorlevel%" equ "0" goto :init
:runas
echo.正在请求管理员权限...
timeout /T 1 /NOBREAK >NUL
powershell -NoProfile -Command "Start-Process '%SystemRoot%\System32\cmd.exe' -ArgumentList '/c \"\"%~f0\" %*\"' -Verb RunAs"
if NOT "%errorlevel%" equ "0" goto :errorUac
goto :end


:init
echo.
echo.卸载程序正在准备环境
set "RegTemplate=!workdir!assets\reg_remove.ini"
echo.workdir: !workdir!
echo.RegTemplate: !RegTemplate!
echo.

:MAIN
echo.正在删除注册表
reg add "HKEY_CLASSES_ROOT\.encR" /ve /t REG_SZ /d "" /f  1>NUL
if NOT "%ERRORLEVEL%" equ "0" goto :errorReg
reg import "!RegTemplate!" 1>NUL 2>NUL
if NOT "%ERRORLEVEL%" equ "0" goto :errorReg
echo.
echo.卸载成功
timeout /T 5 /NOBREAK >NUL
goto :end


:errorReg
echo.
echo.卸载失败
echo.    请确保以管理员身份运行脚本
echo.    如果依然失败，请复制所有输出并反馈
pause
endlocal
exit /B 2

:errorUac
echo.
echo.卸载失败
echo.    无法获得管理员权限
echo.    请确保拥有管理员权限
echo.    如果依然失败，请复制所有输出并反馈
pause
endlocal
exit /B 3


:end
endlocal
exit /B 0

EXIT 1