@echo off
rem Corre los tests de reglas sin interfaz
"E:\tools\godot\Godot_v4.7.2-stable_win64_console.exe" --headless --path "%~dp0.." --script res://tests/run_tests.gd
pause
