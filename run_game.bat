@echo off
setlocal
where godot >nul 2>nul || (echo Godot 4.7.2 must be on PATH. & exit /b 1)
godot --path "%~dp0" %*
