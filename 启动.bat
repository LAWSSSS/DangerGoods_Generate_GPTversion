@echo off
cd /d "%~dp0"

rem Avoid Chinese literals in this bat: some Windows consoles mojibake them and break paths.
set "START_PY="
for /d %%D in (*) do (
  if exist "%%D\start.py" set "START_PY=%%D\start.py"
)

if not defined START_PY (
  echo Cannot find start.py. Check that the project folder is complete.
  pause
  exit /b 1
)

where py >nul 2>nul && (
  py -3 "%START_PY%"
  goto :end
)
python "%START_PY%"
:end
if errorlevel 1 pause
