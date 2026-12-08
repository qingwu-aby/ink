"""Design mockup for the Kedao relation graph (static, not app output).

Renders docs/research/graph-style-mockup.png: one candidate art direction
("谱牒 + 星图") with type-coloured nodes, relation-family edges, cluster
hulls, an insight card, a focus card and a legend.

Run:  python scripts/design/graph_mockup.py
"""

from __future__ import annotations

import math
import os

from PIL import Image, ImageDraw, ImageFilter, ImageFont

W, H = 1600, 1000
S = 2  # supersample factor

PAPER = (247, 245, 239)
RAISED = (255, 254, 249)
INK = (27, 26, 23)
INK_SOFT = (74, 70, 63)
INK_MUTED = (138, 131, 120)
LINE = (227, 222, 209)
VERMILION = (176, 58, 46)
JADE = (63, 122, 110)
INDIGO = (55, 89, 107)
PLUM = (122, 78, 110)
GOLD = (168, 121, 43)
CONCEPT = (107, 102, 92)

FONT_SERIF = "C:/Windows/Fonts/STSONG.TTF"
FONT_SANS = "C:/Windows/Fonts/msyh.ttc"
FONT_SANS_B = "C:/Windows/Fonts/msyhbd.ttc"

_fonts: dict[tuple[str, int], ImageFont.FreeTypeFont] = {}


def F(path: str, size: float) -> ImageFont.FreeTypeFont:
    key = (path, int(size * S))
    if key not in _fonts:
        _fonts[key] = ImageFont.truetype(path, int(size * S))
    return _fonts[key]


def mix(c1, c2, t):
    return tuple(round(a + (b - a) * t) for a, b in zip(c1, c2))


def rgba(c, a):
    return (c[0], c[1], c[2], int(round(255 * a)))


KINDS = {
    "character": (VERMILION, "人物"),
    "location": (JADE, "地点"),
    "item": (GOLD, "物品"),
    "faction": (INDIGO, "势力"),
    "concept": (CONCEPT, "设定"),
    "event": (PLUM, "事件"),
}

FAMILY = {
    "clan": (INDIGO, "亲缘"),
    "mentor": (INDIGO, "师承"),
    "liege": (INDIGO, "效忠"),
    "ally": (JADE, "同盟"),
    "peer": (JADE, "同门"),
    "enemy": (VERMILION, "对立"),
    "crush": (PLUM, "倾心"),
    "other": (GOLD, "其他"),
}

NODES = {
    # name: (x, y, r, kind, importance, status)
    "沈砚之": (432, 432, 40, "character", 5, "alive"),
    "柳三娘": (508, 578, 30, "character", 4, "alive"),
    "苏鸢": (298, 342, 28, "character", 4, "alive"),
    "顾长风": (330, 548, 27, "character", 3, "alive"),
    "白芷": (588, 318, 22, "character", 3, "alive"),
    "老周": (654, 432, 20, "character", 2, "dead"),
    "青囊书": (204, 470, 17, "item", 2, "alive"),
    "听雨楼": (856, 384, 29, "faction", 4, "alive"),
    "洛水城": (1022, 400, 25, "location", 3, "alive"),
    "断水刀": (1104, 506, 19, "item", 3, "alive"),
    "听语": (932, 298, 17, "concept", 2, "unused"),
    "裴无咎": (736, 722, 35, "character", 5, "alive"),
    "铁衣卫": (886, 782, 26, "faction", 4, "alive"),
    "玄机阁": (644, 846, 24, "faction", 3, "alive"),
    "诏狱": (800, 882, 21, "location", 2, "alive"),
}

EDGES = [
    ("沈砚之", "苏鸢", "mentor", 5),
    ("沈砚之", "顾长风", "enemy", 4),
    ("沈砚之", "柳三娘", "crush", 4),
    ("沈砚之", "白芷", "ally", 3),
    ("沈砚之", "老周", "enemy", 5),
    ("沈砚之", "青囊书", "other", 2),
    ("沈砚之", "听雨楼", "other", 3),
    ("苏鸢", "柳三娘", "ally", 4),
    ("顾长风", "柳三娘", "enemy", 3),
    ("柳三娘", "裴无咎", "enemy", 4),
    ("裴无咎", "铁衣卫", "liege", 5),
    ("裴无咎", "玄机阁", "ally", 3),
    ("裴无咎", "诏狱", "other", 2),
    ("裴无咎", "断水刀", "other", 2),
    ("听雨楼", "洛水城", "ally", 4),
    ("听雨楼", "断水刀", "other", 3),
    ("听雨楼", "听语", "other", 2),
]

