@echo off
setlocal EnableDelayedExpansion
cd /D "%~dp0"
set "workdir=%~dp0"
title HyEncSK 加解密 - Windows 安装程序
echo HyEncSK 加解密 Windows 包装版，版本 3
echo.by Hyplant
echo.
echo.安装程序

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
echo.安装程序正在准备环境
echo.workdir: !workdir!
set "RegTemplate=!workdir!assets\reg_install.ini"
echo.RegTemplate: !RegTemplate!
set "ScriptName=main.bat"
set "ScriptPath=!workdir!%ScriptName%"
set "ScriptExecEncSkth=\"!ScriptPath!\" Encrypt skth \"%%1\""
set "ScriptExecEncSkm1=\"!ScriptPath!\" Encrypt skm1 \"%%1\""
set "ScriptExecEncEncr2=\"!ScriptPath!\" Encrypt encr2 \"%%1\""
set "ScriptExecEncLegacy=\"!ScriptPath!\" Encrypt legacy \"%%1\""
set "ScriptExecEncFpt=\"!ScriptPath!\" Encrypt fpt \"%%1\""
set "ScriptExecDecSkth=\"!ScriptPath!\" Decrypt skth \"%%1\""
set "ScriptExecDecSkm1=\"!ScriptPath!\" Decrypt skm1 \"%%1\""
set "ScriptExecDecEncr2=\"!ScriptPath!\" Decrypt encr2 \"%%1\""
set "ScriptExecDecLegacy=\"!ScriptPath!\" Decrypt legacy \"%%1\""
set "ScriptExecDecFpt=\"!ScriptPath!\" Decrypt fpt \"%%1\""
set "ScriptExecKey=\"!ScriptPath!\" SetKey"
echo.ScriptPath: !ScriptPath!
set "UninstallerName=+REMOVE.bat"
set "UninstallerPath=!workdir!!UninstallerName!"
set "UninstallerExec=\"!UninstallerPath!\""
set "ModifyExec=!ScriptExecKey!"
echo.UninstallerExec: !UninstallerExec!
echo.ModifyExec: !ModifyExec!
set "IconScript=!workdir!assets\icon_script.ico,0"
set "IconFileSkth=!workdir!assets\icon_file_skth.ico,0"
set "IconFileSkm1=!workdir!assets\icon_file_skm1.ico,0"
set "IconFileEncr2=!workdir!assets\icon_file_encr2.ico,0"
set "IconFileLegacy=!workdir!assets\icon_file_legacy.ico,0"
set "IconFileFpt=!workdir!assets\icon_file_fpt.ico,0"
set "IconMenu=!workdir!assets\icon_menu.ico,0"
set "IconMenuEnc=!workdir!assets\icon_menu_encrypt.ico,0"
set "IconMenuDec=!workdir!assets\icon_menu_decrypt.ico,0"
set "IconMenuKey=!workdir!assets\icon_menu_key.ico,0"
echo.

