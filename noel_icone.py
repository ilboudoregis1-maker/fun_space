import glob,os,datetime
from PIL import Image,ImageDraw
d=datetime.date.today()
files=glob.glob(os.environ.get('GITHUB_WORKSPACE','.')+'/**/src/main/res/*/ic_launcher*.png',recursive=True)
for f in files if (d.month==12 or (d.month==1 and d.day<=6)) else []:
    n=os.path.basename(f)
    if 'background' in n or 'monochrome' in n: continue
    im=Image.open(f).convert('RGBA'); w,h=im.size
    g=Image.new('RGBA',(1000,1000)); p=ImageDraw.Draw(g)
    p.polygon([(470,300),(540,130),(680,40),(830,80),(930,250),(920,360),(850,240),(820,330)],fill=(196,18,48,255))
    p.rounded_rectangle((430,270,870,390),60,fill=(255,253,248,255))
    p.ellipse((860,300,990,430),fill=(255,253,248,255))
    if 'foreground' in n:
        small=g.resize((int(w*.68),int(h*.68)),Image.LANCZOS)
        g=Image.new('RGBA',(w,h)); g.paste(small,(int(w*.16),int(h*.16)))
    else: g=g.resize((w,h),Image.LANCZOS)
    im.alpha_composite(g); im.save(f)
print(len(files),'icones trouvees')
