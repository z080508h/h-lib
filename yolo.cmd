@echo off
rem 替代 yolo 命令：环境目录被复制到新路径后，Scripts\yolo.exe 会因写死的 python 路径而失效。
rem 本文件用当前环境的 python 调用 ultralytics 入口，与 yolo 完全等价。
rem 只在仓库根目录生效（cmd 优先执行当前目录的同名脚本）。
python "%~dp0scripts\yolo_cli.py" %*
