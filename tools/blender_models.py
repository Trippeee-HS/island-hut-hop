# Modele do Island Hut Hop, budowane skryptem w Blenderze (bpy).
# Styl: niskopoligonowy, płaskie cieniowanie, kolory w wierzchołkach z wypalonym
# cieniowaniem otoczenia (AO) liczonym promieniami w Blenderze (BVHTree).
# Uruchomienie: python3 blender_models.py <katalog_wyjściowy>
# Układ współrzędnych w funkcjach pomocniczych jak w Godocie: X w prawo, Y w górę, Z do przodu.
import bpy, bmesh, math, random, sys, os
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree

OUT = sys.argv[-1]
os.makedirs(OUT, exist_ok=True)


def g(x, y, z):
    """Godot (x, y, z) -> Blender (x, -z, y)."""
    return Vector((x, -z, y))


def srgb_to_lin(c):
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


class Model:
    def __init__(self, seed=1):
        self.bm = bmesh.new()
        self.col = self.bm.faces.layers.float_color.new("fc")
        self.rng = random.Random(seed)
        self.sheet = set()   # cienkie płaty (żagiel, liście palmy): kolejność wierzchołków ustawiona ręcznie

    def _tag(self, faces, color, alpha=1.0):
        for f in faces:
            f[self.col] = (color[0], color[1], color[2], alpha)

    def _jit(self, c, amt=0.05):
        r = self.rng.uniform(-amt, amt)
        return (min(1, max(0, c[0] + r)), min(1, max(0, c[1] + r)), min(1, max(0, c[2] + r)))

    def prism(self, base, top, r0, r1, segs, color, alpha=1.0, twist=0.0, jitter=0.0, cap=True):
        """Ścięty graniastosłup między punktami base i top (współrzędne Godota)."""
        b, t = g(*base), g(*top)
        axis = (t - b)
        up = axis.normalized()
        side = up.orthogonal().normalized()
        side2 = up.cross(side)
        ring0, ring1 = [], []
        for i in range(segs):
            a = 2 * math.pi * i / segs
            a1 = a + twist
            j0 = 1 + self.rng.uniform(-jitter, jitter)
            j1 = 1 + self.rng.uniform(-jitter, jitter)
            ring0.append(self.bm.verts.new(b + (side * math.cos(a) + side2 * math.sin(a)) * r0 * j0))
            ring1.append(self.bm.verts.new(t + (side * math.cos(a1) + side2 * math.sin(a1)) * r1 * j1))
        faces = []
        for i in range(segs):
            j = (i + 1) % segs
            faces.append(self.bm.faces.new((ring0[i], ring0[j], ring1[j], ring1[i])))
        if cap:
            faces.append(self.bm.faces.new(list(reversed(ring0))))
            if r1 > 0.001:
                faces.append(self.bm.faces.new(ring1))
        self._tag(faces, color, alpha)
        return faces

    def cone(self, base, height, r, segs, color, alpha=1.0, jitter=0.0, tilt=(0, 0)):
        b = g(*base)
        tip = b + Vector((tilt[0], -tilt[1], height))
        ring = []
        for i in range(segs):
            a = 2 * math.pi * i / segs + self.rng.uniform(-0.1, 0.1)
            rr = r * (1 + self.rng.uniform(-jitter, jitter))
            ring.append(self.bm.verts.new(b + Vector((math.cos(a) * rr, math.sin(a) * rr, self.rng.uniform(-0.06, 0.06)))))
        tv = self.bm.verts.new(tip)
        faces = [self.bm.faces.new((ring[i], ring[(i + 1) % segs], tv)) for i in range(segs)]
        faces.append(self.bm.faces.new(list(reversed(ring))))
        self._tag(faces, color, alpha)
        return faces

    def blob(self, center, radii, color, alpha=1.0, subdiv=1, jitter=0.12, flat_bottom=None, colors=None):
        """Kanciasta bryła (ikosfera z losowym przesunięciem wierzchołków)."""
        tmp = bmesh.new()
        bmesh.ops.create_icosphere(tmp, subdivisions=subdiv, radius=1.0)
        c = g(*center)
        rx, ry, rz = radii
        for v in tmp.verts:
            d = v.co.copy()
            d *= 1 + self.rng.uniform(-jitter, jitter)
            # Godot: rx dla X, ry dla Y (wysokość), rz dla Z
            v.co = Vector((d.x * rx, d.y * rz, d.z * ry)) + c
            if flat_bottom is not None and v.co.z < flat_bottom:
                v.co.z = flat_bottom
        vmap = {}
        for v in tmp.verts:
            vmap[v] = self.bm.verts.new(v.co)
        faces = []
        for f in tmp.faces:
            try:
                faces.append(self.bm.faces.new([vmap[v] for v in f.verts]))
            except ValueError:
                pass
        tmp.free()
        for f in faces:
            cc = colors[self.rng.randrange(len(colors))] if colors else color
            f[self.col] = (*self._jit(cc, 0.03), alpha)
        return faces

    def strip(self, pts, widths, color, alpha=1.0, normal_up=True):
        """Pasek (liść palmy): lista punktów osi i szerokości, dwustronny przez podwójne ściany."""
        faces = []
        prev = None
        for i, p in enumerate(pts):
            P = g(*p)
            if i < len(pts) - 1:
                d = (g(*pts[i + 1]) - P).normalized()
            else:
                d = (P - g(*pts[i - 1])).normalized()
            side = d.cross(Vector((0, 0, 1))).normalized() * widths[i] * 0.5
            off = Vector((0, 0, 0.025))
            cur = (self.bm.verts.new(P - side), self.bm.verts.new(P + side),
                   self.bm.verts.new(P - side - off), self.bm.verts.new(P + side - off))
            if prev:
                faces.append(self.bm.faces.new((prev[0], prev[1], cur[1], cur[0])))
                faces.append(self.bm.faces.new((cur[2], cur[3], prev[3], prev[2])))
            prev = cur
        self.sheet.update(faces)
        self._tag(faces, color, alpha)
        return faces

    def box(self, center, size, color, alpha=1.0, rot_y=0.0):
        tmp = bmesh.new()
        bmesh.ops.create_cube(tmp, size=1.0)
        c = g(*center)
        m = Matrix.Rotation(rot_y, 3, 'Z')
        vmap = {}
        for v in tmp.verts:
            p = Vector((v.co.x * size[0], v.co.y * size[2], v.co.z * size[1]))
            vmap[v] = self.bm.verts.new(m @ p + c)
        faces = [self.bm.faces.new([vmap[v] for v in f.verts]) for f in tmp.faces]
        tmp.free()
        self._tag(faces, color, alpha)
        return faces

    def finish(self, name, ao_dist=1.6, ao_strength=0.55, ground=True, rays=48):
        bm = self.bm
        bm.normal_update()
        bmesh.ops.recalc_face_normals(bm, faces=[f for f in bm.faces if f not in self.sheet])
        me = bpy.data.meshes.new(name)
        bm.to_mesh(me)
        # AO: promienie z każdego narożnika ściany w półsferę wokół normalnej
        verts = [v.co.copy() for v in bm.verts]
        polys = [[v.index for v in f.verts] for f in bm.faces]
        if ground:
            n0 = len(verts)
            verts += [Vector((-50, -50, 0)), Vector((50, -50, 0)), Vector((50, 50, 0)), Vector((-50, 50, 0))]
            polys.append([n0, n0 + 1, n0 + 2, n0 + 3])
        tree = BVHTree.FromPolygons(verts, polys)
        rng = random.Random(7)
        dirs = []
        for i in range(rays):
            # równomiernie na sferze (spirala Fibonacciego)
            z = 1 - (i + 0.5) / rays * 2
            r = math.sqrt(max(0, 1 - z * z))
            a = i * 2.39996
            dirs.append(Vector((math.cos(a) * r, math.sin(a) * r, z)))
        attr = me.color_attributes.new("Col", 'FLOAT_COLOR', 'CORNER')
        bm.faces.ensure_lookup_table()
        for poly in me.polygons:
            f = bm.faces[poly.index]
            fc = f[self.col]
            n = poly.normal
            for li in poly.loop_indices:
                vco = me.vertices[me.loops[li].vertex_index].co
                # punkt startu lekko w stronę środka ściany i nad nią
                start = vco + (poly.center - vco) * 0.15 + n * 0.01
                hit, tot = 0.0, 0.0
                for d in dirs:
                    cosw = d.dot(n)
                    if cosw <= 0:
                        continue
                    tot += cosw
                    loc, _, _, dist = tree.ray_cast(start, d, ao_dist)
                    if loc is not None:
                        hit += cosw * (1 - dist / ao_dist) ** 0.5
                occ = hit / tot if tot > 0 else 0
                k = 1 - ao_strength * occ
                attr.data[li].color = (srgb_to_lin(fc[0]) * k, srgb_to_lin(fc[1]) * k, srgb_to_lin(fc[2]) * k, fc[3])
        me.color_attributes.active_color = attr
        for p in me.polygons:
            p.use_smooth = False
        bm.free()
        obj = bpy.data.objects.new(name, me)
        bpy.context.scene.collection.objects.link(obj)
        for o in bpy.context.scene.objects:
            o.select_set(False)
        obj.select_set(True)
        bpy.context.view_layer.objects.active = obj
        path = os.path.join(OUT, name + ".glb")
        bpy.ops.export_scene.gltf(filepath=path, use_selection=True, export_format='GLB',
                                  export_vertex_color='ACTIVE', export_all_vertex_colors=False,
                                  export_materials='NONE', export_yup=True, export_apply=True)
        tris = sum(len(p.vertices) - 2 for p in me.polygons)
        print("model", name, "tris", tris)
        bpy.data.objects.remove(obj)


