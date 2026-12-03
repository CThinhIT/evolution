"""Build game art (atlases + rigs) from the concept SVGs.

Concept SVGs live in docs/design/<realm>/art/<era>/ (mortal_realm, infernal_realm, ...). Each one is split into
the parts marked with `<g data-part="name" data-pivot="x y" data-parent="p">`
(an SVG with no parts becomes a single part). Headless Chrome renders every
part on its own, crops it to its visible pixels and packs all parts into one
atlas per team colour. Output, per SVG:

    <out>/<name>_player.png   atlas, player team colour
    <out>/<name>_enemy.png    atlas, enemy team colour
    <out>/<name>.rig.json     parts in draw order: pivot, parent, atlas rect,
                              offset in SVG space; plus size and root data-*
    <out>/<name>_portrait.png whole picture, player colour (units only)

Coordinates in the rig are SVG units (2x the in-game size); the game scales
by 0.5.

World art (docs/design/world/art/, e.g. the floating islands of the realm
map) has no parts and no team colour: each SVG becomes one whole picture at
its viewBox size, not cropped, so pictures drawn on the same frame line up:
assets/images/world/<name>.png.

Run from the repository root; name eras (mortal_era07, infernal_era01, ...),
era folders (era07: that folder in every realm), single files of an era
(infernal_era02:bone_spearman) or world to build only those:

    python tools/build_art.py [name ...]

Each run uses its own Chrome profile, so several builds of different files
can run at the same time.
"""

from __future__ import annotations

import base64
import json
import re
import shutil
import subprocess
import sys
import tempfile
from html import unescape
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DESIGN = ROOT / "docs/design"
WORLD = ROOT / "docs/design/world/art"
# (realm folder, era folder) -> era id, which is also the asset folder.
ERAS = {
    ("mortal_realm", "era01"): "mortal_era01",
    ("mortal_realm", "era02"): "mortal_era02",
    ("mortal_realm", "era03"): "mortal_era03",
    ("mortal_realm", "era04"): "mortal_era04",
    ("mortal_realm", "era05"): "mortal_era05",
    ("mortal_realm", "era06"): "mortal_era06",
    ("mortal_realm", "era07"): "mortal_era07",
    ("infernal_realm", "era01"): "infernal_era01",
    ("infernal_realm", "era02"): "infernal_era02",
    ("infernal_realm", "era03"): "infernal_era03",
    ("infernal_realm", "era04"): "infernal_era04",
    ("infernal_realm", "era05"): "infernal_era05",
    ("infernal_realm", "era06"): "infernal_era06",
    ("infernal_realm", "era07"): "infernal_era07",
}
SIDES = {
    "player": ("#2FB5A8", "#1D7F77"),
    "enemy": ("#D9483B", "#9C2B22"),
}
CHROME_CANDIDATES = [
    r"C:\Program Files\Google\Chrome\Application\chrome.exe",
    r"C:\Program Files (x86)\Google\Chrome\Application\chrome.exe",
    r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe",
    "google-chrome",
    "chromium",
]

