# Enlarges car, driver and track surfaces 2x: upscale3d.py <model.pth> <list.csv> <in folder> <out folder> <shard> <shards> <threads>
# list.csv has "file,method". Methods, chosen by a test that shrinks real textures and enlarges them again:
#   ai = Real-ESRGAN, blend = half Real-ESRGAN and half sharpened original (keeps the grain), filter = sharpened original only,
#   soft = half of blend and half plain enlargement (grass, tarmac, gravel: anything sharper looks harsh and shimmers)
import sys, os, csv, time
import numpy as np, torch
from PIL import Image, ImageFilter
from spandrel import ModelLoader
model_path, lst, src, dst, shard, shards, threads = *sys.argv[1:5], *map(int, sys.argv[5:8])
torch.set_num_threads(threads); dev = "cuda" if torch.cuda.is_available() else "cpu"; model = ModelLoader(device=dev).load_from_file(model_path).eval(); P = 12
def ai(x):
    h, w = x.shape[:2]; y = np.pad(x, ((P, P), (P, P), (0, 0)), mode="wrap")   # surfaces repeat, so their edges must fit together
    with torch.inference_mode(): y = (model(torch.from_numpy(y).to(dev).permute(2, 0, 1)[None].float() / 255)[0].permute(1, 2, 0) * 255).cpu().numpy()
    y = y[P * 4:-P * 4, P * 4:-P * 4].reshape(h * 2, 2, w * 2, 2, 3).mean((1, 3)); d = x - y.reshape(h, 2, w, 2, 3).mean((1, 3))
    return y + np.dstack([np.asarray(Image.fromarray(d[..., k].astype(np.float32)).resize((w * 2, h * 2), Image.BICUBIC)) for k in range(3)])
def plain(x):
    h, w = x.shape[:2]; y = np.pad(x, ((4, 4), (4, 4), (0, 0)), mode="wrap"); return np.asarray(Image.fromarray(y).resize((w * 2 + 16, h * 2 + 16), Image.BICUBIC)).astype(np.float32)[8:-8, 8:-8]
def sharp(x):
    h, w = x.shape[:2]; y = np.pad(x, ((4, 4), (4, 4), (0, 0)), mode="wrap"); b = Image.fromarray(y).resize((w * 2 + 16, h * 2 + 16), Image.BICUBIC); g = np.asarray(b.filter(ImageFilter.GaussianBlur(1.2))).astype(np.float32); b = np.asarray(b).astype(np.float32)
    return (b + 1.2 * (b - g))[8:-8, 8:-8]
rows = list(csv.DictReader(open(lst, encoding="utf-8-sig")))[shard::shards]; t0 = time.time(); n = 0
with open(f"{dst}/report{shard}.csv", "a") as rep:
    for r in rows:
        t = f"{dst}/{r['file']}"
        if os.path.exists(t): continue
        im = np.asarray(Image.open(f"{src}/{r['file']}").convert("RGBA")); h, w = im.shape[:2]; rgb = im[..., :3].copy(); a = im[..., 3]
        o = ai(rgb) if r["method"] == "ai" else sharp(rgb) if r["method"] == "filter" else .5 * ai(rgb) + .5 * sharp(rgb); o = .5 * o + .5 * plain(rgb) if r["method"] == "soft" else o; o = np.clip(o, 0, 255)
        al = np.full((h * 2, w * 2), 255, np.float32) if a.min() == 255 else np.clip(np.asarray(Image.fromarray(a.astype(np.float32)).resize((w * 2, h * 2), Image.BICUBIC)), 0, 255)
        res = (np.dstack([o, al]) + .5).clip(0, 255).astype(np.uint8); e = float(np.abs(res[..., :3].reshape(h, 2, w, 2, 3).astype(np.float32).mean((1, 3)) - rgb).mean())
        Image.fromarray(res).save(t + ".tmp", format="PNG", compress_level=1); os.replace(t + ".tmp", t); rep.write(f"{r['file']},{w}x{h},{e:.2f}\n"); n += 1
        if n % 100 == 0: rep.flush()
print(f"shard {shard}: {n} done in {time.time() - t0:.0f}s on {dev}")