bpy.ops.wm.read_factory_settings(use_empty=True)

BARK = (0.50, 0.33, 0.19)
BARK2 = (0.42, 0.27, 0.15)
LEAF = [(0.28, 0.60, 0.25), (0.33, 0.68, 0.28), (0.24, 0.54, 0.22)]
LA = 0.93   # liście prawie nieprzezroczyste


def trunk(m, h, r0, r1, lean=(0.0, 0.0), segs=6, color=BARK):
    # pień z dwóch odcinków, lekko pochylony, z korzeniami
    mid = (lean[0] * 0.5, h * 0.5, lean[1] * 0.5)
    m.prism((0, 0, 0), mid, r0, (r0 + r1) * 0.5, segs, color, jitter=0.08)
    m.prism(mid, (lean[0], h, lean[1]), (r0 + r1) * 0.5, r1, segs, BARK2 if color == BARK else color, jitter=0.08)
    for k in range(3):
        a = k * 2.1 + m.rng.uniform(0, 0.6)
        m.prism((0, 0.05, 0), (math.cos(a) * r0 * 1.9, -0.02, math.sin(a) * r0 * 1.9), r0 * 0.45, 0.04, 4, BARK2)


# ---- dąb (3 warianty) ----
for v in range(3):
    m = Model(10 + v)
    trunk(m, 2.9, 0.34, 0.24, (m.rng.uniform(-0.15, 0.15), m.rng.uniform(-0.15, 0.15)))
    # gałęzie
    for k in range(2):
        a = m.rng.uniform(0, 6.28)
        m.prism((0, 2.0 + k * 0.4, 0), (math.cos(a) * 0.9, 2.8 + k * 0.3, math.sin(a) * 0.9), 0.12, 0.06, 5, BARK2)
    centers = [(0, 3.4, 0), (0.85, 3.1, 0.2), (-0.8, 3.15, -0.15), (0.1, 3.05, 0.85), (-0.1, 3.1, -0.85), (0.15, 4.15, 0.05)]
    for c in centers:
        c = (c[0] + m.rng.uniform(-0.15, 0.15), c[1] + m.rng.uniform(-0.1, 0.1), c[2] + m.rng.uniform(-0.15, 0.15))
        s = m.rng.uniform(0.8, 1.0)
        m.blob(c, (0.85 * s, 0.75 * s, 0.85 * s), None, LA, colors=LEAF, jitter=0.16)
    m.finish("oak_%d" % v)

