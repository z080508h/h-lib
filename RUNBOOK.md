# RUNBOOK · 从零到能跑（W1 交接物）

给**没参与过搭建**的人看的一页纸。每步都有「通过标准」，全部通过才算环境可用。

## 0. 装 Miniconda

- 下载 <https://docs.conda.io/en/latest/miniconda.html> → **Miniconda3 Windows 64-bit**
- 一路默认，装完**关掉所有 cmd 窗口重开**

**通过标准**：在新窗口里执行下面任一能出结果

```bat
call "%USERPROFILE%\miniconda3\Scripts\activate.bat" "%USERPROFILE%\miniconda3"
conda --version
```

或开始菜单用 `Anaconda Prompt (miniconda3)`，直接 `conda --version`。

## 1. 建环境

```bat
conda create -n seadrone python=3.11 -y
conda activate seadrone
```

**通过标准**：`conda env list` 里有 `seadrone`；提示符变成 `(seadrone)`

**常见失败**：`CondaToSNonInteractiveError` → 按提示执行三条 `conda tos accept --override-channels --channel https://repo.anaconda.com/pkgs/main`（r 与 msys2 各一条），再重试。

## 2. 装 CUDA 版 PyTorch

```bat
pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu128
```

**通过标准**：

```bat
python -c "import torch;print(torch.__version__, torch.cuda.is_available(), torch.version.cuda)"
```

输出 `2.11.0+cu128 True 12.8`。

**常见失败**：`False` 且版本不带 `+cu128` → 装成 CPU 版，卸了重装；RTX 50 系必须是 cu128 及以上。

## 3. 装其余依赖

```bat
pip install -r requirements.txt
```

**通过标准**：`yolo version` 有输出、`python -c "import sahi;print(sahi.__version__)"` 有输出、`python -c "import pycocotools"` 不报错。

## 4. 拿代码

```bat
git clone https://github.com/z080508h/h-lib.git
cd h-lib
```

**通过标准**：`README.md`、`configs/`、`scripts/` 都在；`git log --oneline` 有提交。

## 5. 下数据

```bat
python scripts/download_data.py
```

默认下到 `E:\seadrone-data\SeaDronesSee`，约 6.9 GB，**断了重跑同一条命令即可续传**。

**通过标准**：

```bat
python scripts/download_data.py --verify-only
```

应看到 `图片 10477 / txt 标签 10477 / 图像-标注 1.00 : 1`。

**常见失败**：`429 Rate limited` → 换镜像或降低 `--workers`；`ImportError: huggingface_hub` → `pip install -r requirements.txt` 没跑。

## 6. 跑一张图（链路自检）

```bat
python scripts/predict.py --weights yolov8n.pt --source <任意一张图>
```

**通过标准**：`runs/predict/exp/` 下生成带框图，框的位置肉眼正确。

## 7. 冒烟训练（1–2 epoch）

```bat
yolo detect train data=configs/data.yaml model=yolov8n.pt imgsz=640 epochs=2 batch=8 seed=0 optimizer=SGD lr0=0.01 amp=True workers=2 project=<绝对路径>\runs\train name=smoke
```

**通过标准**：两个 epoch 跑完、损失下降、`weights/best.pt` 生成。

**常见失败**：`cv2.error ... Insufficient memory` → Windows + 4K 图的经典坑，把 `workers` 降到 2、`batch` 降到 8（本机实测就是这样跑通的）。

## 8. 评测（APs 从哪来）

```bat
python scripts/evaluate.py --weights runs/train/smoke/weights/best.pt --out results/E0 --imgsz 640
```

**通过标准**：输出 AP / AP50 / **APs** / APm / APl 与每类 AP。

**注意**：`yolo val` **不给** APs（只有 P/R/mAP50/mAP50-95），必须走本脚本的 pycocotools 路径。

---

## 一句话总结

`conda activate seadrone` → `python scripts/download_data.py --verify-only` → `python scripts/predict.py`，
这三条都能过，说明环境、数据、推理链全部就绪。
