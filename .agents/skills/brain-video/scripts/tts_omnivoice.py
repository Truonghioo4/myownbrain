"""Worker OmniVoice: chạy bằng python của venv OmniVoice. Clone giọng từ ref_audio của kênh.
MPS bắt buộc float32 — float16 làm segfault (mã 139) trên Apple Silicon."""
import json
import os
import sys

import soundfile as sf
import torch
from omnivoice import OmniVoice

job = json.load(open(sys.argv[1], encoding="utf-8"))
c = job["config"]
ref = c["ref_audio"]
if not os.path.isabs(ref):
    cand = [os.path.join(job["vdir"], "assets", "voices", os.path.basename(ref)),
            os.path.join(job["vdir"], ref),
            os.path.expanduser(os.path.join("~/Workspaces/hyperframes-videos", ref))]
    ref = next((p for p in cand if os.path.exists(p)), cand[0])
if not os.path.exists(ref):
    sys.exit(f"thiếu file giọng mẫu {ref} — thu 3–10 giây giọng tiếng Anh vào brand/voices/en-ref.wav")
model = OmniVoice.from_pretrained(c["model"], device_map=c.get("device_map", "mps"), dtype=torch.float32)
for j in job["jobs"]:
    # ref_text null → OmniVoice tự chép lời file mẫu bằng Whisper (tải thêm model lần đầu).
    out = model.generate(text=j["text"], language="en", ref_audio=ref, ref_text=c.get("ref_text"))
    sf.write(j["out"], out[0], c.get("sample_rate", 24000))
    print("ok", j["id"], flush=True)
