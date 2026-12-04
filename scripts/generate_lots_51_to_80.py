import asyncio
import hashlib
import json
import os
import sys
from datetime import datetime, timezone
import edge_tts

if sys.stdout.encoding != 'utf-8':
    try:
        sys.stdout.reconfigure(encoding='utf-8', errors='replace')
    except Exception:
        pass

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PHRASES_PATH = os.path.join(BASE_DIR, "assets", "data", "phrases.json")
MEDIA_DIR = os.path.join(BASE_DIR, "assets", "media")
AUDIO_DIR = os.path.join(MEDIA_DIR, "audio")
MANIFEST_PATH = os.path.join(MEDIA_DIR, "manifest.json")

LOT_METADATA = {
    51: {"title_de": "Redewendungen & Reaktionen", "title_fr": "Expressions & réactions", "title_ar": "تعابير وردود فعل"},
    52: {"title_de": "Sprichwörter & Temperament", "title_fr": "Proverbes & tempérament", "title_ar": "أمثال ومزاج"},
    53: {"title_de": "Alltagsausdrücke", "title_fr": "Expressions du quotidien", "title_ar": "تعابير الحياة اليومية"},
    54: {"title_de": "Klartext im Alltag", "title_fr": "Parler franc au quotidien", "title_ar": "الكلام الصريح في الحياة اليومية"},
    55: {"title_de": "Stress, Erschöpfung & Geduld", "title_fr": "Stress, fatigue & patience", "title_ar": "التوتر والتعب والصبر"},
    56: {"title_de": "Überraschung & Missverständnisse", "title_fr": "Surprises & malentendus", "title_ar": "المفاجآت وسوء الفهم"},
    57: {"title_de": "Ausreden & Eile", "title_fr": "Excuses & précipitation", "title_ar": "الأعذار والعجلة"},
    58: {"title_de": "Jetzt reicht's!", "title_fr": "Ça suffit maintenant !", "title_ar": "لقد طفح الكيل!"},
    59: {"title_de": "Quatsch & Erstaunen", "title_fr": "Bêtises & stupéfaction", "title_ar": "كلام فارغ وذهول"},
    60: {"title_de": "Fehler & Absagen", "title_fr": "Erreurs & refus", "title_ar": "أخطاء ورفض"},
    61: {"title_de": "Laune & Pläne", "title_fr": "Humeur & projets", "title_ar": "المزاج والخطط"},
    62: {"title_de": "Gefühle & Alltag", "title_fr": "Émotions & quotidien", "title_ar": "المشاعر والحياة اليومية"},
    63: {"title_de": "Anspielungen & Menschen", "title_fr": "Sous-entendus & relations", "title_ar": "التلميحات والعلاقات"},
    64: {"title_de": "Meinungen & Verliebtheit", "title_fr": "Opinions & amour", "title_ar": "الآراء والحب"},
    65: {"title_de": "Charaktertypen & Sprüche", "title_fr": "Traits de caractère", "title_ar": "الطباع والأمثال"},
    66: {"title_de": "Gewohnheiten & Geschick", "title_fr": "Habitudes & débrouillardise", "title_ar": "العادات والمهارة"},
    67: {"title_de": "Klassische Sprichwörter", "title_fr": "Proverbes allemands classiques", "title_ar": "أمثال ألمانية كلاسيكية"},
    68: {"title_de": "An der Bar", "title_fr": "Au bar", "title_ar": "في البار"},
    69: {"title_de": "Getränke & im Restaurant", "title_fr": "Boissons & arrivée au restaurant", "title_ar": "المشروبات والوصول إلى المطعم"},
    70: {"title_de": "Bestellen & Bezahlen", "title_fr": "Commander & payer", "title_ar": "الطلب والدفع"},
    71: {"title_de": "Im Büro & Fristen", "title_fr": "Au bureau & délais", "title_ar": "في المكتب والمواعيد النهائية"},
    72: {"title_de": "Arbeit & im Stadion", "title_fr": "Travail & au stade", "title_ar": "العمل وفي الملعب"},
    73: {"title_de": "Fußball & am Schalter", "title_fr": "Football & au guichet", "title_ar": "كرة القدم وفي شباك التذاكر"},
    74: {"title_de": "Post & Behörden", "title_fr": "Poste & administration", "title_ar": "البريد والإدارات"},
    75: {"title_de": "Auf dem Markt", "title_fr": "Au marché", "title_ar": "في السوق"},
    76: {"title_de": "Preise & Diskussionen", "title_fr": "Prix & débats", "title_ar": "الأسعار والنقاشات"},
    77: {"title_de": "Argumente & Gefühle", "title_fr": "Arguments & sentiments", "title_ar": "الحجج والمشاعر"},
    78: {"title_de": "Liebe & Beziehung", "title_fr": "Amour & relation", "title_ar": "الحب والعلاقة"},
    79: {"title_de": "Telefonate mit Freunden", "title_fr": "Appels entre amis", "title_ar": "مكالمات مع الأصدقاء"},
    80: {"title_de": "Auf der Party", "title_fr": "À la fête", "title_ar": "في الحفلة"},
}


