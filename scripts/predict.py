"""整图推理（E0 基线 / 开箱清单第 10 条「用预训练权重跑一张图」）。

用法：
    # 用 COCO 预训练权重快速验证环境（不需要数据集）
    python scripts/predict.py --weights yolov8n.pt --source path/to/test.jpg

    # 用训练好的权重跑 E0
    python scripts/predict.py --weights runs/train/e0_seed0/weights/best.pt ^
        --source E:/seadrone-data/SeaDronesSee/images/val --imgsz 640 --project runs/predict --name e0

产出：runs/predict/<name>/ 下带框图；终端打印张数、平均耗时、结果目录。
耗时口径与规划书一致：单图时延为 ms/张，正式报告取「预热 10 张后 30 张的中位数」，
本脚本给出的是平均值，只用于快速判断管线是否正常。
"""

from __future__ import annotations

import argparse
import sys
import time
from pathlib import Path


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description="整图推理（ultralytics YOLO）")
    ap.add_argument("--weights", default="yolov8n.pt", help="权重路径，默认 COCO 预训练 yolov8n.pt")
    ap.add_argument("--source", required=True, help="图片、目录或 glob，如 path/to/img.jpg")
    ap.add_argument("--imgsz", type=int, default=640, help="推理输入尺寸（E-1 用 1280）")
    ap.add_argument("--conf", type=float, default=0.25)
    ap.add_argument("--iou", type=float, default=0.5, help="NMS IoU")
    ap.add_argument("--device", default=None, help="cuda:0 / cpu，默认自动")
    ap.add_argument("--project", default="runs/predict")
    ap.add_argument("--name", default="exp")
    args = ap.parse_args(argv)

    try:
        from ultralytics import YOLO
    except ImportError:
        print("[ERROR] 未安装 ultralytics：pip install -r requirements.txt", file=sys.stderr)
        return 2

    if not Path(args.weights).exists() and not args.weights.endswith(".pt"):
        print(f"[ERROR] 权重不存在: {args.weights}", file=sys.stderr)
        return 2

    model = YOLO(args.weights)

    t0 = time.perf_counter()
    results = model.predict(
        source=args.source,
        imgsz=args.imgsz,
        conf=args.conf,
        iou=args.iou,
        device=args.device,
        save=True,
        project=args.project,
        name=args.name,
        exist_ok=True,
        verbose=False,
    )
    elapsed = time.perf_counter() - t0

    n = len(results)
    boxes = sum(len(r.boxes) for r in results)
    avg_ms = elapsed / n * 1000 if n else 0.0

    print()
    print(f"权重      {args.weights}")
    print(f"张数      {n}")
    print(f"检出框    {boxes}")
    print(f"总耗时    {elapsed:.1f} s")
    print(f"平均      {avg_ms:.1f} ms/张")
    print(f"结果目录  {(Path(args.project) / args.name).resolve()}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
