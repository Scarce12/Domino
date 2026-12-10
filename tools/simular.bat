@echo off
rem Simulador de balance: un bot juega 200 runs y muestra dónde pierde
"E:\tools\godot\Godot_v4.7.2-stable_win64_console.exe" --headless --path "%~dp0.." --script res://tools/simulate.gd -- 200
pause
