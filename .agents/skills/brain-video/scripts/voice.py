#!/usr/bin/env python3
"""Tạo lời đọc cho một video: mỗi câu một WAV, cắt lặng, ghép, chuẩn hoá -16 LUFS.

Dùng: python3 voice.py <video-dir> [--only s03,s05]
Đọc:  <dir>/SCRIPT.md, <dir>/video.json (lang), <dir>/voice.json (engine theo lang)
Ghi:  <dir>/audio/lines/sNN.wav, <dir>/audio/narration.wav, <dir>/audio/manifest.json

Câu nào không đổi chữ/giọng thì dùng lại file cũ (cache theo sha256), nên sửa một câu
chỉ tạo lại đúng câu đó.
"""
import hashlib
import json
import os
import re
import subprocess
import sys
import unicodedata
from pathlib import Path

HERE = Path(__file__).resolve().parent
LEAD_IN = 0.15   # lặng đầu video: phụ đề không bắt đầu đúng 0 s
GAP = 0.28       # lặng giữa hai câu
GAP_LONG = 0.5   # lặng sau câu hỏi hoặc câu kết đoạn (kết thúc bằng ? ! hoặc …)
SR = 48000


def sh(cmd, **kw):
    r = subprocess.run(cmd, capture_output=True, text=True, **kw)
    if r.returncode != 0:
        sys.stderr.write(r.stdout[-3000:] + r.stderr[-3000:])
        raise SystemExit(f"lệnh lỗi ({r.returncode}): {' '.join(map(str, cmd))[:200]}")
    return r


def parse_script(path):
    lines = []
    for raw in path.read_text(encoding="utf-8").splitlines():
        m = re.match(r"^\s*(s\d+)\s*\|\s*(.+?)\s*$", raw)
        if not m:
            continue
        sid, rest = m.group(1), m.group(2)
        parts = [p.strip() for p in rest.split("|")]
        spoken = unicodedata.normalize("NFC", parts[0])
        caption = unicodedata.normalize("NFC", parts[1]) if len(parts) > 1 and parts[1] else spoken
        lines.append({"id": sid, "text": spoken, "caption": caption})
    ids = [l["id"] for l in lines]
    if len(ids) != len(set(ids)):
        raise SystemExit("SCRIPT.md có id câu bị trùng")
    if not lines:
        raise SystemExit("SCRIPT.md chưa có câu nào (định dạng: `s01 | câu thoại`)")
    return lines


def expand(p):
    return str(Path(os.path.expanduser(p)))


