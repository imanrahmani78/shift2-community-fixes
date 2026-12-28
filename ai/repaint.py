# Replaces guesses with real pictures: repaint.py flags|sheet|badges|smooth <ai folder>
#   flags   the country flags, from the public domain flags in assets/flags (flagcdn.com)
#   sheet   the glossy sheet of small flags used by the menus
#   badges  track badges, using the large track logos that are in the game
import sys, os, csv, glob
import numpy as np
from PIL import Image, ImageDraw
what, A = sys.argv[1], sys.argv[2]; FLAGS = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "flags")
rows = list(csv.DictReader(open(f"{A}/index.csv", encoding="utf-8-sig")))
leaf = lambda r: r["name"].split("\\")[-1][:-4].lower()
load = lambda p: np.asarray(Image.open(p).convert("RGBA")).astype(np.float32)
def size(a, w, h, m=Image.LANCZOS):
    return np.dstack([np.asarray(Image.fromarray(a[..., k]).resize((w, h), m)) for k in range(a.shape[2])])
def save(i, a):
    t = f"{A}/up/{i}.png"; Image.fromarray(np.clip(a + .5, 0, 255).astype(np.uint8)).save(t + ".tmp", format="PNG"); os.replace(t + ".tmp", t)

# the file names do not always say which country is shown
SHOWN = {"ch": "cg", "et": "cm", "gs": "gr", "lt": "ls"}
REGION = ["gb", "us", "it", "jp", "se", "de", "fr", "es", "eu"]
def flag(c):
    im = Image.open(f"{FLAGS}/{c}.png").convert("RGBA"); b = Image.new("RGBA", im.size, "white"); b.alpha_composite(im); return np.asarray(b)[..., :3].astype(np.float32)
def old_flag(c):
    # designs from the time of the game that have changed since
    if c == "ly": im = Image.new("RGB", (640, 384), (0, 132, 61))
    elif c == "mr": f = flag("mr"); h = f.shape[0]; f[: int(h * .22)] = f[int(h * .25), 5]; f[int(h * .78):] = f[int(h * .25), 5]; return f
    elif c == "sy":
        im = Image.new("RGB", (1200, 800), "white"); d = ImageDraw.Draw(im); d.rectangle((0, 0, 1200, 266), fill=(206, 17, 38)); d.rectangle((0, 534, 1200, 800), fill=(0, 0, 0))
        for x in (400, 800): d.polygon([(x + (95 if k % 2 == 0 else 36.3) * np.sin(k * np.pi / 5), 408 - (95 if k % 2 == 0 else 36.3) * np.cos(k * np.pi / 5)) for k in range(10)], fill=(0, 122, 61))
    return np.asarray(im).astype(np.float32)
design = lambda c: old_flag(c) if c in ("ly", "mr", "sy") else flag(c)

def flags():
    n = 0; rep = []
    for r in rows:
        if "REGIONALFLAGS" not in r["pack"]: continue
        s = load(f"{A}/src/{r['id']}.png"); h, w = s.shape[:2]; k = int(r["id"].rsplit("_x", 1)[1]); c = leaf(r)
        c = REGION[int(c[-3:]) - 1] if c.startswith("regionflag") else c[5:]; c = SHOWN.get(c, c)
        f = size(design(c), w * k, h * k); al = size(s[..., 3:], w * k, h * k, Image.BICUBIC) if s[..., 3].min() < 255 else np.full((h * k, w * k, 1), 255., np.float32)
        save(r["id"], np.concatenate([f, al], 2)); rep.append((float(np.abs(size(f, w, h, Image.BOX) - s[..., :3]).mean()), leaf(r), c)); n += 1
    print(n, "flags; least alike:", *[f"{x[1]}={x[2]} {x[0]:.0f}" for x in sorted(rep)[::-1][:10]], sep="\n  ")

