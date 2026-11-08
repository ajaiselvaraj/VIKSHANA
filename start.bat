@echo off
call cleanup.bat
set NODE_TLS_REJECT_UNAUTHORIZED=0
echo Starting Catalyst Server...

catalyst serve
pause


