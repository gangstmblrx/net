@echo off
powershell.exe -NoProfile -Command "Start-Process -FilePath '%~dp0backend\.venv\Scripts\python.exe' -ArgumentList '\"%~dp0backend\desktop.py\"' -WorkingDirectory '%~dp0backend' -Verb RunAs"