# Runs inside headless Chrome. For each job it renders every part alone on a
# canvas, crops to the opaque pixels, packs the crops on shelves and writes
# the results as JSON into <pre id="out">, which --dump-dom hands back.
PAGE_SCRIPT = r"""
const PAD = 2, ATLAS_WIDTH = 1024;
function loadImage(svgText) {
  return new Promise((resolve, reject) => {
    const img = new Image();
    img.onload = () => resolve(img);
    img.onerror = () => reject(new Error('SVG failed to load'));
    img.src = 'data:image/svg+xml;charset=utf-8,' + encodeURIComponent(svgText);
  });
}
function withTeam(text, team, dark) {
  return text.replace(/<style>/, `<style>:root{--team:${team};--team-dark:${dark}}`);
}
function isolate(doc, keepIndex, partEls) {
  const copy = doc.cloneNode(true);
  const all = copy.querySelectorAll('g[data-part]');
  // The kept part is forced visible: a part hidden at rest (data-rest-alpha) still gets its pixels.
  all.forEach((g, i) => {
    if (keepIndex !== null && i !== keepIndex) g.setAttribute('display', 'none');
    else if (keepIndex !== null) g.setAttribute('style', 'opacity:1');
  });
  return new XMLSerializer().serializeToString(copy);
}
async function renderCrop(svgText, w, h) {
  const img = await loadImage(svgText);
  const c = document.createElement('canvas');
  c.width = w; c.height = h;
  const g = c.getContext('2d');
  g.drawImage(img, 0, 0, w, h);
  const d = g.getImageData(0, 0, w, h).data;
  let x0 = w, y0 = h, x1 = -1, y1 = -1;
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
    if (d[(y * w + x) * 4 + 3] > 0) { if (x < x0) x0 = x; if (x > x1) x1 = x; if (y < y0) y0 = y; if (y > y1) y1 = y; }
  }
  if (x1 < 0) return null;
  return { canvas: c, x: x0, y: y0, w: x1 - x0 + 1, h: y1 - y0 + 1 };
}
function readData(root) {
  const meta = {};
  for (const a of root.attributes) if (a.name.startsWith('data-')) {
    const key = a.name.slice(5).replace(/-([a-z])/g, (_, c) => c.toUpperCase());
    const nums = a.value.trim().split(/\s+/).map(Number);
    meta[key] = nums.every(n => !Number.isNaN(n)) ? (nums.length === 1 ? nums[0] : nums) : a.value;
  }
  return meta;
}
async function buildWhole(job) {
  const doc = new DOMParser().parseFromString(job.svg, 'image/svg+xml');
  const vb = doc.documentElement.getAttribute('viewBox').trim().split(/\s+/).map(Number);
  const img = await loadImage(job.svg);
  const c = document.createElement('canvas');
  c.width = vb[2]; c.height = vb[3];
  c.getContext('2d').drawImage(img, 0, 0, vb[2], vb[3]);
  return { name: job.name, whole: c.toDataURL('image/png'), size: [vb[2], vb[3]] };
}
async function buildJob(job) {
  if (job.whole) return buildWhole(job);
  const doc = new DOMParser().parseFromString(job.svg, 'image/svg+xml');
  const root = doc.documentElement;
  const vb = root.getAttribute('viewBox').trim().split(/\s+/).map(Number);
  const W = vb[2], H = vb[3];
  const partEls = [...root.querySelectorAll('g[data-part]')];
  const parts = partEls.length ? partEls.map(g => ({
    name: g.getAttribute('data-part'),
    pivot: (g.getAttribute('data-pivot') || `${W / 2} ${H}`).trim().split(/\s+/).map(Number),
    parent: (g.getAttribute('data-parent') || null),
    restAlpha: parseFloat(g.getAttribute('data-rest-alpha') ?? '1'),
  })) : [{ name: 'all', pivot: [W / 2, H], parent: null, restAlpha: 1 }];
  const names = new Set(parts.map(p => p.name));
  for (const p of parts) {
    if (p.parent && p.parent !== 'none' && !names.has(p.parent)) throw new Error(`${job.name}: part ${p.name} has unknown parent ${p.parent}`);
  }
  const result = { name: job.name, rig: null, atlases: {}, portrait: null };
  let layout = null;
  for (const [side, team, dark] of job.sides) {
    const text = withTeam(new XMLSerializer().serializeToString(doc), team, dark);
    const sideDoc = new DOMParser().parseFromString(text, 'image/svg+xml');
    const crops = [];
    for (let i = 0; i < parts.length; i++) {
      const svg = partEls.length ? isolate(sideDoc, i, partEls) : text;
      crops.push(await renderCrop(svg, W, H));
    }
    if (!layout) {
      layout = []; let x = PAD, y = PAD, shelf = 0;
      const width = Math.max(ATLAS_WIDTH, W + 2 * PAD);
      for (const crop of crops) {
        if (!crop) { layout.push(null); continue; }
        if (x + crop.w + PAD > width) { x = PAD; y += shelf + PAD; shelf = 0; }
        layout.push({ x, y }); x += crop.w + PAD; shelf = Math.max(shelf, crop.h);
      }
      layout.width = width; layout.height = y + shelf + PAD;
    }
    const atlas = document.createElement('canvas');
    atlas.width = layout.width; atlas.height = layout.height;
    const ag = atlas.getContext('2d');
    crops.forEach((crop, i) => {
      if (crop && layout[i]) ag.drawImage(crop.canvas, crop.x, crop.y, crop.w, crop.h, layout[i].x, layout[i].y, crop.w, crop.h);
    });
    result.atlases[side] = atlas.toDataURL('image/png');
    if (!result.rig) {
      result.rig = {
        name: job.name, width: W, height: H, scale: 0.5, meta: readData(root),
        parts: parts.map((p, i) => crops[i] ? {
          name: p.name, parent: p.parent === 'none' ? null : p.parent, detached: p.parent === 'none',
          pivot: p.pivot, rect: [layout[i].x, layout[i].y, crops[i].w, crops[i].h], offset: [crops[i].x, crops[i].y],
          ...(p.restAlpha !== 1 ? { restAlpha: p.restAlpha } : {}),
        } : null).filter(Boolean),
      };
    }
    if (job.portrait && side === 'player') {
      const whole = await renderCrop(text, W, H);
      const c = document.createElement('canvas');
      c.width = whole.w; c.height = whole.h;
      c.getContext('2d').drawImage(whole.canvas, whole.x, whole.y, whole.w, whole.h, 0, 0, whole.w, whole.h);
      result.portrait = c.toDataURL('image/png');
    }
  }
  return result;
}
(async () => {
  const out = document.getElementById('out');
  try {
    const results = [];
    for (const job of JOBS) results.push(await buildJob(job));
    out.textContent = JSON.stringify({ ok: true, results });
  } catch (e) {
    out.textContent = JSON.stringify({ ok: false, error: String(e && e.stack || e) });
  }
})();
"""


