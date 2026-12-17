// Ana menü arka planı (Kızıl ufuk): SVG -> assets/ui/menu/menu_bg.png (720x1560)
// Kullanım: node tools/menu_bg/menu_bg.js   (Playwright + Chromium gerekir)
const W=720,H=1560;
const R=(s=>()=>(s=(s*16807)%2147483647)/2147483647);
const GR=`<filter id="grain"><feTurbulence type="fractalNoise" baseFrequency=".85" numOctaves="2" seed="3"/><feColorMatrix values="0 0 0 0 1  0 0 0 0 .9  0 0 0 0 .85  0 0 0 .045 0"/></filter>
<filter id="b40" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="40"/></filter>
<filter id="b16" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="16"/></filter>
<filter id="b6" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="6"/></filter>
<filter id="b2" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="2"/></filter>
<filter id="fog" x="0" y="0" width="100%" height="100%"><feTurbulence type="fractalNoise" baseFrequency=".004 .012" numOctaves="4" seed="9"/><feColorMatrix values="0 0 0 0 .55  0 0 0 0 .12  0 0 0 0 .1  0 0 0 1.6 -.55"/><feGaussianBlur stdDeviation="6"/></filter>`;
const grain=`<rect width="${W}" height="${H}" filter="url(#grain)"/>`;
// yıkık şehir silüeti: düzensiz binalar, kırık tepeler, anten, vinç
function skyline(seed,base,minH,maxH,col){const r=R(seed);let d=`M0 ${base}`;let x=0;
 while(x<W){const w=26+r()*70,h=minH+r()*(maxH-minH),top=base-h;
  d+=` L${x} ${top+ (r()*14)}`;
  if(r()<.55){const n=2+Math.floor(r()*4);for(let k=1;k<=n;k++){d+=` L${x+w*k/(n+1)} ${top+ (r()<.5?-r()*10:r()*26)}`;}}  // kırık tepe
  else if(r()<.4){d+=` L${x+w*.45} ${top} L${x+w*.48} ${top-40-r()*50} L${x+w*.52} ${top-40-r()*50} L${x+w*.55} ${top}`;} // anten
  d+=` L${x+w} ${top+r()*10}`; x+=w; d+=` L${x} ${top+ (r()*20)}`;}
 d+=` L${W} ${base} L${W} ${H} L0 ${H} Z`; return `<path d="${d}" fill="${col}"/>`;}
function windows(seed,base,n){const r=R(seed);let s='';for(let i=0;i<n;i++){const x=r()*W,y=base-20-r()*160;s+=`<rect x="${x}" y="${y}" width="3" height="4" fill="#ff7a3a" opacity="${.25+r()*.5}"/>`;}return s;}
function embers(seed,n,y0,y1){const r=R(seed);let s='';for(let i=0;i<n;i++){const x=r()*W,y=y0+r()*(y1-y0),rr=.7+r()*1.6;s+=`<circle cx="${x}" cy="${y}" r="${rr*3}" fill="#ff5a2a" opacity=".22" filter="url(#b2)"/><circle cx="${x}" cy="${y}" r="${rr}" fill="#ffc08a" opacity="${.5+r()*.4}"/>`;}return s;}

// 1: Kızıl ufuk — derin siyah, ufukta kor ışık, iki katman yıkık şehir, sis, kıvılcım
const B1=`<defs>${GR}
<linearGradient id="g1" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#060405"/><stop offset=".25" stop-color="#140608"/><stop offset=".47" stop-color="#3a0a0b"/><stop offset=".56" stop-color="#120506"/><stop offset="1" stop-color="#050304"/></linearGradient>
<linearGradient id="fmg" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fff" stop-opacity="0"/><stop offset=".35" stop-color="#fff" stop-opacity=".9"/><stop offset=".6" stop-color="#fff" stop-opacity="1"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></linearGradient>
<mask id="fogm" maskUnits="userSpaceOnUse" x="0" y="520" width="720" height="480"><rect x="0" y="520" width="720" height="480" fill="url(#fmg)"/></mask>
<linearGradient id="fade1" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#060304" stop-opacity="0"/><stop offset=".08" stop-color="#060304" stop-opacity=".55"/><stop offset=".22" stop-color="#060304" stop-opacity=".97"/><stop offset="1" stop-color="#050304"/></linearGradient>
<radialGradient id="sun" cx="50%" cy="50%" r="50%"><stop offset="0" stop-color="#ff6a2a" stop-opacity=".9"/><stop offset=".25" stop-color="#e0301a" stop-opacity=".55"/><stop offset="1" stop-color="#600" stop-opacity="0"/></radialGradient></defs>
<rect width="${W}" height="${H}" fill="url(#g1)"/>
<ellipse cx="360" cy="845" rx="560" ry="240" fill="url(#sun)"/><ellipse cx="360" cy="850" rx="300" ry="40" fill="#ff8a4a" opacity=".35" filter="url(#b16)"/>
${skyline(5,860,60,230,'#2a0a0c')}
${windows(7,860,26)}
${skyline(13,900,30,150,'#0b0405')}
<rect x="0" y="520" width="${W}" height="480" filter="url(#fog)" opacity=".45" mask="url(#fogm)"/>
<rect x="0" y="860" width="${W}" height="${H-860}" fill="url(#fade1)"/>
<ellipse cx="360" cy="330" rx="360" ry="170" fill="#b01a14" opacity=".16" filter="url(#b40)"/>
${grain}`;


const {chromium}=require('playwright');
(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:W,height:H}});
await p.setContent(`<html><body style="margin:0"><svg id=s width=${W} height=${H} xmlns="http://www.w3.org/2000/svg">${B1}</svg></body></html>`);
await (await p.$('#s')).screenshot({path:__dirname+'/../../assets/ui/menu/menu_bg.png'});await b.close();})();