EDGE_LABELS = {
    ("沈砚之", "苏鸢"): "师徒",
    ("柳三娘", "裴无咎"): "敌对",
    ("听雨楼", "洛水城"): "同盟",
    ("沈砚之", "柳三娘"): "倾心",
}

CLUSTERS = [
    ("沈家一脉", ["沈砚之", "苏鸢", "顾长风", "柳三娘", "白芷", "老周", "青囊书"], VERMILION),
    ("听雨楼", ["听雨楼", "洛水城", "断水刀", "听语"], JADE),
    ("铁衣卫线", ["裴无咎", "铁衣卫", "玄机阁", "诏狱"], INDIGO),
]


class Painter:
    def __init__(self, img: Image.Image):
        self.img = img
        self.d = ImageDraw.Draw(img, "RGBA")

    # ---- primitives -----------------------------------------------------
    def text(self, x, y, s, font, fill, anchor="la", stroke=0, stroke_fill=None):
        self.d.text(
            (x * S, y * S),
            s,
            font=font,
            fill=fill,
            anchor=anchor,
            stroke_width=int(stroke * S),
            stroke_fill=stroke_fill,
        )

    def width(self, s, font):
        return self.d.textlength(s, font=font) / S

    def rrect(self, box, r, fill=None, outline=None, width=1):
        self.d.rounded_rectangle(
            [v * S for v in box], radius=r * S, fill=fill, outline=outline, width=int(width * S)
        )

    def circle(self, x, y, r, fill=None, outline=None, width=1):
        self.d.ellipse(
            [(x - r) * S, (y - r) * S, (x + r) * S, (y + r) * S],
            fill=fill,
            outline=outline,
            width=int(width * S),
        )

    def dashed_circle(self, x, y, r, color, width=1.0, dash=7, gap=6):
        seg = math.degrees((dash + gap) / r)
        step = math.degrees(dash / r)
        a = 0.0
        while a < 360:
            self.d.arc(
                [(x - r) * S, (y - r) * S, (x + r) * S, (y + r) * S],
                a,
                a + step,
                fill=color,
                width=int(width * S),
            )
            a += seg

    def line(self, pts, color, width=1.0):
        self.d.line([(p[0] * S, p[1] * S) for p in pts], fill=color, width=int(width * S), joint="curve")

    def dots(self, spacing=26, alpha=0.05):
        for x in range(0, W, spacing):
            for y in range(0, H, spacing):
                self.d.rectangle(
                    [x * S, y * S, x * S + S, y * S + S], fill=(27, 26, 23, int(255 * alpha))
                )

    # ---- pieces ---------------------------------------------------------
    def card(self, box, radius=16, fill=RAISED, border=LINE):
        shadow = Image.new("RGBA", self.img.size, (0, 0, 0, 0))
        sd = ImageDraw.Draw(shadow)
        sd.rounded_rectangle(
            [(box[0]) * S, (box[1] + 3) * S, box[2] * S, (box[3] + 3) * S],
            radius=radius * S,
            fill=(27, 26, 23, 26),
        )
        shadow = shadow.filter(ImageFilter.GaussianBlur(7 * S))
        self.img.paste(shadow, (0, 0), shadow)
        self.rrect(box, radius, fill=fill, outline=border, width=0.8)

    def hull(self, label, names, color):
        pts = [(NODES[n][0], NODES[n][1]) for n in names]
        hull = _convex_hull(pts)
        cx = sum(p[0] for p in hull) / len(hull)
        cy = sum(p[1] for p in hull) / len(hull)
        grown = []
        for x, y in hull:
            dx, dy = x - cx, y - cy
            d = math.hypot(dx, dy) or 1
            grown.append((x + dx / d * 46, y + dy / d * 46))
        for _ in range(3):
            grown = _chaikin(grown)
        layer = Image.new("RGBA", self.img.size, (0, 0, 0, 0))
        ld = ImageDraw.Draw(layer)
        ld.polygon([(x * S, y * S) for x, y in grown], fill=rgba(color, 0.05))
        layer = layer.filter(ImageFilter.GaussianBlur(10 * S))
        self.img.paste(layer, (0, 0), layer)
        self.dashed_polyline(grown, rgba(color, 0.26), 0.9)
        # label on the emptiest top edge of the hull, so it never sits on a node
        gx = sum(p[0] for p in grown) / len(grown)
        x0 = min(p[0] for p in grown) + 40
        x1 = max(p[0] for p in grown) - 40
        y0 = min(p[1] for p in grown)
        base_x = (x0 + x1) / 2
        cx, cy = base_x, y0 - 12
        offsets = [0, -46, 46, -92, 92, -138, 138]
        for ox in offsets:
            cand = base_x + ox
            if not (x0 <= cand <= x1):
                continue
            clash = False
            for nx, ny, nr, *_ in NODES.values():
                if math.hypot(cand - nx, cy - ny) < nr + 40:
                    clash = True
                    break
            if not clash:
                cx = cand
                break
        label_text = _spaced(label)
        f = F(FONT_SERIF, 12)
        w = self.width(label_text, f) + 20
        self.rrect((cx - w / 2, cy - 10, cx + w / 2, cy + 10), 10, fill=rgba(PAPER, 0.95))
        self.circle(cx - w / 2 + 8, cy, 2.4, fill=rgba(color, 0.8))
        self.text(cx + 5, cy, label_text, f, rgba(color, 0.85), anchor="mm")

    def dashed_polyline(self, pts, color, width=1.0, dash=8.0, gap=6.0):
        on, left = True, dash
        n = len(pts)
        for i in range(n):
            p, q = pts[i], pts[(i + 1) % n]
            seg = math.hypot(q[0] - p[0], q[1] - p[1])
            if seg <= 0:
                continue
            t = 0.0
            while t < seg:
                step = min(left, seg - t)
                if on:
                    a = (p[0] + (q[0] - p[0]) * t / seg, p[1] + (q[1] - p[1]) * t / seg)
                    b = (
                        p[0] + (q[0] - p[0]) * (t + step) / seg,
                        p[1] + (q[1] - p[1]) * (t + step) / seg,
                    )
                    self.line([a, b], color, width)
                t += step
                left -= step
                if left <= 0:
                    on = not on
                    left = dash if on else gap

    def edge(self, a, b, kind, strength):
        x1, y1 = NODES[a][0], NODES[a][1]
        x2, y2 = NODES[b][0], NODES[b][1]
        ra, rb = NODES[a][2], NODES[b][2]
        color = FAMILY[kind][0]
        dx, dy = x2 - x1, y2 - y1
        dist = math.hypot(dx, dy) or 1
        ux, uy = dx / dist, dy / dist
        # bend
        bend = 0.075 * dist * (1 if (hash((a, b)) % 2) else -1)
        mx, my = (x1 + x2) / 2 - uy * bend, (y1 + y2) / 2 + ux * bend
        # trim to circle edges
        p0 = (x1 + ux * (ra + 4), y1 + uy * (ra + 4))
        p2 = (x2 - ux * (rb + 8), y2 - uy * (rb + 8))
        pts = []
        for i in range(41):
            t = i / 40
            x = (1 - t) ** 2 * p0[0] + 2 * (1 - t) * t * mx + t * t * p2[0]
            y = (1 - t) ** 2 * p0[1] + 2 * (1 - t) * t * my + t * t * p2[1]
            pts.append((x, y))
        alpha = 0.30 + 0.05 * strength
        self.line(pts, rgba(color, alpha), 1.5 + 0.45 * strength)
        # directed arrow for a few kinds
        if kind in ("mentor", "liege", "enemy"):
            tip = p2
            back = pts[-5]
            ax, ay = tip[0] - back[0], tip[1] - back[1]
            al = math.hypot(ax, ay) or 1
            ax, ay = ax / al, ay / al
            px, py = -ay, ax
            size = 7.0
            tri = [
                tip,
                (tip[0] - ax * size + px * size * 0.62, tip[1] - ay * size + py * size * 0.62),
                (tip[0] - ax * size - px * size * 0.62, tip[1] - ay * size - py * size * 0.62),
            ]
            self.d.polygon([(x * S, y * S) for x, y in tri], fill=rgba(color, 0.7))
        return pts[20]

    def node(self, name):
        x, y, r, kind, importance, status = NODES[name]
        color = KINDS[kind][0]
        if importance >= 4:
            self.circle(x, y, r + 6, outline=rgba(color, 0.16), width=1.2)
        self.circle(x, y, r, fill=rgba(color, 0.12))
        if status == "unused":
            self.dashed_circle(x, y, r, rgba(color, 0.55), 1.3)
        else:
            self.circle(x, y, r, outline=rgba(color, 0.85 if status == "alive" else 0.45), width=2.2)
        glyph = F(FONT_SERIF, r * 0.92)
        self.text(x, y, name[0], glyph, rgba(color, 0.92 if status == "alive" else 0.45), anchor="mm")
        if status == "dead":
            d = r * 0.72
            self.line([(x - d, y + d), (x + d, y - d)], rgba(INK, 0.45), 1.4)
        self.text(
            x,
            y + r + 8,
            name,
            F(FONT_SERIF, 13.2),
            rgba(INK, 0.84 if status == "alive" else 0.45),
            anchor="ma",
            stroke=2.6,
            stroke_fill=rgba(PAPER, 0.92),
        )

    def chip(self, x, y, label, count, kind, active=False):
        color, _ = KINDS[kind]
        pad = 13
        f = F(FONT_SANS, 12.5)
        w = 20 + self.width(label, f) + 16 + self.width(str(count), f) + pad
        h = 32
        fill = rgba(color, 0.10) if active else None
        self.rrect((x, y, x + w, y + h), h / 2, fill=fill, outline=rgba(color, 0.30 if active else 0.16), width=0.9)
        self.circle(x + 15, y + h / 2, 3.2, fill=rgba(color, 0.9))
        self.text(x + 24, y + h / 2, label, f, rgba(color if active else INK_SOFT, 0.95), anchor="lm")
        self.text(x + w - pad, y + h / 2, str(count), F(FONT_SANS, 11.5), rgba(color, 0.7), anchor="rm")
        return w