# ---- omszały dąb (wyspa 3) ----
for v in range(2):
    m = Model(20 + v)
    trunk(m, 2.8, 0.36, 0.25, (m.rng.uniform(-0.1, 0.1), 0))
    m.blob((0.22, 0.5, 0.3), (0.22, 0.35, 0.1), (0.42, 0.58, 0.30))   # mech na pniu
    for c in [(0, 3.4, 0), (0.9, 3.1, 0.1), (-0.9, 3.1, -0.1), (0.1, 3.1, 0.9), (0, 4.2, 0)]:
        m.blob(c, (0.9, 0.75, 0.9), None, LA, colors=[(0.20, 0.44, 0.22), (0.26, 0.52, 0.26), (0.30, 0.56, 0.30)], jitter=0.16)
    m.finish("mossy_oak_%d" % v)

# ---- brzoza (2) ----
for v in range(2):
    m = Model(30 + v)
    faces = m.prism((0, 0, 0), (0.05, 2.2, 0), 0.24, 0.2, 6, (0.93, 0.92, 0.88), jitter=0.05)
    faces += m.prism((0.05, 2.2, 0), (m.rng.uniform(-0.15, 0.15), 4.2, 0.05), 0.2, 0.15, 6, (0.93, 0.92, 0.88), jitter=0.05)
    # czarne plamki na korze: dodatkowe małe pudełka wtopione w pień
    for k in range(6):
        y = 0.4 + k * 0.6
        a = m.rng.uniform(0, 6.28)
        m.box((math.cos(a) * 0.2, y, math.sin(a) * 0.2), (0.16, 0.06, 0.16), (0.15, 0.15, 0.15), rot_y=a)
    for c in [(0, 4.1, 0), (0.6, 3.6, 0.2), (-0.55, 3.7, -0.2), (0.1, 3.5, 0.6), (-0.05, 4.7, 0)]:
        m.blob(c, (0.62, 0.62, 0.62), None, LA, colors=[(0.55, 0.80, 0.35), (0.48, 0.74, 0.30), (0.60, 0.84, 0.40)], jitter=0.18)
    m.finish("birch_%d" % v)

