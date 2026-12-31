"""Build the portable listening copy from the finished album."""
from pathlib import Path
import json
import wave
import zipfile

src = Path(__file__).resolve().parent
game = src.parents[1]
out = game / "Preview/Seri"
items = json.loads((src / "album.json").read_text("utf-8"))
assert len({entry[0] for entry in items}) == 21
playlist = []
total = 0
archive = out / "Album-MP3.zip"
with zipfile.ZipFile(archive, "w", compression=zipfile.ZIP_STORED) as z:
    for i, (name, title, _, artist) in enumerate(items, start=1):
        for file in [src / (name + ".wav"), src / (name + ".dat"), game / "Sunete" / (name + ".ogg")]:
            assert file.stat().st_size > 0
        with wave.open(str(out / (name + ".wav")), "rb") as audio:
            seconds = audio.getnframes() / audio.getframerate()
            assert audio.getnchannels() == 2 and seconds > 60
        total += seconds
        mp3 = out / (name + ".mp3")
        assert mp3.stat().st_size > 1000000
        stem = f"{i:02} - {artist} - {title}".replace("?", "")
        z.write(mp3, stem + ".mp3")
        m, s = divmod(round(seconds), 60)
        playlist.append(f"{i:02}   {m:02}:{s:02}   {artist} · {title}")
    m, s = divmod(round(total), 60)
    data = f"Pălmuța · A doua seară\n{len(playlist)} piese · {m}:{s:02}\n\n" + "\n".join(playlist) + "\n"
    z.writestr("Piese.txt", data.encode("utf-8-sig"))
with zipfile.ZipFile(archive) as z:
    assert z.testzip() is None and len(z.namelist()) == len(items)+1
print(len(items), "MP3, WAV, OGG verified, zip bytes", archive.stat().st_size, "time", m, s)