def find_chrome() -> str:
    for candidate in CHROME_CANDIDATES:
        if Path(candidate).exists() or shutil.which(candidate):
            return candidate
    sys.exit("Chrome or Edge not found; edit CHROME_CANDIDATES.")


def collect_jobs(only: set[str]) -> list[dict]:
    """Every SVG under the era folders, routed to its asset folder by name,
    then the world art. `only` limits the build to those eras (by era id or
    era folder), single files (era id:file stem) and/or the world art."""
    jobs = []
    files = {tuple(name.split(":", 1)) for name in only if ":" in name}
    for (realm, era_folder), era_id in ERAS.items():
        whole_era = not only or era_folder in only or era_id in only
        if not whole_era and not any(era in (era_id, era_folder) for era, _ in files):
            continue
        for svg in sorted((DESIGN / realm / "art" / era_folder).glob("*.svg")):
            stem = svg.stem
            if not whole_era and (era_id, stem) not in files and (era_folder, stem) not in files:
                continue
            if stem.startswith("turret_"):
                out, name, portrait = ROOT / "assets/images/turrets" / era_id, stem.removeprefix("turret_"), True
            elif stem.startswith("base_"):
                out, name, portrait = ROOT / "assets/images/bases" / era_id, stem, False
            else:
                out, name, portrait = ROOT / "assets/images/units" / era_id, stem, True
            jobs.append({
                "name": name,
                "svg": svg.read_text(encoding="utf-8"),
                "sides": [[side, *colours] for side, colours in SIDES.items()],
                "portrait": portrait,
                "out": out,
            })
    if not only or "world" in only:
        for svg in sorted(WORLD.glob("*.svg")):
            jobs.append({
                "name": svg.stem,
                "svg": svg.read_text(encoding="utf-8"),
                "whole": True,
                "out": ROOT / "assets/images/world",
            })
    return jobs


def write_data_url(url: str, path: Path) -> None:
    header, data = url.split(",", 1)
    assert header == "data:image/png;base64", header
    path.write_bytes(base64.b64decode(data))


def main() -> None:
    chrome = find_chrome()
    jobs = collect_jobs(set(sys.argv[1:]))
    if not jobs:
        sys.exit(f"Nothing to build for {sys.argv[1:]}")
    page_jobs = [{k: v for k, v in job.items() if k != "out"} for job in jobs]
    with tempfile.TemporaryDirectory() as tmp:
        page = Path(tmp) / "build.html"
        page.write_text(
            "<!doctype html><html><head><meta charset='utf-8'></head><body><pre id='out'>pending</pre><script>"
            f"const JOBS = {json.dumps(page_jobs)};{PAGE_SCRIPT}</script></body></html>",
            encoding="utf-8",
        )
        dom = subprocess.run(
            [
                chrome,
                "--headless=new",
                "--disable-gpu",
                f"--user-data-dir={Path(tmp) / 'profile'}",
                "--virtual-time-budget=600000",
                "--dump-dom",
                page.as_uri(),
            ],
            check=True,
            capture_output=True,
            text=True,
            encoding="utf-8",
        ).stdout
    match = re.search(r"<pre id=\"out\">(.*?)</pre>", dom, re.S)
    if not match:
        sys.exit("No output from the build page")
    payload = json.loads(unescape(match.group(1)))
    if not payload["ok"]:
        sys.exit(payload["error"])

    for job, result in zip(jobs, payload["results"]):
        out: Path = job["out"]
        out.mkdir(parents=True, exist_ok=True)
        name = result["name"]
        if "whole" in result:
            write_data_url(result["whole"], out / f"{name}.png")
            print(f"{out.relative_to(ROOT)}/{name}.png: {result['size'][0]}x{result['size'][1]}")
            continue
        for side, url in result["atlases"].items():
            write_data_url(url, out / f"{name}_{side}.png")
        if result["portrait"]:
            write_data_url(result["portrait"], out / f"{name}_portrait.png")
        (out / f"{name}.rig.json").write_text(json.dumps(result["rig"], indent=1), encoding="utf-8")
        print(f"{out.relative_to(ROOT)}/{name}: {len(result['rig']['parts'])} parts")


if __name__ == "__main__":
    main()