def _convex_hull(points):
    pts = sorted(set(points))
    if len(pts) <= 2:
        return pts

    def cross(o, a, b):
        return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0])

    lower, upper = [], []
    for p in pts:
        while len(lower) >= 2 and cross(lower[-2], lower[-1], p) <= 0:
            lower.pop()
        lower.append(p)
    for p in reversed(pts):
        while len(upper) >= 2 and cross(upper[-2], upper[-1], p) <= 0:
            upper.pop()
        upper.append(p)
    return lower[:-1] + upper[:-1]


def _chaikin(points, iterations=1):
    pts = list(points)
    for _ in range(iterations):
        out = []
        n = len(pts)
        for i in range(n):
            p, q = pts[i], pts[(i + 1) % n]
            out.append((0.75 * p[0] + 0.25 * q[0], 0.75 * p[1] + 0.25 * q[1]))
            out.append((0.25 * p[0] + 0.75 * q[0], 0.25 * p[1] + 0.75 * q[1]))
        pts = out
    return pts


def _spaced(s):
    return " ".join(s)


def _sparkline(d: Painter, x, y, w, h, values, color):
    n = len(values)
    gap = w / n
    bw = max(3.0, gap * 0.34)
    mx = max(values) or 1
    for i, v in enumerate(values):
        bh = max(3.0, h * v / mx)
        d.rrect((x + i * gap, y + h - bh, x + i * gap + bw, y + h), bw / 2, fill=rgba(color, 0.40))
    d.line([(x, y + h + 0.5), (x + w, y + h + 0.5)], rgba(LINE, 1.0), 0.8)


