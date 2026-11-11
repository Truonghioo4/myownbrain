#!/usr/bin/env python3
"""Căn thời gian: từ audio/manifest.json sinh phụ đề, thẻ audio, độ dài video, timeline.json.

Dùng: python3 timing.py <video-dir>
Ghi:  <dir>/words.json, <dir>/timeline.json; sửa các khối CAPTIONS / CAPANIM / AUDIO
      và data-duration của #root, #title trong <dir>/index.html.

Mốc đầu–cuối từng câu là chính xác (cộng dồn độ dài WAV). Trong một câu, mốc từng từ được
chia theo trọng số (âm tiết với tiếng Việt, cụm nguyên âm với tiếng Anh, cộng thêm nghỉ ở dấu
câu) — đủ cho phụ đề cụm 3–5 từ. Đánh dấu từ khoá trong cột caption bằng **từ** (vàng),
++từ++ (xanh lá, đúng), --từ-- (đỏ, sai), ^^từ^^ (cyan, đang nói tới).
"""
import html
import json
import re
import sys
import unicodedata
from pathlib import Path

TAIL = 0.8          # giữ khung cuối sau câu cuối
MAX_WORDS = 6       # phụ đề dọc: tối đa ~6 từ mỗi nhóm
MIN_WORDS = 3
MAX_CHARS = 26      # dải 900 px, chữ 58 px đậm ≈ 26–28 ký tự/dòng; quá là gãy dòng (đo trên video thread-java)
MERGE_SLACK = 2     # nhóm ngắn được nhập vào nhóm trước nếu tổng không quá MAX_CHARS + MERGE_SLACK
MIN_GROUP_SEC = 1.2  # nhóm ngắn hơn thì gộp, tránh nháy
MARK = {"**": "k", "++": "ok", "--": "bad", "^^": "f"}


def tokens(caption):
    """Tách caption thành [(chữ hiển thị, class màu|None)] theo khoảng trắng, giữ dấu đánh từ khoá.
    Từ bọc backtick (`count++`, `i--`) giữ nguyên ký tự, tô cyan — để code không bị đọc nhầm thành dấu màu."""
    out, cls = [], None
    for raw in unicodedata.normalize("NFC", caption).split():
        code = re.match(r"^`(.+)`([.,;:?!…]*)$", raw)
        if code:
            out.append((code.group(1) + code.group(2), "f"))
            continue
        word = raw
        opened = None
        for m, c in MARK.items():
            if word.startswith(m):
                cls, opened, word = c, m, word[len(m):]
                break
        closing = False
        for m in MARK:
            if m in word:
                word = word.replace(m, "")
                closing = True
        out.append((word, cls))
        if closing:
            cls = None
    return [(w, c) for w, c in out if w]


def weight(word, lang):
    core = re.sub(r"[^\wÀ-ỹ]", "", word, flags=re.UNICODE)
    if lang == "en":
        w = max(1, len(re.findall(r"[aeiouy]+", core.lower())))
    else:
        w = 1.0 if core else 0.2
    if re.search(r"[,;:]$", word):
        w += 0.6
    elif re.search(r"[.?!…]$", word):
        w += 0.9
    return w


