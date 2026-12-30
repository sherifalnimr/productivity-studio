import {GIFEncoder,quantize,applyPalette} from './gif.js'
const $=id=>document.getElementById(id),click=(id,fn)=>$(id).onclick=fn
function download(name,data,type){
 const a=document.createElement('a')
 a.href=URL.createObjectURL(new Blob([data],{type}));a.download=name;a.click()
 setTimeout(()=>URL.revokeObjectURL(a.href),60000)
}
if('serviceWorker' in navigator)navigator.serviceWorker.register('./sw.js').then(()=>navigator.serviceWorker.ready).then(()=>$('status').textContent='Offline ready').catch(()=>{})
window.addEventListener('beforeinstallprompt',e=>{e.preventDefault();$('install').hidden=false;click('install',()=>{e.prompt();$('install').hidden=true})})
document.querySelectorAll('nav button').forEach(b=>b.onclick=()=>{
 stop();document.querySelectorAll('section').forEach(s=>s.hidden=s.id!==b.dataset.view)
 document.querySelectorAll('nav button').forEach(t=>t.classList.toggle('on',t===b))
})
const canvas=$('art'),ctx=canvas.getContext('2d',{willReadFrequently:true})
let frames=[[]],i=0,timer,stroke
function draw(frame){
 ctx.fillStyle='white';ctx.fillRect(0,0,800,450)
 for(const {color,width,points} of frame){
 ctx.strokeStyle=color;ctx.lineWidth=width;ctx.lineJoin=ctx.lineCap='round'
 if(points.length===1){ctx.beginPath();ctx.fillStyle=color;ctx.arc(...points[0],width/2,0,2*Math.PI);ctx.fill();continue}
 ctx.beginPath();ctx.moveTo(...points[0]);for(const p of points)ctx.lineTo(...p);ctx.stroke()
 }
}
function refresh(){
 $('strip').replaceChildren()
 frames.forEach((frame,n)=>{
 draw(frame);const b=document.createElement('button')
 b.style.backgroundImage='url('+canvas.toDataURL('image/jpeg',.45)+')'
 b.innerHTML='<b>'+(n+1)+'</b>';if(n===i)b.className='on'
 b.onclick=()=>{stop();i=n;refresh()};$('strip').append(b)
 })
 draw(frames[i]);$('count').textContent=(i+1)+' / '+frames.length
 $('del').disabled=frames.length===1
}
function stop(){clearInterval(timer);timer=null;$('play').textContent='▶ Play';draw(frames[i])}
function point(e){
 const r=canvas.getBoundingClientRect()
 return [(e.clientX-r.left)*800/r.width,(e.clientY-r.top)*450/r.height]
}
canvas.onpointerdown=e=>{
 if(!e.isPrimary)return
 stop();canvas.setPointerCapture(e.pointerId)
 stroke={width:+$('size').value,color:$('ink').value,points:[point(e)]}
 frames[i].push(stroke);draw(frames[i])
}
canvas.onpointermove=e=>{if(e.isPrimary&&stroke){stroke.points.push(point(e));draw(frames[i])}}
canvas.onpointerup=canvas.onpointercancel=()=>{stroke=null;refresh()}
function edit(fn){stop();fn();refresh()}
function add(frame){if(frames.length>=48)return alert('48 frame limit');edit(()=>frames.splice(++i,0,frame))}
click('blank',()=>add([]));click('dup',()=>add(structuredClone(frames[i])))
click('del',()=>edit(()=>{frames.splice(i,1);i=Math.max(0,i-1)}))
click('clear',()=>edit(()=>frames[i]=[]));click('undo',()=>edit(()=>frames[i].pop()))
click('play',()=>{if(timer)return stop();let j=i;$('play').textContent='Pause';timer=setInterval(()=>draw(frames[j=(j+1)%frames.length]),1000/+$('fps').value)})
click('png',()=>{stop();canvas.toBlob(b=>download('drawing.png',b,'image/png'))})
click('gif',()=>{
 stop();const enc=GIFEncoder()
 try{for(const f of frames){
 draw(f);const rgba=ctx.getImageData(0,0,800,450).data,palette=quantize(rgba,256)
 enc.writeFrame(applyPalette(rgba,palette),800,450,{palette,delay:1000/+$('fps').value})
 }enc.finish();download('animation.gif',enc.bytes(),'image/gif')}finally{draw(frames[i])}
})
click('save',()=>download('studio.json',JSON.stringify({frames,fps:$('fps').value}),'application/json'))
function load(id,fn){$(id).onchange=async e=>{
 const f=e.target.files[0];if(!f)return
 try{if(f.size>12000000)throw Error('Maximum input size is 12 MB');fn(await f.text())}catch(err){alert(err.message)}finally{e.target.value=''}
}}
load('open',text=>{
 const d=JSON.parse(text)
 if(!['4','8','12','24'].includes(d.fps)||!Array.isArray(d.frames)||!d.frames.length||d.frames.length>48||!d.frames.every(f=>Array.isArray(f)&&f.every(s=>/^#[a-f0-9]{6}$/i.test(s.color)&&Number.isFinite(s.width)&&s.width>0&&s.width<=55&&Array.isArray(s.points)&&s.points.length&&s.points.every(p=>Array.isArray(p)&&p.length===2&&p.every(Number.isFinite)))))throw Error('Invalid Studio project')
 edit(()=>{frames=d.frames;i=0;$('fps').value=d.fps})
})
refresh()
load('txt',s=>$('note').value=s)
click('write',()=>download('notes.txt',$('note').value,'text/plain'))
click('print',()=>{const win=window.open('','_blank');if(!win)return alert('Allow a print window');win.document.body.style.whiteSpace='pre-wrap';win.document.body.textContent=$('note').value;win.print()})
let data=Array.from({length:6},()=>Array(4).fill(''))
function grid(rows){
 const w=Math.max(1,...rows.map(r=>r.length))
 if(w*rows.length>10000)throw Error('Maximum 10,000 cells')
 data=rows;const t=document.createElement('table')
 for(const r of data){
 while(r.length<w)r.push('')
 const row=t.insertRow()
 r.forEach((v,j)=>{const input=document.createElement('input');input.value=v;input.oninput=()=>r[j]=input.value;row.insertCell().append(input)})
 }
 $('grid').replaceChildren(t)
}
grid(data)
load('csv',s=>{const rows=Papa.parse(s,{delimiter:','}).data;if(!rows.length||rows.length>10000)throw Error('Check CSV size');grid(rows)})
click('row',()=>{if((data.length+1)*data[0].length<=10000)grid([...data,[]])})
click('col',()=>{if((data[0].length+1)*data.length<=10000)grid(data.map(r=>[...r,'']))})
click('export',()=>download('table.csv',Papa.unparse(data,{escapeFormulae:true}),'text/csv'))
const apps={LibreOffice:'https://www.libreoffice.org/download/download-libreoffice/',Kdenlive:'https://kdenlive.org/download/',OBS:'https://obsproject.com/download','ArtCraft':'https://getartcraft.com/apps'}
for(const n of 'Ani CAD Deck Design Effect Film Grid Light Material Pdf Photo Sound Texture Vector Word'.split(' '))apps[n+'Craft']='https://github.com/storytold/'+n.toLowerCase()+'craft/releases'
for(const [name,url] of Object.entries(apps)){const a=document.createElement('a');a.href=url;a.target='_blank';a.rel='noopener';a.textContent=name;$('links').append(a)}
