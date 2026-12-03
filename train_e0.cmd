@echo off
rem =====================================================================
rem  E0 正式训练（60 epoch）—— 双击我，或在已激活的终端里运行
rem  参数对应规划书 6.3：SGD / lr0=0.01 / patience=15 / amp / seed=0
rem  workers=2 与 batch=8 是本机实测能跑通的组合（4K 图 + 8 个 worker 会 OOM）
rem =====================================================================
setlocal

if "%CONDA_ROOT%"=="" set "CONDA_ROOT=E:\threesave\miniconda"

if not exist "%CONDA_ROOT%\Scripts\activate.bat" (
    echo [ERROR] 找不到 %CONDA_ROOT%\Scripts\activate.bat
    echo 请设置 CONDA_ROOT 指向你的 Miniconda 安装目录。
    pause
    exit /b 1
)

call "%CONDA_ROOT%\Scripts\activate.bat" "%CONDA_ROOT%"
call conda activate seadrone
cd /d "%~dp0"

echo.
echo  ============================================================
echo   开始 E0 正式训练：60 epoch / imgsz=640 / batch=8 / seed=0
echo   预计 3 小时左右，中途不要关闭窗口
echo   产物：%CD%\runs\train\e0_seed0
echo  ============================================================
echo.

yolo detect train data=configs/data.yaml model=yolov8n.pt imgsz=640 epochs=60 batch=8 seed=0 optimizer=SGD lr0=0.01 patience=15 amp=True workers=2 project=%CD%\runs\train name=e0_seed0

echo.
echo  ============================================================
echo   训练结束。下一步跑 eval_e0.cmd 出 APs / APm / APl
echo  ============================================================
pause
endlocal