def get_mp3_duration_ms(data: bytes) -> int:
    pos = 0
    total_frames = 0
    samples_per_frame = 576
    sample_rate = 24000
    while pos < len(data) - 4:
        if data[pos] == 0xFF and (data[pos + 1] & 0xE0) == 0xE0:
            b1, b2 = data[pos + 1], data[pos + 2]
            version_bits = (b1 >> 3) & 0x03
            bitrate_idx = (b2 >> 4) & 0x0F
            sr_idx = (b2 >> 2) & 0x03
            padding = (b2 >> 1) & 0x01

            if version_bits == 3:
                srs = [44100, 48000, 32000]
                rates = [0, 32, 40, 48, 56, 64, 80, 96, 112, 128, 160, 192, 224, 256, 320, 0]
                samples_per_frame = 1152
                coeff = 144
            else:
                srs = [22050, 24000, 16000]
                rates = [0, 8, 16, 24, 32, 40, 48, 56, 64, 80, 96, 112, 128, 144, 160, 0]
                samples_per_frame = 576
                coeff = 72

            if sr_idx < len(srs) and bitrate_idx < len(rates) and rates[bitrate_idx] > 0:
                sr = srs[sr_idx]
                sample_rate = sr
                br = rates[bitrate_idx] * 1000
                frame_len = int((coeff * br // sr) + padding)
                total_frames += 1
                pos += frame_len
            else:
                pos += 1
        else:
            pos += 1
    if total_frames == 0 or sample_rate == 0:
        return 0
    return int(total_frames * (samples_per_frame / sample_rate) * 1000)


async def synthesize_line(text: str, voice: str, rate: str, sem: asyncio.Semaphore) -> bytes:
    async with sem:
        comm = edge_tts.Communicate(text, voice, rate=rate)
        data = bytearray()
        async for chunk in comm.stream():
            if chunk["type"] == "audio":
                data.extend(chunk["data"])
        return bytes(data)


async def generate_lot_dialogue(lot_id: int, phrases_subset: list, manifest: dict, sem: asyncio.Semaphore):
    meta = LOT_METADATA.get(lot_id, {
        "title_de": f"Gespräch Lot {lot_id}",
        "title_fr": f"Dialogue du Lot {lot_id}",
        "title_ar": f"محادثة المجموعة {lot_id}",
    })

    lignes = []
    for i, p in enumerate(phrases_subset):
        locuteur = "Conrad" if i % 2 == 0 else "Katja"
        lignes.append({
            "locuteur": locuteur,
            "de": p["de_parle"],
            "ar": p["ar"],
            "fr": p["fr"],
            "debut_ms": 0,
            "fin_ms": 0,
            "phrase_id": p["id"],
        })

    # Synthesize normal and slow lines in parallel for this lot
    norm_tasks = [
        synthesize_line(
            line["de"],
            "de-DE-ConradNeural" if line["locuteur"] == "Conrad" else "de-DE-KatjaNeural",
            "+0%",
            sem,
        )
        for line in lignes
    ]
    slow_tasks = [
        synthesize_line(
            line["de"],
            "de-DE-ConradNeural" if line["locuteur"] == "Conrad" else "de-DE-KatjaNeural",
            "-20%",
            sem,
        )
        for line in lignes
    ]

    norm_chunks, slow_chunks = await asyncio.gather(
        asyncio.gather(*norm_tasks),
        asyncio.gather(*slow_tasks),
    )

    combined_audio = bytearray()
    current_ms = 0
    for line, chunk in zip(lignes, norm_chunks):
        chunk_ms = get_mp3_duration_ms(chunk)
        line["debut_ms"] = current_ms
        current_ms += chunk_ms
        line["fin_ms"] = current_ms
        combined_audio.extend(chunk)

    combined_slow = bytearray()
    for chunk in slow_chunks:
        combined_slow.extend(chunk)

    dur_s = round(current_ms / 1000.0, 1)
    size_bytes = len(combined_audio)
    checksum = hashlib.sha256(combined_audio).hexdigest()
    slow_checksum = hashlib.sha256(combined_slow).hexdigest()

    audio_file = f"lot_{lot_id:03d}_dialogue.mp3"
    slow_file = f"lot_{lot_id:03d}_dialogue_slow.mp3"
    json_file = f"lot_{lot_id:03d}_dialogue.json"

    with open(os.path.join(AUDIO_DIR, audio_file), "wb") as f:
        f.write(combined_audio)
    with open(os.path.join(AUDIO_DIR, slow_file), "wb") as f:
        f.write(combined_slow)

    dialogue_data = {
        "lot_id": lot_id,
        "type": "dialogue",
        "title_de": meta["title_de"],
        "title_ar": meta["title_ar"],
        "title_fr": meta["title_fr"],
        "lignes": lignes,
    }
    with open(os.path.join(MEDIA_DIR, json_file), "w", encoding="utf-8") as f:
        json.dump(dialogue_data, f, indent=2, ensure_ascii=False)

    manifest["contents"] = [
        c for c in manifest["contents"]
        if not (c.get("lot_id") == lot_id and c.get("type") == "dialogue")
    ]
    manifest["contents"].append({
        "lot_id": lot_id,
        "type": "dialogue",
        "audio_file": audio_file,
        "audio_slow_file": slow_file,
        "content_json_file": json_file,
        "duration_seconds": max(1, int(round(dur_s))),
        "size_bytes": size_bytes,
        "checksum": checksum,
        "checksum_slow": slow_checksum,
        "version": 1,
        "statut_licence": "approuve",
        "source": "Voix natives de-DE-ConradNeural & de-DE-KatjaNeural",
        "created_at": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "title_de": meta["title_de"],
        "title_ar": meta["title_ar"],
        "title_fr": meta["title_fr"],
    })
    print(f"[OK] Lot {lot_id:02d} ({len(lignes)} phrases): {dur_s}s, {size_bytes} bytes")


async def main():
    with open(PHRASES_PATH, "r", encoding="utf-8") as f:
        all_phrases = json.load(f)
    with open(MANIFEST_PATH, "r", encoding="utf-8") as f:
        manifest = json.load(f)

    os.makedirs(AUDIO_DIR, exist_ok=True)
    sem = asyncio.Semaphore(10)
    total_lots = (len(all_phrases) + 9) // 10  # 80

    for lot_id in range(51, total_lots + 1):
        start = (lot_id - 1) * 10
        end = start + 10
        phrases_subset = all_phrases[start:end]
        if not phrases_subset:
            continue
        await generate_lot_dialogue(lot_id, phrases_subset, manifest, sem)

    with open(MANIFEST_PATH, "w", encoding="utf-8") as f:
        json.dump(manifest, f, indent=2, ensure_ascii=False)

    print(f"\n>>> LOTS 51 A {total_lots} GENERES AVEC SUCCES ! <<<")


if __name__ == "__main__":
    asyncio.run(main())
