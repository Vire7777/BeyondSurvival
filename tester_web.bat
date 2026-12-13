@echo off
rem Lance la version web exportee dans le navigateur, via un petit serveur local.
rem Un navigateur refuse de charger le jeu depuis un fichier ouvert directement
rem (adresse file://) : il faut une adresse http://.
cd /d "%~dp0exports\web"
if not exist index.html (
  echo Pas de version web : exportez d'abord le projet vers exports\web.
  pause
  exit /b 1
)
set PY=python
where python >nul 2>nul || set PY="%LOCALAPPDATA%\Python\bin\python.exe"
start "" http://127.0.0.1:8060/index.html
echo Serveur local sur http://127.0.0.1:8060 - fermez cette fenetre pour l'arreter.
%PY% -m http.server 8060 --bind 127.0.0.1
