import glob,plistlib,html,os
h=html.escape
out='''<!doctype html><meta charset=utf-8><title>Productivity Studio | Format guide</title>
<style>body{font:16px/1.6 system-ui;color:#193148;max-width:960px;margin:6vh auto;padding:0 25px}h1{font-size:42px;margin:0}small,a{color:#006860}input{font:inherit;padding:12px;width:90%;border:1px solid #9babb9;border-radius:10px}article{padding:14px 0;border-bottom:1px solid #dce3e9;display:grid;grid-template-columns:200px auto}span{overflow-wrap:anywhere}small{display:block}</style>
<small>PRODUCTIVITY STUDIO　 /　 PERSONAL EDITION</small>
<h1>Find an editor</h1>
Copy the entire Productivity Studio folder to a writable location before launching. Keep the apps, ArtCraft folder, guide and PDF Tools together. Open individual apps directly if needed. Some services require accounts, network access or additional downloads.
<p>Search by extension without a dot. Entries combine macOS app declarations with suggested workflows. A match is a starting point. Import, editing and export may differ. Test copies before saving, especially with macros, fonts, proprietary layers, forms and digital signatures.</p>
<input type=search placeholder="Search for docx, PDF, svg, video…" oninput="for(let a of document.querySelectorAll('article'))a.hidden=false;for(let a of document.querySelectorAll('article'))a.style.display=a.textContent.toLowerCase().includes(this.value.toLowerCase().replace(/^\\./,''))?'grid':'none'">
'''
desc={'WordCraft':'Documents • docx','DeckCraft':'Presentations','GridCraft':'Spreadsheets','PhotoCraft':'Image editing • jpg png psd','LightCraft':'Photo development • raw','FilmCraft':'Video editing','AniCraft':'Animation','EffectCraft':'Motion graphics','DesignCraft':'Page layout','TextureCraft':'Textures','MaterialCraft':'Materials','CADCraft':'CAD modeling','VectorCraft':'Vector illustration','SoundCraft':'Audio • wav','PdfCraft':'PDF editing','Craft Anything':'Creative tools','ArtCraft Launcher':'ArtCraft library','OBS':'Recording and streaming','kdenlive':'Video editing • mp4 mov mkv','LibreOffice':'Writer, Calc, Impress, Draw, Math and Base • doc docx odt rtf xls xlsx ods ppt pptx odp odg odb csv pdf','Productivity Studio':'Scan to text • PDF to txt via local OCR. Assemble PDF • merge, extract and rotate pdf pages, add jpg and png.'}
for f in sorted(glob.glob('work/stage/ArtCraft/*.app')+glob.glob('work/stage/*.app'),key=lambda x:x.split('/')[-1].lower()):
 p=plistlib.load(open(f+'/Contents/Info.plist','rb'))
 n=os.path.basename(f)[:-4]
 ex=sorted(set(str(i).lower() for t in p.get('CFBundleDocumentTypes',[]) for i in t.get('CFBundleTypeExtensions',[]) if i!='*'))
 out+='<article><b>'+h(n)+'<small>'+h(p.get('CFBundleShortVersionString','1'))+'</small></b><span>'+h(desc[n])+('<br>Registered extensions • '+h(', '.join(ex)) if ex else '')+'</span></article>'
out+='''<h2>Scope and sources</h2>Personal collection for Apple silicon. This edition does not reproduce Microsoft or Adobe cloud services or guarantee feature parity. OpenOffice is not bundled. OCR produces plain text. No certified redaction, signature validation or PDF accessibility compliance is promised.
<p>Original notices remain with each app. Review licenses and trademark terms before sharing. <a href="https://www.libreoffice.org/download/download-libreoffice/">LibreOffice</a> · <a href="https://github.com/obsproject/obs-studio">OBS</a> · <a href="https://github.com/KDE/kdenlive">Kdenlive</a> · <a href="https://github.com/Hopding/pdf-lib">pdf-lib</a> · <a href="PDF Tools/Assemble.html">Open PDF assembly</a></p>'''
open('work/stage/Guide.html','w').write(out)
