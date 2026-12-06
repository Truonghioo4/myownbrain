#!/usr/bin/env python3
"""Add vocabulary cards to desktop Anki using the compact Blue Glass template."""

import argparse
import base64
import hashlib
import json
import re
from html import escape, unescape
from pathlib import Path
from urllib.error import URLError
from urllib.request import Request, urlopen


ASSETS = Path(__file__).resolve().parents[1] / "assets"
MODEL = "Gen Anki Card - Compact v1"
TEMPLATE = "Nhớ nghĩa"
FIELDS = [
    "Expression", "PartOfSpeech", "IPA", "Image", "Audio", "Vietnamese",
    "Example", "ExampleVietnamese", "Hint",
]
INPUT_KEYS = {
    "expression", "kind", "ipa", "meaning", "example", "example_vi",
    "highlight", "image", "audio", "hint",
}
IMAGE_EXTENSIONS = {".png", ".jpg", ".jpeg", ".webp", ".gif"}


def api(action, **params):
    request = Request(
        "http://127.0.0.1:8765",
        data=json.dumps({"action": action, "version": 6, "params": params}).encode(),
        headers={"Content-Type": "application/json"},
    )
    try:
        with urlopen(request, timeout=30) as response:
            result = json.load(response)
    except (URLError, TimeoutError) as error:
        raise RuntimeError(f"AnkiConnect không phản hồi tại 127.0.0.1:8765 ({action}).") from error
    if result["error"] is not None:
        raise RuntimeError(f"{action}: {result['error']}")
    return result["result"]


def load_input(path):
    cards = json.loads(path.read_text(encoding="utf-8"))
    if not isinstance(cards, list) or not cards:
        raise ValueError("Cần một mảng JSON có ít nhất một thẻ.")
    for index, card in enumerate(cards, start=1):
        if not isinstance(card, dict) or set(card) - INPUT_KEYS:
            raise ValueError(f"Thẻ {index} có trường chưa được hỗ trợ.")
        if any(not isinstance(value, str) for value in card.values()):
            raise ValueError(f"Trường dữ liệu của thẻ {index} phải là chuỗi.")
        for key in card:
            card[key] = card[key].strip()
        if not card.get("expression") or not card.get("meaning"):
            raise ValueError(f"Thẻ {index} cần expression và meaning.")
        if card.get("example_vi") and not card.get("example"):
            raise ValueError(f"Thẻ {index} có bản dịch nhưng thiếu câu ví dụ.")
        if card.get("highlight") and not re.search(re.escape(card["highlight"]), card.get("example", ""), re.IGNORECASE):
            raise ValueError(f"Thẻ {index} có highlight nằm ngoài câu ví dụ.")
        for key in ("image", "audio"):
            if not card.get(key) or (key == "image" and card[key] == "glass"):
                continue
            media = (path.parent / card[key]).resolve()
            extensions = IMAGE_EXTENSIONS if key == "image" else {".mp3"}
            if not media.is_file() or media.suffix.lower() not in extensions:
                raise ValueError(f"Thẻ {index} có tệp {key} sai định dạng hoặc không tìm thấy: {media}")
            card[key] = str(media)
    return cards


def expression_key(text):
    return " ".join(unescape(text).split()).casefold()


def ensure_model():
    header = (ASSETS / "prompt.html").read_text(encoding="utf-8").rstrip()
    front = (ASSETS / "front.html").read_text(encoding="utf-8").replace("<!-- prompt -->", header)
    back = (ASSETS / "back.html").read_text(encoding="utf-8").replace("<!-- prompt -->", header)
    css = (ASSETS / "style.css").read_text(encoding="utf-8")
    if MODEL not in api("modelNames"):
        api(
            "createModel", modelName=MODEL, inOrderFields=FIELDS, css=css, isCloze=False,
            cardTemplates=[{"Name": TEMPLATE, "Front": front, "Back": back}],
        )
        return
    current = api("modelTemplates", modelName=MODEL).get(TEMPLATE, {})
    current_css = api("modelStyling", modelName=MODEL)["css"]
    if (api("modelFieldNames", modelName=MODEL) != FIELDS
        or current.get("Front", "").strip() != front.strip()
        or current.get("Back", "").strip() != back.strip()
        or current_css.strip() != css.strip()):
        raise RuntimeError(f"Note type {MODEL!r} đã khác template của skill.")


def note_data(card, deck):
    example = card.get("example", "")
    highlight = card.get("highlight", "")
    match = re.search(re.escape(highlight), example, re.IGNORECASE) if highlight else None
    markup = escape(example)
    if match:
        markup = f"{escape(example[:match.start()])}<strong>{escape(match[0])}</strong>{escape(example[match.end():])}"
    hint = card.get("hint") or ("Cụm này nghĩa là gì?" if " " in card["expression"] else "Từ này nghĩa là gì?")
    return {
        "deckName": deck,
        "modelName": MODEL,
        "options": {
            "allowDuplicate": False,
            "duplicateScope": "deck",
            "duplicateScopeOptions": {"deckName": deck, "checkChildren": False, "checkAllModels": False},
        },
        "fields": {
            "Expression": escape(card["expression"]),
            "PartOfSpeech": escape(card.get("kind", "")),
            "IPA": escape(card.get("ipa", "")),
            "Image": "",
            "Audio": "",
            "Vietnamese": escape(card["meaning"]),
            "Example": markup,
            "ExampleVietnamese": escape(card.get("example_vi", "")),
            "Hint": escape(hint),
        },
        "tags": ["gen-anki-card"],
    }


