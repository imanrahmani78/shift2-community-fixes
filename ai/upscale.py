# Enlarges pictures with a Real-ESRGAN model: upscale.py <model.pth> <in folder> <out folder> <shard> <shards> <threads>
# Input files are named <id>_x<scale>.png. Colours are matched back to the original so the model only changes edges and detail.
import sys, os, glob, time
import numpy as np, torch
from PIL import Image, ImageFilter
from spandrel import ModelLoader

model_path, src, dst, shard, shards, threads = sys.argv[1], sys.argv[2], sys.argv[3], *map(int, sys.argv[4:7])
torch.set_num_threads(threads)
model = ModelLoader(device="cpu").load_from_file(model_path).eval()
S, PAD = model.scale, 16

def enlarge(rgb):
    h, w = rgb.shape[:2]
    x = np.pad(rgb, ((PAD, PAD), (PAD, PAD), (0, 0)), mode="edge" if min(h, w) <= PAD else "reflect")
    with torch.inference_mode():
        y = model(torch.from_numpy(x.copy()).permute(2, 0, 1)[None].float() / 255)
    y = y[0].permute(1, 2, 0).numpy() * 255
    return y[PAD * S:-PAD * S, PAD * S:-PAD * S]

def match(big, small):
    # add back the slow colour difference; blurring it keeps the original pixel steps out
    h, w, n = small.shape
    low = np.clip(big, 0, 255).reshape(h, S, w, S, n).mean((1, 3))
    out = np.empty_like(big)
    for k in range(n):
        d = np.pad(small[..., k].astype(np.float32) - low[..., k], 4, mode="edge")
        g = np.exp(-0.5 * (np.arange(-4, 5) / 1.5) ** 2); g /= g.sum()
        d = np.apply_along_axis(lambda v: np.convolve(v, g, "same"), 0, d)
        d = np.apply_along_axis(lambda v: np.convolve(v, g, "same"), 1, d)[4:-4, 4:-4]
        out[..., k] = big[..., k] + np.asarray(Image.fromarray(d.astype(np.float32)).resize((w * S, h * S), Image.BICUBIC))
    return np.clip(out, 0, 255)

def fill(rgb, al):
    # spread the visible colours into fully transparent areas, whose hidden colour can mislead the model
    c, seen = rgb.astype(np.float32), al[..., 0] > 8
    for _ in range(24):
        if seen.all(): break
        s = np.zeros_like(c); n = np.zeros(seen.shape, np.float32); p = np.pad(c * seen[..., None], ((1, 1), (1, 1), (0, 0))); q = np.pad(seen, 1)
        for dy in (0, 1, 2):
            for dx in (0, 1, 2):
                s += p[dy:dy + c.shape[0], dx:dx + c.shape[1]]; n += q[dy:dy + c.shape[0], dx:dx + c.shape[1]]
        new = ~seen & (n > 0); c[new] = s[new] / n[new][:, None]; seen = seen | new
    if not seen.all(): c[~seen] = c[seen].mean(0) if seen.any() else 0
    return np.clip(c + 0.5, 0, 255).astype(np.uint8)

def shift(big, rgb, al):
    # average colour difference from the original, visible parts only
    h, w = rgb.shape[:2]; a = al[..., 0] / 255.0
    low = np.clip(big, 0, 255).reshape(h, S, w, S, 3).mean((1, 3))
    return float((np.abs(low - rgb).mean(2) * a).sum() / max(a.sum(), 1))

files = sorted(glob.glob(os.path.join(src, "*.png")))[shard::shards]
t0 = time.time()
with open(os.path.join(dst, f"report{shard}.csv"), "a") as rep:
    for i, f in enumerate(files):
        name = os.path.basename(f); target = os.path.join(dst, name)
        if os.path.exists(target): continue
        scale = int(name[:-4].rsplit("_x", 1)[1])
        im = np.array(Image.open(f).convert("RGBA")); h, w = im.shape[:2]; rgb, al = im[..., :3], im[..., 3:]
        if min(h, w) <= 16: continue   # too small for the model; the built-in filter handles these
        out = match(enlarge(rgb), rgb)
        if al.min() == 0 and shift(out, rgb, al) > 8:
            base = fill(rgb, al); alt = match(enlarge(base), base)
            if shift(alt, rgb, al) < shift(out, rgb, al): out = alt
            if shift(out, rgb, al) > 8:   # thin lines: keep the original colours and let the model redraw only the shape
                out = np.asarray(Image.fromarray(base).resize((w * S, h * S), Image.BICUBIC)).astype(np.float32)
        if shift(out, rgb, al) > 10: continue   # the model changed it too much; the built-in filter handles it
        if al.min() == al.max(): oa = np.full((h * S, w * S, 1), float(al.min()), np.float32)
        else: oa = match(enlarge(np.repeat(al, 3, 2)).mean(2, keepdims=True), al)
        big = np.concatenate([out, oa], 2)
        if scale != S:
            big = np.dstack([np.asarray(Image.fromarray(big[..., k].astype(np.float32)).resize((w * scale, h * scale), Image.BOX if S % scale == 0 else Image.LANCZOS)) for k in range(4)])
        res = np.clip(big + 0.5, 0, 255).astype(np.uint8)
        low = res.reshape(h, scale, w, scale, 4).astype(np.float32).mean((1, 3)); a = al[..., 0] / 255.0
        crgb = float((np.abs(low[..., :3] - rgb).mean(2) * a).sum() / max(a.sum(), 1)); calp = float(np.abs(low[..., 3] - al[..., 0]).mean())
        tmp = target + ".tmp"; Image.fromarray(res).save(tmp, format="PNG", compress_level=1); os.replace(tmp, target)
        rep.write(f"{name},{w}x{h},{crgb:.2f},{calp:.2f}\n"); rep.flush()
        if i % 50 == 0: print(f"shard {shard}: {i + 1}/{len(files)} after {time.time() - t0:.0f}s", flush=True)
print(f"shard {shard} done, {len(files)} files, {time.time() - t0:.0f}s", flush=True)