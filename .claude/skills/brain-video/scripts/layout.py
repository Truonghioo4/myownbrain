#!/usr/bin/env python3
"""Dò chồng chéo trong từng cảnh trước khi render.

Dùng: python3 layout.py <video-dir>     (mã thoát 1 nếu có chồng chéo)

Lấy hộp của mọi phần tử con trực tiếp trong .cam (hoặc trong cảnh) có style left/top + width/height —
icon, .neon, .hd, .big, .label, .bar, .ring, .code. Chữ không có width thì ước lượng theo số ký tự
(0,56 em; mono 0,6 em). Hai hộp cắt nhau quá 6 px là lỗi, trừ khi:
  - một bên có data-in="<id bên kia>": bên này phải nằm GỌN trong bên kia (chữ trong khung);
  - một bên có data-overlap-ok (cố ý chồng, ví dụ chip chạy dọc dây, vòng bao quanh hộp) hoặc
    data-layout-allow-overlap (dấu của HyperFrames — `check` cũng bỏ qua; dùng cho chữ đứng trước cụm đã defocus);
  - hai phần tử thay thế nhau theo thời gian: đánh data-swap="nhóm" giống nhau.
Ngoài ra báo phần tử tràn khỏi sân khấu (dọc x 0–1080, y 0–690; ngang x 0–1920, y 0–900).
"""
import json
import re
import sys
from html.parser import HTMLParser
from pathlib import Path

STAGE = {"vertical": (1080, 690), "wide": (1920, 900)}
W, H, TOL = 1080, 690, 6
VOID = {"br", "img", "input", "path", "circle", "rect", "line", "polyline", "polygon", "ellipse", "use"}


def num(style, key):
    m = re.search(rf"(?<![-\w]){key}\s*:\s*(-?[\d.]+)px", style)
    return float(m.group(1)) if m else None


class P(HTMLParser):
    """Mọi phần tử trong một cảnh có style left + top (toạ độ sân khấu). Chữ bên trong gom vào phần tử đó."""

    def __init__(self):
        super().__init__()
        self.depth, self.scenes, self.cur, self.open, self.wire = 0, {}, None, [], None

    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        cls = a.get("class", "").split()
        if tag not in VOID:
            self.depth += 1
        if tag == "svg" and "wire" in cls:
            self.wire = self.depth
        if "scene" in cls and "clip" in cls:
            self.cur = {"id": a.get("id"), "depth": self.depth, "items": []}
            self.scenes[a.get("id")] = self.cur
            return
        if not self.cur:
            return
        if tag == "path" and a.get("d") and self.wire is not None and not re.search(r"[a-z]", a["d"]):
            # dây nối / đường ray trong svg.wire (toạ độ tuyệt đối): xét riêng, không phải hộp
            self.cur.setdefault("paths", []).append({"id": a.get("id", "path"), "d": a["d"], "ok": "data-overlap-ok" in a})
            return
        st = a.get("style", "")
        x, y = num(st, "left"), num(st, "top")
        if x is None or y is None or "pt" in cls:  # hạt chấm: cố ý bay chồng, không xét từng hạt
            return
        absolute = {"neon", "hd", "icon", "code", "bar", "ring", "dots", "verdict", "dot", "scene", "cam",
                    "phone", "win", "packet", "timer", "reveal", "gate", "headline", "tile", "tag", "codeline"}
        if not (absolute & set(cls)) and "position:absolute" not in st.replace(" ", ""):
            self.cur.setdefault("noabs", []).append(a.get("id", tag))
        item = {"id": a.get("id", tag), "cls": " ".join(cls) + (" mono" if "mono" in st else ""), "x": x, "y": y,
                "w": num(st, "width"), "h": num(st, "height"), "fs": num(st, "font-size"), "in": a.get("data-in"),
                "ok": "data-overlap-ok" in a or "data-layout-allow-overlap" in a, "swap": a.get("data-swap"), "text": ""}
        self.cur["items"].append(item)
        if tag not in VOID:
            self.open.append((item, self.depth))

    def handle_endtag(self, tag):
        if tag in VOID:
            return
        if tag == "svg" and self.wire == self.depth:
            self.wire = None
        if self.open and self.open[-1][1] == self.depth:
            self.open.pop()
        if self.cur and self.depth == self.cur["depth"]:
            self.cur = None
        self.depth -= 1

    def handle_data(self, data):
        if self.open:
            self.open[-1][0]["text"] += data


def box(it):
    cls = it["cls"].split()
    w, h, t = it["w"], it["h"], " ".join(it["text"].split())
    fs = it["fs"] or (84 if "hd" in cls else 140 if "big" in cls else 30 if "label" in cls else 52 if "codeline" in cls
                      else 40 if "tag" in cls else 42)
    pad = (68, 48) if "codeline" in cls else (0, 12) if "tag" in cls else (0, 0)  # đệm + viền của hộp
    if w is None:
        per = 0.6 if "mono" in it["cls"] or "code" in cls else 0.56
        w = max(1, len(t)) * per * fs + 8 + pad[0]
    if h is None:
        h = fs * 1.15 + pad[1]
    return it["x"], it["y"], it["x"] + w, it["y"] + h