# ---- świerk (3) i świerk ośnieżony (2) ----
for snowy in (False, True):
    for v in range(2 if snowy else 3):
        m = Model(40 + v + (10 if snowy else 0))
        m.prism((0, 0, 0), (0, 1.3, 0), 0.24, 0.18, 6, BARK2)
        for i in range(4):
            w = 1.15 - i * 0.24
            y = 1.0 + i * 0.85
            col = [(0.16, 0.42, 0.24), (0.20, 0.48, 0.28)][i % 2]
            m.cone((0, y, 0), 1.15, w, 9, col, LA, jitter=0.12)
            if snowy:
                m.cone((0, y + 0.42, 0), 0.75, w * 0.62, 9, (0.96, 0.98, 1.0), 1.0, jitter=0.1)
        if snowy:
            m.cone((0, 4.25, 0), 0.6, 0.22, 6, (0.96, 0.98, 1.0))
        m.finish(("spruce_snow_%d" if snowy else "spruce_%d") % v)

# ---- wierzba płacząca (2) ----
for v in range(2):
    m = Model(60 + v)
    trunk(m, 2.4, 0.38, 0.26, (0.2, 0.05))
    m.blob((0.1, 2.9, 0), (1.25, 0.55, 1.25), None, LA, colors=[(0.50, 0.68, 0.32), (0.44, 0.62, 0.28)], jitter=0.12)
    m.blob((0.1, 3.35, 0), (0.75, 0.45, 0.75), None, LA, colors=[(0.54, 0.72, 0.34)], jitter=0.12)
    for a in range(10):
        ang = a * math.tau / 10 + m.rng.uniform(-0.1, 0.1)
        x, z = math.cos(ang) * 1.1 + 0.1, math.sin(ang) * 1.1
        h = 1.2 + m.rng.uniform(0, 0.6)
        m.prism((x, 2.8, z), (x * 1.05, 2.8 - h, z * 1.05), 0.16, 0.08, 4, (0.46, 0.64, 0.30), LA)
    m.finish("willow_%d" % v)

# ---- sosna wygięta wiatrem (2) ----
for v in range(2):
    m = Model(70 + v)
    pts = [(0, 0, 0), (0.25, 1.1, 0), (0.6, 2.1, 0.05), (1.0, 2.9, 0.05)]
    for i in range(3):
        m.prism(pts[i], pts[i + 1], 0.24 - i * 0.04, 0.2 - i * 0.04, 6, BARK)
    m.blob((1.1, 3.2, 0), (1.35, 0.42, 0.85), None, LA, colors=[(0.22, 0.46, 0.28), (0.26, 0.52, 0.30)], jitter=0.12)
    m.blob((1.5, 3.65, 0.1), (0.85, 0.32, 0.6), None, LA, colors=[(0.26, 0.52, 0.30)], jitter=0.12)
    m.blob((0.3, 2.75, -0.1), (0.6, 0.28, 0.55), None, LA, colors=[(0.22, 0.46, 0.28)], jitter=0.12)
    m.finish("bent_pine_%d" % v)