def send_media(path):
    data = path.read_bytes()
    if not data:
        raise ValueError(f"Tệp media rỗng: {path}")
    name = f"gac-{hashlib.sha256(data).hexdigest()[:24]}{path.suffix.lower()}"
    actual = api("storeMediaFile", filename=name, data=base64.b64encode(data).decode(), deleteExisting=False)
    if not actual:
        raise RuntimeError(f"Không nhận được tên media từ Anki: {name}")
    return actual


def quote_search(value):
    return '"' + value.replace("\\", "\\\\").replace('"', '\\"') + '"'


def disable_autoplay(deck):
    original = api("getDeckConfig", deck=deck)
    if not original or not isinstance(original.get("autoplay"), bool):
        raise RuntimeError(f"Không đọc được cài đặt audio của deck {deck!r}.")
    if not original["autoplay"]:
        return
    name = f"{deck} - Tap audio"
    preset_id = api("cloneDeckConfigId", name=name, cloneFrom=original["id"])
    if not preset_id:
        raise RuntimeError(f"Không tạo được preset riêng cho {deck!r}.")
    preset = {**original, "id": preset_id, "name": name, "autoplay": False}
    if not api("saveDeckConfig", config=preset):
        raise RuntimeError(f"Không lưu được preset audio cho {deck!r}.")
    if not api("setDeckConfigId", decks=[deck], configId=preset_id):
        raise RuntimeError(f"Không gắn được preset audio cho {deck!r}.")
    current = api("getDeckConfig", deck=deck)
    if current.get("id") != preset_id or current.get("autoplay") is not False:
        raise RuntimeError(f"Deck {deck!r} chưa xác nhận tắt tự phát âm thanh.")


def add_cards(cards, deck, tap_audio=False):
    api("version")
    is_new_deck = deck not in api("deckNames")
    api("createDeck", deck=deck)
    ensure_model()
    if is_new_deck or tap_audio:
        disable_autoplay(deck)
    query = f"deck:{quote_search(deck)} note:{quote_search(MODEL)}"
    ids = api("findNotes", query=query)
    existing = api("notesInfo", notes=ids) if ids else []
    seen = {expression_key(note["fields"]["Expression"]["value"]) for note in existing}
    pending, skipped = [], []
    for card in cards:
        key = expression_key(card["expression"])
        if key in seen:
            skipped.append(card["expression"])
        else:
            seen.add(key)
            pending.append((card, note_data(card, deck)))
    probes = api("canAddNotesWithErrorDetail", notes=[note for _, note in pending]) if pending else []
    if len(probes) != len(pending):
        raise RuntimeError("Anki trả thiếu kết quả kiểm tra thẻ.")
    for (card, _), probe in zip(pending, probes):
        if not probe.get("canAdd"):
            raise RuntimeError(f"Anki từ chối {card['expression']!r}: {probe.get('error')}")
    for card, note in pending:
        image = card.get("image")
        if image:
            image_path = ASSETS / "blue-glass.png" if image == "glass" else Path(image)
            name = send_media(image_path)
            note["fields"]["Image"] = f'<img src="{escape(name, quote=True)}" alt="">'
        if card.get("audio"):
            note["fields"]["Audio"] = f"[sound:{send_media(Path(card['audio']))}]"
    created = api("addNotes", notes=[note for _, note in pending]) if pending else []
    if len(created) != len(pending):
        raise RuntimeError("Anki trả số noteId không khớp số thẻ gửi. Kiểm tra deck trước khi chạy lại.")
    result = {
        "deck": deck,
        "added": [{"text": card["expression"], "noteId": note_id} for (card, _), note_id in zip(pending, created)],
        "skippedDuplicates": skipped,
    }
    print(json.dumps(result, ensure_ascii=False, indent=2))
    if any(note_id is None for note_id in created):
        raise RuntimeError("Anki chỉ thêm được một phần. Kiểm tra noteId trước khi chạy lại.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("cards", type=Path)
    parser.add_argument("--deck", required=True)
    parser.add_argument("--dry-run", action="store_true", help="Chỉ kiểm tra JSON và đường dẫn media.")
    parser.add_argument("--tap-audio", action="store_true", help="Tắt tự phát âm thanh bằng preset riêng cho deck có sẵn.")
    args = parser.parse_args()
    try:
        cards = load_input(args.cards.resolve())
        if args.dry_run:
            print(json.dumps({"deck": args.deck, "validated": [card["expression"] for card in cards]}, ensure_ascii=False))
        else:
            add_cards(cards, args.deck, args.tap_audio)
    except (ValueError, RuntimeError, OSError) as error:
        parser.exit(1, f"{error}\n")


if __name__ == "__main__":
    main()
