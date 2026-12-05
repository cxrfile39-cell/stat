# =====================================================================
#  Excel 欄位分析器：統計方法與 R 的核對腳本
#  https://cxrfile39-cell.github.io/stat/
#
#  使用方式：在 RStudio 開啟本檔，全選後執行（或按 Source）。
#  第一次執行會自動安裝缺少的套件（需要網路）。
#  最後會印出對照表，並在工作目錄存成 r_check_result.csv。
#  請把畫面最後的「總結」和對照表貼回給 Claude。
#
#  資料：工具內建「範例資料」180 位虛構病人，以及教學頁
#  評分者一致性的三個範例（ex1 兩位醫師 1–4 級、ex2 三位病理師
#  三分類、ex3 兩位測量者連續值）。tool 向量是工具算出的數值。
# =====================================================================

pkgs <- c("rstatix", "dunn.test", "irr", "effectsize", "DescTools")
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss)) install.packages(miss)

dat <- read.csv(text = "
id,group,sex,age,bmi,sbp,smoke,dm,los,sat
P10001,ctl,M,56,20.7,143,current,1,5,3
P10002,tx,M,55,28.9,141,former,0,4,3
P10003,ctl,F,56,19.8,116,former,0,8,4
P10004,ctl,M,68,18.6,130,never,0,17,2
P10005,ctl,M,71,22.1,146,never,0,2,1
P10006,ctl,M,70,25.5,140,never,0,2,2
P10007,tx,F,72,34.2,147,former,0,3,4
P10008,tx,F,39,24.5,127,never,0,6,1
P10009,tx,M,47,21.6,109,current,0,17,4
P10010,ctl,M,58,20.8,163,former,0,1,5
P10011,ctl,F,74,19.9,136,never,0,2,2
P10012,ctl,M,60,29.2,125,former,0,12,1
P10013,ctl,M,55,20.3,148,never,0,1,5
P10014,tx,M,45,24.6,154,never,0,1,5
P10015,ctl,F,59,29.8,121,current,0,1,3
P10016,tx,F,68,23.3,134,current,0,4,3
P10017,tx,M,42,29.5,123,never,0,4,4
P10018,ctl,M,63,24.6,122,never,0,7,3
P10019,ctl,F,69,25.5,127,former,0,9,2
P10020,ctl,F,57,28.1,141,never,0,4,5
P10021,ctl,M,78,19.3,156,never,0,12,3
P10022,ctl,M,72,23.4,137,former,0,2,3
P10023,tx,M,63,25.5,116,former,0,3,3
P10024,tx,M,40,30.8,145,never,1,4,3
P10025,tx,F,57,23.4,127,current,0,3,4
P10026,ctl,F,66,22.9,125,former,0,6,2
P10027,tx,M,24,31.6,106,current,1,10,4
P10028,tx,F,39,19.4,NA,never,0,3,4
P10029,ctl,M,60,26.1,142,never,1,1,1
P10030,tx,F,72,33.5,131,never,0,3,4
P10031,ctl,M,49,21.4,NA,former,0,7,2
P10032,tx,F,59,20.9,158,never,0,6,3
P10033,ctl,F,56,22.8,135,never,0,6,2
P10034,ctl,M,52,27.7,132,former,0,1,4
P10035,tx,F,62,23.3,126,never,1,7,4
P10036,ctl,M,66,19.5,145,current,0,2,4
P10037,ctl,M,65,22.9,123,never,0,10,2
P10038,ctl,M,60,NA,142,former,0,6,3
P10039,tx,F,71,24.9,NA,current,0,19,2
P10040,tx,M,70,23.6,128,former,1,5,2
P10041,ctl,M,54,17.9,97,current,0,8,5
P10042,tx,M,89,19.9,106,never,0,4,5
P10043,ctl,M,60,26.3,135,never,0,2,2
P10044,tx,F,58,28.8,136,former,0,4,2
P10045,tx,M,59,23.1,145,never,0,5,1
P10046,tx,F,25,23.6,117,never,0,1,4
P10047,ctl,F,42,NA,155,former,0,1,4
P10048,tx,M,59,20.5,141,former,0,3,2
P10049,ctl,F,48,25.7,126,never,0,1,4
P10050,tx,M,57,NA,103,current,0,2,5
P10051,tx,M,53,27.1,119,never,0,4,1
P10052,ctl,M,56,25.8,155,current,0,2,2
P10053,tx,M,50,29.3,104,former,0,5,4
P10054,ctl,M,65,18.1,144,former,0,4,2
P10055,tx,M,60,34.3,115,never,0,4,5
P10056,ctl,F,95,21.5,151,current,0,7,1
P10057,tx,M,53,24.2,133,never,0,4,3
P10058,tx,M,61,19,120,current,0,3,2
P10059,tx,M,59,25.3,134,never,0,3,5
P10060,tx,M,63,18.6,126,former,1,3,3
P10061,tx,M,54,35.8,123,current,1,9,3
P10062,tx,F,50,21,103,never,0,5,3
P10063,ctl,M,64,23.3,106,never,0,8,2
P10064,tx,M,32,20.9,121,current,1,5,2
P10065,tx,M,81,19.6,150,current,1,1,3
P10066,tx,F,50,25.2,119,former,0,3,1
P10067,ctl,M,55,22.2,143,never,0,3,4
P10068,ctl,M,55,33.9,125,never,0,2,3
P10069,ctl,M,83,NA,123,current,0,12,1
P10070,ctl,F,68,26.6,130,current,0,2,3
P10071,tx,M,56,18.9,102,never,0,8,5
P10072,ctl,M,71,33.7,141,former,1,3,3
P10073,ctl,M,59,20,156,former,0,6,4
P10074,tx,M,45,26.5,NA,current,1,6,1
P10075,tx,M,79,25.3,151,never,0,7,5
P10076,tx,M,53,30.4,123,current,0,2,5
P10077,ctl,M,51,24.8,143,never,0,3,2
P10078,ctl,F,70,25.6,124,never,0,3,1
P10079,tx,F,74,26.6,115,never,0,2,1
P10080,tx,M,53,19.4,137,never,1,3,4
P10081,ctl,M,72,19,125,never,0,2,1
P10082,ctl,F,79,20.8,138,current,0,17,3
P10083,tx,M,61,24.5,149,current,0,1,3
P10084,ctl,M,58,21.9,129,former,0,5,3
P10085,tx,M,59,31.4,150,never,1,12,1
P10086,ctl,F,59,19.8,146,current,0,10,5
P10087,tx,F,44,26.2,131,current,1,1,3
P10088,ctl,M,58,18.6,129,current,0,5,1
P10089,ctl,F,73,21.7,132,current,0,8,3
P10090,ctl,M,56,21.6,133,never,0,2,3
P10091,tx,M,66,29.1,127,never,0,5,4
P10092,tx,M,55,NA,148,never,0,1,5
P10093,tx,M,70,24.9,138,never,0,5,2
P10094,tx,F,48,23.2,121,never,0,2,3
P10095,tx,F,49,26.6,147,never,1,1,4
P10096,ctl,F,63,17.3,134,never,1,8,1
P10097,ctl,M,53,25.2,148,never,1,3,2
P10098,tx,F,42,21.1,NA,current,0,1,2
P10099,tx,F,57,24.6,132,current,0,3,5
P10100,ctl,F,50,18.8,133,never,1,3,4
P10101,tx,M,61,23.3,109,never,0,2,1
P10102,ctl,F,62,22.4,150,current,0,4,2
P10103,ctl,M,67,19.4,141,never,0,3,4
P10104,ctl,M,49,31.6,113,current,0,5,4
P10105,tx,F,76,29.2,111,never,1,1,5
P10106,ctl,F,58,27.1,146,never,0,4,4
P10107,tx,F,68,24.2,121,former,0,5,3
P10108,ctl,F,68,24.9,152,never,0,11,1
P10109,tx,M,69,24.4,115,current,0,4,3
P10110,tx,F,60,19.6,145,never,0,20,4
P10111,tx,F,66,16.5,125,never,0,4,3
P10112,tx,M,69,NA,123,never,0,2,4
P10113,tx,F,54,24.2,113,current,0,6,3
P10114,ctl,M,53,25.8,97,current,0,1,2
P10115,ctl,M,46,20.7,128,former,0,11,2
P10116,ctl,F,67,24.2,130,never,0,10,3
P10117,tx,M,71,24.2,91,never,1,5,4
P10118,ctl,F,39,28.1,106,never,1,2,5
P10119,ctl,F,47,27.9,147,never,0,6,5
P10120,tx,M,65,30,127,never,0,5,5
P10121,ctl,M,50,20.5,145,never,1,1,2
P10122,tx,F,53,26.2,130,never,0,1,2
P10123,ctl,M,64,19.5,140,current,0,2,4
P10124,ctl,F,51,21.9,141,former,1,3,3
P10125,ctl,M,43,28.7,144,current,0,2,4
P10126,tx,M,42,19.1,155,current,0,2,2
P10127,ctl,M,51,23.3,137,never,1,2,1
P10128,ctl,M,65,23,127,never,0,9,2
P10129,ctl,M,65,21,137,current,0,8,2
P10130,ctl,F,42,25.1,166,never,0,5,4
P10131,tx,F,33,27.8,117,current,0,3,5
P10132,ctl,F,69,23.5,142,current,0,5,4
P10133,ctl,F,43,25.4,120,former,1,2,3
P10134,tx,F,51,26,NA,former,0,3,3
P10135,tx,M,52,23.5,137,current,0,5,4
P10136,tx,F,56,21.7,144,former,0,8,2
P10137,ctl,M,37,20.4,118,former,0,3,3
P10138,ctl,F,43,23.1,143,current,0,6,4
P10139,ctl,F,45,21.6,150,former,0,4,2
P10140,tx,F,56,20.2,111,never,0,1,5
P10141,tx,F,65,22.3,114,never,0,1,5
P10142,tx,M,45,29.4,117,never,0,1,2
P10143,ctl,M,57,27.1,130,former,0,8,2
P10144,ctl,M,57,29.5,131,former,0,2,4
P10145,tx,F,57,24.9,136,current,1,4,5
P10146,ctl,M,54,23,132,former,0,12,4
P10147,ctl,M,54,27.5,124,never,1,2,1
P10148,tx,M,48,22.6,108,never,0,2,4
P10149,tx,M,66,23.5,126,current,0,2,3
P10150,tx,F,60,31.7,126,never,0,6,3
P10151,ctl,M,47,25.9,127,current,1,9,4
P10152,tx,F,53,23.4,116,former,0,2,5
P10153,tx,F,50,19,157,current,0,7,1
P10154,ctl,F,73,25.8,147,current,0,3,3
P10155,ctl,F,55,22.9,140,never,0,3,5
P10156,tx,M,57,26.7,98,never,0,8,1
P10157,tx,F,52,NA,148,never,0,5,3
P10158,ctl,M,46,18.6,118,former,1,8,1
P10159,tx,M,34,25.5,134,current,1,6,2
P10160,ctl,F,60,25.7,115,current,1,24,1
P10161,tx,M,61,28.5,148,never,0,4,3
P10162,tx,M,33,25.4,112,never,0,3,3
P10163,tx,M,39,26.4,120,never,1,2,2
P10164,tx,M,73,27.6,124,current,0,3,1
P10165,ctl,M,53,21.3,127,former,1,4,5
P10166,ctl,M,50,22.1,134,current,0,3,2
P10167,ctl,M,45,28.9,139,never,1,15,4
P10168,ctl,M,55,25.5,141,never,1,3,3
P10169,ctl,M,54,23,142,former,0,2,2
P10170,tx,M,55,25.1,133,never,1,5,4
P10171,ctl,M,68,20.8,128,never,1,2,2
P10172,tx,F,51,25.2,123,current,0,2,3
P10173,ctl,F,52,31.3,141,never,1,2,5
P10174,tx,M,52,24.6,131,current,0,3,4
P10175,tx,M,49,23.4,143,current,0,7,2
P10176,ctl,M,62,22.9,138,never,0,3,3
P10177,tx,M,54,23.8,117,never,1,6,3
P10178,tx,F,72,24.5,116,never,0,1,3
P10179,tx,M,46,NA,123,never,0,18,2
P10180,ctl,F,60,22.6,120,never,0,17,1
", stringsAsFactors = FALSE)
dat$smoke <- factor(dat$smoke, levels = c("never", "former", "current"))
dat$group <- factor(dat$group, levels = c("tx", "ctl"))

ex1 <- data.frame(A=c(2,2,4,3,3,4,3,1,1,4,1,2,1,3,4,1,1,3,4,1,3,4,4,1,3,2,3,1,1,2,2,3,2,1,3,3,2,2,3,4,4,4,1,1,4,2,2,1,4,2,2,3,2,3,4,2,4,3,1,1,3,4,4,4,3,2,2,3,2,2,4,1,2,3,1,3,2,2,2,2),B=c(2,1,4,3,3,4,3,1,2,4,1,2,2,4,4,1,1,3,3,1,3,3,4,1,3,2,3,1,1,2,2,2,2,1,3,2,2,3,3,3,3,4,1,1,4,2,2,2,3,2,2,3,1,2,3,2,4,3,1,1,3,4,3,4,2,3,1,3,2,3,3,1,2,3,1,4,2,1,2,2))
ex2 <- data.frame(R1=c("suspicious","suspicious","benign","benign","suspicious","benign","benign","benign","benign","benign","benign","benign","benign","benign","suspicious","malignant","malignant","benign","benign","benign","malignant","suspicious","benign","benign","suspicious","benign","suspicious","suspicious","benign","malignant","benign","malignant","malignant","malignant","malignant","malignant","benign","malignant","benign","suspicious","benign","suspicious","malignant","suspicious","malignant","benign","malignant","suspicious","suspicious","benign"),R2=c("suspicious","benign","benign","benign","suspicious","benign","benign","benign","benign","benign","benign","benign","benign","benign","benign","malignant","benign","benign","benign","benign","malignant","suspicious","benign","benign","suspicious","benign","suspicious","suspicious","benign","malignant","benign","malignant","malignant","malignant","malignant","malignant","benign","malignant","benign","suspicious","benign","suspicious","malignant","benign","benign","benign","malignant","malignant","suspicious","benign"),R3=c("suspicious","benign","benign","benign","suspicious","benign","benign","benign","benign","benign","benign","benign","suspicious","benign","suspicious","malignant","malignant","benign","benign","benign","malignant","suspicious","benign","benign","suspicious","benign","suspicious","suspicious","benign","malignant","benign","malignant","benign","malignant","benign","malignant","benign","malignant","benign","suspicious","benign","suspicious","malignant","benign","benign","benign","malignant","suspicious","suspicious","benign"))
ex3 <- data.frame(A=c(45.4,39.8,46.8,24.4,32.4,30.9,29.1,28.7,33.9,21.1,38.3,32.5,39.6,22.4,17.4,45.7,32.5,26.9,45,15.3,31.1,36,46,37,27.9,39.3,34.9,27.6,24.3,40.8,30.6,28.9,24.1,32,25.3,28.7,27.3,23.9,39,33.1,31.3,11.1,23.3,18.9,33.2,22.7,46.2,14.1,43.5,39.7,6,19.2,34.2,30.2,30.6,41.4,21.7,25.9,23,20.8),B=c(47.2,40,49.5,25.3,31.7,31.6,32.8,25.5,34.7,24.9,39.4,33,41,23,16.8,47.2,31.3,28.8,47.4,18.7,30.8,37.2,46.2,36.8,31.2,40.6,36.3,27.4,26.4,41.8,31.8,30.5,26.8,36,27.1,31.4,29.2,29.7,39.7,36,30.1,12.3,23.7,22.3,32.4,21.9,47,14.8,40.9,40.1,10.9,19.6,37.7,31,33.9,43,20.2,26.3,24.4,21))

tool <- c(
  "welch_p" = 0.0005343527468,
  "student_p" = 0.0005091895736,
  "meandiff" = -7.636748182,
  "meandiff_lo" = -11.90586831,
  "meandiff_hi" = -3.367628057,
  "hedges_g" = -0.5350010624,
  "hl_est" = 0,
  "hl_lo" = -1,
  "hl_hi" = 0,
  "kw2_p" = 0.2983719438,
  "anova_p" = 0.7984283349,
  "eta2" = 0.002629403305,
  "kw3_p" = 0.4168012898,
  "kw3_H" = 1.750291388,
  "kw3_eps2" = 0.009778164178,
  "gh_p_never-former" = 0.7610223743,
  "gh_p_never-current" = 0.9956775938,
  "gh_p_former-current" = 0.8467427057,
  "dunn_z_never-former" = -1.034767853,
  "dunn_p_never-former" = 0.3007773558,
  "dunn_padj_never-former" = 0.7846251995,
  "dunn_z_never-current" = -1.122754638,
  "dunn_p_never-current" = 0.2615417332,
  "dunn_padj_never-current" = 0.7846251995,
  "dunn_z_former-current" = 0.02689503182,
  "dunn_p_former-current" = 0.978543397,
  "dunn_padj_former-current" = 0.978543397,
  "sw_sbp_tx_W" = 0.9826182842,
  "sw_sbp_tx_p" = 0.3093247581,
  "sw_los_W" = 0.7974922953,
  "sw_los_p" = 1.587618925e-14,
  "chisq_sex_x" = 0.2093293707,
  "chisq_sex_p" = 0.6472935448,
  "cramerV_sex" = 0.03410192001,
  "chisq_smoke_x" = 4.811733595,
  "chisq_smoke_p" = 0.0901872876,
  "cramerV_smoke" = 0.1634987869,
  "fisher_2x2_p" = 0.52,
  "fisher_3x2_p" = 0.2140120416,
  "fisher_3x5_p" = 0.6768646271,
  "wilson_lo" = 0.1487133543,
  "wilson_hi" = 0.3184731047,
  "newcombe_d" = 0,
  "newcombe_lo" = -0.1211106356,
  "newcombe_hi" = 0.1211106356,
  "pearson_r" = 0.09260001019,
  "pearson_p" = 0.2242566932,
  "spearman_rho" = 0.1093689146,
  "spearman_p" = 0.1438773847,
  "holm_1" = 0.04,
  "holm_2" = 0.09,
  "holm_3" = 0.09,
  "holm_4" = 0.2,
  "holm_5" = 0.025,
  "kappa_unw" = 0.597146454,
  "kappa_lin" = 0.7416576964,
  "kappa_quad" = 0.8616714697,
  "fleiss_kappa" = 0.8008555834,
  "icc1" = 0.9741152335,
  "icc1k" = 0.9868879151,
  "icc21" = 0.9742244134,
  "icc2k" = 0.986943943,
  "icc31" = 0.9825127383,
  "icc3k" = 0.9911792437,
  "ba_bias" = -1.221666667,
  "ba_loa_lo" = -4.597269671,
  "ba_loa_hi" = 2.153936338,
  "ba_p" = 8.764024668e-07
)

res <- list()
add <- function(key, r_value, tol = 1e-4, note = "") {
  res[[length(res) + 1]] <<- data.frame(item = key, tool = unname(tool[key]),
    R = as.numeric(r_value), tol = tol, note = note, stringsAsFactors = FALSE)
}
safely <- function(label, expr) tryCatch(expr, error = function(e)
  message("!! ", label, " 無法執行：", conditionMessage(e)))

sT <- na.omit(dat$sbp[dat$group == "tx"]);  sC <- na.omit(dat$sbp[dat$group == "ctl"])
lT <- dat$los[dat$group == "tx"];           lC <- dat$los[dat$group == "ctl"]

# ---- 兩組連續變項 -------------------------------------------------------
add("welch_p",   t.test(sT, sC)$p.value)
add("student_p", t.test(sT, sC, var.equal = TRUE)$p.value)
tt <- t.test(sT, sC)
add("meandiff",    unname(tt$estimate[1] - tt$estimate[2]))
add("meandiff_lo", tt$conf.int[1]); add("meandiff_hi", tt$conf.int[2])
safely("Hedges g", add("hedges_g", effectsize::hedges_g(sT, sC)$Hedges_g, tol = 1e-3,
  note = "小樣本校正公式不同，允許 0.001"))
hl <- wilcox.test(lT, lC, conf.int = TRUE, exact = FALSE, correct = FALSE)
add("hl_est", hl$estimate, tol = 0.5, note = "整數資料有同分，HL 估計可能差一格")
add("hl_lo",  hl$conf.int[1], tol = 1, note = "工具用常態近似取排序位置，R 用反推檢定；允許差 1")
add("hl_hi",  hl$conf.int[2], tol = 1, note = "同上")
add("kw2_p", kruskal.test(list(lT, lC))$p.value)

# ---- 三組以上 -----------------------------------------------------------
a <- aov(sbp ~ smoke, data = dat); s <- summary(a)[[1]]
add("anova_p", s[["Pr(>F)"]][1])
add("eta2", s[["Sum Sq"]][1] / sum(s[["Sum Sq"]]))
kt <- kruskal.test(los ~ smoke, data = dat)
add("kw3_p", kt$p.value); add("kw3_H", kt$statistic)
add("kw3_eps2", kt$statistic / (sum(!is.na(dat$los)) - 1))

key2 <- function(a, b) paste(sort(c(a, b)), collapse = "|")
tkey <- function(k) { p <- strsplit(sub("^[a-z_]+_(p|z|padj)_", "", k), "-")[[1]]; key2(p[1], p[2]) }
safely("Games-Howell", {
  gh <- rstatix::games_howell_test(dat[!is.na(dat$sbp), ], sbp ~ smoke)
  for (k in grep("^gh_p_", names(tool), value = TRUE)) {
    i <- which(mapply(key2, gh$group1, gh$group2) == tkey(k)); add(k, gh$p.adj[i], tol = 1e-3,
      note = "Tukey 分布數值積分，允許 0.001") }
})
safely("Dunn", {
  dn <- dunn.test::dunn.test(dat$los, dat$smoke, method = "holm", altp = TRUE, kw = FALSE, table = FALSE)
  cmp <- strsplit(dn$comparisons, " - ")
  ck <- vapply(cmp, function(p) key2(p[1], p[2]), "")
  for (k in grep("^dunn_", names(tool), value = TRUE)) {
    i <- which(ck == tkey(k))
    if (grepl("^dunn_z_", k)) add(k, abs(dn$Z[i]) * sign(tool[k]), note = "z 只比絕對值（正負號取決於相減順序）")
    if (grepl("^dunn_p_", k)) add(k, dn$altP[i])
    if (grepl("^dunn_padj_", k)) add(k, dn$altP.adjusted[i])
  }
})

# ---- 常態性 -------------------------------------------------------------
sw <- shapiro.test(sT); add("sw_sbp_tx_W", sw$statistic); add("sw_sbp_tx_p", sw$p.value)
sw <- shapiro.test(dat$los); add("sw_los_W", sw$statistic); add("sw_los_p", sw$p.value, tol = 1e-12)

# ---- 類別變項 -----------------------------------------------------------
t1 <- table(factor(dat$sex, levels = c("F", "M")), dat$group)
c1 <- chisq.test(t1, correct = FALSE)
add("chisq_sex_x", c1$statistic); add("chisq_sex_p", c1$p.value, note = "R 的 2×2 預設有 Yates 校正；此處用 correct = FALSE 對照")
safely("Cramer V", add("cramerV_sex", DescTools::CramerV(t1)))
t2 <- table(dat$smoke, dat$group); c2 <- chisq.test(t2)
add("chisq_smoke_x", c2$statistic); add("chisq_smoke_p", c2$p.value)
safely("Cramer V", add("cramerV_smoke", DescTools::CramerV(t2)))
d25 <- dat[1:25, ]; d30 <- dat[1:30, ]
add("fisher_2x2_p", fisher.test(table(factor(d25$sex, levels = c("F","M")), factor(d25$dm, levels = 0:1)))$p.value)
add("fisher_3x2_p", fisher.test(table(d30$smoke, factor(d30$dm, levels = 0:1)))$p.value)
add("fisher_3x5_p", fisher.test(table(d30$smoke, factor(d30$sat, levels = 1:5)))$p.value, tol = 0.02,
  note = "工具對較大的表改用蒙地卡羅 5000 次，允許 ±0.02")

# ---- 比例 ---------------------------------------------------------------
xT <- sum(dat$dm[dat$group == "tx"]); nT <- sum(dat$group == "tx")
xC <- sum(dat$dm[dat$group == "ctl"]); nC <- sum(dat$group == "ctl")
w <- prop.test(xT, nT, correct = FALSE)$conf.int; add("wilson_lo", w[1]); add("wilson_hi", w[2])
safely("Newcombe", {
  nb <- DescTools::BinomDiffCI(xT, nT, xC, nC, method = "score")
  add("newcombe_d", nb[1, "est"]); add("newcombe_lo", nb[1, "lwr.ci"]); add("newcombe_hi", nb[1, "upr.ci"]) })

# ---- 相關 ---------------------------------------------------------------
ok <- complete.cases(dat$age, dat$sbp); ct <- cor.test(dat$age[ok], dat$sbp[ok])
add("pearson_r", ct$estimate); add("pearson_p", ct$p.value)
cs <- suppressWarnings(cor.test(dat$age, dat$los, method = "spearman", exact = FALSE))
add("spearman_rho", cs$estimate); add("spearman_p", cs$p.value, note = "工具用 t 近似，對照 exact = FALSE")

# ---- 多重比較校正 -------------------------------------------------------
h <- p.adjust(c(0.01, 0.04, 0.03, 0.2, 0.005), "holm")
for (i in 1:5) add(paste0("holm_", i), h[i])

# ---- 評分者一致性 -------------------------------------------------------
safely("kappa", {
  add("kappa_unw",  irr::kappa2(ex1, "unweighted")$value)
  add("kappa_lin",  irr::kappa2(ex1, "equal")$value)
  add("kappa_quad", irr::kappa2(ex1, "squared")$value)
  add("fleiss_kappa", irr::kappam.fleiss(ex2)$value)
  ic <- function(m, t, u) irr::icc(ex3, model = m, type = t, unit = u)$value
  add("icc1",  ic("oneway", "consistency", "single"));  add("icc1k", ic("oneway", "consistency", "average"))
  add("icc21", ic("twoway", "agreement", "single"));    add("icc2k", ic("twoway", "agreement", "average"))
  add("icc31", ic("twoway", "consistency", "single"));  add("icc3k", ic("twoway", "consistency", "average"))
})
dd <- ex3$A - ex3$B
add("ba_bias", mean(dd)); add("ba_loa_lo", mean(dd) - 1.96 * sd(dd)); add("ba_loa_hi", mean(dd) + 1.96 * sd(dd))
add("ba_p", t.test(dd)$p.value, tol = 1e-9)

# ---- 結果 ---------------------------------------------------------------
out <- do.call(rbind, res)
out$diff <- out$tool - out$R
out$result <- ifelse(is.na(out$diff), "無法比對",
  ifelse(abs(out$diff) <= pmax(out$tol, 1e-6 * abs(out$R)), "一致", "不一致"))
missing <- setdiff(names(tool), out$item)
op <- options(width = 200, digits = 7)
print(out[, c("item", "tool", "R", "diff", "result", "note")], row.names = FALSE)
write.csv(out, "r_check_result.csv", row.names = FALSE, fileEncoding = "UTF-8")
cat("\n==== 總結 ====\n")
cat(R.version.string, "\n")
cat("比對項目：", nrow(out), "；一致：", sum(out$result == "一致"),
    "；不一致：", sum(out$result == "不一致"), "；未比對：", length(missing), "\n")
if (length(missing)) cat("未比對（多半是套件沒裝好）：", paste(missing, collapse = ", "), "\n")
bad <- out[out$result != "一致", ]
if (nrow(bad)) { cat("\n需要檢查的項目：\n"); print(bad[, c("item", "tool", "R", "diff", "note")], row.names = FALSE) }
options(op)