:main
echo.正在写入注册表
reg add "HKEY_CLASSES_ROOT\.sukisu" /ve /t REG_SZ /d "HyEncSK" /f  1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg import "!RegTemplate!" 1>NUL 2>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
echo.正在注册：右键加解密菜单
reg add "HKEY_CLASSES_ROOT\*\shell\HyEncSK" /v "Icon" /t REG_SZ /d "!IconMenu!" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_CLASSES_ROOT\*\shell\HyEncSK\ExtendedSubCommands\shell\HyEncSK_01_enc" /v "Icon" /t REG_SZ /d "!IconMenuEnc!" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_CLASSES_ROOT\*\shell\HyEncSK\ExtendedSubCommands\shell\HyEncSK_01_enc\ExtendedSubCommands\shell\HyEncSK_01_enc_01_skth" /v "Icon" /t REG_SZ /d "!IconFileSkth!" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_CLASSES_ROOT\*\shell\HyEncSK\ExtendedSubCommands\shell\HyEncSK_01_enc\ExtendedSubCommands\shell\HyEncSK_01_enc_01_skth\command" /ve /t REG_SZ /d "!ScriptExecEncSkth!" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_CLASSES_ROOT\*\shell\HyEncSK\ExtendedSubCommands\shell\HyEncSK_01_enc\ExtendedSubCommands\shell\HyEncSK_01_enc_02_skm1" /v "Icon" /t REG_SZ /d "!IconFileSkm1!" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_CLASSES_ROOT\*\shell\HyEncSK\ExtendedSubCommands\shell\HyEncSK_01_enc\ExtendedSubCommands\shell\HyEncSK_01_enc_02_skm1\command" /ve /t REG_SZ /d "!ScriptExecEncSkm1!" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_CLASSES_ROOT\*\shell\HyEncSK\ExtendedSubCommands\shell\HyEncSK_01_enc\ExtendedSubCommands\shell\HyEncSK_01_enc_03_encr2" /v "Icon" /t REG_SZ /d "!IconFileEncr2!" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_CLASSES_ROOT\*\shell\HyEncSK\ExtendedSubCommands\shell\HyEncSK_01_enc\ExtendedSubCommands\shell\HyEncSK_01_enc_03_encr2\command" /ve /t REG_SZ /d "!ScriptExecEncEncr2!" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_CLASSES_ROOT\*\shell\HyEncSK\ExtendedSubCommands\shell\HyEncSK_01_enc\ExtendedSubCommands\shell\HyEncSK_01_enc_04_legacy" /v "Icon" /t REG_SZ /d "!IconFileLegacy!" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_CLASSES_ROOT\*\shell\HyEncSK\ExtendedSubCommands\shell\HyEncSK_01_enc\ExtendedSubCommands\shell\HyEncSK_01_enc_04_legacy\command" /ve /t REG_SZ /d "!ScriptExecEncLegacy!" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_CLASSES_ROOT\*\shell\HyEncSK\ExtendedSubCommands\shell\HyEncSK_01_enc\ExtendedSubCommands\shell\HyEncSK_01_enc_05_fpt" /v "Icon" /t REG_SZ /d "!IconFileFpt!" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_CLASSES_ROOT\*\shell\HyEncSK\ExtendedSubCommands\shell\HyEncSK_01_enc\ExtendedSubCommands\shell\HyEncSK_01_enc_05_fpt\command" /ve /t REG_SZ /d "!ScriptExecEncFpt!" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_CLASSES_ROOT\*\shell\HyEncSK\ExtendedSubCommands\shell\HyEncSK_02_dec" /v "Icon" /t REG_SZ /d "!IconMenuDec!" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_CLASSES_ROOT\*\shell\HyEncSK\ExtendedSubCommands\shell\HyEncSK_02_dec\ExtendedSubCommands\shell\HyEncSK_02_dec_01_skth" /v "Icon" /t REG_SZ /d "!IconFileSkth!" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_CLASSES_ROOT\*\shell\HyEncSK\ExtendedSubCommands\shell\HyEncSK_02_dec\ExtendedSubCommands\shell\HyEncSK_02_dec_01_skth\command" /ve /t REG_SZ /d "!ScriptExecDecSkth!" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_CLASSES_ROOT\*\shell\HyEncSK\ExtendedSubCommands\shell\HyEncSK_02_dec\ExtendedSubCommands\shell\HyEncSK_02_dec_02_skm1" /v "Icon" /t REG_SZ /d "!IconFileSkm1!" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_CLASSES_ROOT\*\shell\HyEncSK\ExtendedSubCommands\shell\HyEncSK_02_dec\ExtendedSubCommands\shell\HyEncSK_02_dec_02_skm1\command" /ve /t REG_SZ /d "!ScriptExecDecSkm1!" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_CLASSES_ROOT\*\shell\HyEncSK\ExtendedSubCommands\shell\HyEncSK_02_dec\ExtendedSubCommands\shell\HyEncSK_02_dec_03_encr2" /v "Icon" /t REG_SZ /d "!IconFileEncr2!" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_CLASSES_ROOT\*\shell\HyEncSK\ExtendedSubCommands\shell\HyEncSK_02_dec\ExtendedSubCommands\shell\HyEncSK_02_dec_03_encr2\command" /ve /t REG_SZ /d "!ScriptExecDecEncr2!" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_CLASSES_ROOT\*\shell\HyEncSK\ExtendedSubCommands\shell\HyEncSK_02_dec\ExtendedSubCommands\shell\HyEncSK_02_dec_04_legacy" /v "Icon" /t REG_SZ /d "!IconFileLegacy!" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_CLASSES_ROOT\*\shell\HyEncSK\ExtendedSubCommands\shell\HyEncSK_02_dec\ExtendedSubCommands\shell\HyEncSK_02_dec_04_legacy\command" /ve /t REG_SZ /d "!ScriptExecDecLegacy!" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_CLASSES_ROOT\*\shell\HyEncSK\ExtendedSubCommands\shell\HyEncSK_02_dec\ExtendedSubCommands\shell\HyEncSK_02_dec_05_fpt" /v "Icon" /t REG_SZ /d "!IconFileFpt!" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_CLASSES_ROOT\*\shell\HyEncSK\ExtendedSubCommands\shell\HyEncSK_02_dec\ExtendedSubCommands\shell\HyEncSK_02_dec_05_fpt\command" /ve /t REG_SZ /d "!ScriptExecDecFpt!" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_CLASSES_ROOT\*\shell\HyEncSK\ExtendedSubCommands\shell\HyEncSK_03_key" /v "Icon" /t REG_SZ /d "!IconMenuKey!" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_CLASSES_ROOT\*\shell\HyEncSK\ExtendedSubCommands\shell\HyEncSK_03_key\command" /ve /t REG_SZ /d "!ScriptExecKey!" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
echo.正在注册：加密文件打开方式
reg add "HKEY_CLASSES_ROOT\HyEncSkth" /v "AppUserModelId" /t REG_SZ /d "%ScriptName%" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_CLASSES_ROOT\HyEncSkth\Application" /v "ApplicationIcon" /t REG_SZ /d "!IconScript!" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_CLASSES_ROOT\HyEncSkth\Application" /v "AppUserModelId" /t REG_SZ /d "%ScriptName%" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_CLASSES_ROOT\HyEncSkth\Application" /v "ApplicationDescription" /t REG_SZ /d "!ScriptPath!" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_CLASSES_ROOT\HyEncSkth\DefaultIcon" /ve /t REG_SZ /d "!IconFileSkth!" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_CLASSES_ROOT\HyEncSkth\shell\open" /v "Icon" /t REG_SZ /d "!IconScript!" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_CLASSES_ROOT\HyEncSkth\shell\open\command" /ve /t REG_SZ /d "!ScriptExecDecSkth!" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_CLASSES_ROOT\HyEncSkm1" /v "AppUserModelId" /t REG_SZ /d "%ScriptName%" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_CLASSES_ROOT\HyEncSkm1\Application" /v "ApplicationIcon" /t REG_SZ /d "!IconScript!" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_CLASSES_ROOT\HyEncSkm1\Application" /v "AppUserModelId" /t REG_SZ /d "%ScriptName%" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_CLASSES_ROOT\HyEncSkm1\Application" /v "ApplicationDescription" /t REG_SZ /d "!ScriptPath!" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_CLASSES_ROOT\HyEncSkm1\DefaultIcon" /ve /t REG_SZ /d "!IconFileSkm1!" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_CLASSES_ROOT\HyEncSkm1\shell\open" /v "Icon" /t REG_SZ /d "!IconScript!" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_CLASSES_ROOT\HyEncSkm1\shell\open\command" /ve /t REG_SZ /d "!ScriptExecDecSkm1!" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
echo.正在注册：加密文件默认打开方式
reg add "HKEY_CLASSES_ROOT\.sukisu\OpenWithList" /v "b" /t REG_SZ /d "%ScriptName%" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_CLASSES_ROOT\.sukisu\OpenWithList\%ScriptName%" /ve /t REG_SZ /d "!ScriptExecDecSkth!" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\FileExts\.sukisu\OpenWithList" /v "b" /t REG_SZ /d "%ScriptName%" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\FileExts\.sukisu\OpenWithList\%ScriptName%" /ve /t REG_SZ /d "!ScriptExecDecSkth!" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_CLASSES_ROOT\.sukim1\OpenWithList" /v "b" /t REG_SZ /d "%ScriptName%" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_CLASSES_ROOT\.sukim1\OpenWithList\%ScriptName%" /ve /t REG_SZ /d "!ScriptExecDecSkm1!" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\FileExts\.sukim1\OpenWithList" /v "b" /t REG_SZ /d "%ScriptName%" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\FileExts\.sukim1\OpenWithList\%ScriptName%" /ve /t REG_SZ /d "!ScriptExecDecSkm1!" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
echo.正在注册：控制面板卸载程序
reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\HyEncSK" /v "DisplayIcon" /t REG_SZ /d "!IconMenu!" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\HyEncSK" /v "InstallDate" /t REG_SZ /d "%date:~0,4%%date:~5,2%%date:~8,2%" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\HyEncSK" /v "InstallLocation" /t REG_SZ /d "!workdir!\" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\HyEncSK" /v "InstallSource" /t REG_SZ /d "!workdir!\" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\HyEncSK" /v "ModifyPath" /t REG_SZ /d "!ModifyExec!" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
reg add "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\HyEncSK" /v "UninstallString" /t REG_SZ /d "!UninstallerExec!" /f 1>NUL
if NOT "%errorlevel%" equ "0" goto :errorReg
echo.
echo.安装成功
echo.将在新窗口中初始化配置文件
timeout /T 2 /NOBREAK >NUL
start "" /MIN "%SystemRoot%\System32\cmd.exe" /C ""!workdir!main.bat" SetKey default"
timeout /T 1 /NOBREAK >NUL
goto :end


:errorReg
echo.
echo.安装失败
echo.    1. 请确保安装在没有中文和空格等特殊符号的路径
echo.    2. 请确保以安装者拥有管理员权限
echo.    如果做到上述两点依然失败，请复制所有输出并反馈
pause
endlocal
exit /B 2

:errorUac
echo.
echo.安装失败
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