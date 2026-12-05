import re,sys
s=open(sys.argv[1]).read()
s=re.sub(r'<link rel="preconnect"[^>]*>\s*','',s)
s=re.sub(r'<link href="https://fonts\.googleapis\.com[^>]*>\s*','',s)
s=s.replace('<script src="https://cdnjs.cloudflare.com/ajax/libs/xlsx/0.18.5/xlsx.full.min.js"></script>','')
s=s.replace('<title>Excel 欄位分析器</title>','<title>Excel 欄位分析器（離線版）</title>\n<script>window.OFFLINE=1</script>',1)
s=s.replace('<h1>Excel 欄位分析器</h1>','<h1>Excel 欄位分析器 <small class="offbadge">離線版</small></h1>',1)
s=re.sub(r'<details class="offdl" id="offdl">.*?</details>','<p class="offnote">你正在使用<b>離線版</b>：不連線到任何外部網站。可讀取 .xlsx 與 .csv（不支援舊版 .xls）；匯出的 Excel 不含圖表圖片，圖表請匯出 HTML 報告。</p>',s,count=1,flags=re.S)
s=s.replace('.offdl{','.offbadge{font-size:.4em;vertical-align:middle;background:var(--hot);color:#fff;border-radius:99px;padding:4px 12px}.offnote{margin:10px 0 0;font-size:14.5px;max-width:90ch}\n.offdl{',1)
assert 'cdnjs.cloudflare.com/ajax/libs/xlsx' not in s and 'fonts.googleapis' not in s
open(sys.argv[2],'w').write(s)
print('offline ok', len(s))
