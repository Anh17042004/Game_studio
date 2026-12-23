// Vẽ tinh đồ ba vòng (đỏ: Bắc Đẩu, lục: nhị thập bát tú, lam: vòng chòm sao và thước chia) -> assets/skill/tinh_do.svg
const fs=require('fs');let sd=11;const rnd=()=>{sd=(sd*1664525+1013904223)>>>0;return sd/4294967296};
const C=512,P=(r,a)=>[C+Math.sin(a)*r*C,C-Math.cos(a)*r*C].map(x=>x.toFixed(1)),T=Math.PI*2;
const star=(p,s,c)=>{const[x,y]=p.map(Number);let d='';for(let i=0;i<8;i++){const r=i%2?s*.34:s,a=i*Math.PI/4;d+=(i?'L':'M')+(x+Math.sin(a)*r).toFixed(1)+' '+(y-Math.cos(a)*r).toFixed(1)}return `<path d="${d}Z" fill="${c}"/>`};
const ring=(r,w,c,d='')=>`<circle cx="512" cy="512" r="${r*C}" fill="none" stroke="${c}" stroke-width="${w}" ${d}/>`;
const link=(L,w,c)=>`<path d="M${L.map(p=>p.join(' ')).join('L')}" fill="none" stroke="${c}" stroke-width="${w}" stroke-linejoin="round"/>`;
let o='';const R='#f00',G='#0f0',B='#00f';
o+=ring(.305,3.6,R)+ring(.285,1.2,R);
const D=[[-.20,-.05],[-.115,-.085],[-.05,-.03],[.015,.012],[.035,.105],[.155,.125],[.175,.02]].map(([x,y])=>[(C+x*C).toFixed(1),(C+y*C).toFixed(1)]);
o+=link([...D,D[3]],1.6,R)+D.map(p=>star(p,10,R)).join('');
for(let i=0;i<24;i++)o+=link([P(.262,i*T/24),P(.285,i*T/24)],1.3,R);
o+=ring(.345,1.4,G)+ring(.60,3.6,G)+ring(.575,1.1,G);
for(let i=0;i<28;i++){const a=i*T/28,L=[];const m=3+Math.floor(rnd()*3);for(let k=0;k<m;k++)L.push(P(.385+.155*k/(m-1),a+(rnd()-.5)*.15));o+=link(L,1.9,G)+L.map(p=>star(p,4.5+rnd()*4,G)).join('')+link([P(.575,a+T/56),P(.60,a+T/56)],1.6,G)}
o+=ring(.655,1.4,B)+ring(.965,5,B)+ring(.935,1.2,B)+ring(.90,1.2,B);
for(let i=0;i<120;i++)o+=link([P(i%10?.915:.90,i*T/120),P(.935,i*T/120)],i%10?1.1:2.4,B);
for(let i=0;i<12;i++){const a=(i+.5)*T/12,L=[];const m=5+Math.floor(rnd()*3);for(let k=0;k<m;k++)L.push(P(.70+rnd()*.165,a+(k/(m-1)-.5)*.40));o+=link(L,2,B);const b=Math.floor(m/2);const q=P(.70+rnd()*.15,a+(rnd()-.5)*.3);o+=link([L[b],q],2,B)+star(q,7,B)+L.map(p=>star(p,5+rnd()*6,B)).join('');o+=link([P(.655,i*T/12),P(.90,i*T/12)],.9,B)}
fs.writeFileSync('assets/skill/tinh_do.svg',`<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024"><rect width="1024" height="1024" fill="#000"/>${o}</svg>`);