def samples(d, step=0.04):
    """Điểm mẫu dọc một path tuyệt đối (M, L, H, V, C, Q). Đủ để biết dây có chạy xuyên hộp chữ không."""
    toks = re.findall(r"[MLHVCQ]|-?[\d.]+", d)
    pts, cur, i, cmd = [], (0.0, 0.0), 0, None
    while i < len(toks):
        if toks[i] in "MLHVCQ":
            cmd = toks[i]
            i += 1
        n = {"M": 2, "L": 2, "H": 1, "V": 1, "C": 6, "Q": 4}[cmd]
        v = [float(t) for t in toks[i:i + n]]
        i += n
        if cmd == "M":
            cur = (v[0], v[1])
            pts.append(cur)
            cmd = "L"
            continue
        if cmd in "LHV":
            end = (v[0], v[1]) if cmd == "L" else (v[0], cur[1]) if cmd == "H" else (cur[0], v[0])
            ctrl = [cur, end]
        else:
            ctrl = [cur] + [(v[k], v[k + 1]) for k in range(0, n, 2)]
        t = step
        while t <= 1.0001:
            if len(ctrl) == 2:
                p = (ctrl[0][0] + (ctrl[1][0] - ctrl[0][0]) * t, ctrl[0][1] + (ctrl[1][1] - ctrl[0][1]) * t)
            else:  # Bézier bậc 2/3 theo de Casteljau
                q = ctrl
                while len(q) > 1:
                    q = [(q[k][0] + (q[k + 1][0] - q[k][0]) * t, q[k][1] + (q[k + 1][1] - q[k][1]) * t) for k in range(len(q) - 1)]
                p = q[0]
            pts.append(p)
            t += step
        cur = ctrl[-1]
    return pts


def main():
    global W, H
    vdir = Path(sys.argv[1]).expanduser()
    vj = vdir / "video.json"
    fmt = json.loads(vj.read_text(encoding="utf-8")).get("format", "vertical") if vj.exists() else "vertical"
    W, H = STAGE.get(fmt, STAGE["vertical"])
    p = P()
    p.feed((vdir / "index.html").read_text(encoding="utf-8"))
    bad = 0
    for sid, sc in p.scenes.items():
        items = sc["items"]
        for nid in sc.get("noabs", []):
            print(f"{sid}: #{nid} có left/top nhưng không định vị tuyệt đối — thêm position:absolute (sẽ bị đẩy về góc trên trái)")
            bad += 1
        for it in items:
            it["box"] = box(it)
            x0, y0, x1, y1 = it["box"]
            if x0 < -TOL or y0 < -TOL or x1 > W + TOL or y1 > H + TOL:
                print(f"{sid}: #{it['id']} tràn sân khấu ({x0:.0f},{y0:.0f})–({x1:.0f},{y1:.0f})")
                bad += 1
            elif y0 < 12 and it["text"].strip() and not ({"icon", "neon", "win", "code", "phone", "timer", "packet", "bar", "ring", "codeline"}
                                                         & set(it["cls"].split())):  # hộp có đệm: chữ không chạm mép
                # #stage có overflow:hidden — dấu thanh của chữ in hoa (Á, Ố…) nhô trên dòng chữ và bị cắt
                print(f"{sid}: #{it['id']} có chữ ở top {y0:.0f} — dấu thanh chữ in hoa bị mép sân khấu cắt, đặt top ≥ 12")
                bad += 1
        for i, a in enumerate(items):
            for b in items[i + 1:]:
                if a["ok"] or b["ok"] or (a["swap"] and a["swap"] == b["swap"]):
                    continue
                ax0, ay0, ax1, ay1 = a["box"]
                bx0, by0, bx1, by1 = b["box"]
                ix, iy = min(ax1, bx1) - max(ax0, bx0), min(ay1, by1) - max(ay0, by0)
                if ix <= TOL or iy <= TOL:
                    continue
                inner, outer = (a, b) if a["in"] == b["id"] else (b, a) if b["in"] == a["id"] else (None, None)
                if inner:
                    ox0, oy0, ox1, oy1 = outer["box"]
                    ix0, iy0, ix1, iy1 = inner["box"]
                    if ix0 >= ox0 - TOL and iy0 >= oy0 - TOL and ix1 <= ox1 + TOL and iy1 <= oy1 + TOL:
                        continue
                    print(f"{sid}: #{inner['id']} khai data-in=\"{outer['id']}\" nhưng tràn ra ngoài nó")
                else:
                    print(f"{sid}: #{a['id']} chồng #{b['id']} ({ix:.0f}×{iy:.0f} px)")
                bad += 1
        # Dây không chạy xuyên hộp/chữ: bỏ 8 % đầu và cuối dây (chỗ dây nối vào vật), hộp co vào 8 px.
        for pth in sc.get("paths", []):
            if pth["ok"]:
                continue
            pts = samples(pth["d"])
            cut = max(1, int(len(pts) * 0.08))
            for it in items:
                if it["ok"] or "dots" in it["cls"].split():
                    continue
                x0, y0, x1, y1 = it["box"]
                hit = [p for p in pts[cut:-cut] if x0 + 8 < p[0] < x1 - 8 and y0 + 8 < p[1] < y1 - 8]
                if hit:
                    print(f"{sid}: dây #{pth['id']} chạy xuyên #{it['id']} quanh ({hit[0][0]:.0f},{hit[0][1]:.0f}) — "
                          "dời dây ra mép vật, hoặc data-overlap-ok trên path nếu cố ý (gạch ngang)")
                    bad += 1
    print("layout: OK" if not bad else f"layout: {bad} chỗ cần sửa")
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()
