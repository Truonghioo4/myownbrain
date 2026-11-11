#!/usr/bin/env python3
"""Sinh HTML tĩnh cho cảnh. In ra stdout để dán vào cảnh. Toạ độ tính trong sân khấu
(dọc 1080×690, ngang 1920×900).

  python3 fx.py icon <tên> --id s1-key [--size 220] [--x 430] [--y 40] [--color key|ok|bad|focus|text|muted]
  python3 fx.py dots --id s1-dots --n 36 --area x,y,w,h [--to x,y] [--color focus] [--seed 1]
  python3 fx.py phone --id s1-ph [--x 310 --y 0 --w 460 --h 660] [--clock 02:00] --notif "Tiêu đề|Dòng phụ" [--notif …] [--bad 2] [--newest-top] [--icon thumbs-up]
  python3 fx.py timer --id s2-t [--x 0 --y 0 --size 150] [--secs 5]
  python3 fx.py reveal --id s4-rv --l1 "TRẢ 200 TRƯỚC," --l2 "XỬ LÝ SAU" [--color ok] [--y 140] [--w 1080] [--s1 80 --s2 150]
  python3 fx.py tile --id s3-t1 --icon lock --color bad --x 820 --y 240 [--size 260] [--label "KHÓA"]   (khung ngang)
  python3 fx.py list

icon: mọi nét có pathLength="1" để drawIcon() vẽ dần.
dots: hạt đặt ngẫu nhiên có seed (tất định); --to cho mỗi hạt data-dx/dy để flowDots() bay về một điểm.
phone: thông báo id <id>-n1, -n2… ẩn sẵn — hiện bằng notify(); --bad N tô đỏ thông báo thứ N.
       Mặc định xếp từ trên xuống (n1 trên cùng, không cần shove). --newest-top: mọi thông báo cùng một chỗ,
       cái mới chen lên trên — gọi shove() cho các cái cũ đúng lúc notify() cái mới.
       --icon <tên Lucide>: icon trong ô xanh của thông báo (mặc định lịch — đổi cho đúng nghĩa: thumbs-up, mail…).
timer: số <id> .d0…dN, ✓ .d.ok, ✗ .d.bad — chạy bằng countdown(), chốt bằng timerEnd().
reveal: mỗi từ một span .w — hiện bằng reveal(). --w = bề ngang sân khấu (ngang: 1920).
tile: ô icon kiểu Sydexa — glyph trắng <id>-i trong ô viền màu; --label đặt nhãn <id>-lb cùng màu dưới ô.
       Hiện: pop(ô) rồi drawIcon(ô) — vẽ nét glyph trong ô.
"""
import argparse
import html
import random
import re
import sys
from pathlib import Path

CAL = ('<svg viewBox="0 0 24 24"><rect x="3.5" y="5" width="17" height="15" rx="3"/>'
       '<path d="M3.5 10h17M8 3v4M16 3v4M9 15l2 2 4-4"/></svg>')

ICONS = Path(__file__).resolve().parent.parent / "template" / "assets" / "icons"
SHAPES = ("path", "circle", "rect", "line", "polyline", "polygon", "ellipse")


def icon_body(name):
    f = ICONS / f"{name}.svg"
    if not f.exists():
        sys.exit(f"không có icon '{name}'. Xem: python3 fx.py list")
    body = re.search(r"<svg[^>]*>(.*)</svg>", f.read_text(), re.S).group(1)
    body = re.sub(r"<!--.*?-->", "", body, flags=re.S)
    body = re.sub(r"<(%s)\b" % "|".join(SHAPES), r'<\1 pathLength="1"', body)
    return " ".join(body.split())


def tile(a):
    isz = round(a.size * 0.56)
    print(f'<div class="tile {a.color}" id="{a.id}" style="left:{a.x}px;top:{a.y}px;width:{a.size}px;height:{a.size}px;">'
          f'<svg class="icon" id="{a.id}-i" viewBox="0 0 24 24" style="width:{isz}px;height:{isz}px;">{icon_body(a.icon)}</svg></div>')
    if a.label:
        print(f'<div class="label {a.color}" id="{a.id}-lb" style="position:absolute;left:{a.x - 50}px;top:{a.y + a.size + 22}px;'
              f'width:{a.size + 100}px;text-align:center;font-size:40px;">{html.escape(a.label)}</div>')


def icon(a):
    body = icon_body(a.name)
    print(f'<svg class="icon {a.color}" id="{a.id}" viewBox="0 0 24 24" '
          f'style="left:{a.x}px;top:{a.y}px;width:{a.size}px;height:{a.size}px;">{body}</svg>')


def dots(a):
    x, y, w, h = map(float, a.area.split(","))
    rnd = random.Random(a.seed)
    tx = ty = None
    if a.to:
        tx, ty = map(float, a.to.split(","))
    out = [f'<div class="dots {a.color}" id="{a.id}">']
    for i in range(a.n):
        px, py = x + rnd.random() * w, y + rnd.random() * h
        extra = f' data-dx="{tx - px:.0f}" data-dy="{ty - py:.0f}"' if tx is not None else ""
        out.append(f'<i class="pt" style="left:{px:.0f}px;top:{py:.0f}px;"{extra}></i>')
    out.append("</div>")
    print("".join(out))