def main():
    global MAX_WORDS, MAX_CHARS
    vdir = Path(sys.argv[1]).expanduser().resolve()
    vj = vdir / "video.json"
    if vj.exists() and json.loads(vj.read_text(encoding="utf-8")).get("format") == "wide":
        MAX_WORDS, MAX_CHARS = 10, 50  # khung ngang: dải phụ đề rộng 1600 px, chữ 46 px
    man = json.loads((vdir / "audio" / "manifest.json").read_text(encoding="utf-8"))
    lang = man["lang"]
    total_video = round(man["total"] + TAIL, 2)

    words, sentences = [], []
    for line in man["lines"]:
        toks = tokens(line["caption"])
        ws = [weight(w, lang) for w, _ in toks]
        span = line["end"] - line["start"]
        t = line["start"]
        first = len(words)
        for (w, c), wt in zip(toks, ws):
            d = span * wt / sum(ws)
            words.append({"text": w, "cls": c, "start": round(t, 3), "end": round(t + d, 3), "line": line["id"]})
            t += d
        sentences.append({"id": line["id"], "start": line["start"], "end": line["end"],
                          "text": line["text"], "words": [first, len(words) - 1]})

    # Nhóm phụ đề: ngắt ở cuối câu, ở dấu phẩy khi nhóm đã đủ 2 từ, hoặc khi chạm giới hạn.
    groups, cur = [], []
    for i, w in enumerate(words):
        # Từ sắp thêm làm dòng vượt bề ngang → ngắt trước nó (kể cả giữa cụm tô màu): gãy dòng xấu hơn tách cụm.
        if cur and cur[-1]["line"] == w["line"] and sum(len(x["text"]) + 1 for x in cur) + len(w["text"]) > MAX_CHARS + MERGE_SLACK:
            groups.append(cur)
            cur = []
        cur.append(w)
        last_in_line = i == len(words) - 1 or words[i + 1]["line"] != w["line"]
        chars = sum(len(x["text"]) + 1 for x in cur)
        punct = re.search(r"[,;:.?!…]$", w["text"])
        in_mark = (not last_in_line and w["cls"] and words[i + 1]["cls"] == w["cls"]
                   and not punct and len(cur) < MAX_WORDS + 2)
        if in_mark:
            continue  # không cắt giữa cụm từ khoá
        if last_in_line or len(cur) >= MAX_WORDS or chars >= MAX_CHARS or (punct and len(cur) >= MIN_WORDS):
            groups.append(cur)
            cur = []
    # Nhóm quá ngắn (≤2 từ hoặc < MIN_GROUP_SEC) thì nhập vào nhóm trước cùng câu nếu còn chỗ.
    merged = []
    for g in groups:
        short = len(g) <= 2 or (g[-1]["end"] - g[0]["start"]) < MIN_GROUP_SEC
        if (merged and short and merged[-1][-1]["line"] == g[0]["line"]
                and len(merged[-1]) + len(g) <= MAX_WORDS + 2
                and sum(len(x["text"]) + 1 for x in merged[-1] + g) <= MAX_CHARS + MERGE_SLACK):
            merged[-1].extend(g)
        else:
            merged.append(g)
    groups = merged

    cap_html, cap_js = [], []
    for n, g in enumerate(groups, 1):
        gid = f"c{n:03d}"
        start = max(0.1, g[0]["start"] - 0.05)
        nxt = groups[n][0]["start"] - 0.05 if n < len(groups) else total_video
        same_line_next = n < len(groups) and groups[n][0]["line"] == g[-1]["line"]
        end = nxt if same_line_next else min(g[-1]["end"] + 0.2, nxt, total_video)
        dur = round(max(0.3, end - start), 3)
        inner = " ".join(
            f'<span class="{w["cls"]}">{html.escape(w["text"])}</span>' if w["cls"] else html.escape(w["text"])
            for w in g)
        cap_html.append(
            f'        <div id="{gid}" class="clip cap" data-start="{start:.3f}" data-duration="{dur:.3f}" '
            f'data-track-index="5"><div class="ct" id="{gid}t">{inner}</div></div>')
        # Nhóm sau thay chỗ nhóm trước, không mờ đi giữa hai nhóm (mờ ra rồi mờ vào = nháy mỗi giây).
        # Chỉ nhóm đầu câu mới hiện dần nhẹ; nhóm nối tiếp trong cùng câu đổi chữ tại chỗ.
        first_in_line = n == 1 or groups[n - 2][-1]["line"] != g[0]["line"]
        if first_in_line:
            cap_js.append(
                f'      tl.fromTo("#{gid}t", {{ opacity: 0, y: 6 }}, {{ opacity: 1, y: 0, duration: 0.18, ease: "power2.out" }}, {start:.3f});')
        for w in g:
            w["group"] = gid

    audio = [f'      <audio id="narration" class="clip" src="{man["narration"]}" data-start="0" '
             f'data-duration="{man["total"]:.3f}" data-track-index="9" data-volume="1"></audio>']
    # SFX: <dir>/sfx.json = [{"at": 2.0, "s": "pop"}, …] — tên trong assets/sfx (pop, click, tick, ok, bad,
    # whoosh, glitch). pop/whoosh tự xoay vòng giữa 2 bản để không lặp y hệt. Đặt trễ 1 khung sau hình.
    sfx_file = vdir / "sfx.json"
    if sfx_file.exists():
        import subprocess
        alt = {"pop": ["pop", "pop2"], "whoosh": ["whoosh", "whoosh2"]}
        turn = {}
        for i, e in enumerate(sorted(json.loads(sfx_file.read_text(encoding="utf-8")), key=lambda e: e["at"]), 1):
            name = e["s"]
            if name in alt:
                k = turn.get(name, 0); turn[name] = k + 1
                name = alt[name][k % 2]
            src = vdir / "assets" / "sfx" / f"{name}.wav"
            if not src.exists():
                raise SystemExit(f"sfx.json: không có assets/sfx/{name}.wav")
            dur = float(subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0",
                                        str(src)], capture_output=True, text=True).stdout)
            at = min(float(e["at"]) + 0.033, total_video - dur)
            vol = e.get("vol", 0.35)  # 0,5 đẩy bản mix lên quá −14 LUFS
            audio.append(f'      <audio id="fx{i:02d}" class="clip" src="assets/sfx/{name}.wav" data-start="{at:.3f}" '
                         f'data-duration="{dur:.3f}" data-track-index="{11 + i % 3}" data-volume="{vol}"></audio>')

    for ext in ("mp3", "wav", "m4a"):
        music = vdir / "assets" / f"music.{ext}"
        if music.exists():
            audio.append(f'      <audio id="music" class="clip" src="assets/music.{ext}" data-start="0" '
                         f'data-duration="{total_video:.3f}" data-track-index="10" data-volume="0.14" '
                         f'data-fade-out="1"></audio>')
            break

    page = (vdir / "index.html").read_text(encoding="utf-8")

    def block(page, name, body, js=False):
        if js:
            pat = r"(/\* %s:BEGIN[^*]*\*/)(.*?)(/\* %s:END \*/)" % (name, name)
        else:
            pat = r"(<!-- %s:BEGIN[^>]*-->)(.*?)(<!-- %s:END -->)" % (name, name)
        if not re.search(pat, page, re.S):
            raise SystemExit(f"index.html thiếu khối {name}:BEGIN/END")
        indent = "      " if js else "        "
        return re.sub(pat, lambda m: m.group(1) + "\n" + "\n".join(body) + "\n" + indent + m.group(3), page, flags=re.S)

    page = block(page, "CAPTIONS", cap_html)
    page = block(page, "CAPANIM", cap_js, js=True)
    page = block(page, "AUDIO", audio)
    page = re.sub(r'(<div id="root"[^>]*data-duration=")[\d.]+(")', rf"\g<1>{total_video}\g<2>", page)
    page = re.sub(r'(<div id="title"[^>]*data-duration=")[\d.]+(")', rf"\g<1>{total_video}\g<2>", page)
    (vdir / "index.html").write_text(page, encoding="utf-8")

    (vdir / "words.json").write_text(json.dumps(words, ensure_ascii=False, indent=1), encoding="utf-8")
    timeline = {"duration": total_video, "narration_end": man["total"],
                "sentences": [{k: s[k] for k in ("id", "start", "end", "text")} for s in sentences]}
    (vdir / "timeline.json").write_text(json.dumps(timeline, ensure_ascii=False, indent=1), encoding="utf-8")

    print(f"video {total_video:.2f} s · {len(sentences)} câu · {len(groups)} nhóm phụ đề")
    for s in sentences:
        print(f"  {s['id']}  {s['start']:6.2f}–{s['end']:6.2f}")


if __name__ == "__main__":
    main()