# the menu sheet from left to right; "-" keeps the picture (old or unofficial designs)
SHEET = """sn ad ae - ag ai al am ao aq ar as at au aw az ba bb bd be bf bg bh bi bj bm bn bo br bs bt bv bw by bz ca
cd cf cg ch ci ck cl cm cn co cr - cu cv cx cy cz de dj dk dm do dz ec ee eg ma er - et fi fj fk fm fo fr
ga gb gd ge fr gh gi gl gm gn - gq gr gs gt gu gw gy hk au hn hr ht hu id gb in io iq ir il it jm jo jp ke
kg kh ly km kn kp kr kw - kz la lb lc li lk lr ls lt lu lv mc ma mc md me mg mh mk ml - mn mo mp - mr ms
mt mu mv mw mx my mz na nc ne nf ng ni - no np nr nu nz om pa pe pf pg ph pk pl pm pn pr ps pt pw py qa -
ro - ru rw sa sb sc sd se sg sh si no sk sl sm so sr st sv sy sz tc td tf tg th tj tk tl tm tn to tr tt tv
tz ua ug us us uy uz va vc ve vg vi vn vu - ws ye yt - za zm zw""".split()

def sheet():
    r = [r for r in rows if leaf(r) == "regionflags000"][0]; s = load(f"{A}/src/{r['id']}.png"); K = int(r["id"].rsplit("_x", 1)[1])
    keep = f"{A}/ai_only/{r['id']}.png"; big = load(keep if os.path.exists(keep) else f"{A}/up/{r['id']}.png"); w, h = 26, 14
    P, F, use = [], [], []
    for n, c in enumerate(SHEET):
        x, y = n % 18 * 28, n // 18 * 16
        if c == "-": continue
        P.append(s[y:y + h, x:x + w, :3]); F.append(size(design(c), w, h, Image.BOX)); use.append((n, x, y, c))
    # the same shine lies over every flag: learn it as a gain and an offset for each pixel
    P, F = np.stack(P), np.stack(F); mP, mF = P.mean((0, 3)), F.mean((0, 3))
    g = ((P - mP[None, ..., None]) * (F - mF[None, ..., None])).sum((0, 3)) / ((F - mF[None, ..., None]) ** 2).sum((0, 3)); g = g.mean(1, keepdims=True) * np.ones((1, w)); o = (mP - g * mF).mean(1, keepdims=True) * np.ones((1, w))
    up = lambda m: np.asarray(Image.fromarray(m.astype(np.float32)).resize((w * K, h * K), Image.BICUBIC))[..., None]; err = []
    for (n, x, y, c), p, f in zip(use, P, F):
        big[y * K:(y + h) * K, x * K:(x + w) * K, :3] = np.clip(size(design(c), w * K, h * K) * up(g) + up(o), 0, 255); err.append((float(np.abs(f * g[..., None] + o[..., None] - p).mean()), n, c))
    save(r["id"], big); print(len(use), "of", len(SHEET), "redrawn; shine", np.round(g[:, 0], 2), np.round(o[:, 0]), "least alike:", [f"{n}={c} {e:.0f}" for e, n, c in sorted(err)[::-1][:14]])

