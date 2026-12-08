@echo off
title DARKNET - Network Intelligence
cd /d "%~dp0backend"
set PYTHONPATH=%~dp0backend
"%~dp0backend\.venv\Scripts\pythonw.exe" "%~dp0backend\desktop.py"
