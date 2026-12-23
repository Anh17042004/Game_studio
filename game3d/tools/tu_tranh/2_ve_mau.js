// Bước 2: vẽ bản đồ màu mới. Mặt trước lấy thẳng từ tranh, chỗ khuất lấy từ màu của bản 3D.
// node 2_ve_mau.js thu_muc_tam [cỡ ảnh]
const fs = require('fs'), dir = process.argv[2], S = +(process.argv[3] || 2048);
const F = n => { const b = fs.readFileSync(`${dir}/${n}.bin`); return new Float32Array(b.buffer.slice(b.byteOffset, b.byteOffset + b.length)); };
const I32 = n => { const b = fs.readFileSync(`${dir}/${n}.bin`); return new Int32Array(b.buffer.slice(b.byteOffset, b.byteOffset + b.length)); };
const size = JSON.parse(fs.readFileSync(`${dir}/size.json`)), [TW, TH] = size.tex, [W, H] = size.pic;
const hp = F('hi_p'), hn = F('hi_n'), hu = F('hi_uv'), hi = I32('hi_i'), tex = fs.readFileSync(`${dir}/hi_tex.bin`), pic = fs.readFileSync(`${dir}/pic.bin`);
const lp = F('lo_p'), ln = F('lo_n'), lu = F('lo_uv'), li = I32('lo_i');

