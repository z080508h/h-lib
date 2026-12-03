@echo off
rem yolo CLI shim - ASCII only + CRLF on purpose.
rem cmd.exe reads .cmd with the OEM codepage, so non-ASCII text breaks parsing.
rem Needed only when the conda env was moved to a new path: Scripts\yolo.exe
rem embeds the original python path and would fail. This shim calls the entry
rem point with the current interpreter, which is equivalent to "yolo".
rem Works only when the current directory is the repo root.
python "%~dp0scripts\yolo_cli.py" %*
