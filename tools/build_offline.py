"""產生離線版並蓋上版本時間。
用法：python3 tools/build_offline.py index.html offline.html [--note "這次更新的說明"]
會：1) 把版本時間與更新紀錄寫進 index.html  2) 產生 offline.html  3) 產生 version.json（供離線版檢查更新）"""
import re,sys,json,os,datetime
try:
    from zoneinfo import ZoneInfo; now=datetime.datetime.now(ZoneInfo('Asia/Taipei'))
except Exception:
    now=datetime.datetime.utcnow()+datetime.timedelta(hours=8)
src,dst=sys.argv[1],sys.argv[2]
note=sys.argv[sys.argv.index('--note')+1] if '--note' in sys.argv else None
base=os.path.dirname(os.path.abspath(src));logf=os.path.join(base,'tools','changelog.json')
log=json.load(open(logf,encoding='utf-8')) if os.path.exists(logf) else []
date=now.strftime('%Y-%m-%d %H:%M')
if note: log.insert(0,{'date':date,'text':note})
os.makedirs(os.path.dirname(logf),exist_ok=True);json.dump(log,open(logf,'w',encoding='utf-8'),ensure_ascii=False,indent=1)
ver={'v':now.strftime('%Y%m%d%H%M'),'date':date,'notes':log[:10]}
s=open(src,encoding='utf-8').read()
s,n=re.subn(r'const APPVER=.*?;/\*APPVER\*/','const APPVER='+json.dumps(ver,ensure_ascii=False).replace('</','<\\/')+';/*APPVER*/',s,count=1)
assert n==1,'APPVER marker not found'
open(src,'w',encoding='utf-8').write(s)
json.dump(ver,open(os.path.join(base,'version.json'),'w',encoding='utf-8'),ensure_ascii=False,indent=1)
o=re.sub(r'<link rel="preconnect"[^>]*>\s*','',s)
o=re.sub(r'<!--GC-->.*?<!--/GC-->\s*','',o,flags=re.S)
o=re.sub(r'<link href="https://fonts\.googleapis\.com[^>]*>\s*','',o)
o=o.replace('<script src="https://cdnjs.cloudflare.com/ajax/libs/xlsx/0.18.5/xlsx.full.min.js"></script>','')
o=o.replace('<title>Excel 欄位分析器</title>','<title>Excel 欄位分析器（離線版）</title>\n<script>window.OFFLINE=1</script>',1)
o=o.replace('<h1>Excel 欄位分析器</h1>','<h1>Excel 欄位分析器 <small class="offbadge">離線版</small></h1>',1)
o=re.sub(r'<p class="updbar" id="updbar"[^>]*></p>\s*','',o,count=1)
o=re.sub(r'<details class="offdl" id="offdl">.*?</details>','<div class="offnote"><p>你正在使用<b>離線版</b>（版本 '+date+'）：不連線到任何外部網站。可讀取 .xlsx 與 .csv（不支援舊版 .xls）；匯出的 Excel 不含圖表圖片，圖表請匯出 HTML 報告。</p><p><button type="button" id="chkbtn">檢查更新</button> <small class="mute">按下後才會連線到 GitHub 比對版本，不會傳送任何資料。</small></p><div id="chkmsg" role="status"></div></div>',o,count=1,flags=re.S)
o=o.replace('.offdl{','.offbadge{font-size:.4em;vertical-align:middle;background:var(--hot);color:#fff;border-radius:99px;padding:4px 12px}.offnote{margin:10px 0 0;font-size:14.5px;max-width:90ch;background:var(--card);border-radius:12px;padding:12px 16px}.offnote p{margin:0 0 8px}#chkbtn{min-height:38px;font-size:14px}#chkmsg{font-size:14.5px}\n.offdl{',1)
assert 'goatcounter' not in o
assert 'cdnjs.cloudflare.com/ajax/libs/xlsx' not in o and 'fonts.googleapis' not in o
open(dst,'w',encoding='utf-8').write(o)
print('offline ok',date,len(o))