# ---- palma (3) ----
for v in range(3):
    m = Model(80 + v)
    bend = 0.55 + v * 0.12
    n = 7
    pts = [(bend * (i / n) ** 2, i * 0.62, 0) for i in range(n + 1)]
    for i in range(n):
        col = (0.66, 0.52, 0.33) if i % 2 == 0 else (0.58, 0.45, 0.28)
        m.prism(pts[i], pts[i + 1], 0.22 - i * 0.012, 0.2 - i * 0.012, 6, col, twist=0.2)
    top = Vector(pts[-1])
    for k in range(7):
        ang = k * math.tau / 7 + m.rng.uniform(-0.2, 0.2)
        L = 1.9 + m.rng.uniform(-0.2, 0.2)
        fp = []
        for t in range(5):
            s = t / 4
            fp.append((top.x + math.cos(ang) * L * s, top.y + 0.25 + 0.35 * s - 1.2 * s * s, top.z + math.sin(ang) * L * s))
        m.strip(fp, [0.12, 0.55, 0.6, 0.42, 0.08], m.rng.choice([(0.30, 0.66, 0.26), (0.36, 0.72, 0.30), (0.26, 0.58, 0.22)]), LA)
    for c in [(0.2, -0.28, 0.16), (-0.16, -0.3, -0.12), (0.02, -0.32, -0.22)]:
        m.blob((top.x + c[0], top.y + c[1], top.z + c[2]), (0.15, 0.15, 0.15), (0.40, 0.27, 0.14), subdiv=1, jitter=0.05)
    m.finish("palm_%d" % v)

# ---- skały (szare, mnożone przez kolor z gry) ----
GREY = [(0.86, 0.86, 0.86), (0.80, 0.80, 0.80), (0.92, 0.92, 0.92)]
for v in range(4):
    m = Model(90 + v)
    m.blob((0, 0.45, 0), (0.75, 0.62, 0.65), None, colors=GREY, jitter=0.2, flat_bottom=0.0)
    m.blob((0.35 + m.rng.uniform(-0.1, 0.1), 0.95, 0.05), (0.45, 0.42, 0.45), None, colors=GREY, jitter=0.2)
    m.blob((-0.55, 0.22, 0.3), (0.35, 0.3, 0.32), None, colors=GREY, jitter=0.2, flat_bottom=0.0)
    m.finish("rock_%d" % v, ao_dist=1.2)

# ---- granit (wyspa 7): różowawy, ciemno nakrapiany ----
PINK = [(0.70, 0.60, 0.60), (0.64, 0.55, 0.57), (0.74, 0.64, 0.63)]
for v in range(3):
    m = Model(95 + v)
    fs = m.blob((0, 0.45, 0), (0.75, 0.62, 0.65), None, colors=PINK, jitter=0.2, flat_bottom=0.0)
    fs += m.blob((0.35 + m.rng.uniform(-0.1, 0.1), 0.95, 0.05), (0.45, 0.42, 0.45), None, colors=PINK, jitter=0.2)
    fs += m.blob((-0.55, 0.22, 0.3), (0.35, 0.3, 0.32), None, colors=PINK, jitter=0.2, flat_bottom=0.0)
    for f in fs:
        f.normal_update()
        if m.rng.random() < 0.08:
            f[m.col] = (0.22, 0.20, 0.22, 1.0)   # ciemne nakrapianie
    m.finish("granite_%d" % v, ao_dist=1.2)

# ---- skały warstwowe (piaskowiec, łupek) ----
for v in range(2):
    m = Model(100 + v)
    for k in range(4):
        w = 0.78 - k * 0.12
        m.blob((0.06 * k, 0.16 + k * 0.32, 0.03 * k), (w, 0.2, w * 0.85), None, colors=[GREY[k % 2]], jitter=0.1, flat_bottom=0.0 if k == 0 else None)
    m.finish("layered_%d" % v, ao_dist=1.0)

# ---- krzak (2) ----
for v in range(2):
    m = Model(110 + v)
    m.blob((0, 0.42, 0), (0.62, 0.45, 0.6), None, colors=[(0.22, 0.52, 0.22), (0.26, 0.58, 0.26)], jitter=0.15, flat_bottom=0.0)
    m.blob((0.12, 0.85, -0.08), (0.42, 0.32, 0.42), None, colors=[(0.30, 0.62, 0.30)], jitter=0.15)
    m.blob((-0.35, 0.35, 0.3), (0.32, 0.28, 0.3), None, colors=[(0.24, 0.54, 0.24)], jitter=0.15, flat_bottom=0.0)
    m.finish("bush_%d" % v, ao_dist=1.0)

