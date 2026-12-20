import sys, os
# Bezszwowe tekstury detalu 128x128 (modulacja koloru klocka, średnia ~0.5).
import numpy as np
from PIL import Image
N = int(os.environ.get('TEX_N', '512'))
K = N / 128.0
rng = np.random.default_rng(7)
yy, xx = np.mgrid[0:N, 0:N].astype(np.float32)

def pnoise(freq, seed, aniso=(1.0, 1.0)):
    """Okresowy szum: filtr dolnoprzepustowy białego szumu w dziedzinie FFT."""
    r = np.random.default_rng(seed)
    w = r.standard_normal((N, N))
    fy = np.fft.fftfreq(N)[:, None] * N * aniso[1]
    fx = np.fft.fftfreq(N)[None, :] * N * aniso[0]
    f = np.sqrt(fx**2 + fy**2)
    filt = np.exp(-(f / freq) ** 2)
    out = np.real(np.fft.ifft2(np.fft.fft2(w) * filt))
    out -= out.min(); out /= out.max()
    return out.astype(np.float32)

def fbm(seed, base=4, octs=4, aniso=(1, 1)):
    octs = octs + int(np.log2(K)); s = np.zeros((N, N), np.float32); a = 1.0; t = 0
    for o in range(octs):
        s += pnoise(base * 2**o, seed + o, aniso) * a; t += a; a *= 0.5
    return s / t

def wrapdist(px, py):
    dx = np.abs(xx - px); dx = np.minimum(dx, N - dx)
    dy = np.abs(yy - py); dy = np.minimum(dy, N - dy)
    return dx, dy

def voronoi(n, seed):
    r = np.random.default_rng(seed)
    pts = r.uniform(0, N, (n, 2))
    d = np.full((N, N, n), 1e9, np.float32)
    for i, (px, py) in enumerate(pts):
        dx, dy = wrapdist(px, py)
        d[:, :, i] = np.sqrt(dx * dx + dy * dy)
    d.sort(axis=2)
    return d[:, :, 0], d[:, :, 1], np.argmin(np.stack([wrapdist(*p)[0]**2 + wrapdist(*p)[1]**2 for p in pts], 2), 2)

def norm(a, mean=0.5, spread=0.5):
    a = a - a.mean()
    m = np.abs(a).max() + 1e-6
    return np.clip(mean + a / m * spread, 0, 1)

def save(name, rgb):
    rgb = np.clip(rgb, 0, 1)
    # wyrównanie średniej każdego kanału do 0.5 (kolor klocka zostaje ten sam)
    for c in range(3):
        rgb[:, :, c] *= 0.5 / max(rgb[:, :, c].mean(), 1e-3)
    Image.fromarray((np.clip(rgb, 0, 1) * 255).astype(np.uint8)).save(os.path.join(OUT, name + ".png"))

def gray(a, tint=(1, 1, 1)):
    return np.stack([a * tint[0], a * tint[1], a * tint[2]], 2)

OUT = sys.argv[1]
os.makedirs(OUT, exist_ok=True)

# 0 trawa: plamy + źdźbła (zwężające się kreski, jaśniejsze i ciemniejsze), lekko żółtawe kępki
from PIL import ImageDraw, ImageFilter
g = fbm(1, 3, 3) * 0.5 + 0.5
img = gray(norm(g, 0.5, 0.08))
yel = fbm(11, 2, 2)
img[:, :, 0] += (yel - 0.5) * 0.10; img[:, :, 2] -= (yel - 0.5) * 0.06
lay_l = Image.new("L", (N, N), 0); lay_d = Image.new("L", (N, N), 0)
dl = ImageDraw.Draw(lay_l); dd = ImageDraw.Draw(lay_d)
for i in range(int(1100 * K)):
    x0, y0 = rng.uniform(0, N, 2); L = rng.uniform(4, 8) * K; ang = rng.uniform(0, np.pi * 2)
    light = rng.uniform() < 0.55
    d = dl if light else dd
    val = int(rng.uniform(90, 200))
    for ox in (-N, 0, N):
        for oy in (-N, 0, N):
            pts = []
            for t, w in ((0.0, 1.6), (0.5, 1.1), (1.0, 0.4)):
                pts.append((x0 + ox + np.cos(ang) * L * t, y0 + oy + np.sin(ang) * L * t, w))
            for a, b in zip(pts, pts[1:]):
                d.line([a[:2], b[:2]], fill=val, width=max(1, int(a[2] * K * 0.6)))
