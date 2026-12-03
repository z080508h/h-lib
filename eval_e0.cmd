@echo off
rem =====================================================================
rem  E0 评测：整图 imgsz=640 -> APs / APm / APl + 每类 AP
rem  前提：train_e0.cmd 已跑完，存在 runs\train\e0_seed0\weights\best.pt
rem =====================================================================
setlocal

if "%CONDA_ROOT%"=="" set "CONDA_ROOT=E:\threesave\miniconda"

if not exist "%CONDA_ROOT%\Scripts\activate.bat" (
    echo [ERROR] 找不到 %CONDA_ROOT%\Scripts\activate.bat
    pause
    exit /b 1
)

call "%CONDA_ROOT%\Scripts\activate.bat" "%CONDA_ROOT%"
call conda activate seadrone
cd /d "%~dp0"

if not exist "runs\train\e0_seed0\weights\best.pt" (
    echo [ERROR] 没找到 runs\train\e0_seed0\weights\best.pt
    echo 先运行 train_e0.cmd
    pause
    exit /b 1
)

echo.
echo  ============================================================
echo   E0 评测：整图 640，COCO 口径（pycocotools）
echo   约 1-2 分钟，产出 results\E0\metrics.csv
echo  ============================================================
echo.

python scripts\evaluate.py --weights runs\train\e0_seed0\weights\best.pt --out results\E0 --imgsz 640

echo.
echo  ============================================================
echo   完成。把 results\E0\metrics.csv 里的 AP / AP50 / APs / APm / APl
echo   抄进 results\experiments.csv 的第一行，并写一句结论。
echo  ============================================================
pause
endlocal