def notif_icon(name):
    if not name:
        return CAL
    f = ICONS / f"{name}.svg"
    if not f.exists():
        sys.exit(f"không có icon '{name}'. Xem: python3 fx.py list")
    body = re.search(r"<svg[^>]*>(.*)</svg>", f.read_text(), re.S).group(1)
    return '<svg viewBox="0 0 24 24">' + " ".join(re.sub(r"<!--.*?-->", "", body, flags=re.S).split()) + "</svg>"


def phone(a):
    ic = notif_icon(a.icon)
    out = [f'<div class="phone" id="{a.id}" style="left:{a.x}px;top:{a.y}px;width:{a.w}px;height:{a.h}px;">',
           '<div class="notch"></div>', f'<div class="clock">{html.escape(a.clock)}</div>']
    for i, n in enumerate(a.notif or [], 1):
        title, _, sub = n.partition("|")
        cls = "notif bad" if i in (a.bad or []) else "notif"
        top = 220 if a.newest_top else 220 + (i - 1) * 112
        out.append(f'<div class="{cls}" id="{a.id}-n{i}" style="top:{top}px;"><div class="ni">{ic}</div>'
                   f'<div><div class="nt">{html.escape(title)}</div><div class="nb">{html.escape(sub)}</div></div></div>')
    out.append("</div>")
    print("".join(out))


def timer(a):
    circ = '<circle cx="50" cy="50" r="42"'
    digits = "".join(f'<div class="d d{i}" style="font-size:{round(a.size * 0.31)}px;">{i}s</div>' for i in range(a.secs + 1))
    verdicts = (f'<div class="d ok" style="font-size:{round(a.size * 0.36)}px;">✓</div>'
                f'<div class="d bad" style="font-size:{round(a.size * 0.36)}px;">✗</div>')
    print(f'<div class="timer" id="{a.id}" style="left:{a.x}px;top:{a.y}px;width:{a.size}px;height:{a.size}px;">'
          f'<svg viewBox="0 0 100 100">{circ} class="tt"/>{circ} class="tp" pathLength="1" transform="rotate(-90 50 50)"/>'
          f'{circ} class="te ok"/>{circ} class="te bad"/></svg>{digits}{verdicts}</div>')


def reveal(a):
    def words(t):
        return " ".join(f'<span class="w">{html.escape(w)}</span>' for w in t.split())
    h = round(a.s1 * 1.08 + a.s2 * 1.04) + 8
    print(f'<div class="reveal" id="{a.id}" style="left:0px;top:{a.y}px;width:{a.w}px;height:{h}px;">'
          f'<div class="l1" style="font-size:{a.s1}px;">{words(a.l1)}</div>'
          f'<div class="l2 {a.color}" style="font-size:{a.s2}px;">{words(a.l2)}</div></div>')


def main():
    p = argparse.ArgumentParser()
    sub = p.add_subparsers(dest="cmd", required=True)
    pp = sub.add_parser("phone")
    pp.add_argument("--id", required=True)
    pp.add_argument("--x", type=int, default=310)
    pp.add_argument("--y", type=int, default=0)
    pp.add_argument("--w", type=int, default=460)
    pp.add_argument("--h", type=int, default=660)
    pp.add_argument("--clock", default="02:00")
    pp.add_argument("--notif", action="append")
    pp.add_argument("--bad", type=int, action="append")
    pp.add_argument("--newest-top", action="store_true")
    pp.add_argument("--icon")
    pt = sub.add_parser("timer")
    pt.add_argument("--id", required=True)
    pt.add_argument("--x", type=int, default=0)
    pt.add_argument("--y", type=int, default=0)
    pt.add_argument("--size", type=int, default=150)
    pt.add_argument("--secs", type=int, default=5)
    pr = sub.add_parser("reveal")
    pr.add_argument("--id", required=True)
    pr.add_argument("--l1", required=True)
    pr.add_argument("--l2", required=True)
    pr.add_argument("--color", default="ok")
    pr.add_argument("--y", type=int, default=140)
    pr.add_argument("--w", type=int, default=1080)
    pr.add_argument("--s1", type=int, default=80)
    pr.add_argument("--s2", type=int, default=150)
    pl = sub.add_parser("tile")
    pl.add_argument("--id", required=True)
    pl.add_argument("--icon", required=True)
    pl.add_argument("--color", default="focus")
    pl.add_argument("--x", type=int, default=820)
    pl.add_argument("--y", type=int, default=240)
    pl.add_argument("--size", type=int, default=260)
    pl.add_argument("--label")
    pi = sub.add_parser("icon")
    pi.add_argument("name")
    pi.add_argument("--id", required=True)
    pi.add_argument("--size", type=int, default=200)
    pi.add_argument("--x", type=int, default=440)
    pi.add_argument("--y", type=int, default=40)
    pi.add_argument("--color", default="focus")
    pd = sub.add_parser("dots")
    pd.add_argument("--id", required=True)
    pd.add_argument("--n", type=int, default=36)
    pd.add_argument("--area", required=True)
    pd.add_argument("--to")
    pd.add_argument("--color", default="focus")
    pd.add_argument("--seed", type=int, default=1)
    sub.add_parser("list")
    a = p.parse_args()
    if a.cmd == "icon":
        icon(a)
    elif a.cmd == "dots":
        dots(a)
    elif a.cmd in ("phone", "timer", "reveal", "tile"):
        globals()[a.cmd](a)
    else:
        print(" ".join(sorted(f.stem for f in ICONS.glob("*.svg"))))


if __name__ == "__main__":
    main()
