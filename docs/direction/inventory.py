"""Run from the project root. Reads the exact audited revision, including ignored-by-export docs."""
from pathlib import Path
import subprocess,re,csv,struct,hashlib,collections
rev='09927178e8c8fd68e885fc7ebef63a5b3469eb75'
dest=Path(__file__).resolve().parent
files=subprocess.check_output(['git','ls-tree','-r','--name-only',rev]).decode().splitlines()
rows=[]; anchors=[]; scene=[]; sizes=collections.Counter()
proc=subprocess.Popen(['git','cat-file','--batch'],stdin=subprocess.PIPE,stdout=subprocess.PIPE)
for p in files:
 proc.stdin.write((rev+':'+p+'\n').encode());proc.stdin.flush()
 n=int(proc.stdout.readline().split()[-1]);b=proc.stdout.read(n);proc.stdout.read(1)
 ext=Path(p).suffix; more=''
 if ext=='.png':more='%d × %d'%struct.unpack('>II',b[16:24])
 elif ext=='.ogg':
  i=b.find(b'\x01vorbis');ch=b[i+11];hz=int.from_bytes(b[i+12:i+16],'little');j=b.rfind(b'OggS');samples=int.from_bytes(b[j+6:j+14],'little')
  more=f'{ch}ch {hz}Hz {samples/hz:.3f}s'
 elif ext in ['.gd','.gdshader','.md','.tscn','.sh','.txt','.godot','.cfg','.py','.cpp','.import']:
  s=b.decode(errors='replace')
  if ext=='.tscn':
   nodes=re.findall(r'^\[node name="([^"]+)"',s,re.M);refs=re.findall(r'path="res://([^"]+)"',s)
   more=' / '.join(nodes)
   scene.append([p,nodes[0],len(nodes),' | '.join(refs),' | '.join(x for x in refs if x not in files)])
  if ext=='.gd':
   more=', '.join(re.findall(r'func (\w+)',s))
   for i,line in enumerate(s.splitlines(),1):
    if p.startswith('scripts/') and re.search(r'talk.begin|dialogue.begin|\[\["|change_scene|\.load_run|\.store_run|checkpoint\(|\.advance\(|hint = "|\.result\(|set_meta\(|notify\("|\.seen\[|\.start\(action|_button\(panel,',line):anchors.append([p,i,line.strip()])
  elif ext=='.md':more=' | '.join(re.findall('^#{1,3} (.+)',s,re.M))
  elif ext=='.import':more=' '.join(re.findall('^(?:source_file|importer)=.+',s,re.M))
  elif ext!='.tscn':more=str(len(s.splitlines()))+' lines'
 rows.append([p,n,more,hashlib.sha256(b).hexdigest()])
 sizes[p.split('/')[0],ext]+=1
proc.stdin.close();proc.wait()
for name,header,data in [('INVENTORY',['path','bytes','dimensions, duration, functions, nodes or headings','sha256'],rows),('EVENTS',['script','line','evidence at 0992717'],anchors),('SCENES',['path','root','node count','direct references','missing direct references'],scene)]:
 with (dest/(name+'.csv')).open('w',encoding='utf-8-sig',newline='') as f:
  w=csv.writer(f);w.writerow(header);w.writerows(data)
print(len(rows),len(anchors),len(scene),[r[0] for r in scene if r[-1]],sum(k.startswith('assets/') and k.endswith(('.png','.ogg')) and k+'.import' not in files for k in files))
print([(k,v) for k,v in sizes.items() if v>1])
