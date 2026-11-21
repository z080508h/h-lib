@echo off
rem =====================================================================
rem  双击我 = 进入 seadrone 环境（不依赖 conda 命令是否在 PATH 里）
rem
rem  用法：
rem    1. Miniconda 放在下面 CONDA_ROOT 指的路径（默认 E:\miniconda）
rem    2. 双击本文件
rem    3. 窗口里出现 (seadrone) 前缀就能用了
rem
rem  如果 Miniconda 不在 E:\miniconda，改下面这一行即可。
rem =====================================================================
setlocal

set "CONDA_ROOT=E:\miniconda"
set "PROJECT_ROOT=E:\seadrone"

if not exist "%CONDA_ROOT%\Scripts\activate.bat" (
    echo [ERROR] 找不到 %CONDA_ROOT%\Scripts\activate.bat
    echo 请把 Miniconda 放到该路径，或修改本文件里的 CONDA_ROOT。
    pause
    exit /b 1
)

if not exist "%PROJECT_ROOT%\configs\data.yaml" (
    echo [ERROR] 找不到 %PROJECT_ROOT%\configs\data.yaml
    echo 请把仓库放到该路径，或修改本文件里的 PROJECT_ROOT。
    pause
    exit /b 1
)

title seadrone env - %PROJECT_ROOT%
call "%CONDA_ROOT%\Scripts\activate.bat" "%CONDA_ROOT%"
call conda activate seadrone
cd /d "%PROJECT_ROOT%"

echo.
echo   环境已激活：应看到 (seadrone) 前缀
echo   验证：python -V      应输出 Python 3.11.x
echo         yolo version    应输出 8.4.x
echo.
cmd /k
endlocal