lay_l = np.asarray(lay_l.filter(ImageFilter.GaussianBlur(0.5 * K / 2)), np.float32) / 255
lay_d = np.asarray(lay_d.filter(ImageFilter.GaussianBlur(0.5 * K / 2)), np.float32) / 255
img += (lay_l * 0.12)[:, :, None] * np.array([1.05, 1.0, 0.85])
img -= (lay_d * 0.08)[:, :, None]
save("grass", img)

# 1 ziemia: grudki i kamyczki
d = fbm(2, 6, 3)
img = gray(norm(d, 0.5, 0.22))
for i in range(160):
    px, py = rng.uniform(0, N, 2); r = rng.uniform(1.2, 3.2) * K
    dx, dy = wrapdist(px, py); m = (dx * dx + dy * dy) < r * r
    img[m] += rng.uniform(-0.25, 0.2)
save("dirt", img)

# 2 kamień: komórki z pęknięciami, plamy
f1, f2, cell = voronoi(14, 3)
edge = np.clip((f2 - f1) / (3.0 * K), 0, 1)
crack = 1.0 - (1.0 - edge) ** 6
cellshade = (np.random.default_rng(5).uniform(-0.12, 0.12, 14))[cell]
img = gray(norm(fbm(4, 5, 4), 0.5, 0.18) + cellshade)
img *= (0.55 + 0.45 * crack)[:, :, None]
img += (np.clip(1 - (f1 / (18 * K)), 0, 1) * 0.06)[:, :, None]
save("stone", img)

# 3 piasek: drobne ziarno + łagodne zmarszczki
grain = np.random.default_rng(6).uniform(-1, 1, (N, N)).astype(np.float32)
rip = np.sin((yy / N * 4 + fbm(7, 2, 2) * 0.8) * np.pi * 2) * 0.5 + 0.5
img = gray(0.5 + grain * 0.07 + (rip - 0.5) * 0.14 + (fbm(8, 4, 2) - 0.5) * 0.12)
save("sand", img)

# 4 drewno: słoje wzdłuż X, dwie deski na klocek, szczeliny między nimi
gr = fbm(9, 6, 4, aniso=(0.12, 1.0))
rings = np.sin((gr * 10 + yy / N * 6) * np.pi * 2) * 0.5 + 0.5
img = gray(0.5 + (gr - 0.5) * 0.35 + (rings - 0.5) * 0.12, (1.0, 0.97, 0.92))
h2 = N / 2
seam = (np.minimum(yy % h2, h2 - (yy % h2)) < 1.2 * K)
img[seam] *= 0.55
knots = 0
for i in range(3):
    px, py = rng.uniform(0, N, 2); dx, dy = wrapdist(px, py)
    k = np.sqrt((dx / (2.5 * K)) ** 2 + (dy / (1.4 * K)) ** 2)
    img *= (1 - 0.35 * np.exp(-k * k / 4))[:, :, None]
save("wood", img)

# 5 liście: wiele małych listków z cieniem
img = gray(norm(fbm(12, 4, 2), 0.42, 0.1))
for i in range(700):
    px, py = rng.uniform(0, N, 2); ang = rng.uniform(0, np.pi)
    a, b = rng.uniform(3, 5.5) * K, rng.uniform(1.6, 2.6) * K
    dx = (xx - px + N / 2) % N - N / 2; dy = (yy - py + N / 2) % N - N / 2
    u = dx * np.cos(ang) + dy * np.sin(ang); v = -dx * np.sin(ang) + dy * np.cos(ang)
    m = (u / a) ** 2 + (v / b) ** 2 < 1
    lit = rng.uniform(0.5, 0.85)
    img[m] = (lit + (v[m] / b) * 0.08)[:, None] * np.array([1.0, 1.04, 0.95])
save("leaves", img)

# 6 śnieg / lód: bardzo miękki szum + drobne iskierki
img = gray(0.5 + (fbm(13, 3, 3) - 0.5) * 0.12)
sp = np.random.default_rng(14).uniform(0, 1, (N, N)) > 1 - 0.008 / K
img[sp] += 0.25
save("snow", img)

# 7 cegła: 4 rzędy na klocek, przesunięte, fugi
img = np.zeros((N, N, 3), np.float32)
q = N / 4
row = (yy // q).astype(int)
bx = (xx + (row % 2) * q) % N
tone = np.random.default_rng(15).uniform(-0.12, 0.12, 64)[(row * 2 + (bx // (2 * q)).astype(int)) % 64]
mort = (np.minimum(yy % q, q - yy % q) < 2.2 * K) | (np.minimum(bx % (2 * q), 2 * q - bx % (2 * q)) < 2.2 * K)
base = 0.5 + tone + (fbm(16, 8, 3) - 0.5) * 0.2
img = gray(base)
img[mort] = np.array([0.80, 0.78, 0.74])
save("brick", img)
print("ok")
