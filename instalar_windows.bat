@echo off
chcp 65001 >nul
echo ════════════════════════════════════════
echo   notas — Instalador
echo ════════════════════════════════════════
echo.

python --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Python no encontrado.
    echo Descargalo desde https://www.python.org/downloads/
    echo Marca "Add Python to PATH" al instalar.
    pause
    exit /b 1
)
echo [1/2] Python encontrado OK
echo.

echo [2/2] Instalando pynput...
pip install pynput
if errorlevel 1 (
    echo ERROR: No se pudo instalar pynput.
    pause
    exit /b 1
)

echo.
echo ════════════════════════════════════════
echo   Instalacion completada.
echo.
echo   Doble clic en quicknotepad.pyw  →  abrir
echo   Win + Alt                       →  mostrar / ocultar
echo   Escape                          →  ocultar
echo.
echo   Para arrancar con Windows:
echo   Abre el programa y pulsa "inicio"
echo   en la esquina superior derecha.
echo ════════════════════════════════════════
pause
