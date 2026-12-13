# Excel 欄位分析器

> ⚠ 此網頁僅供教學與快速瀏覽資料表格使用；如需進行學術研究分析或發表，請使用專業統計軟體（如 R、SAS、SPSS、Stata）進行統計分析。

上傳 Excel 或 CSV，自動判斷每個欄位是連續變項或類別變項，分別產出描述統計、分布圖與總表。整個工具是單一 HTML 檔，資料只在瀏覽器中處理，不會上傳。

## 使用的程式語言

- 以 **HTML、CSS 與 JavaScript** 撰寫，整個工具在瀏覽器中執行，不需要伺服器。
- 所有統計計算都是以 JavaScript 自行實作，沒有使用統計套件，也不會呼叫 R、Python、SPSS 或 SAS；計算結果已與 R 4.6.2 逐項核對（見下方「與 R 的核對」）。
- 圖表以 SVG 繪製；線上版讀取 Excel 使用 [SheetJS](https://sheetjs.com/)（xlsx.js），離線版使用內建的讀取程式。
- 頁面上的 R、SAS、SPSS 程式碼是提供給使用者在那些軟體中重現結果，工具本身不會執行。
- 開發用的輔助腳本（`tools/build_offline.py` 產生離線版、`tools/r_check/` 的 R 核對腳本）分別以 Python 與 R 撰寫，不影響工具本身。

## 功能

- 自動判斷欄位類型（連續／類別／排除），並顯示排除原因；可手動改判
- 連續變項（Continuous variables）：n、缺失、平均 ± SD、中位數、IQR、最小–最大、偏態、離群值，附直方圖與盒鬚圖
- 類別變項（Categorical variables）：次數、百分比、眾數，附長條圖
- 分組：可勾選多個類別變項交叉分組（如 組別 × 性別），多選組別並排比較、合併檢視，或只看單一子群
- 進階圖表（可勾選）：
  - 散佈圖：兩個連續變項的關係，附 Pearson r、Spearman ρ 與迴歸線
  - 相關係數熱圖：所有連續變項兩兩的相關強弱（Pearson／Spearman）
  - 平均值加誤差線圖：各組平均與 95% 信賴區間、SD 或 SE
  - 小提琴圖：各組數值的完整分布形狀
  - Q-Q 圖：檢查是否接近常態分布，附偏態與峰度
  - 堆疊百分比長條圖：類別變項在各組的組成比例
- 統計方法建議：點選 1、2 或多個變項，依類型、樣本數、常態性（Shapiro-Wilk）、變異數比與期望次數，逐項說明每種方法適用／不適用的原因並算出結果
- 組間檢定：Welch t 檢定、ANOVA、Kruskal–Wallis（偏態明顯時）、卡方檢定、Fisher 精確檢定（期望值小時自動改用）；三組以上提供 Games-Howell／Dunn 事後比較；總表可選 Holm／Bonferroni 校正並列出效果量與 95% CI
- 描述統計總表（Table 1），可在子群內再分組，一鍵複製
- 顯示設定：勾選要分析的變數、要顯示的區塊與統計項目
- 匯出 Excel（說明、欄位概覽、原始資料、總表、連續變項、類別變項，圖表以 PNG 附在表格旁，含標題、範圍、檢定結果與圖示說明；進階圖表另有工作表）與 HTML 報告
- 「統計分析教學」分頁：拿到新資料的分析流程圖、觀察者間一致性（Cohen／加權／Fleiss κ、ICC、Bland–Altman）教學與計算器、變項類型、描述統計、常態性、檢定選擇、p 值、相關、圖表判讀、報告撰寫與工具限制，附參考文獻（DOI／PMID）與互動練習（檢定選擇小幫手、偏態、Q-Q 圖、相關係數、多重比較、SD／SE／CI）
- 工具頁各表格與圖表說明附參考文獻編號；匯出的 Excel 與 HTML 報告附完整文獻清單
- 常駐目錄（寬螢幕為左側欄，較窄時為區塊捷徑列），快速跳到各區塊與變數
- **配對與重複測量**：依時間順序點選同一批人的重複測量欄位（寬格式），自動選擇配對 t 檢定／Wilcoxon 符號等級檢定（2 次）、重複量數 ANOVA（含 Mauchly 與 Greenhouse-Geisser）／Friedman（3 次以上），二元結果用 McNemar／Cochran's Q，附 Holm 校正的事後比較與平均變化圖
- **迴歸分析**：連續依變項用線性迴歸（係數、95% CI、R²、VIF、殘差圖），二元依變項用邏輯斯迴歸（OR、Wald CI、概似比檢定、Nagelkerke R²、AUC 與 ROC、EPV 與分離警示），三類以上用多類別邏輯斯迴歸（各類別 vs 參考組的 OR、各變項概似比檢定）或序位邏輯斯迴歸（比例勝算模型、切點、Brant 檢定，可調整類別順序）；類別自變項自動轉成虛擬變項
- **存活分析**：Kaplan-Meier 存活曲線（含 number at risk 與 95% CI）、中位存活時間、反向 Kaplan-Meier 中位追蹤時間、log-rank 檢定與 Cox 比例風險迴歸（Efron ties，HR、概似比／Wald／score 檢定、concordance）
- **ROC 曲線**：AUC 與 DeLong 95% CI、Youden 最佳切點與敏感度／特異度、PPV／NPV（Clopper-Pearson 精確 CI，可依預期盛行率換算）與概似比、最多四個檢驗的 AUC 比較（DeLong 檢定）
- **對應的 SPSS 操作**：同樣位置有「SPSS 操作」，列出選單路徑（SPSS 27 以上、英文介面）與要放入的變項、要勾選的選項及該看哪一列輸出；教學頁的對照表也列出 SPSS 選單
- **對應的 SAS 程式碼**：同樣位置有「SAS 程式碼」（SAS/STAT 9.4 或 Viya，PROC IMPORT／MEANS／UNIVARIATE／TTEST／GLM／NPAR1WAY／FREQ／CORR／MULTTEST），可複製或下載完整 .sas 檔；SAS 沒有內建的方法（Games-Howell、Dunn、Fleiss κ）會註明替代做法
- **對應的 R 程式碼**：開頭會列出需要手動安裝的套件；可下載 .R 腳本或 Google Colab 筆記本（.ipynb）；總表、每張變數卡片、方法建議、進階圖表與一致性計算器下方都有「R 程式碼」，依目前的資料、篩選與分組產生，可複製或下載完整 R 腳本；教學頁另有 R 函式對照表
- R、SAS、SPSS 區塊都附上軟體官方文件的參考資料（教學頁參考資料 38–47：R 與 CRAN 套件、IBM SPSS Statistics、SAS/STAT User's Guide、SAS MAGREE 巨集）

## 與 R 的核對

工具的統計計算已用 **R 4.6.2（Google Colab）逐項核對 232 項，全部一致**，差異多在小數第 7 位以後（多類別邏輯斯迴歸因 nnet 的收斂精度差約 10⁻⁴；Brant 整體檢定差 0.04%，因 brant 套件的共變異數矩陣下三角區塊未轉置）。核對腳本 `tools/r_check/stat_check.R`（RStudio）或 `tools/r_check/stat_check.ipynb`（Google Colab，R 執行階段）內含範例資料與工具算出的數值，執行即可重新比對；結果見 `tools/r_check/r_check_result.txt`。

- 涵蓋：Welch／Student t、Mann-Whitney、ANOVA、Kruskal-Wallis、Games-Howell、Dunn、Shapiro-Wilk、卡方、Fisher、Cramér's V、Wilson、Newcombe、Pearson、Spearman、Holm、κ、Fleiss κ、ICC、Bland-Altman、配對 t、Wilcoxon 符號等級、重複量數 ANOVA（Mauchly、Greenhouse-Geisser、generalized η²）、Friedman、McNemar、Cochran's Q、線性迴歸、邏輯斯迴歸（OR、Wald CI、概似比、Nagelkerke、AUC）、Kaplan-Meier（存活率與 95% CI、中位存活時間與 CI、反向 KM 中位追蹤）、log-rank、Cox 迴歸（Efron；係數、SE、HR CI、概似比／Wald／score、concordance）、ROC（AUC、DeLong CI、Youden 切點、DeLong 比較、PPV／NPV 精確 CI、概似比）、Hosmer-Lemeshow 檢定與 Brier 分數（ResourceSelection::hoslem.test）、多類別邏輯斯迴歸（nnet::multinom）、序位邏輯斯迴歸（MASS::polr、brant）。
- Dunn 事後比較的 Holm 校正與 R 的 `p.adjust(..., "holm")` 相同；`dunn.test` 套件內建的 Holm 沒有做單調化，數值可能較小。
- 卡方檢定在 2×2 表不做 Yates 連續性校正，對應 `chisq.test(tab, correct = FALSE)`。
- Spearman 的 p 值用 t 近似，對應 `cor.test(..., method = "spearman", exact = FALSE)`。
- 較大的 Fisher 表格以蒙地卡羅（1000–5000 次）估計，與 R 精確值相差在 ±0.02 內。
- 一致性指標（κ、ICC）的 95% CI 用 bootstrap，R 的 `irr` 套件用 F 分布，區間會略有不同。

## 分組變項與總表分組欄

- **控制列的「分組變項」**：決定整份分析的範圍，也就是要看哪些人、要不要並排比較，會影響概覽、總表、卡片和匯出。可複選，多選時依組合交叉分組。
- **「總表分組欄」**：只影響總表要怎麼拆欄。最常用的情況是先在控制列選「只看 治療組」，再把總表分組欄設成「性別」，就能在治療組裡比較男女。
- 控制列設成各組並排比較時，總表分組欄會自動選成同一個分組變項，通常不用動它。

## 使用方式

- **網頁版**：直接開啟 <https://cxrfile39-cell.github.io/stat/>（GitHub Pages），或用瀏覽器開啟 `index.html`。讀取 Excel 時會從 cdnjs 載入 [SheetJS](https://sheetjs.com/)，匯出含圖的 Excel 時會載入 [ExcelJS](https://github.com/exceljs/exceljs)；若載入失敗會自動改用內建的讀寫器。
- **離線版**：下載 `offline.html`，用瀏覽器直接開啟，完全不連線到任何外部網站。

| 項目 | 網頁版 | 離線版 |
|---|---|---|
| 需要網路 | 需要（元件與字型） | 不需要 |
| 可讀取的檔案 | .xlsx、.xls、.csv | .xlsx、.csv（不支援 .xls） |
| 匯出 Excel | 含統計表與圖表圖片 | 含統計表，不含圖表圖片 |
| 匯出 HTML 報告 | ✓ | ✓（含圖表） |
| 統計功能與教學頁 | ✓ | ✓ 完全相同 |
| 字型 | 網路字型 | 電腦內建字型 |
| 更新 | 自動最新版 | 需重新下載 |

### 更新離線版

修改 `index.html` 後，在 repo 根目錄執行：

```
python3 tools/build_offline.py index.html offline.html --note "這次更新的說明"
```

這個指令會：
1. 在 `index.html` 蓋上版本時間，並把說明加入 `tools/changelog.json` 更新紀錄；
2. 產生 `offline.html`；
3. 產生 `version.json`，離線版按「檢查更新」時會比對這個檔案。

接著把 `index.html`、`offline.html`、`version.json`、`tools/changelog.json` 一起 commit 並 push。

網頁版會顯示離線版的更新時間與更新紀錄；曾下載過舊版的使用者會看到重新下載的提醒。離線版只有在使用者按下「檢查更新」時才會連線到 GitHub 讀取 `version.json`。兩個版本都只在瀏覽器中處理資料，不會上傳檔案。

> 在 Claude artifact 中開啟時，匯出使用平台的下載確認；在一般網頁或離線版中則直接以瀏覽器下載。

## 加到手機主畫面（App）

網站支援「加到主畫面」（Progressive Web App）：

- **iPhone／iPad（Safari）**：分享按鈕 →「加入主畫面」。
- **Android（Chrome）**：右上角「⋮」→「加到主畫面」或「安裝應用程式」。
- **電腦（Chrome／Edge）**：網址列右側的「安裝」圖示。

安裝後從桌面圖示開啟、全螢幕顯示；開過一次後可離線使用（`sw.js` 快取頁面與 Excel 讀寫程式庫），連上網路時自動更新。相關檔案：`manifest.webmanifest`、`sw.js`、`icons/`。

## 自動測試

`tests/` 內是自動測試，每次推送到 GitHub 時會由 GitHub Actions（`.github/workflows/tests.yml`）自動執行：

- 以 Chromium 開啟線上版與離線版，確認各區塊都有內容、沒有 JavaScript 錯誤、手機版沒有橫向捲軸。
- 用範例資料操作 Welch t 檢定、線性／邏輯斯／多類別／序位迴歸、重複量數 ANOVA、Kaplan-Meier、log-rank、Cox、ROC，比對結果與 R 4.6.2 的數值。
- 變數整理、統計方法建議、統計方法段落、Excel 匯出（工作表與結論）、各區塊圖表轉圖片。
- 離線版產生程式不含外部連結，且 `offline.html` 與 `index.html` 版本一致。

在本機執行：

```bash
pip install -r tests/requirements.txt
python -m playwright install chromium
pytest tests -v
```
