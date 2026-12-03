@echo off
rem E0 evaluation launcher - ASCII only + CRLF.
rem Calls the env python directly; no conda activation or "yolo" needed.
setlocal

if "%CONDA_ROOT%"=="" set "CONDA_ROOT=E:\threesave\miniconda"
set "PY=%CONDA_ROOT%\envs\seadrone\python.exe"

if not exist "%PY%" (
    echo [ERROR] python.exe not found: %PY%
    pause
    exit /b 1
)

cd /d "%~dp0"

if not exist "runs\train\e0_seed0\weights\best.pt" (
    echo [ERROR] missing runs\train\e0_seed0\weights\best.pt
    echo Run train_e0.cmd first.
    pause
    exit /b 1
)

echo.
echo ============================================================
echo  E0 eval: whole image, imgsz=640, COCO metrics via pycocotools
echo  about 1-2 minutes. output: results\E0
echo ============================================================
echo.

"%PY%" "%~dp0scripts\evaluate.py" --weights runs\train\e0_seed0\weights\best.pt --out results\E0 --imgsz 640

echo.
echo ============================================================
echo  done. copy AP / AP50 / APs / APm / APl into results\experiments.csv
echo ============================================================
pause
endlocal
