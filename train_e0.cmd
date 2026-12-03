@echo off
rem E0 training launcher - ASCII only + CRLF on purpose.
rem cmd.exe reads .cmd with the OEM codepage, so non-ASCII text breaks parsing.
setlocal

if "%CONDA_ROOT%"=="" set "CONDA_ROOT=E:\threesave\miniconda"

if not exist "%CONDA_ROOT%\Scripts\activate.bat" (
    echo [ERROR] not found: %CONDA_ROOT%\Scripts\activate.bat
    echo Set CONDA_ROOT to your Miniconda install dir.
    pause
    exit /b 1
)

call "%CONDA_ROOT%\Scripts\activate.bat" "%CONDA_ROOT%"
call conda activate seadrone
cd /d "%~dp0"

echo.
echo ============================================================
echo  E0 training: 60 epochs / imgsz=640 / batch=8 / seed=0
echo  about 3 hours. do not close this window.
echo  output: %CD%\runs\train\e0_seed0
echo ============================================================
echo.

yolo detect train data=configs/data.yaml model=yolov8n.pt imgsz=640 epochs=60 batch=8 seed=0 optimizer=SGD lr0=0.01 patience=15 amp=True workers=2 project=%CD%\runs\train name=e0_seed0

echo.
echo ============================================================
echo  finished. next: eval_e0.cmd
echo ============================================================
pause
endlocal
