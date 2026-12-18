"""Worker VieNeu-TTS: chạy bằng python của môi trường VieNeu. Đọc jobs.json do voice.py ghi."""
import json
import sys

import onnxruntime

# onnxruntime >= 1.23 chặn file .data nằm ngoài thư mục model, mà cache HuggingFace để .onnx và .data ở
# hai blob khác nhau → "External data path escapes model directory". Báo rõ thay vì để traceback.
if tuple(int(x) for x in onnxruntime.__version__.split(".")[:2]) >= (1, 23):
    sys.exit(f"onnxruntime {onnxruntime.__version__} không nạp được model VieNeu từ cache HuggingFace. "
             "Ghim bản cũ: uv tool install vieneu --python 3.12 --with \"onnxruntime==1.22.1\" --reinstall")

from vieneu import Vieneu  # noqa: E402

job = json.load(open(sys.argv[1], encoding="utf-8"))
voice = job["config"]["voice"]
tts = Vieneu()
for j in job["jobs"]:
    tts.save(tts.infer(j["text"], voice=voice), j["out"])
    print("ok", j["id"], flush=True)
