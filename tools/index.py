from pathlib import Path
import sqlite3,re
root=Path(__file__).resolve().parents[1]
lib=root/'library'
s=next(lib.glob('*.txt')).read_bytes().decode('gb18030')
(lib/'bible.utf8').write_text(s,encoding='utf8')
books=re.split('@{5,}',s.split('正文',1)[1])[:66]
sizes=[50,40,27,36,34,24,21,4,31,24,22,25,29,36,10,13,10,42,150,31,12,8,66,52,5,48,12,14,3,9,1,4,7,3,3,3,2,14,4,28,16,24,21,28,16,16,13,6,6,4,4,5,3,6,4,3,1,13,5,5,3,5,1,1,1,22]
rows=[]
for b,n in zip(books,sizes):
    lines=[v.strip() for v in b.splitlines() if v.strip()]
    name=lines[0]
    chunks=[]
    for x in lines:
        if x==name: chunks.append([])
        else: chunks[-1].append(x)
    assert len(chunks)==n,(name,len(chunks),n)
    for i,chunk in enumerate(chunks,1):
        rows.append((name,i,'\n'.join(chunk)))
assert len(rows)==1189 and all(x[2] for x in rows)
with sqlite3.connect(lib/'bible.sqlite') as db:
    db.execute('CREATE TABLE IF NOT EXISTS chapters(book TEXT, chapter INTEGER, body TEXT, PRIMARY KEY(book,chapter))')
    db.execute('DELETE FROM chapters')
    db.executemany('INSERT INTO chapters VALUES(?,?,?)',rows)
    print(db.execute('SELECT count(distinct book),count(*) FROM chapters').fetchone())
luke=dict((i,x) for b,i,x in rows if b=='路加福音')[5]
passage=luke[luke.index('1耶稣站'):luke.index('治好痲风病人')]
verses=re.split('[0-9]+',passage)[1:]
assert len(verses)==11
(lib/'luke5.txt.local').write_text('\n'.join(f'{i}  {v}' for i,v in enumerate(verses,1)))
