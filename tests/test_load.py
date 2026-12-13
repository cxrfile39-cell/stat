"""頁面能正常開啟、各區塊都有內容、沒有 JavaScript 錯誤。"""
import pytest

TOOL_SECTIONS = ["#ov", "#recsec", "#advise", "#t1sec", "#contsec", "#catsec", "#pairsec", "#regsec", "#survsec", "#rocsec", "#adv", "#methsec"]


@pytest.mark.parametrize("path", ["index.html", "offline.html"])
def test_page_loads_without_errors(open_app, path):
    w = open_app(path=path)
    w.p.wait_for_timeout(800)
    assert w.errors == []
    for sec in TOOL_SECTIONS:
        assert w.p.locator(sec).count() == 1, f"缺少區塊 {sec}"
    assert w.p.locator("#cont .card").count() >= 5
    assert w.p.locator("#cat .card").count() >= 5
    assert w.p.locator("#advcards .card").count() >= 4, "進階圖表預設應顯示 4 張圖"


def test_mobile_layout(open_app):
    w = open_app(width=390, mobile=True)
    w.p.wait_for_timeout(600)
    assert w.errors == []
    over = w.p.evaluate("document.documentElement.scrollWidth - innerWidth")
    assert over <= 2, f"手機版出現橫向捲軸（多出 {over}px）"


def test_tutorial_gallery_and_links(app):
    p = app.p
    p.goto(p.url.split("#")[0] + "#learn-charts")
    p.wait_for_timeout(800)
    drawn = p.evaluate("[...document.querySelectorAll('#learn-charts svg[id^=gl-]')].filter(s=>s.childElementCount>0).length")
    assert drawn >= 14, f"教學頁圖表只畫出 {drawn} 張"
    for a in p.eval_on_selector_all("#learn-charts p.mute a", "e=>e.map(x=>x.getAttribute('href'))"):
        p.locator(f'#learn-charts p.mute a[href="{a}"]').click()
        p.wait_for_timeout(150)
        assert p.evaluate("document.body.dataset.view") == "learn", f"連結 {a} 跳回了分析工具"
    assert app.errors == []


def test_toc_lists_sections(app):
    toc = app.p.text_content("#tocl")
    for t in ["資料概覽", "變數整理", "統計方法建議", "迴歸分析", "存活分析", "統計方法段落", "各種圖怎麼看", "本工具的限制"]:
        assert t in toc