// tô tam giác trong không gian ảnh, gọi cb(x, y, w0, w1, w2)
function raster(ax, ay, bx, by, cx, cy, w, h, pad, cb) {
  const d = (by - cy) * (ax - cx) + (cx - bx) * (ay - cy); if (Math.abs(d) < 1e-12) return;
  const x0 = Math.max(0, Math.floor(Math.min(ax, bx, cx) - pad)), x1 = Math.min(w - 1, Math.ceil(Math.max(ax, bx, cx) + pad));
  const y0 = Math.max(0, Math.floor(Math.min(ay, by, cy) - pad)), y1 = Math.min(h - 1, Math.ceil(Math.max(ay, by, cy) + pad));
  for (let y = y0; y <= y1; y++) for (let x = x0; x <= x1; x++) {
    const px = x + .5, py = y + .5;
    const u = ((by - cy) * (px - cx) + (cx - bx) * (py - cy)) / d, v = ((cy - ay) * (px - cx) + (ax - cx) * (py - cy)) / d, t = 1 - u - v;
    if (u >= -1e-6 && v >= -1e-6 && t >= -1e-6) cb(x, y, u, v, t);
  }
}
// 1. rải điểm màu dày trên bản 3D gốc
const pts = [], C = .0025;
for (let t = 0; t < hi.length; t += 3) {
  const a = hi[t], b = hi[t + 1], c = hi[t + 2]; let any = false;
  const put = (x, y, u, v, w) => { any = true; const q = (y * TW + x) * 4;     pts.push(hp[3*a]*u+hp[3*b]*v+hp[3*c]*w, hp[3*a+1]*u+hp[3*b+1]*v+hp[3*c+1]*w, hp[3*a+2]*u+hp[3*b+2]*v+hp[3*c+2]*w, hn[3*a]*u+hn[3*b]*v+hn[3*c]*w, hn[3*a+1]*u+hn[3*b+1]*v+hn[3*c+1]*w, hn[3*a+2]*u+hn[3*b+2]*v+hn[3*c+2]*w, tex[q], tex[q+1], tex[q+2]); };
  raster(hu[2*a]*TW, hu[2*a+1]*TH, hu[2*b]*TW, hu[2*b+1]*TH, hu[2*c]*TW, hu[2*c+1]*TH, TW, TH, 0, put);
  if (!any) put(Math.min(TW-1, Math.max(0, Math.floor((hu[2*a]+hu[2*b]+hu[2*c])/3*TW))), Math.min(TH-1, Math.max(0, Math.floor((hu[2*a+1]+hu[2*b+1]+hu[2*c+1])/3*TH))), 1/3, 1/3, 1/3);
}
const PT = new Float32Array(pts), n = PT.length / 9;
let lo = [1e9,1e9,1e9], hiB = [-1e9,-1e9,-1e9];
for (let i = 0; i < n; i++) for (let k = 0; k < 3; k++) { lo[k] = Math.min(lo[k], PT[9*i+k]); hiB[k] = Math.max(hiB[k], PT[9*i+k]); }
const G = [0,1,2].map(k => Math.ceil((hiB[k]-lo[k])/C)+1), start = new Int32Array(G[0]*G[1]*G[2]+1), cell = i => { const x=Math.floor((PT[9*i]-lo[0])/C), y=Math.floor((PT[9*i+1]-lo[1])/C), z=Math.floor((PT[9*i+2]-lo[2])/C); return x+G[0]*(y+G[1]*z); };
for (let i = 0; i < n; i++) start[cell(i)+1]++; for (let i = 1; i < start.length; i++) start[i] += start[i-1];
const fill = start.slice(), ord = new Int32Array(n); for (let i = 0; i < n; i++) ord[fill[cell(i)]++] = i;
const acc=[0,0,0];
function near(x, y, z, nx, ny, nz) {
  const cx=Math.floor((x-lo[0])/C), cy=Math.floor((y-lo[1])/C), cz=Math.floor((z-lo[2])/C);
  for (let r = 1; r <= 4; r += r < 2 ? 1 : 2) { let best = 1e9, bi = -1, sw = 0; acc[0]=acc[1]=acc[2]=0;
    for (let k=Math.max(0,cz-r);k<=Math.min(G[2]-1,cz+r);k++) for (let j=Math.max(0,cy-r);j<=Math.min(G[1]-1,cy+r);j++) for (let i=Math.max(0,cx-r);i<=Math.min(G[0]-1,cx+r);i++) {
      const c=i+G[0]*(j+G[1]*k); for (let q=start[c];q<start[c+1];q++) { const o=9*ord[q]; const dn=PT[o+3]*nx+PT[o+4]*ny+PT[o+5]*nz; const d=(PT[o]-x)**2+(PT[o+1]-y)**2+(PT[o+2]-z)**2+(dn<.3?4e-5:0); if (d<best){best=d;bi=o;} if(dn>=.3&&d<6e-6){const w=1/(d+3e-7);sw+=w;acc[0]+=PT[o+6]*w;acc[1]+=PT[o+7]*w;acc[2]+=PT[o+8]*w;} } }
    if (bi >= 0) { if(sw>0){acc[0]/=sw;acc[1]/=sw;acc[2]/=sw;}else{acc[0]=PT[bi+6];acc[1]=PT[bi+7];acc[2]=PT[bi+8];} return bi; } }
  return -1;
}
// 2. khớp khung tranh với hình chiếu mặt trước
const ys = [], xs = []; for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (pic[4*(y*W+x)+3] > 128) { ys.push(y); xs.push(x); }
const mm = a => { let l=1e9,h=-1e9; for (const v of a){ if(v<l)l=v; if(v>h)h=v; } return [l,h]; }, [px0,px1]=mm(xs), [py0,py1]=mm(ys);
let fit = { sx: (px1-px0)/(hiB[0]-lo[0]), sy: (py1-py0)/(hiB[1]-lo[1]) }; fit.ox = px0 - lo[0]*fit.sx; fit.oy = py0 + hiB[1]*fit.sy;
function iou(f) { const m = new Uint8Array(W*H); let inA=0, un=0; for (let i=0;i<hp.length;i+=3){ const x=Math.round(hp[i]*f.sx+f.ox), y=Math.round(f.oy-hp[i+1]*f.sy); if(x>0&&y>0&&x<W-1&&y<H-1){m[y*W+x]=1;m[y*W+x+1]=1;m[y*W+W+x]=1;m[y*W+x-1]=1;m[y*W-W+x]=1;} } for(let i=0;i<W*H;i++){const a=m[i],b=pic[4*i+3]>128;if(a||b)un++;if(a&&b)inA++;} return inA/un; }
let best = iou(fit); for (let step = 1; step > .1; step /= 2) for (let go = true; go;) { go = false; for (const k of ['sx','sy','ox','oy']) for (const s of [-1,1]) { const g={...fit}; const am=(k[0]=='s'?5:2)*step*s; g[k]+=am; const v=iou(g); if(v>best+1e-5){best=v;fit=g;go=true;} } }
function silh(f){const m=new Uint8Array(W*H);for(let t=0;t<hi.length;t+=3){const X=i=>hp[3*i]*f.sx+f.ox,Y=i=>f.oy-hp[3*i+1]*f.sy,a=hi[t],b=hi[t+1],c=hi[t+2];raster(X(a),Y(a),X(b),Y(b),X(c),Y(c),W,H,0,(x,y)=>{m[y*W+x]=1;});}return m;}
let inner=silh(fit);for(let r=0;r<7;r++){const o=inner.slice();for(let y=1;y<H-1;y++)for(let x=1;x<W-1;x++){const i=y*W+x;if(o[i]&&(!o[i-1]||!o[i+1]||!o[i-W]||!o[i+W]))inner[i]=0;}}
for(let i=0;i<W*H;i++)if(inner[i])pic[4*i+3]=255;
best=iou(fit);for (let step = 1; step > .1; step /= 2) for (let go = true; go;) { go = false; for (const k of ['sx','sy','ox','oy']) for (const s of [-1,1]) { const g={...fit}; const am=(k[0]=='s'?5:2)*step*s; g[k]+=am; const v=iou(g); if(v>best+1e-5){best=v;fit=g;go=true;} } }
console.log('khớp tranh', best.toFixed(3), fit);
// 3. độ sâu nhìn từ trước
const Z = new Float32Array(W*H).fill(-9);
for (let t=0;t<hi.length;t+=3){const [a,b,c]=[hi[t],hi[t+1],hi[t+2]];const X=i=>hp[3*i]*fit.sx+fit.ox,Y=i=>fit.oy-hp[3*i+1]*fit.sy;raster(X(a),Y(a),X(b),Y(b),X(c),Y(c),W,H,0,(x,y,u,v,w)=>{const z=hp[3*a+2]*u+hp[3*b+2]*v+hp[3*c+2]*w;if(z>Z[y*W+x])Z[y*W+x]=z;});}
// lùi mép tranh vào trong để không dính màu nền
let alpha = new Float32Array(W*H); for (let i=0;i<W*H;i++) alpha[i]=pic[4*i+3]>200?1:0;
for (let r=0;r<3;r++){const o=alpha.slice();for(let y=1;y<H-1;y++)for(let x=1;x<W-1;x++){const i=y*W+x;alpha[i]=Math.min(o[i],(o[i]+o[i-1]+o[i+1]+o[i-W]+o[i+W])/5*(r<2?1:1));if(r<2&&(!o[i-1]||!o[i+1]||!o[i-W]||!o[i+W]))alpha[i]=0;}}
const cub = t => { t=Math.abs(t); return t<1?1.5*t*t*t-2.5*t*t+1:t<2?-.5*t*t*t+2.5*t*t-4*t+2:0; };
function sample(x, y, out) { x-=.5;y-=.5; const ix=Math.floor(x),iy=Math.floor(y);let s=0;out[0]=out[1]=out[2]=0; for(let j=-1;j<=2;j++)for(let i=-1;i<=2;i++){const X=Math.min(W-1,Math.max(0,ix+i)),Y=Math.min(H-1,Math.max(0,iy+j)),w=cub(x-ix-i)*cub(y-iy-j),q=4*(Y*W+X);s+=w;for(let k=0;k<3;k++)out[k]+=pic[q+k]*w;} for(let k=0;k<3;k++)out[k]=Math.min(255,Math.max(0,out[k]/s)); }
const sm=(a,b,x)=>{x=Math.min(1,Math.max(0,(x-a)/(b-a)));return x*x*(3-2*x)};
// 4. vẽ
const base = new Float32Array(S*S*3), proj = new Float32Array(S*S*4), pos = new Float32Array(S*S*3), nrm = new Float32Array(S*S), has = new Uint8Array(S*S), col=[0,0,0]; let miss=0;
for (let t=0;t<li.length;t+=3){const [a,b,c]=[li[t],li[t+1],li[t+2]];raster(lu[2*a]*S,lu[2*a+1]*S,lu[2*b]*S,lu[2*b+1]*S,lu[2*c]*S,lu[2*c+1]*S,S,S,0,(x,y,u,v,w)=>{
  const g=(A,k)=>A[3*a+k]*u+A[3*b+k]*v+A[3*c+k]*w; const X=g(lp,0),Y=g(lp,1),Zp=g(lp,2);let nx=g(ln,0),ny=g(ln,1),nz=g(ln,2);const l=Math.hypot(nx,ny,nz)||1;nx/=l;ny/=l;nz/=l;
  const i=y*S+x,o=near(X,Y,Zp,nx,ny,nz); has[i]=1; pos.set([X,Y,Zp],3*i); nrm[i]=nz; if(o<0){miss++;}else{base[3*i]=acc[0];base[3*i+1]=acc[1];base[3*i+2]=acc[2];}
  const qx=X*fit.sx+fit.ox,qy=fit.oy-Y*fit.sy,q=Math.floor(qy)*W+Math.floor(qx); if(q<0||q>=W*H)return;
  const vis=1-sm(.011,.022,Z[q]-Zp); const m=sm(.30,.62,nz)*vis*alpha[q]; if(m>0){sample(qx,qy,col);proj[4*i]=col[0];proj[4*i+1]=col[1];proj[4*i+2]=col[2];proj[4*i+3]=m;}
});}
// 5. chỉnh màu phần khuất cho khớp tranh, theo từng loại chất liệu (da, vải sáng, đồ tối)
const kind=(r,g,b)=>{const L=(r+g+b)/3;if(L<62)return 2;if(r-b>32&&L>70)return 0;return 1};const A=[0,1,2].map(()=>[0,0,0,0,0,0,0]);
for(let i=0;i<S*S;i++)if(proj[4*i+3]>.8){const k=kind(base[3*i],base[3*i+1],base[3*i+2]);if(k!=kind(proj[4*i],proj[4*i+1],proj[4*i+2]))continue;for(let c=0;c<3;c++){A[k][c]+=base[3*i+c];A[k][3+c]+=proj[4*i+c];}A[k][6]++;}
const gain=A.map(a=>[0,1,2].map(c=>a[6]>200?Math.min(1.6,Math.max(.6,a[3+c]/a[c])):1));console.log('chỉnh màu',gain.map(g=>g.map(v=>+v.toFixed(2))));
const off=A[2][6]>200?[0,1,2].map(c=>Math.min(30,Math.max(0,(A[2][3+c]-A[2][c])/A[2][6]*.8))):[0,0,0];console.log('bù tối',off);
// hoa văn thêu ở vạt trước, lấy phần chi tiết để thêu lại lên vạt sau
const lum=new Float32Array(W*H),blur=new Float32Array(W*H);for(let i=0;i<W*H;i++)lum[i]=(pic[4*i]+pic[4*i+1]+pic[4*i+2])/3;{const R=9,t=new Float32Array(W*H);for(let y=0;y<H;y++)for(let x=R;x<W-R;x++){let s=0;for(let k=-R;k<=R;k++)s+=lum[y*W+x+k];t[y*W+x]=s/(2*R+1);}for(let y=R;y<H-R;y++)for(let x=0;x<W;x++){let s=0;for(let k=-R;k<=R;k++)s+=t[(y+k)*W+x];blur[y*W+x]=s/(2*R+1);}}
const hash=(x,s)=>{const v=Math.sin(x*127.1+s*311.7)*43758.5453;return v-Math.floor(v)},noise=(x,s)=>{const i=Math.floor(x),f=x-i,u=f*f*(3-2*f);return hash(i,s)*(1-u)+hash(i+1,s)*u};
const HAIR_Y=+(process.argv[4]||.17);
const out=Buffer.alloc(S*S*4);
for(let i=0;i<S*S;i++)if(has[i]){const kd=kind(base[3*i],base[3*i+1],base[3*i+2]),g=gain[kd],X=pos[3*i],Y=pos[3*i+1],Zp=pos[3*i+2];let m=proj[4*i+3];
  // tranh và khối lệch nhau vài điểm: không để áo trắng dính lên tóc, giày và ngược lại
  if(m>0&&Y<.455&&(Y>HAIR_Y||Y<-.25)){const r=proj[4*i],gg=proj[4*i+1],bb=proj[4*i+2],L=(r+gg+bb)/3,bl=(base[3*i]+base[3*i+1]+base[3*i+2])/3;const face=Y<.415&&Math.abs(X)<.036;if(!face&&bl<62&&r-bb<22)m*=1-sm(70,110,L);else if(!face&&kd==1&&bl>110&&bb-r<6&&Math.abs(X)>.03)m*=sm(45,95,L);}const b=[0,1,2].map(c=>kd==2?base[3*i+c]+off[c]:base[3*i+c]*g[c]);
  if(kd==2&&Y>HAIR_Y){const crown=Y>.36,f=u=>.6*noise(u,1)+.4*noise(u*2.1+Y*6,2),cr=sm(.335,.385,Y);const st=f(X*620)*(1-cr)+f(Math.atan2(X,Zp+.02)*26)*cr;const band=Math.exp(-(((Y-(crown?.425:.30)-.012*noise(X*90,4))/.022)**2));const v=(st-.42)*(30+60*band);for(let c=0;c<3;c++)b[c]=Math.max(6,b[c]+v*(c==2?1.06:1));}
  if(kd==1&&nrm[i]<-.15){const qx=Math.floor(-X*fit.sx+fit.ox),qy=Math.floor(fit.oy-Y*fit.sy);if(qy>655&&qy<960&&qx>10&&qx<W-10){const j=qy*W+qx;if(pic[4*j+3]>200&&blur[j]>120){const d=Math.min(1.12,Math.max(.88,lum[j]/blur[j])),k=sm(655,700,qy)*sm(.15,.4,-nrm[i])*sm(.045,.075,Math.abs(d-1)>.1?0:1);for(let c=0;c<3;c++)b[c]*=1+(d-1)*1.3*k;}}}
  for(let c=0;c<3;c++)out[4*i+c]=Math.min(255,Math.max(0,b[c]*(1-m)+proj[4*i+c]*m));out[4*i+3]=255;}
// 6. loang mép mảnh ra ngoài để không lộ đường nối
let cur=has.slice();for(let r=0;r<6;r++){const nx=cur.slice();for(let y=1;y<S-1;y++)for(let x=1;x<S-1;x++){const i=y*S+x;if(cur[i])continue;let s=[0,0,0],k=0;for(const j of [i-1,i+1,i-S,i+S,i-S-1,i-S+1,i+S-1,i+S+1])if(cur[j]){k++;for(let c=0;c<3;c++)s[c]+=out[4*j+c];}if(k){for(let c=0;c<3;c++)out[4*i+c]=s[c]/k;out[4*i+3]=255;nx[i]=1;}}cur=nx;}
for(let i=0;i<S*S;i++)out[4*i+3]=255;
fs.writeFileSync(`${dir}/out_tex.bin`,out);console.log('điểm màu',n,'ô vẽ',has.reduce((a,b)=>a+b,0),'lạc',miss);