def main():
    img = Image.new("RGB", (W * S, H * S), PAPER)
    p = Painter(img)

    p.dots(26, 0.045)

    # header -------------------------------------------------------------
    p.text(56, 38, "听雨录", F(FONT_SERIF, 30), rgba(INK, 0.95))
    p.text(57, 82, "人物谱 · 15 个实体 · 19 条关系", F(FONT_SANS, 12), rgba(INK_MUTED, 0.95))
    p.line([(56, 106), (300, 106)], rgba(LINE, 1.0), 0.9)

    # view switch (top right)
    sw_x, sw_y, sw_h = 1148, 40, 30
    options = ["关系网", "矩阵", "时间轴"]
    widest = 0
    for o in options:
        widest = max(widest, p.width(o, F(FONT_SANS, 11.5)) + 26)
    p.rrect((sw_x, sw_y, sw_x + widest * 3, sw_y + sw_h), sw_h / 2, fill=rgba(RAISED, 0.9), outline=rgba(LINE, 1.0), width=0.8)
    for i, o in enumerate(options):
        x0 = sw_x + i * widest
        if i == 0:
            p.rrect((x0 + 3, sw_y + 3, x0 + widest - 3, sw_y + sw_h - 3), (sw_h - 6) / 2, fill=rgba(INK, 0.06))
        p.text(x0 + widest / 2, sw_y + sw_h / 2, o, F(FONT_SANS, 11.5), rgba(INK if i == 0 else INK_MUTED, 0.95), anchor="mm")

    # filter chips -------------------------------------------------------
    x = 56
    for kind, label, count, active in [
        ("character", "人物", 7, True),
        ("location", "地点", 3, False),
        ("item", "物品", 2, False),
        ("faction", "势力", 2, False),
        ("concept", "设定", 1, False),
    ]:
        x += p.chip(x, 120, label, count, kind, active) + 12

    # hulls, edges, labels ------------------------------------------------
    for label, names, color in CLUSTERS:
        p.hull(label, names, color)

    drawn_labels = []
    for a, b, kind, strength in EDGES:
        mid = p.edge(a, b, kind, strength)
        if (a, b) in EDGE_LABELS:
            drawn_labels.append((mid, EDGE_LABELS[(a, b)], FAMILY[kind][0]))

    for (mx, my), text, color in drawn_labels:
        f = F(FONT_SANS, 10.5)
        w = p.width(text, f) + 14
        p.rrect((mx - w / 2, my - 9, mx + w / 2, my + 9), 9, fill=rgba(PAPER, 0.92), outline=rgba(color, 0.35), width=0.7)
        p.text(mx, my, text, f, rgba(color, 0.95), anchor="mm")

    for name in NODES:
        p.node(name)

    # legend -------------------------------------------------------------
    p.card((56, 742, 396, 948), radius=14)
    p.text(76, 760, "图例", F(FONT_SERIF, 14), rgba(INK, 0.9))
    ty, tx = 790, 76
    for kind, label in [("character", "人物"), ("location", "地点"), ("item", "物品"), ("faction", "势力"), ("concept", "设定")]:
        color = KINDS[kind][0]
        p.circle(tx + 5, ty + 7, 5, fill=rgba(color, 0.12), outline=rgba(color, 0.85), width=1.4)
        p.text(tx + 16, ty + 7, label, F(FONT_SANS, 10.5), rgba(INK_SOFT, 0.92), anchor="lm")
        tx += 58
    ty, tx = 820, 76
    for kind, label in [("clan", "亲缘"), ("ally", "同盟"), ("enemy", "对立"), ("crush", "倾心"), ("other", "其他")]:
        color = FAMILY[kind][0]
        p.line([(tx, ty + 7), (tx + 18, ty + 7)], rgba(color, 0.7), 2.2)
        p.text(tx + 24, ty + 7, label, F(FONT_SANS, 10.5), rgba(INK_SOFT, 0.92), anchor="lm")
        tx += 58
    ty = 852
    p.dashed_circle(81, ty + 6, 5, rgba(CONCEPT, 0.65), 1.0)
    p.text(94, ty + 6, "未入正文", F(FONT_SANS, 10.5), rgba(INK_SOFT, 0.92), anchor="lm")
    p.line([(176, ty), (188, ty + 13)], rgba(INK, 0.45), 1.3)
    p.text(196, ty + 6, "已故", F(FONT_SANS, 10.5), rgba(INK_SOFT, 0.92), anchor="lm")
    p.text(76, 884, "线色表关系族 · 箭头表方向", F(FONT_SANS, 10), rgba(INK_MUTED, 0.9))
    p.text(76, 904, "拖动钉住 · 长按多选 · 双指缩放", F(FONT_SANS, 10), rgba(INK_MUTED, 0.9))

    # insight card -------------------------------------------------------
    p.card((1196, 170, 1560, 486), radius=16)
    p.text(1220, 190, "图谱体检", F(FONT_SERIF, 18), rgba(INK, 0.95))
    p.rrect((1452, 194, 1508, 214), 10, fill=rgba(VERMILION, 0.10))
    p.text(1480, 204, "4 项", F(FONT_SANS, 10.5), rgba(VERMILION, 0.9), anchor="mm")
    rows = [
        (GOLD, "孤岛", "青囊书 没有任何关系"),
        (JADE, "同框未连线", "柳三娘 × 裴无咎 同章 6 次"),
        (VERMILION, "断档", "顾长风 已 12 章未出场"),
        (INK_MUTED, "已故仍在场", "老周 第 9 章后仍被提及"),
    ]
    ry = 232
    for color, title, detail in rows:
        p.circle(1226, ry + 9, 4, fill=rgba(color, 0.85))
        p.text(1240, ry, title, F(FONT_SANS_B, 12), rgba(INK, 0.92))
        p.text(1240, ry + 18, detail, F(FONT_SANS, 11), rgba(INK_MUTED, 0.95))
        p.text(1536, ry + 9, "›", F(FONT_SANS, 16), rgba(INK_MUTED, 0.7), anchor="rm")
        ry += 60
    p.line([(1220, 470), (1536, 470)], rgba(LINE, 1.0), 0.8)
    p.text(1220, 478, "查看全部 4 项 →", F(FONT_SANS, 11), rgba(VERMILION, 0.85))

    # focus card ---------------------------------------------------------
    p.card((1196, 510, 1560, 948), radius=16)
    p.text(1220, 530, "聚焦", F(FONT_SANS, 10.5), rgba(INK_MUTED, 0.95))
    p.text(1220, 548, "沈砚之", F(FONT_SERIF, 26), rgba(INK, 0.96))
    p.rrect((1352, 552, 1444, 576), 12, fill=rgba(VERMILION, 0.10))
    p.text(1398, 564, "人物 · 重要度 5", F(FONT_SANS, 10.5), rgba(VERMILION, 0.92), anchor="mm")
    p.text(1220, 590, "正文出现 128 次 · 第 1 章起 · 关系 7 条", F(FONT_SANS, 10.8), rgba(INK_MUTED, 0.95))
    p.text(1220, 616, "章节热度", F(FONT_SANS, 10.2), rgba(INK_MUTED, 0.85))
    _sparkline(p, 1220, 634, 316, 44, [4, 7, 11, 8, 13, 17, 11, 19, 25, 21, 27, 33, 29, 39], VERMILION)
    p.text(1220, 692, "关系", F(FONT_SANS, 10.5), rgba(INK_MUTED, 0.95))
    rels = [
        (INDIGO, "师徒", "苏鸢"),
        (VERMILION, "敌对", "老周"),
        (PLUM, "倾心", "柳三娘"),
        (JADE, "同盟", "白芷"),
        (GOLD, "其他", "听雨楼"),
    ]
    ry = 710
    for color, kind, name in rels:
        p.line([(1220, ry + 8), (1234, ry + 8)], rgba(color, 0.8), 2.0)
        p.text(1242, ry, kind, F(FONT_SANS, 11.5), rgba(INK, 0.9))
        p.text(1284, ry, name, F(FONT_SERIF, 12.5), rgba(INK_SOFT, 0.95))
        ry += 26
    p.line([(1220, 836), (1536, 836)], rgba(LINE, 1.0), 0.8)
    p.rrect((1220, 852, 1536, 888), 18, fill=rgba(INK, 0.035), outline=rgba(INK, 0.12), width=0.8)
    p.text(1378, 870, "在正文中查看", F(FONT_SANS, 11.5), rgba(INK, 0.85), anchor="mm")
    p.text(1220, 902, "双击空白处退出聚焦", F(FONT_SANS, 10), rgba(INK_MUTED, 0.8))

    # bloom down ---------------------------------------------------------
    out = img.resize((W, H), Image.LANCZOS)
    path = os.path.join(os.path.dirname(__file__), "..", "..", "docs", "research", "graph-style-mockup.png")
    path = os.path.abspath(path)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    out.save(path)
    print("written", path, out.size)


if __name__ == "__main__":
    main()
