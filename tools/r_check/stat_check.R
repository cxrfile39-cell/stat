# =====================================================================
#  Excel 欄位分析器：統計方法與 R 的核對腳本
#  https://cxrfile39-cell.github.io/stat/
#
#  使用方式：在 RStudio 開啟本檔，全選後執行（或按 Source）。
#  第一次執行會自動安裝缺少的套件（需要網路）。
#  最後會印出對照表，並在工作目錄存成 r_check_result.csv。
#  請把畫面最後的「總結」和對照表貼回給 Claude。
#
#  資料：工具內建「範例資料」180 位虛構病人（含重複測量欄位 sbp3、sbp6、ctl0、ctl6 與存活資料 fu、death），以及教學頁
#  評分者一致性的三個範例（ex1 兩位醫師 1–4 級、ex2 三位病理師
#  三分類、ex3 兩位測量者連續值）。tool 向量是工具算出的數值。
# =====================================================================

pkgs <- c("dunn.test", "irr", "pROC", "brant", "ResourceSelection")   # 都是小套件，安裝很快；其他都用 R 內建功能（survival、MASS、nnet 為 R 隨附）
miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(miss)) install.packages(miss)

dat <- read.csv(text = "
id,group,sex,age,bmi,sbp,smoke,dm,los,sat,sbp3,sbp6,ctl0,ctl6,fu,death
P10001,ctl,M,56,20.7,143,current,1,5,3,164,171,no,no,0.5,1
P10002,tx,M,55,28.9,141,former,0,4,3,151,155,no,no,26.5,0
P10003,ctl,F,56,19.8,116,former,0,8,4,112,114,yes,yes,16,0
P10004,ctl,M,68,18.6,130,never,0,17,2,128,128,yes,yes,41.5,0
P10005,ctl,M,71,22.1,146,never,0,2,1,133,130,no,yes,34,0
P10006,ctl,M,70,25.5,140,never,0,2,2,140,149,no,no,13,1
P10007,tx,F,72,34.2,147,former,0,3,4,136,121,no,yes,21,0
P10008,tx,F,39,24.5,127,never,0,6,1,121,111,yes,yes,22,0
P10009,tx,M,47,21.6,109,current,0,17,4,92,84,yes,yes,25.5,1
P10010,ctl,M,58,20.8,163,former,0,1,5,145,143,no,no,19,1
P10011,ctl,F,74,19.9,136,never,0,2,2,143,148,yes,no,32,0
P10012,ctl,M,60,29.2,125,former,0,12,1,130,123,yes,yes,11.5,1
P10013,ctl,M,55,20.3,148,never,0,1,5,141,127,no,yes,8,1
P10014,tx,M,45,24.6,154,never,0,1,5,169,171,no,no,24,0
P10015,ctl,F,59,29.8,121,current,0,1,3,112,107,yes,yes,6.5,0
P10016,tx,F,68,23.3,134,current,0,4,3,137,NA,yes,NA,41,1
P10017,tx,M,42,29.5,123,never,0,4,4,97,NA,yes,NA,31.5,0
P10018,ctl,M,63,24.6,122,never,0,7,3,124,126,yes,yes,38.5,1
P10019,ctl,F,69,25.5,127,former,0,9,2,134,134,yes,yes,21.5,0
P10020,ctl,F,57,28.1,141,never,0,4,5,136,127,no,yes,13,1
P10021,ctl,M,78,19.3,156,never,0,12,3,145,NA,no,NA,19,0
P10022,ctl,M,72,23.4,137,former,0,2,3,139,128,yes,yes,5.5,1
P10023,tx,M,63,25.5,116,former,0,3,3,NA,NA,yes,NA,8,0
P10024,tx,M,40,30.8,145,never,1,4,3,131,116,no,yes,40.5,0
P10025,tx,F,57,23.4,127,current,0,3,4,125,125,yes,yes,20,0
P10026,ctl,F,66,22.9,125,former,0,6,2,130,130,yes,yes,20.5,0
P10027,tx,M,24,31.6,106,current,1,10,4,92,89,yes,yes,21.5,1
P10028,tx,F,39,19.4,NA,never,0,3,4,NA,NA,NA,NA,12.5,0
P10029,ctl,M,60,26.1,142,never,1,1,1,134,127,no,yes,9,0
P10030,tx,F,72,33.5,131,never,0,3,4,132,126,yes,yes,21.5,1
P10031,ctl,M,49,21.4,NA,former,0,7,2,NA,NA,NA,NA,45.5,0
P10032,tx,F,59,20.9,158,never,0,6,3,143,NA,no,NA,13,1
P10033,ctl,F,56,22.8,135,never,0,6,2,133,119,yes,yes,44.5,0
P10034,ctl,M,52,27.7,132,former,0,1,4,128,NA,yes,NA,39.5,0
P10035,tx,F,62,23.3,126,never,1,7,4,112,103,yes,yes,12.5,0
P10036,ctl,M,66,19.5,145,current,0,2,4,164,168,no,no,17,0
P10037,ctl,M,65,22.9,123,never,0,10,2,127,132,yes,yes,33,0
P10038,ctl,M,60,NA,142,former,0,6,3,153,152,no,no,8,0
P10039,tx,F,71,24.9,NA,current,0,19,2,NA,NA,NA,NA,33,1
P10040,tx,M,70,23.6,128,former,1,5,2,NA,NA,yes,NA,36,0
P10041,ctl,M,54,17.9,97,current,0,8,5,105,102,yes,yes,12.5,0
P10042,tx,M,89,19.9,106,never,0,4,5,105,97,yes,yes,39,0
P10043,ctl,M,60,26.3,135,never,0,2,2,128,NA,yes,NA,9,0
P10044,tx,F,58,28.8,136,former,0,4,2,121,116,yes,yes,21.5,0
P10045,tx,M,59,23.1,145,never,0,5,1,144,145,no,no,14,0
P10046,tx,F,25,23.6,117,never,0,1,4,121,123,yes,yes,36,0
P10047,ctl,F,42,NA,155,former,0,1,4,NA,NA,no,NA,8,1
P10048,tx,M,59,20.5,141,former,0,3,2,140,137,no,yes,8.5,0
P10049,ctl,F,48,25.7,126,never,0,1,4,122,118,yes,yes,32.5,0
P10050,tx,M,57,NA,103,current,0,2,5,102,103,yes,yes,18.5,0
P10051,tx,M,53,27.1,119,never,0,4,1,112,110,yes,yes,22.5,0
P10052,ctl,M,56,25.8,155,current,0,2,2,153,164,no,no,18.5,0
P10053,tx,M,50,29.3,104,former,0,5,4,106,97,yes,yes,25,0
P10054,ctl,M,65,18.1,144,former,0,4,2,150,148,no,no,14.5,0
P10055,tx,M,60,34.3,115,never,0,4,5,106,103,yes,yes,21,0
P10056,ctl,F,95,21.5,151,current,0,7,1,130,121,no,yes,27,1
P10057,tx,M,53,24.2,133,never,0,4,3,121,115,yes,yes,23,0
P10058,tx,M,61,19,120,current,0,3,2,108,109,yes,yes,34.5,0
P10059,tx,M,59,25.3,134,never,0,3,5,130,NA,yes,NA,32.5,0
P10060,tx,M,63,18.6,126,former,1,3,3,129,129,yes,yes,33,1
P10061,tx,M,54,35.8,123,current,1,9,3,NA,NA,yes,NA,32.5,0
P10062,tx,F,50,21,103,never,0,5,3,106,104,yes,yes,14,0
P10063,ctl,M,64,23.3,106,never,0,8,2,102,103,yes,yes,42,0
P10064,tx,M,32,20.9,121,current,1,5,2,127,129,yes,yes,17.5,0
P10065,tx,M,81,19.6,150,current,1,1,3,139,146,no,no,35,1
P10066,tx,F,50,25.2,119,former,0,3,1,123,127,yes,yes,8.5,1
P10067,ctl,M,55,22.2,143,never,0,3,4,129,132,no,yes,10,0
P10068,ctl,M,55,33.9,125,never,0,2,3,122,122,yes,yes,31.5,0
P10069,ctl,M,83,NA,123,current,0,12,1,123,112,yes,yes,19,0
P10070,ctl,F,68,26.6,130,current,0,2,3,138,134,yes,yes,7,0
P10071,tx,M,56,18.9,102,never,0,8,5,NA,NA,yes,NA,34.5,0
P10072,ctl,M,71,33.7,141,former,1,3,3,154,144,no,no,21.5,0
P10073,ctl,M,59,20,156,former,0,6,4,151,155,no,no,33.5,0
P10074,tx,M,45,26.5,NA,current,1,6,1,NA,NA,NA,NA,39.5,0
P10075,tx,M,79,25.3,151,never,0,7,5,142,134,no,yes,22,0
P10076,tx,M,53,30.4,123,current,0,2,5,121,122,yes,yes,2,1
P10077,ctl,M,51,24.8,143,never,0,3,2,142,139,no,yes,22,0
P10078,ctl,F,70,25.6,124,never,0,3,1,125,126,yes,yes,7.5,0
P10079,tx,F,74,26.6,115,never,0,2,1,123,128,yes,yes,13,0
P10080,tx,M,53,19.4,137,never,1,3,4,145,149,yes,no,41.5,1
P10081,ctl,M,72,19,125,never,0,2,1,120,126,yes,yes,2.5,1
P10082,ctl,F,79,20.8,138,current,0,17,3,132,124,yes,yes,36,0
P10083,tx,M,61,24.5,149,current,0,1,3,136,131,no,yes,25.5,0
P10084,ctl,M,58,21.9,129,former,0,5,3,127,125,yes,yes,38.5,0
P10085,tx,M,59,31.4,150,never,1,12,1,138,149,no,no,39.5,0
P10086,ctl,F,59,19.8,146,current,0,10,5,136,143,no,no,44,0
P10087,tx,F,44,26.2,131,current,1,1,3,141,141,yes,no,37,0
P10088,ctl,M,58,18.6,129,current,0,5,1,129,131,yes,yes,24.5,0
P10089,ctl,F,73,21.7,132,current,0,8,3,138,132,yes,yes,10.5,0
P10090,ctl,M,56,21.6,133,never,0,2,3,125,121,yes,yes,13,0
P10091,tx,M,66,29.1,127,never,0,5,4,124,122,yes,yes,42.5,0
P10092,tx,M,55,NA,148,never,0,1,5,147,130,no,yes,21.5,0
P10093,tx,M,70,24.9,138,never,0,5,2,135,152,yes,no,25,1
P10094,tx,F,48,23.2,121,never,0,2,3,119,101,yes,yes,13,0
P10095,tx,F,49,26.6,147,never,1,1,4,151,153,no,no,27,0
P10096,ctl,F,63,17.3,134,never,1,8,1,125,129,yes,yes,9.5,0
P10097,ctl,M,53,25.2,148,never,1,3,2,130,126,no,yes,17.5,1
P10098,tx,F,42,21.1,NA,current,0,1,2,NA,NA,NA,NA,41,0
P10099,tx,F,57,24.6,132,current,0,3,5,115,109,yes,yes,22,0
P10100,ctl,F,50,18.8,133,never,1,3,4,136,142,yes,no,48,0
P10101,tx,M,61,23.3,109,never,0,2,1,98,NA,yes,NA,11,0
P10102,ctl,F,62,22.4,150,current,0,4,2,152,152,no,no,30.5,0
P10103,ctl,M,67,19.4,141,never,0,3,4,134,142,no,no,8.5,0
P10104,ctl,M,49,31.6,113,current,0,5,4,109,105,yes,yes,17,1
P10105,tx,F,76,29.2,111,never,1,1,5,116,122,yes,yes,2,1
P10106,ctl,F,58,27.1,146,never,0,4,4,161,159,no,no,7,0
P10107,tx,F,68,24.2,121,former,0,5,3,122,108,yes,yes,39,0
P10108,ctl,F,68,24.9,152,never,0,11,1,148,146,no,no,23.5,0
P10109,tx,M,69,24.4,115,current,0,4,3,98,80,yes,yes,28.5,0
P10110,tx,F,60,19.6,145,never,0,20,4,140,154,no,no,42,0
P10111,tx,F,66,16.5,125,never,0,4,3,119,107,yes,yes,45,0
P10112,tx,M,69,NA,123,never,0,2,4,123,128,yes,yes,19.5,0
P10113,tx,F,54,24.2,113,current,0,6,3,NA,NA,yes,NA,24,0
P10114,ctl,M,53,25.8,97,current,0,1,2,94,NA,yes,NA,12.5,0
P10115,ctl,M,46,20.7,128,former,0,11,2,128,130,yes,yes,44.5,0
P10116,ctl,F,67,24.2,130,never,0,10,3,124,116,yes,yes,20,0
P10117,tx,M,71,24.2,91,never,1,5,4,81,65,yes,yes,27,0
P10118,ctl,F,39,28.1,106,never,1,2,5,98,88,yes,yes,46.5,0
P10119,ctl,F,47,27.9,147,never,0,6,5,130,123,no,yes,17,0
P10120,tx,M,65,30,127,never,0,5,5,127,127,yes,yes,44.5,0
P10121,ctl,M,50,20.5,145,never,1,1,2,148,142,no,no,33.5,0
P10122,tx,F,53,26.2,130,never,0,1,2,127,113,yes,yes,16.5,0
P10123,ctl,M,64,19.5,140,current,0,2,4,142,143,no,no,27.5,0
P10124,ctl,F,51,21.9,141,former,1,3,3,148,160,no,no,44,0
P10125,ctl,M,43,28.7,144,current,0,2,4,126,NA,no,NA,26,1
P10126,tx,M,42,19.1,155,current,0,2,2,149,NA,no,NA,9.5,0
P10127,ctl,M,51,23.3,137,never,1,2,1,140,NA,yes,NA,1,1
P10128,ctl,M,65,23,127,never,0,9,2,118,115,yes,yes,28,0
P10129,ctl,M,65,21,137,current,0,8,2,129,123,yes,yes,6.5,0
P10130,ctl,F,42,25.1,166,never,0,5,4,161,165,no,no,11.5,0
P10131,tx,F,33,27.8,117,current,0,3,5,125,132,yes,yes,22,0
P10132,ctl,F,69,23.5,142,current,0,5,4,149,159,no,no,11.5,1
P10133,ctl,F,43,25.4,120,former,1,2,3,114,110,yes,yes,9,0
P10134,tx,F,51,26,NA,former,0,3,3,NA,NA,NA,NA,36,0
P10135,tx,M,52,23.5,137,current,0,5,4,148,144,yes,no,36,0
P10136,tx,F,56,21.7,144,former,0,8,2,152,142,no,no,44.5,0
P10137,ctl,M,37,20.4,118,former,0,3,3,109,111,yes,yes,11,0
P10138,ctl,F,43,23.1,143,current,0,6,4,136,135,no,yes,23,1
P10139,ctl,F,45,21.6,150,former,0,4,2,147,152,no,no,7.5,0
P10140,tx,F,56,20.2,111,never,0,1,5,106,88,yes,yes,21.5,0
P10141,tx,F,65,22.3,114,never,0,1,5,112,129,yes,yes,10,0
P10142,tx,M,45,29.4,117,never,0,1,2,127,122,yes,yes,21.5,0
P10143,ctl,M,57,27.1,130,former,0,8,2,135,133,yes,yes,27.5,0
P10144,ctl,M,57,29.5,131,former,0,2,4,127,120,yes,yes,25,1
P10145,tx,F,57,24.9,136,current,1,4,5,141,136,yes,yes,12.5,0
P10146,ctl,M,54,23,132,former,0,12,4,127,129,yes,yes,18.5,0
P10147,ctl,M,54,27.5,124,never,1,2,1,121,129,yes,yes,45.5,0
P10148,tx,M,48,22.6,108,never,0,2,4,103,99,yes,yes,42,0
P10149,tx,M,66,23.5,126,current,0,2,3,107,79,yes,yes,30,0
P10150,tx,F,60,31.7,126,never,0,6,3,122,120,yes,yes,10,0
P10151,ctl,M,47,25.9,127,current,1,9,4,129,133,yes,yes,7.5,0
P10152,tx,F,53,23.4,116,former,0,2,5,106,92,yes,yes,24.5,0
P10153,tx,F,50,19,157,current,0,7,1,153,134,no,yes,7,0
P10154,ctl,F,73,25.8,147,current,0,3,3,167,182,no,no,1,1
P10155,ctl,F,55,22.9,140,never,0,3,5,132,135,no,yes,22.5,0
P10156,tx,M,57,26.7,98,never,0,8,1,88,73,yes,yes,7.5,0
P10157,tx,F,52,NA,148,never,0,5,3,140,NA,no,NA,7.5,0
P10158,ctl,M,46,18.6,118,former,1,8,1,115,102,yes,yes,14,0
P10159,tx,M,34,25.5,134,current,1,6,2,121,123,yes,yes,34.5,0
P10160,ctl,F,60,25.7,115,current,1,24,1,97,89,yes,yes,4,1
P10161,tx,M,61,28.5,148,never,0,4,3,139,131,no,yes,6.5,0
P10162,tx,M,33,25.4,112,never,0,3,3,102,105,yes,yes,33.5,0
P10163,tx,M,39,26.4,120,never,1,2,2,117,123,yes,yes,17.5,0
P10164,tx,M,73,27.6,124,current,0,3,1,110,93,yes,yes,8,0
P10165,ctl,M,53,21.3,127,former,1,4,5,135,137,yes,yes,19,1
P10166,ctl,M,50,22.1,134,current,0,3,2,134,NA,yes,NA,13.5,1
P10167,ctl,M,45,28.9,139,never,1,15,4,143,144,yes,no,11,1
P10168,ctl,M,55,25.5,141,never,1,3,3,153,162,no,no,10.5,1
P10169,ctl,M,54,23,142,former,0,2,2,142,162,no,no,10,1
P10170,tx,M,55,25.1,133,never,1,5,4,126,126,yes,yes,32.5,0
P10171,ctl,M,68,20.8,128,never,1,2,2,117,108,yes,yes,7,1
P10172,tx,F,51,25.2,123,current,0,2,3,109,101,yes,yes,34.5,0
P10173,ctl,F,52,31.3,141,never,1,2,5,141,152,no,no,33,0
P10174,tx,M,52,24.6,131,current,0,3,4,138,142,yes,no,14,0
P10175,tx,M,49,23.4,143,current,0,7,2,141,142,no,no,34,0
P10176,ctl,M,62,22.9,138,never,0,3,3,134,128,yes,yes,12.5,0
P10177,tx,M,54,23.8,117,never,1,6,3,115,111,yes,yes,37.5,0
P10178,tx,F,72,24.5,116,never,0,1,3,NA,NA,yes,NA,30.5,0
P10179,tx,M,46,NA,123,never,0,18,2,108,96,yes,yes,20.5,0
P10180,ctl,F,60,22.6,120,never,0,17,1,109,107,yes,yes,36,0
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
  "ba_p" = 8.764024668e-07,
  "pt_t" = 4.528891928,
  "pt_p" = 1.12783141e-05,
  "pt_lo" = 1.682025709,
  "pt_hi" = 4.282046147,
  "pt_dz" = 0.3504561791,
  "wsr_V" = 8780,
  "wsr_p" = 1.417968013e-05,
  "rm_F" = 15.62713286,
  "rm_p" = 3.466484138e-07,
  "rm_gg" = 0.6495575246,
  "rm_pgg" = 2.043444165e-05,
  "rm_ges" = 0.01160806632,
  "rm_mauW" = 0.4604904692,
  "rm_mauP" = 0,
  "fr_X" = 17.90136054,
  "fr_p" = 0.0001296489335,
  "rm_ph1" = 0.0005110984377,
  "rm_ph2" = 0.0001161120064,
  "rm_ph3" = 0.001376910034,
  "fr_ph1" = 0.0005225862689,
  "fr_ph2" = 0.0002813415641,
  "fr_ph3" = 0.001571493179,
  "mc_x" = 3.703703704,
  "mc_p" = 0.05429182837,
  "mc_pex" = 0.0522389859,
  "cq_Q" = 7.5625,
  "cq_p" = 0.02279418088,
  "lm_b0" = -11.34664032,
  "lm_p0" = 0.3387843108,
  "lm_b1" = 1.103135233,
  "lm_p1" = 2.02038975e-28,
  "lm_b2" = -4.733682229,
  "lm_p2" = 0.04167698036,
  "lm_b3" = -0.08944196406,
  "lm_p3" = 0.3544581493,
  "lm_b4" = 0.4650261594,
  "lm_p4" = 0.8556252804,
  "lm_b5" = 2.041223328,
  "lm_p5" = 0.476275471,
  "lm_r2" = 0.6086609789,
  "lm_ar2" = 0.5953501279,
  "lm_F" = 45.7266764,
  "lm_pF" = 2.64000099e-28,
  "lg_b0" = 1.855886362,
  "lg_p0" = 0.3525036531,
  "lg_b1" = -0.00220792628,
  "lg_p1" = 0.8656809542,
  "lg_orlo1" = 0.9725907349,
  "lg_orhi1" = 1.023651416,
  "lg_b2" = -0.1999002993,
  "lg_p2" = 0.6141165332,
  "lg_orlo2" = 0.3764543989,
  "lg_orhi2" = 1.780969286,
  "lg_b3" = -0.04516204899,
  "lg_p3" = 0.0102248504,
  "lg_orlo3" = 0.9234587623,
  "lg_orhi3" = 0.9893620239,
  "lg_b4" = -0.3624151698,
  "lg_p4" = 0.4141043155,
  "lg_orlo4" = 0.2916594708,
  "lg_orhi4" = 1.660864107,
  "lg_b5" = -0.4041802434,
  "lg_p5" = 0.423398502,
  "lg_orlo5" = 0.2481462982,
  "lg_orhi5" = 1.795666582,
  "lg_LR" = 7.902840392,
  "lg_pLR" = 0.1616721999,
  "lg_nag" = 0.06779099217,
  "lg_mcf" = 0.04267901167,
  "lg_auc" = 0.6581196581,
  "km_s25_g0" = 0.6724232898,
  "km_lo25_g0" = 0.5661655575,
  "km_hi25_g0" = 0.7986234321,
  "km_s25_g1" = 0.8983836383,
  "km_lo25_g1" = 0.8274149896,
  "km_hi25_g1" = 0.9754393765,
  "fu_med" = 25,
  "lr_chi" = 7.34148141,
  "lr_p" = 0.006738128809,
  "cox_b0" = -0.9002621708,
  "cox_se0" = 0.3424220202,
  "cox_p0" = 0.008561085732,
  "cox_hrlo0" = 0.2077547465,
  "cox_hrhi0" = 0.7952272603,
  "cox_b1" = 0.02038410773,
  "cox_se1" = 0.0142257552,
  "cox_p1" = 0.1518859575,
  "cox_hrlo1" = 0.9925301787,
  "cox_hrhi1" = 1.049449851,
  "cox_b2" = 0.667582616,
  "cox_se2" = 0.359125587,
  "cox_p2" = 0.06303970572,
  "cox_hrlo2" = 0.9643600088,
  "cox_hrhi2" = 3.941084081,
  "cox_LR" = 11.46932926,
  "cox_W" = 10.69510652,
  "cox_score" = 11.24264357,
  "cox_C" = 0.6922818792,
  "km2_med" = 5,
  "km2_medlo" = 4,
  "km2_medhi" = 6,
  "roc_auc1" = 0.63375,
  "roc_lo1" = 0.5325859927,
  "roc_hi1" = 0.7349140073,
  "roc_thr1" = 55.5,
  "roc_se1" = 0.65,
  "roc_sp1" = 0.6142857143,
  "roc_auc2" = 0.5682765152,
  "roc_lo2" = 0.4596771553,
  "roc_hi2" = 0.676875875,
  "roc_thr2" = 24.85,
  "roc_se2" = 0.575,
  "roc_sp2" = 0.6212121212,
  "hl_X2" = 10.51575379,
  "hl_p" = 0.2306745567,
  "brier" = 0.16474006,
  "roc_cmp_p" = 0.3337036377,
  "roc_ppv1" = 0.325,
  "roc_ppvlo1" = 0.2244595852,
  "roc_ppvhi1" = 0.4389370456,
  "roc_npv1" = 0.86,
  "roc_npvlo1" = 0.7762720186,
  "roc_npvhi1" = 0.9212945951,
  "roc_lrp1" = 1.685185185,
  "roc_lrn1" = 0.5697674419,
  "roc_ppv2" = 0.3150684932,
  "roc_ppvlo2" = 0.2112956877,
  "roc_ppvhi2" = 0.4343865966,
  "roc_npv2" = 0.8282828283,
  "roc_npvlo2" = 0.739361082,
  "roc_npvhi2" = 0.8966666781,
  "roc_lrp2" = 1.518,
  "roc_lrn2" = 0.6841463415,
  "mn_LR" = 1.884260538,
  "mn_ll" = -177.2717739,
  "mn_b_former_0" = 0.3922054293,
  "mn_se_former_0" = 1.762848044,
  "mn_b_former_1" = -0.009004209874,
  "mn_se_former_1" = 0.01785611329,
  "mn_b_former_2" = 0.158290344,
  "mn_se_former_2" = 0.4127540575,
  "mn_b_former_3" = -0.03428140974,
  "mn_se_former_3" = 0.05234681385,
  "mn_b_current_0" = 1.278280253,
  "mn_se_current_0" = 1.566553898,
  "mn_b_current_1" = -0.01254988151,
  "mn_se_current_1" = 0.0158437441,
  "mn_b_current_2" = -0.1382083017,
  "mn_se_current_2" = 0.3608312537,
  "mn_b_current_3" = -0.04084480728,
  "mn_se_current_3" = 0.04711518263,
  "mn_lr_sex" = 0.4441948765,
  "ord_LR" = 5.468002369,
  "ord_ll" = -282.3709895,
  "ord_b0" = 0.4258948296,
  "ord_se0" = 0.2693495291,
  "ord_b1" = -0.01744899186,
  "ord_se1" = 0.01188502984,
  "ord_z0" = -2.598945534,
  "ord_z1" = -1.319513696,
  "ord_z2" = -0.248835559,
  "ord_z3" = 0.9831250816,
  "brant_X2" = 11.57673915,
  "brant_age" = 9.283944246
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
n1 <- length(sT); n2 <- length(sC); dfh <- n1 + n2 - 2
sp <- sqrt(((n1 - 1) * var(sT) + (n2 - 1) * var(sC)) / dfh)
J <- exp(lgamma(dfh / 2) - log(sqrt(dfh / 2)) - lgamma((dfh - 1) / 2))   # 精確的小樣本校正（effectsize 套件的公式）
add("hedges_g", (mean(sT) - mean(sC)) / sp * J, tol = 1e-3, note = "工具用近似校正 1 - 3/(4df - 1)，允許 0.001")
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
# Games-Howell：用 R 內建的 ptukey()（studentized range 分布）計算
gs <- split(na.omit(dat[, c("sbp", "smoke")])$sbp, na.omit(dat[, c("sbp", "smoke")])$smoke)
for (k in grep("^gh_p_", names(tool), value = TRUE)) {
  p <- strsplit(sub("^gh_p_", "", k), "-")[[1]]; a1 <- gs[[p[1]]]; a2 <- gs[[p[2]]]
  v1 <- var(a1) / length(a1); v2 <- var(a2) / length(a2)
  tt <- abs(mean(a1) - mean(a2)) / sqrt(v1 + v2)
  dfw <- (v1 + v2)^2 / (v1^2 / (length(a1) - 1) + v2^2 / (length(a2) - 1))
  add(k, ptukey(tt * sqrt(2), length(gs), dfw, lower.tail = FALSE), tol = 1e-4, note = "R 內建 ptukey()") }
safely("Dunn", {
  dn <- dunn.test::dunn.test(dat$los, dat$smoke, method = "holm", altp = TRUE, kw = FALSE, table = FALSE)
  dn$altP.adjusted <- p.adjust(dn$altP, "holm")   # 用 p.adjust 的 Holm（含單調化），與工具相同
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
add("cramerV_sex", sqrt(c1$statistic / sum(t1)))
t2 <- table(dat$smoke, dat$group); c2 <- chisq.test(t2)
add("chisq_smoke_x", c2$statistic); add("chisq_smoke_p", c2$p.value)
add("cramerV_smoke", sqrt(c2$statistic / sum(t2)))
d25 <- dat[1:25, ]; d30 <- dat[1:30, ]
add("fisher_2x2_p", fisher.test(table(factor(d25$sex, levels = c("F","M")), factor(d25$dm, levels = 0:1)))$p.value)
add("fisher_3x2_p", fisher.test(table(d30$smoke, factor(d30$dm, levels = 0:1)))$p.value)
add("fisher_3x5_p", fisher.test(table(d30$smoke, factor(d30$sat, levels = 1:5)))$p.value, tol = 0.02,
  note = "工具對較大的表改用蒙地卡羅 5000 次，允許 ±0.02")

# ---- 比例 ---------------------------------------------------------------
xT <- sum(dat$dm[dat$group == "tx"]); nT <- sum(dat$group == "tx")
xC <- sum(dat$dm[dat$group == "ctl"]); nC <- sum(dat$group == "ctl")
w <- prop.test(xT, nT, correct = FALSE)$conf.int; add("wilson_lo", w[1]); add("wilson_hi", w[2])
w1 <- prop.test(xT, nT, correct = FALSE)$conf.int; w2 <- prop.test(xC, nC, correct = FALSE)$conf.int; p1 <- xT / nT; p2 <- xC / nC
add("newcombe_d", p1 - p2); add("newcombe_lo", p1 - p2 - sqrt((p1 - w1[1])^2 + (w2[2] - p2)^2)); add("newcombe_hi", p1 - p2 + sqrt((w1[2] - p1)^2 + (p2 - w2[1])^2))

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

# ---- 配對與重複測量 -----------------------------------------------------
pr <- na.omit(data.frame(a = dat$sbp, b = dat$sbp3))
tt <- t.test(pr$a, pr$b, paired = TRUE)
add("pt_t", tt$statistic); add("pt_p", tt$p.value); add("pt_lo", tt$conf.int[1]); add("pt_hi", tt$conf.int[2])
add("pt_dz", mean(pr$a - pr$b) / sd(pr$a - pr$b))
ws <- suppressWarnings(wilcox.test(pr$a, pr$b, paired = TRUE)); add("wsr_V", ws$statistic); add("wsr_p", ws$p.value)
w3 <- na.omit(data.frame(id = dat$id, t1 = dat$sbp, t2 = dat$sbp3, t3 = dat$sbp6))
long <- reshape(w3, direction = "long", varying = c("t1", "t2", "t3"), v.names = "y", timevar = "time", idvar = "id")
long$time <- factor(long$time); long$id <- factor(long$id)
av <- summary(aov(y ~ time + Error(id/time), data = long))[["Error: id:time"]][[1]]
add("rm_F", av[["F value"]][1]); add("rm_p", av[["Pr(>F)"]][1])
ss <- summary(aov(y ~ time + Error(id/time), data = long))
sst <- ss[["Error: id:time"]][[1]][["Sum Sq"]]; sss <- ss[["Error: id"]][[1]][["Sum Sq"]]
add("rm_ges", sst[1] / (sst[1] + sst[2] + sum(sss)))   # generalized η²
mf <- lm(cbind(t1, t2, t3) ~ 1, data = w3)
mt3 <- mauchly.test(mf, X = ~1); add("rm_mauW", mt3$statistic); add("rm_mauP", mt3$p.value, tol = 1e-6)
sph <- anova(mf, X = ~1, test = "Spherical"); gge <- as.numeric(sub(".*Greenhouse-Geisser epsilon: *([0-9.]+).*", "\\1", paste(attr(sph, "heading"), collapse = " ")))
add("rm_gg", gge, tol = 1e-4, note = "anova.mlm 只印到小數第 4 位"); add("rm_pgg", sph[1, "G-G Pr"])
fq <- friedman.test(as.matrix(w3[, c("t1", "t2", "t3")])); add("fr_X", fq$statistic); add("fr_p", fq$p.value)
pt <- pairwise.t.test(long$y, long$time, paired = TRUE, p.adjust.method = "holm")$p.value
add("rm_ph1", pt["2", "1"]); add("rm_ph2", pt["3", "1"]); add("rm_ph3", pt["3", "2"])
pw <- suppressWarnings(pairwise.wilcox.test(long$y, long$time, paired = TRUE, p.adjust.method = "holm"))$p.value
add("fr_ph1", pw["2", "1"]); add("fr_ph2", pw["3", "1"]); add("fr_ph3", pw["3", "2"])
bn <- na.omit(data.frame(c0 = as.integer(dat$ctl0 == "yes"), c6 = as.integer(dat$ctl6 == "yes"), c3 = as.integer(dat$sbp3 < 140)))
mt <- mcnemar.test(table(factor(bn$c0, 0:1), factor(bn$c6, 0:1))); add("mc_x", mt$statistic); add("mc_p", mt$p.value)
tb <- table(factor(bn$c0, 0:1), factor(bn$c6, 0:1)); add("mc_pex", binom.test(min(tb[1, 2], tb[2, 1]), tb[1, 2] + tb[2, 1])$p.value)
cq <- friedman.test(as.matrix(bn[, c("c0", "c3", "c6")]))   # 二元資料的 Friedman（含同分校正）即 Cochran's Q
add("cq_Q", cq$statistic, note = "以 friedman.test 計算"); add("cq_p", cq$p.value)

# ---- 迴歸 ---------------------------------------------------------------
dat$smoke2 <- factor(as.character(dat$smoke), levels = c("never", "current", "former"))
dat$group2 <- factor(as.character(dat$group), levels = c("ctl", "tx"))
lmf <- lm(sbp6 ~ sbp + group2 + age + smoke2, data = dat); sl <- summary(lmf)
for (i in 1:6) { add(paste0("lm_b", i - 1), coef(lmf)[i]); add(paste0("lm_p", i - 1), sl$coefficients[i, 4]) }
add("lm_r2", sl$r.squared); add("lm_ar2", sl$adj.r.squared); add("lm_F", sl$fstatistic[1])
add("lm_pF", pf(sl$fstatistic[1], sl$fstatistic[2], sl$fstatistic[3], lower.tail = FALSE))
lgd <- na.omit(dat[, c("dm", "sbp", "group2", "age", "smoke2")])
lgf <- glm(dm ~ sbp + group2 + age + smoke2, data = lgd, family = binomial); sg <- summary(lgf)$coefficients
ci <- exp(confint.default(lgf))
for (i in 1:6) { add(paste0("lg_b", i - 1), coef(lgf)[i], tol = 1e-5); add(paste0("lg_p", i - 1), sg[i, 4], tol = 1e-5)
  if (i > 1) { add(paste0("lg_orlo", i - 1), ci[i, 1], tol = 1e-5); add(paste0("lg_orhi", i - 1), ci[i, 2], tol = 1e-5) } }
ll <- as.numeric(logLik(lgf)); ll0 <- as.numeric(logLik(update(lgf, . ~ 1))); nn <- nrow(lgd)
add("lg_LR", 2 * (ll - ll0)); add("lg_pLR", pchisq(2 * (ll - ll0), 5, lower.tail = FALSE))
add("lg_nag", (1 - exp(2 * (ll0 - ll) / nn)) / (1 - exp(2 * ll0 / nn))); add("lg_mcf", 1 - ll / ll0)
safely("hoslem", { hl <- ResourceSelection::hoslem.test(lgf$y, fitted(lgf), g = 10); add("hl_X2", unname(hl$statistic)); add("hl_p", hl$p.value) })
add("brier", mean((lgf$y - fitted(lgf))^2))
pp <- fitted(lgf); yy <- lgd$dm
add("lg_auc", mean(outer(pp[yy == 1], pp[yy == 0], ">") + 0.5 * outer(pp[yy == 1], pp[yy == 0], "==")))

# ---- 存活分析 -----------------------------------------------------------
library(survival)
sv <- data.frame(time = dat$fu, event = dat$death, g = factor(as.character(dat$group), levels = c("ctl", "tx")), age = dat$age, dm = factor(dat$dm, levels = 0:1))
sk <- summary(survfit(Surv(time, event) ~ g, data = sv), times = 25)
add("km_s25_g0", sk$surv[1]); add("km_lo25_g0", sk$lower[1]); add("km_hi25_g0", sk$upper[1])
add("km_s25_g1", sk$surv[2]); add("km_lo25_g1", sk$lower[2]); add("km_hi25_g1", sk$upper[2])
add("fu_med", quantile(survfit(Surv(time, 1 - event) ~ 1, data = sv), 0.5)$quantile)
sdf <- survdiff(Surv(time, event) ~ g, data = sv); add("lr_chi", sdf$chisq); add("lr_p", pchisq(sdf$chisq, 1, lower.tail = FALSE))
cx <- coxph(Surv(time, event) ~ g + age + dm, data = sv); sc <- summary(cx)
for (i in 1:3) { add(paste0("cox_b", i - 1), coef(cx)[i]); add(paste0("cox_se", i - 1), sc$coefficients[i, "se(coef)"])
  add(paste0("cox_p", i - 1), sc$coefficients[i, "Pr(>|z|)"]); add(paste0("cox_hrlo", i - 1), sc$conf.int[i, "lower .95"]); add(paste0("cox_hrhi", i - 1), sc$conf.int[i, "upper .95"]) }
add("cox_LR", sc$logtest["test"]); add("cox_W", unname(cx$wald.test), note = "summary() 的 waldtest 只印到小數第 2 位，改用 cx$wald.test"); add("cox_score", sc$sctest["test"]); add("cox_C", sc$concordance["C"])
q2 <- quantile(survfit(Surv(los, as.integer(sat >= 3)) ~ 1, data = dat), 0.5)
add("km2_med", q2$quantile); add("km2_medlo", q2$lower); add("km2_medhi", q2$upper)

# ---- ROC 曲線 -----------------------------------------------------------
safely("pROC", {
  for (j in 1:2) { x <- if (j == 1) dat$age else dat$bmi
    r <- pROC::roc(dat$dm, x, ci = TRUE, quiet = TRUE); cc <- as.numeric(r$ci)
    add(paste0("roc_auc", j), as.numeric(pROC::auc(r))); add(paste0("roc_lo", j), cc[1]); add(paste0("roc_hi", j), cc[3])
    cb <- pROC::coords(r, "best", ret = c("threshold", "sensitivity", "specificity"), transpose = FALSE)
    add(paste0("roc_thr", j), cb$threshold[1]); add(paste0("roc_se", j), cb$sensitivity[1]); add(paste0("roc_sp", j), cb$specificity[1])
    k <- pROC::coords(r, "best", ret = c("tp", "fp", "fn", "tn"), transpose = FALSE)[1, ]
    bp <- binom.test(k$tp, k$tp + k$fp)$conf.int; bn <- binom.test(k$tn, k$tn + k$fn)$conf.int
    add(paste0("roc_ppv", j), k$tp / (k$tp + k$fp)); add(paste0("roc_ppvlo", j), bp[1]); add(paste0("roc_ppvhi", j), bp[2])
    add(paste0("roc_npv", j), k$tn / (k$tn + k$fn)); add(paste0("roc_npvlo", j), bn[1]); add(paste0("roc_npvhi", j), bn[2])
    add(paste0("roc_lrp", j), (k$tp / (k$tp + k$fn)) / (k$fp / (k$fp + k$tn))); add(paste0("roc_lrn", j), (k$fn / (k$tp + k$fn)) / (k$tn / (k$fp + k$tn))) }
  okr <- !is.na(dat$age) & !is.na(dat$bmi)
  add("roc_cmp_p", pROC::roc.test(pROC::roc(dat$dm[okr], dat$age[okr], quiet = TRUE), pROC::roc(dat$dm[okr], dat$bmi[okr], quiet = TRUE), method = "delong")$p.value) })

# ---- 多類別與序位邏輯斯迴歸 -------------------------------------------------
mm <- na.omit(data.frame(smoke = relevel(factor(dat$smoke), ref = "never"), age = dat$age, sex = factor(dat$sex, levels = c("F", "M")), bmi = dat$bmi))
mf <- nnet::multinom(smoke ~ age + sex + bmi, data = mm, trace = FALSE); ms <- summary(mf)
mf0 <- nnet::multinom(smoke ~ 1, data = mm, trace = FALSE)
add("mn_ll", as.numeric(logLik(mf)), tol = 1e-4); add("mn_LR", 2 * (as.numeric(logLik(mf)) - as.numeric(logLik(mf0))), tol = 1e-4)
for (cat in c("former", "current")) for (a in 0:3) { add(paste0("mn_b_", cat, "_", a), ms$coefficients[cat, a + 1], tol = 1e-3); add(paste0("mn_se_", cat, "_", a), ms$standard.errors[cat, a + 1], tol = 1e-3) }
add("mn_lr_sex", 2 * (as.numeric(logLik(mf)) - as.numeric(logLik(nnet::multinom(smoke ~ age + bmi, data = mm, trace = FALSE)))), tol = 1e-3)
om <- data.frame(sat = factor(dat$sat, levels = 1:5, ordered = TRUE), group = factor(dat$group, levels = c("ctl", "tx")), age = dat$age)
of <- MASS::polr(sat ~ group + age, data = om, Hess = TRUE); oc <- coef(summary(of))
add("ord_ll", as.numeric(logLik(of))); add("ord_LR", 2 * (as.numeric(logLik(of)) - as.numeric(logLik(MASS::polr(sat ~ 1, data = om)))))
for (a in 0:1) { add(paste0("ord_b", a), oc[a + 1, "Value"]); add(paste0("ord_se", a), oc[a + 1, "Std. Error"], tol = 1e-3) }
for (k in 0:3) add(paste0("ord_z", k), of$zeta[k + 1])
safely("brant", { bt <- brant::brant(of)
  add("brant_X2", bt[1, "X2"], tol = 0.01, note = "brant 套件的共變異數矩陣下三角區塊未轉置，工具用對稱形式；允許 0.01")
  add("brant_age", bt[3, "X2"], tol = 0.001, note = "glm() 預設收斂精度") })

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
