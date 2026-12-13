"""加到主畫面（PWA）：manifest、圖示與離線快取。"""
import json, os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def test_manifest_and_icons():
    m = json.load(open(os.path.join(ROOT, "manifest.webmanifest"), encoding="utf-8"))
    assert m["display"] == "standalone" and m["start_url"].startswith("./")
    sizes = {i["sizes"] for i in m["icons"]}
    assert {"192x192", "512x512"} <= sizes
    assert any(i.get("purpose") == "maskable" for i in m["icons"])
    for i in m["icons"]:
        assert os.path.exists(os.path.join(ROOT, i["src"])), i["src"]
    assert os.path.exists(os.path.join(ROOT, "icons", "apple-touch-icon.png"))
    html = open(os.path.join(ROOT, "index.html"), encoding="utf-8").read()
    assert 'rel="manifest"' in html and 'rel="apple-touch-icon"' in html


def test_service_worker_offline(open_app):
    w = open_app()
    p = w.p
    p.evaluate("navigator.serviceWorker.ready")
    p.wait_for_function("navigator.serviceWorker.controller !== null || caches.has('xa-v1')", timeout=15000)
    p.wait_for_function("caches.open('xa-v1').then(c=>c.match('./index.html')).then(r=>!!r)", timeout=15000)
    p.context.set_offline(True)
    p.reload()
    p.wait_for_function("window.__xa && document.querySelector('#cont .card')", timeout=15000)
    assert p.locator("#cont .card").count() >= 5
    p.context.set_offline(False)
    assert w.errors == []
