"""共用設定：在本機啟動靜態伺服器，用 Chromium 開啟工具。
外部網址（字型、CDN）一律擋掉，讓測試結果不受網路影響。"""
import functools, http.server, os, socketserver, threading
import pytest
from playwright.sync_api import sync_playwright

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


class _Quiet(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *a):
        pass


@pytest.fixture(scope="session")
def base_url():
    handler = functools.partial(_Quiet, directory=ROOT)
    srv = socketserver.TCPServer(("127.0.0.1", 0), handler)
    t = threading.Thread(target=srv.serve_forever, daemon=True)
    t.start()
    yield f"http://127.0.0.1:{srv.server_address[1]}"
    srv.shutdown()


@pytest.fixture(scope="session")
def browser():
    with sync_playwright() as p:
        b = p.chromium.launch()
        yield b
        b.close()


class Page:
    """包一層 page：記錄 JavaScript 錯誤，並提供常用操作。"""

    def __init__(self, page):
        self.p = page
        self.errors = []
        page.on("pageerror", lambda e: self.errors.append(str(e)))

    def ex(self, key):
        return self.p.evaluate(f"__xa.ex().{key}")


def _open(browser, base_url, path="index.html", width=1300, mobile=False):
    ctx = browser.new_context(viewport={"width": width, "height": 900}, is_mobile=mobile, has_touch=mobile, accept_downloads=True)
    page = ctx.new_page()
    host = base_url.split("//")[1]
    page.route("**/*", lambda r: r.continue_() if host in r.request.url else r.abort())
    w = Page(page)
    page.goto(f"{base_url}/{path}")
    page.wait_for_function("window.__xa && document.querySelector('#cont .card')")
    return w


@pytest.fixture
def app(browser, base_url):
    w = _open(browser, base_url)
    yield w
    w.p.context.close()


@pytest.fixture
def open_app(browser, base_url):
    made = []

    def f(**kw):
        w = _open(browser, base_url, **kw)
        made.append(w)
        return w

    yield f
    for w in made:
        w.p.context.close()
