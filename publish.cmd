@echo off
cd /d "%~dp0"
git add -A
git commit -m "update site %date% %time%"
git push
echo.
echo Done. If GitHub Actions is configured, the site will be live in 1-2 minutes.
pause