# ---- łódka: kadłub z deskami (dziób w stronę +Z) ----
m = Model(120)
HULL = (0.64, 0.44, 0.26)
HULL2 = (0.74, 0.54, 0.32)
# przekroje wzdłuż Z: (z, pół-szerokość u góry, pół-szerokość dna, wysokość burty)
sections = [(-1.3, 0.58, 0.36, 0.62), (-0.7, 0.66, 0.42, 0.58), (0.0, 0.68, 0.42, 0.56), (0.7, 0.6, 0.34, 0.6), (1.15, 0.38, 0.14, 0.66), (1.5, 0.04, 0.02, 0.74)]
rings = []
for (z, wt, wb, hh) in sections:
    # przekrój: lewa góra, lewa połowa, lewe dno, prawe dno, prawa połowa, prawa góra
    pts = [(-wt, hh, z), (-(wt + wb) * 0.55, hh * 0.45, z), (-wb, -0.12, z), (wb, -0.12, z), ((wt + wb) * 0.55, hh * 0.45, z), (wt, hh, z)]
    rings.append([m.bm.verts.new(g(*p)) for p in pts])
for i in range(len(rings) - 1):
    a, b = rings[i], rings[i + 1]
    for k in range(5):
        f = m.bm.faces.new((a[k], a[k + 1], b[k + 1], b[k]))
        col = HULL2 if k in (0, 4) else (HULL if k in (1, 3) else (0.50, 0.33, 0.19))
        if k in (1, 3):
            col = (0.26, 0.45, 0.70)   # niebieski pas na burcie
        f[m.col] = (*m._jit(col, 0.03), 1.0)
# rufa
f = m.bm.faces.new(list(reversed(rings[0])))
f[m.col] = (*HULL, 1.0)
# wnętrze: podłoga z desek, ławka, listwa na burcie, kotwica
m.box((0, 0.02, 0.05), (0.8, 0.06, 2.3), (0.66, 0.46, 0.27))
m.box((0, 0.3, -0.35), (1.15, 0.08, 0.32), HULL2)
for side in (-1, 1):
    m.prism((side * 0.6, 0.62, -1.3), (side * 0.62, 0.62, 0.7), 0.05, 0.05, 4, (0.38, 0.24, 0.13))
    m.prism((side * 0.62, 0.62, 0.7), (side * 0.06, 0.72, 1.5), 0.05, 0.04, 4, (0.38, 0.24, 0.13))
m.box((0.3, 0.2, -0.95), (0.26, 0.26, 0.26), (0.55, 0.55, 0.58))
m.finish("boat_hull", ao_dist=0.9)

# ---- olinowanie: maszt, żagiel wydęty wiatrem, flaga ----
m = Model(121)
m.prism((0, 0.1, 0.3), (0, 2.75, 0.3), 0.08, 0.06, 6, (0.45, 0.30, 0.16))
m.prism((0, 0.75, 0.3), (0, 0.75, -1.0), 0.04, 0.04, 4, (0.45, 0.30, 0.16))   # bom
sail, sail_b = [], []
for j in range(4):
    row = []
    for i in range(4):
        u = i / 3
        vv = j / 3
        z = 0.25 - u * 1.2 * (1 - vv * 0.55)
        y = 0.8 + vv * 1.85
        bulge = math.sin(u * math.pi) * 0.22 * (1 - vv * 0.5)
        row.append(m.bm.verts.new(g(0.08 + bulge, y, z)))
    sail.append(row)
    sail_b.append([m.bm.verts.new(v.co + Vector((-0.02, 0, 0))) for v in row])
fs = []
for j in range(3):
    for i in range(3):
        fs.append(m.bm.faces.new((sail[j][i], sail[j][i + 1], sail[j + 1][i + 1], sail[j + 1][i])))
        fs.append(m.bm.faces.new((sail_b[j + 1][i], sail_b[j + 1][i + 1], sail_b[j][i + 1], sail_b[j][i])))
m.sheet.update(fs)
m._tag(fs, (0.97, 0.95, 0.88))
m.box((0, 2.7, 0.48), (0.03, 0.2, 0.36), (0.9, 0.25, 0.2))
m.finish("boat_rig", ao_dist=0.6, ground=False)
print("done")
