@echo off
chcp 65001 >nul
echo ════════════════════════════════════════
echo   Quick Notepad — Instalador Windows
echo ════════════════════════════════════════
echo.

:: Comprobar Python
python --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Python no encontrado.
    echo Descargalo desde https://www.python.org/downloads/
    echo Marca "Add Python to PATH" al instalar.
    pause
    exit /b 1
)

echo [1/3] Python encontrado OK
echo.

:: Instalar pynput
echo [2/3] Instalando pynput...
pip install pynput
if errorlevel 1 (
    echo ERROR: No se pudo instalar pynput.
    pause
    exit /b 1
)
echo.

:: Copiar a inicio automatico (opcional)
echo [3/3] Quieres que Quick Notepad arranque con Windows? (S/N)
set /p resp="> "
if /i "%resp%"=="S" (
    set STARTUP=%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup
    copy "%~dp0quicknotepad.pyw" "%STARTUP%\quicknotepad.pyw" >nul
    echo Añadido al inicio automatico: %STARTUP%
) else (
    echo Omitido.
)

echo.
echo ════════════════════════════════════════
echo   Instalacion completada.
echo.
echo   Para usar: doble clic en quicknotepad.pyw
echo   Atajo:     Alt + Espacio (mostrar/ocultar)
echo   Escape:    oculta la ventana
echo ════════════════════════════════════════
pause
