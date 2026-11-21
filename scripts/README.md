# scripts/ · 脚本清单

| 脚本 | 对应任务 | 用途 | 状态 |
|---|---|---|---|
| `download_data.py` | W1 / 第 9 步 | 数据集下载（断点续传 + hf-mirror 镜像）+ 目录核验 | 可用 |
| `factors.py` | W2-2 / W2-3 | 目标短边分桶 + 图像分辨率分布（H3 裁决依据） | 可用 |
| `predict.py` | 开箱清单 #10 / E0 | 整图推理，生成带框图 | 可用 |
| `sahi_infer.py` | 卡 6 / E1–E4 | SAHI 切片推理，导出 COCO 预测与四联图素材 | 可用 |
| `check_repo.py` | 8.4 纪律 | 提交前自检：50MB 上限、数据/权重禁入 | 可用 |
| `evaluate.py` | W5-3 | **统一评测脚本 v1**（yolo val 或 pycocotools 路径，待写） | TODO |
| `h3_rule.py` | W10-2 | 分辨率自适应规则（H3 成立时才写） | 条件性 |

## 常用命令

```bat
:: 数据集下载（中断就重跑同一条，自动续传）
pip install -U huggingface_hub
python scripts/download_data.py --dest E:\seadrone-data\SeaDronesSee

:: 只核验目录与文件数
python scripts/download_data.py --verify-only --dest E:\seadrone-data\SeaDronesSee

:: 数据集因子统计
python scripts/factors.py --images E:/seadrone-data/SeaDronesSee/images ^
    --labels E:/seadrone-data/SeaDronesSee/labels --out results/w2_factors.csv

:: 环境自检：用 COCO 预训练权重跑一张图
python scripts/predict.py --weights yolov8n.pt --source path\to\test.jpg

:: E0：整图 640
python scripts/predict.py --weights runs/train/e0_seed0/weights/best.pt ^
    --source E:/seadrone-data/SeaDronesSee/images/val --imgsz 640 --name e0

:: E2：切片 640 / overlap 0.2
python scripts/sahi_infer.py --weights runs/train/e0_seed0/weights/best.pt ^
    --source E:/seadrone-data/SeaDronesSee/images/val ^
    --slice 640 --overlap 0.2 --imgsz 640 --out results/E2

:: 提交前自检
python scripts/check_repo.py
```

## 约定

- **路径一律用英文绝对路径**，不要相对路径、不要中文、不要空格（`E:\seadrone-data\...` 这种）。
- 脚本的默认参数与 `configs/*.yaml` 保持一致；改参数先改配置，再改脚本注释。
- `sahi_infer.py` 关闭了 `perform_standard_pred`，只统计切片结果——否则整图预测会混进来，对比就不可比了。
- 所有实验的 AP 必须由**同一份**评测脚本在原图坐标下算出。脚本改动须写明原因并全量重跑。

## TODO（按计划表推进）

- `evaluate.py`：W5 完成。先验证 `yolo val` 是否直接输出 APs（W3 截图存证），有则直接用；
  没有则走「SAHI 导出 COCO + pycocotools」备选，并在脚本头部注释版本与 maxDets 设置。
