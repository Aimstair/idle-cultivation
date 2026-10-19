"""SVG -> PNG export through headless Chrome (renders blur filters and masks exactly as designed).

  py tools/export_png.py <manifest.txt> <out_dir> [--scale 1.0]

Manifest: one SVG path per line (relative to the repo), optionally followed by an output name
and a scale:  art/ui/hub/act_battle.svg  act_battle  1.0
Each SVG renders at its own width/height x scale (our SVGs are authored at 2x their display size).
"""
import os, re, sys, subprocess, tempfile, shutil

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CHROMES = [os.environ.get("CHROME_PATH", ""), r"C:\Program Files\Google\Chrome\Application\chrome.exe",
           r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe",
           "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"]
CHROME = next((c for c in CHROMES if c and os.path.exists(c)), None)


def size_of(svg):
    head = open(svg, encoding="utf-8").read(2000)
    w = re.search(r'\swidth="([0-9.]+)"', head)
    h = re.search(r'\sheight="([0-9.]+)"', head)
    return float(w.group(1)), float(h.group(1))


def render(svg, out_png, scale=1.0):
    w, h = size_of(svg)
    W, H = max(1, round(w * scale)), max(1, round(h * scale))
    tmp = tempfile.mkdtemp()
    try:
        page = os.path.join(tmp, "p.html")
        uri = "file:///" + os.path.abspath(svg).replace("\\", "/")
        open(page, "w", encoding="utf-8").write(
            f'<html><body style="margin:0;background:transparent"><img src="{uri}" style="display:block;width:{W}px;height:{H}px"></body></html>')
        subprocess.run([CHROME, "--headless=new", "--disable-gpu", "--hide-scrollbars", "--allow-file-access-from-files",
                        "--default-background-color=00000000", "--force-device-scale-factor=1",
                        f"--screenshot={out_png}", f"--window-size={W},{H}", "file:///" + page.replace("\\", "/")],
                       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=120)
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
    return W, H


if __name__ == "__main__":
    if not CHROME:
        sys.exit("Chrome or Edge not found: set CHROME_PATH.")
    manifest, out_dir = sys.argv[1], sys.argv[2]
    gscale = float(sys.argv[sys.argv.index("--scale") + 1]) if "--scale" in sys.argv else 1.0
    os.makedirs(out_dir, exist_ok=True)
    n = 0
    for line in open(manifest, encoding="utf-8"):
        line = line.split("#")[0].strip()
        if not line:
            continue
        parts = line.split()
        svg = os.path.join(ROOT, parts[0])
        name = parts[1] if len(parts) > 1 else os.path.splitext(os.path.basename(svg))[0]
        scale = float(parts[2]) if len(parts) > 2 else gscale
        W, H = render(svg, os.path.join(out_dir, name + ".png"), scale)
        n += 1
        print(f"  {name}.png {W}x{H}")
    print(n, "exported")
