"""Review outputs for the trailer MP4s (store/trailer/video/): a poster frame PNG per format and a contact sheet
of one frame per second (at n + 0.5 s) with timecodes.

  py tools/trailer/review.py [file.mp4 ...]     default: every idle_cultivation_trailer_*.mp4 in store/trailer/video/

Writes <name>_poster.png (the end card at full size, before the fade) and <name>_contact.jpg next to each video.
"""
import glob, os, subprocess, sys, tempfile
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "store", "trailer", "video")


def ffmpeg():
    if os.environ.get("FFMPEG"):
        return os.environ["FFMPEG"]
    base = os.path.join(os.environ.get("LOCALAPPDATA", ""), "Microsoft", "WinGet", "Packages")
    for f in glob.glob(os.path.join(base, "Gyan.FFmpeg*", "*", "bin", "ffmpeg.exe")):
        return f
    return "ffmpeg"


def probe_dur(f):
    fp = ffmpeg().replace("ffmpeg.exe", "ffprobe.exe") if ffmpeg().endswith(".exe") else "ffprobe"
    r = subprocess.run([fp, "-v", "error", "-show_entries", "format=duration", "-of", "default=nw=1:nk=1", f], capture_output=True, text=True)
    return float(r.stdout.strip())


def grab(f, t, dst):
    subprocess.run([ffmpeg(), "-y", "-loglevel", "error", "-ss", f"{t:.3f}", "-i", f, "-frames:v", "1", dst], check=True)


def review(f):
    name = os.path.splitext(os.path.basename(f))[0]
    dur = probe_dur(f)
    poster_t = dur - 1.6 if dur > 10 else dur / 2
    grab(f, poster_t, os.path.join(OUT, name + "_poster.png"))
    tmp = tempfile.mkdtemp()
    times = [k + 0.5 for k in range(int(dur))]
    ims = []
    for t in times:
        p = os.path.join(tmp, f"{t:05.1f}.png")
        grab(f, t, p)
        ims.append(Image.open(p).convert("RGB"))
    w, h = ims[0].size
    cols = 6 if w > h else 10
    tw = 480 if w > h else 270
    th = round(h * tw / w)
    rows = (len(ims) + cols - 1) // cols
    pad, lab = 8, 26
    sheet = Image.new("RGB", (cols * (tw + pad) + pad, rows * (th + lab + pad) + pad + 40), "#140A12")
    d = ImageDraw.Draw(sheet)
    try:
        font = ImageFont.truetype(os.path.join(ROOT, "game", "assets", "fonts", "Nunito-Bold.ttf"), 18)
        big = ImageFont.truetype(os.path.join(ROOT, "game", "assets", "fonts", "Nunito-ExtraBold.ttf"), 24)
    except OSError:
        font = big = ImageFont.load_default()
    d.text((pad, 8), f"{name}  ·  {w}x{h}  ·  {dur:.2f} s  ·  one frame per second (n + 0.5 s)", fill="#FFD45A", font=big)
    for i, (t, im) in enumerate(zip(times, ims)):
        x, y = pad + (i % cols) * (tw + pad), 40 + pad + (i // cols) * (th + lab + pad)
        sheet.paste(im.resize((tw, th), Image.LANCZOS), (x, y))
        d.text((x + 2, y + th + 3), f"0:{t:04.1f}", fill="#F4E6D0", font=font)
    sheet.save(os.path.join(OUT, name + "_contact.jpg"), quality=88)
    print("wrote", name + "_poster.png", "and", name + "_contact.jpg")


if __name__ == "__main__":
    files = sys.argv[1:] or sorted(f for f in glob.glob(os.path.join(OUT, "idle_cultivation_trailer_*.mp4")))
    for f in files:
        review(f)
