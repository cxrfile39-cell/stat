"""用範例資料操作工具，比對結果與 R 4.6.2 的數值（見 tools/r_check/r_check_result.txt）。
工具輸出多為 4 位小數，因此容許差異依顯示精度設定。"""
import pytest


def approx(a, b, tol):
    return abs(float(a) - float(b)) <= tol


def pick(app, sel, names, attr):
    for n in names:
        app.p.locator(f'{sel} .avc[data-{attr}="{n}"]').click()
        app.p.wait_for_timeout(120)


def row(rows, first):
    return next(r for r in rows if r and str(r[0]).startswith(first))


def test_welch_and_descriptives(app):
    app.p.locator('#glist .gv[data-gv="組別"]').click()
    app.p.wait_for_timeout(800)
    sbp = [r for r in app.ex("cont") if r[0] == "收縮壓"]
    assert len(sbp) == 2, "收縮壓應分成兩組"
    # R：t.test(sT, sC)$p.value = 5.343527e-04；Shapiro-Wilk（治療組）p = 0.3093248
    assert approx(sbp[0][14], 5.343527e-4, 5e-5) and "Welch" in sbp[0][15]
    assert approx(sbp[1][13], 0.3093248, 1e-4)
    assert approx(sbp[0][4], 134.7191, 1e-4)


def test_linear_regression(app):
    app.p.select_option("#rgy", "收縮壓_6月")
    pick(app, "#rgpick", ["收縮壓", "組別", "年齡", "吸菸"], "rg")
    rg = app.ex("rg")
    assert approx(row(rg, "R²")[1], 0.608661, 1e-4)
    assert approx(row(rg, "調整後 R²")[1], 0.5953501, 1e-4)
    assert approx(row(rg, "收縮壓")[1], 1.103135, 1e-4)
    assert app.p.locator("#rgout .aconc").count() == 1


def test_logistic_regression_and_calibration(app):
    app.p.select_option("#rgy", "糖尿病")
    pick(app, "#rgpick", ["收縮壓", "組別", "年齡", "吸菸"], "rg")
    rg = app.ex("rg")
    txt = " ".join(str(c) for r in rg for c in r)
    assert "7.903" in txt, "概似比 χ² 應為 7.903（R：7.902840）"
    assert approx(row(rg, "AUC")[1], 0.6581197, 1e-4)
    assert approx(row(rg, "Brier 分數")[1], 0.1647401, 1e-4)
    assert "10.516" in row(rg, "Hosmer-Lemeshow χ²")[1]


def test_multinomial_and_ordinal(app):
    app.p.select_option("#rgy", "吸菸")
    pick(app, "#rgpick", ["年齡", "性別", "BMI"], "rg")
    app.p.select_option("#rgmod", "mn")
    app.p.select_option("#rgev", "從未")
    app.p.wait_for_timeout(200)
    assert "1.884" in row(app.ex("rg"), "概似比 χ²")[1]  # R：1.884261
    app.p.select_option("#rgy", "滿意度")
    app.p.locator("#rgpick .avclr").click()
    pick(app, "#rgpick", ["組別", "年齡"], "rg")
    app.p.select_option("#rgmod", "ord")
    app.p.wait_for_timeout(200)
    assert "5.468" in row(app.ex("rg"), "概似比 χ²")[1]  # R：5.468002


def test_repeated_measures(app):
    app.p.locator('#prpick button[data-prg="0"]').click()
    app.p.wait_for_timeout(300)
    rm = app.ex("pr")[0]
    assert "F(2, 304) = 15.627" in rm[4]  # R：15.62713
    assert app.p.locator("#prout .aconc").count() == 1


def test_survival_km_logrank_cox(app):
    app.p.select_option("#svt", "追蹤月數")
    app.p.select_option("#sve", "死亡")
    app.p.select_option("#svg", "組別")
    pick(app, "#svpick", ["年齡", "糖尿病"], "sv")
    sv = app.ex("sv")
    assert approx(row(sv, "對照組")[-1], 0.6724233, 1e-4)
    assert approx(row(sv, "治療組")[-1], 0.8983836, 1e-4)
    assert "7.341" in row(sv, "Log-rank")[1]
    cox = row(sv, "Cox 迴歸")
    assert "11.469" in cox[2] and "0.6923" in cox[4]
    assert approx(row(sv, "組別：")[1], -0.9002622, 1e-4)


def test_roc_auc_cutoff_ppv(app):
    app.p.select_option("#rcy", "糖尿病")
    pick(app, "#rcpick", ["年齡"], "rc")
    rc = app.ex("rc")
    r = next(x for x in rc if x and x[0] == "年齡" and isinstance(x[3], (int, float)))
    assert approx(r[3], 0.63375, 1e-4) and approx(r[4], 0.532586, 1e-4)
    assert r[8] == 55.5
    acc = [x for x in rc if x and x[0] == "年齡"][-1]
    assert approx(acc[12], 0.325, 1e-4) and approx(acc[15], 0.86, 1e-4)


def test_no_errors_after_all_analyses(app):
    test_linear_regression(app)
    test_survival_km_logrank_cox(app)
    test_roc_auc_cutoff_ppv(app)
    assert app.errors == []