def duration(path):
    r = sh(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", str(path)])
    return float(r.stdout.strip())


def main():
    args = sys.argv[1:]
    if not args:
        raise SystemExit(__doc__)
    vdir = Path(args[0]).expanduser().resolve()
    only = set()
    if "--only" in args:
        only = set(args[args.index("--only") + 1].split(","))

    video = json.loads((vdir / "video.json").read_text(encoding="utf-8"))
    lang = video["lang"]
    cfg = json.loads((vdir / "voice.json").read_text(encoding="utf-8"))[lang]
    lines = parse_script(vdir / "SCRIPT.md")
    ldir = vdir / "audio" / "lines"
    ldir.mkdir(parents=True, exist_ok=True)

    sig = json.dumps({k: cfg.get(k) for k in ("engine", "voice", "ref_audio", "ref_text", "model")}, sort_keys=True)
    jobs = []
    for l in lines:
        key = hashlib.sha256((sig + "\n" + l["text"]).encode()).hexdigest()[:16]
        raw = ldir / f"{l['id']}.raw.wav"
        keyf = ldir / f"{l['id']}.key"
        l["_raw"], l["_key"], l["_keyf"] = raw, key, keyf
        fresh = raw.exists() and keyf.exists() and keyf.read_text().strip() == key
        if l["id"] in only or not fresh:
            jobs.append({"id": l["id"], "text": l["text"], "out": str(raw)})

    if jobs:
        jobf = vdir / "audio" / "jobs.json"
        payload = {"config": cfg, "vdir": str(vdir), "jobs": jobs}
        jobf.write_text(json.dumps(payload, ensure_ascii=False, indent=1), encoding="utf-8")
        if cfg["engine"] == "vieneu-tts":
            env = dict(os.environ, **cfg.get("env", {}))
            if cfg.get("python"):  # cài bằng `uv tool install vieneu` → gọi thẳng python của tool
                cmd = [expand(cfg["python"]), str(HERE / "tts_vieneu.py"), str(jobf)]
            else:
                cmd = ["uv", "run", "--project", expand(cfg["project"]), "python",
                       str(HERE / "tts_vieneu.py"), str(jobf)]
        elif cfg["engine"] == "omnivoice":
            env = dict(os.environ)
            cmd = [expand(cfg["python"]), str(HERE / "tts_omnivoice.py"), str(jobf)]
        else:
            raise SystemExit(f"engine lạ: {cfg['engine']}")
        print(f"tạo {len(jobs)}/{len(lines)} câu bằng {cfg['engine']} …", flush=True)
        sh(cmd, env=env)
        for l in lines:
            if any(j["id"] == l["id"] for j in jobs):
                l["_keyf"].write_text(l["_key"])
    else:
        print("không câu nào đổi, dùng lại audio cũ", flush=True)

    # Cắt lặng hai đầu từng câu, đưa về 48 kHz mono.
    trim = ("silenceremove=start_periods=1:start_threshold=-50dB:start_silence=0.03,"
            "areverse,silenceremove=start_periods=1:start_threshold=-50dB:start_silence=0.05,areverse")
    for l in lines:
        out = ldir / f"{l['id']}.wav"
        sh(["ffmpeg", "-loglevel", "error", "-y", "-i", str(l["_raw"]), "-af", trim,
            "-ar", str(SR), "-ac", "1", str(out)])
        l["file"] = str(out.relative_to(vdir))
        l["dur"] = round(duration(out), 3)

    # Ghép: lặng đầu + (câu + lặng) … bằng concat filter.
    t = LEAD_IN
    inputs = []

    def silence(sec):
        inputs.extend(["-f", "lavfi", "-t", f"{sec:.3f}", "-i", f"anullsrc=r={SR}:cl=mono"])

    silence(LEAD_IN)
    for i, l in enumerate(lines):
        l["start"] = round(t, 3)
        inputs.extend(["-i", str(vdir / l["file"])])
        t += l["dur"]
        l["end"] = round(t, 3)
        if i < len(lines) - 1:
            gap = GAP_LONG if re.search(r"[?!…]\s*$", l["text"]) else GAP
            l["pause_after"] = gap
            silence(gap)
            t += gap
    n_inputs = sum(1 for x in inputs if x == "-i")
    labels = [f"[{k}:a]" for k in range(n_inputs)]
    filters = "".join(labels) + f"concat=n={n_inputs}:v=0:a=1[out]"
    raw_mix = vdir / "audio" / "narration.raw.wav"
    sh(["ffmpeg", "-loglevel", "error", "-y", *inputs, "-filter_complex", filters, "-map", "[out]",
        "-ar", str(SR), "-ac", "1", str(raw_mix)])

    # Loudnorm hai lượt: −16 LUFS, true peak ≤ −1.5 dBTP, linear (không đổi thời gian).
    # Đo và xuất ở STEREO: bản render là stereo, file mono bị nhân đôi ra hai kênh thì to thêm đúng +3 LU
    # (đo được: lời mono −17 → render −14). Chuẩn hoá trên stereo để video ra đúng −16.
    up = "pan=stereo|c0=c0|c1=c0,"
    r = subprocess.run(["ffmpeg", "-hide_banner", "-i", str(raw_mix), "-af",
                        up + "loudnorm=I=-16:TP=-1.5:LRA=11:print_format=json", "-f", "null", "-"],
                       capture_output=True, text=True)
    meas = json.loads(re.search(r"\{[^{}]*\"input_i\"[^{}]*\}", r.stderr, re.S).group(0))
    af = (up + "loudnorm=I=-16:TP=-1.5:LRA=11:linear=true:"
          f"measured_I={meas['input_i']}:measured_TP={meas['input_tp']}:"
          f"measured_LRA={meas['input_lra']}:measured_thresh={meas['input_thresh']}:"
          f"offset={meas['target_offset']}")
    final = vdir / "audio" / "narration.wav"
    sh(["ffmpeg", "-loglevel", "error", "-y", "-i", str(raw_mix), "-af", af, "-ar", str(SR), "-ac", "2", str(final)])

    total = round(duration(final), 3)
    manifest = {
        "lang": lang, "engine": cfg["engine"], "voice": cfg.get("voice") or cfg.get("ref_audio"),
        "lead_in": LEAD_IN, "total": total, "narration": "audio/narration.wav",
        "lines": [{k: l[k] for k in ("id", "text", "caption", "file", "dur", "start", "end")}
                  | ({"pause_after": l["pause_after"]} if "pause_after" in l else {}) for l in lines],
    }
    (vdir / "audio" / "manifest.json").write_text(json.dumps(manifest, ensure_ascii=False, indent=1), encoding="utf-8")

    syl = sum(len(l["text"].split()) for l in lines)
    print(f"xong: {len(lines)} câu, {total:.2f} s, {syl} từ/âm tiết ({syl / max(total, 0.1):.1f}/s)")
    for l in lines:
        print(f"  {l['id']}  {l['start']:6.2f}–{l['end']:6.2f}  {l['text'][:70]}")
    print(f"nghe: afplay {final}")


if __name__ == "__main__":
    main()