def badges():
    from PIL import ImageFilter
    shard, shards = (int(sys.argv[3]), int(sys.argv[4])) if len(sys.argv) > 4 else (0, 1)
    logos = {leaf(r): f"{A}/up/{r['id']}.png" for r in rows if "GUITRACKLOGOS" in r["pack"]}; N, K, P = 60, 3, 128
    B = [(r, leaf(r).split("trackmaster_master_")[1]) for r in rows if "trackmaster_master_" in leaf(r)]
    ai = lambda i: f"{A}/ai_only/{i}.png" if os.path.exists(f"{A}/ai_only/{i}.png") else f"{A}/up/{i}.png"
    src = {r["id"]: load(f"{A}/src/{r['id']}.png") for r, _ in B}; up = {r["id"]: load(ai(r["id"])) for r, _ in B}; night = lambda t: t.endswith("_night"); back = {}
    for q in (0, 1):
        ids = [r["id"] for r, t in B if night(t) == q]; back[q] = [np.median([d[i][..., :3] for i in ids], 0).astype(np.float32) for d in (src, up)]
    ft = lambda m: np.fft.rfft2(m, (P, P)); done, left, score = 0, [], []
    for r, t in B[shard::shards]:
        name = t[:-6] if night(t) else t; c = next((logos[x] for x in (name, name.replace("_reverse", ""), name.replace("_rev", ""), name.replace("_short", "").replace("_reverse", "")) if x in logos), None)
        if c is None: left.append(t + " no logo"); continue
        L = load(c); L[..., :3] *= L[..., 3:] / 255; yy, xx = np.nonzero(L[..., 3] > 20); L = L[yy.min():yy.max() + 1, xx.min():xx.max() + 1]; H, W = L.shape[:2]
        G, GU = back[night(t)]; S = src[r["id"]][..., :3]; D = S - G; fD, fDG, fG, fGG = [[ft(m[..., k]) for k in range(3)] for m in (D, D * G, G, G * G)]; best = (1e18,)
        for w in range(26, 61, 2):
            for q in (.8, .9, 1, 1.12, 1.25, 1.4, 1.6, 1.8, 2.05):
                h = round(H * w / W * q)
                if h > 58 or h < 4: continue
                l = size(L, w, h); ak = l[..., 3] / 255; A1, A2 = np.conj(ft(ak)), np.conj(ft(ak * ak)); e = 0
                for k in range(3): e = e - 2 * fD[k] * np.conj(ft(l[..., k])) + 2 * fDG[k] * A1 - 2 * fG[k] * np.conj(ft(l[..., k] * ak)) + fGG[k] * A2
                e = np.fft.irfft2(e, (P, P))[:N - h + 1, :N - w + 1] + (l[..., :3] ** 2).sum(); y, x = np.unravel_index(e.argmin(), e.shape)
                if e[y, x] < best[0]: best = (float(e[y, x]), x, y, w, h)
        def place(x, y, w, h, z):
            q = size(L, max(1, round(w * z)), max(1, round(h * z))); fx, fy = q.shape[1] / (w * z), q.shape[0] / (h * z)
            return np.dstack([np.asarray(Image.fromarray(q[..., k]).transform((N * z, N * z), Image.AFFINE, (fx, 0, -x * z * fx, 0, fy, -y * z * fy), Image.BILINEAR)) for k in range(4)])
        def cost(v):
            l = place(*v, 1); a = l[..., 3:] / 255; return float(((l[..., :3] - G * a - D) ** 2).sum())
        v = [float(q) for q in best[1:]]; e = cost(v)
        for step in (1, .5, .25):
            moved = True
            while moved:
                moved = False
                for k in range(4):
                    for s in (-step, step):
                        u = list(v); u[k] += s; q = cost(u)
                        if q < e - 1: v, e, moved = u, q, True
        l = place(*v, 1); a = l[..., 3:] / 255; m = a[..., 0] > .1; p, d = (l[..., :3] - G * a)[m].ravel(), D[m].ravel(); like = float((p * d).sum() / np.sqrt((p * p).sum() * (d * d).sum() + 1)); score.append((like, t))
        if like < .8: left.append(f"{t} {like:.2f}"); save(r["id"], up[r["id"]]); continue
        l = np.clip(place(*v, K), 0, 255); a = l[..., 3:] / 255; blur = lambda n, b: np.asarray(Image.fromarray((a[..., 0] * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(n)).filter(ImageFilter.GaussianBlur(b))).astype(np.float32)[..., None] / 255
        o = up[r["id"]].copy(); wide = blur(9, 1.5); under = o[..., :3] * (1 - wide) + GU * wide; under *= 1 - .45 * blur(3, 2.5); o[..., :3] = l[..., :3] + under * (1 - a); save(r["id"], o); done += 1
    print(done, "badges use the real logo; kept as they were:", left); print("weakest accepted:", [f"{t} {q:.2f}" for q, t in sorted(score) if q >= .8][:12])

def smooth():
    # soft glows and thin lettering that both the model and the sharpening filter spoil
    for r in rows:
        if leaf(r) not in ("display_generic_light_sls", "display_nissan_r34", "mercedes-benz"): continue
        s = load(f"{A}/src/{r['id']}.png"); h, w = s.shape[:2]; k = int(r["id"].rsplit("_x", 1)[1]); s[..., :3] *= s[..., 3:] / 255
        o = np.clip(size(s, w * k, h * k, Image.BICUBIC), 0, 255); o[..., :3] = np.clip(o[..., :3] / np.maximum(o[..., 3:] / 255, 1 / 255), 0, 255); save(r["id"], o); print("smooth", leaf(r))

{"smooth": smooth, "flags": flags, "sheet": sheet, "badges": badges}[what]()