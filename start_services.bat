@echo off
echo =======================================
echo   INICIANDO SISTEMA COMPLETO
echo =======================================
echo.

REM Configurar PATH de Python
set PATH=%PATH%;C:\Python314;C:\Python314\Scripts
echo Configurando Python PATH...

echo [2/3] Iniciando Frontend (Node.js)...
cd "Front"
start "Frontend" cmd /c "npm start"
cd ..

echo [3/3] Iniciando Microservicio IA (Flask)...
cd "Microservice Flask"
REM Configurar PATH local de pip y python
set PATH=%PATH%;%CD%\Scripts
start "Flask IA" cmd /c "set PATH=%PATH%;C:\Python314;C:\Python314\Scripts;%CD%\Scripts && python app.py"
cd ..

echo.
echo =======================================
echo   SERVICIOS INICIADOS
echo =======================================
echo Ollama IA Local: http://localhost:11434
echo Frontend: http://localhost:3000
echo Flask IA: http://localhost:5001
echo.
echo 🦸‍♂️ Dr. Sneaker Pro ahora usa IA LOCAL REAL!
echo Presiona cualquier tecla para continuar...
pause > nul