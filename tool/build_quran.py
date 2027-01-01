# Usage: python3 tool/build_quran.py <quran-json/dist> <dir with fawazahmed0 editions>
import json,sys
dist,ed=sys.argv[1:3]
load=lambda p:json.load(open(p,encoding='utf-8'))
base=load(dist+'/quran_en.json')
tr={}
for lang,name in [('fa','prs-mawlawimuhammad'),('ps','pus-zakariaabulsala'),('en','eng-rowwadtranslati')]:
    d={(v['chapter'],v['verse']):v['text'] for v in load(f'{ed}/{name}.json')['quran']}
    assert len(d)==6236 and all(x.strip() for x in d.values()),(name,len(d))
    tr[lang]=d
out=[]
for s in base:
    assert s['total_verses']==len(s['verses'])
    out.append({'id':s['id'],'name':s['name'],'latin':s['transliteration'],'meaning':s['translation'],'type':s['type'],
      'verses':[{'ar':v['text'],**{l:tr[l][(s['id'],v['id'])] for l in tr}} for v in s['verses']]})
assert len(out)==114 and sum(len(s['verses']) for s in out)==6236
json.dump(out,open('assets/quran/quran.json','w',encoding='utf-8'),ensure_ascii=False,separators=(',',':'))
print('ok')
