@echo off
REM Exporta el juego completo y la demo para Windows en E:\Game\build
set GODOT=E:\tools\godot\Godot_v4.7.2-stable_win64_console.exe
"%GODOT%" --headless --path E:\Game --export-release "Windows" E:/Game/build/windows/Dominoom.exe
"%GODOT%" --headless --path E:\Game --export-release "Windows Demo" E:/Game/build/windows_demo/Dominoom_Demo.exe
pause
