"""變數整理、方法建議、統計方法段落、Excel 匯出等功能。"""
import os
import openpyxl

DATA = os.path.join(os.path.dirname(__file__), "data")


def test_recode_detect_and_apply(app):
    p = app.p
    p.set_input_files("input[type=file]", os.path.join(DATA, "recode.csv"))
    p.wait_for_timeout(1200)
    titles = p.eval_on_selector_all("#recout .recsug .rech", "e=>e.map(x=>x.textContent)")
    joined = " ".join(titles)
    for kw in ["BP", "HbA1c", "comorbid", "sex", "smk"]:
        assert kw in joined, f"應偵測到 {kw}"
    before = len(app.p.evaluate("__xa.cols()"))
    p.locator("#recout button[data-rsa]").first.click()
    p.wait_for_timeout(600)
    after = app.p.evaluate("__xa.cols()")
    assert len(after) > before
    assert p.locator("#recout .recmsg").count() == 1
    assert p.locator("#recout .reclog li").count() == 1
    assert app.errors == []


def test_recode_manual_cut(app):
    p = app.p
    p.select_option("#rec-op", "cut")
    p.select_option("#rec-c", "BMI")
    p.fill("#rec-cuts", "18.5, 24, 27")
    p.locator("#rec-cuts").dispatch_event("change")
    p.locator("#rec-go").click()
    p.wait_for_timeout(500)
    names = [c["name"] for c in app.p.evaluate("__xa.cols()")]
    assert "BMI_分組" in names
    assert app.errors == []


def test_advisor_pairs_and_singles(app):
    p = app.p
    for n in ["年齡", "組別", "收縮壓", "吸菸"]:
        p.locator(f'#avpick .avc[data-av="{n}"]').click()
        p.wait_for_timeout(120)
    assert p.locator("#avout td.aipair").count() == 6
    assert p.locator("#avout details.aione").count() == 4
    assert p.locator("#avout .avty").count() >= 12


def test_methods_paragraph(app):
    p = app.p
    p.locator('#glist .gv[data-gv="組別"]').click()
    p.select_option("#rgy", "糖尿病")
    for n in ["年齡", "BMI"]:
        p.locator(f'#rgpick .avc[data-rg="{n}"]').click()
    p.wait_for_timeout(400)
    zh = p.inner_text("#methout .methbox")
    assert "Welch t 檢定" in zh and "二元邏輯斯迴歸" in zh and "Hosmer-Lemeshow" in zh
    refs = p.locator("#methout .methref li").count()
    assert refs >= 10
    p.select_option("#meth-l", "en")
    en = p.inner_text("#methout .methbox")
    assert "binary logistic regression" in en and "References" in en


def test_excel_export_lite(app, tmp_path):
    p = app.p
    p.select_option("#rgy", "收縮壓_6月")
    for n in ["收縮壓", "年齡"]:
        p.locator(f'#rgpick .avc[data-rg="{n}"]').click()
    p.wait_for_timeout(300)
    with p.expect_download() as d:
        p.evaluate("__xa.xlsx(true)")
    f = tmp_path / "out.xlsx"
    d.value.save_as(f)
    wb = openpyxl.load_workbook(f)
    for sh in ["說明", "原始資料", "連續變項", "類別變項", "迴歸分析", "統計方法", "程式碼"]:
        assert sh in wb.sheetnames, f"缺少工作表 {sh}"
    vals = [c for r in wb["迴歸分析"].iter_rows(values_only=True) for c in r if c]
    assert "結論" in vals


def test_section_charts_render(app):
    p = app.p
    p.select_option("#rgy", "收縮壓_6月")
    p.locator('#rgpick .avc[data-rg="收縮壓"]').click()
    p.select_option("#svt", "追蹤月數")
    p.select_option("#sve", "死亡")
    p.select_option("#svg", "組別")
    p.wait_for_timeout(400)
    n = p.evaluate("__xa.charts()")
    assert n.get("迴歸分析", 0) >= 2 and n.get("存活分析", 0) >= 1
