@echo off
echo =======================================
echo   CONFIGURANDO OLLAMA IA LOCAL
echo =======================================
echo.

echo Verificando si Ollama está instalado...
ollama --version
if %errorlevel% neq 0 (
    echo ERROR: Ollama no está instalado. Instálalo desde https://ollama.com/download
    pause
    exit /b 1
)

echo.
echo Descargando modelo de IA inteligente (Qwen 3.4B)...
echo Esto puede tomar unos minutos...
ollama pull qwen2.5:3b

echo.
echo Probando el modelo...
echo Hola | ollama run qwen2.5:3b

echo.
echo =======================================
echo   OLLAMA CONFIGURADO EXITOSAMENTE
echo =======================================
echo Modelo instalado: qwen2.5:3b (Qwen 3.4B)
echo Servidor: http://localhost:11434
echo.
echo ¡Ya puedes usar el Dr. Sneaker Pro con IA LOCAL REAL!
echo.
pause