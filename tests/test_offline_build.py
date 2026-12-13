"""離線版產生程式：不含外部連結，且與線上版的程式碼一致。"""
import os, shutil, subprocess, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def test_build_offline(tmp_path):
    for f in ["index.html"]:
        shutil.copy(os.path.join(ROOT, f), tmp_path / f)
    shutil.copytree(os.path.join(ROOT, "tools"), tmp_path / "tools")
    r = subprocess.run([sys.executable, "tools/build_offline.py", "index.html", "offline.html"], cwd=tmp_path, capture_output=True, text=True)
    assert r.returncode == 0, r.stderr
    off = (tmp_path / "offline.html").read_text(encoding="utf-8")
    assert "gc.zgo.at" not in off
    assert "fonts.googleapis.com" not in off
    assert "cdnjs.cloudflare.com/ajax/libs/xlsx" not in off
    assert "window.__xa" in off


def test_committed_offline_is_current():
    a = open(os.path.join(ROOT, "index.html"), encoding="utf-8").read()
    b = open(os.path.join(ROOT, "offline.html"), encoding="utf-8").read()
    import re
    va = re.search(r"const APPVER=\{\"v\": \"(\d+)\"", a).group(1)
    vb = re.search(r"const APPVER=\{\"v\": \"(\d+)\"", b).group(1)
    assert va == vb, "offline.html 不是由目前的 index.html 產生的，請執行 tools/build_offline.py"
