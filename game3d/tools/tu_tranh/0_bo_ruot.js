// Bước 0: mô hình từ TRELLIS rỗng ruột, bên trong có mặt thừa sát lớp ngoài. Nhìn từ nhiều hướng, giữ mặt thấy được.
// node 0_bo_ruot.js vao.glb ra.bin   (mỗi tam giác một byte, 1 = bỏ)
const fs=require('fs');const b=fs.readFileSync(process.argv[2]);const n=b.readUInt32LE(12);const j=JSON.parse(b.slice(20,20+n));const o=28+n;
const g=i=>{const a=j.accessors[i],v=j.bufferViews[a.bufferView];const c={SCALAR:1,VEC2:2,VEC3:3}[a.type];const T=a.componentType==5125?Uint32Array:a.componentType==5123?Uint16Array:Float32Array;const s=o+(v.byteOffset||0)+(a.byteOffset||0);return new T(b.buffer.slice(b.byteOffset+s,b.byteOffset+s+a.count*c*T.BYTES_PER_ELEMENT))};
const p=j.meshes[0].primitives[0],P=g(p.attributes.POSITION),I=g(p.indices),nt=I.length/3,nv=P.length/3;
const id=new Map(),W=new Uint32Array(nv);for(let i=0;i<nv;i++){const k=P[3*i]+','+P[3*i+1]+','+P[3*i+2];let x=id.get(k);if(x===undefined)id.set(k,x=id.size);W[i]=x;}
const R=640,VIEWS=44,see=new Uint16Array(nt),Q=new Float32Array(nv*3),Z=new Float32Array(R*R),T=new Int32Array(R*R);
for(let v=0;v<VIEWS;v++){const y=1-2*(v+.5)/VIEWS,r=Math.sqrt(1-y*y),a=v*2.399963,d=[Math.cos(a)*r,y,Math.sin(a)*r];
 const h=Math.abs(d[1])>.95?[1,0,0]:[0,1,0];let u=[h[1]*d[2]-h[2]*d[1],h[2]*d[0]-h[0]*d[2],h[0]*d[1]-h[1]*d[0]];const l=Math.hypot(...u);u=u.map(x=>x/l);const w=[d[1]*u[2]-d[2]*u[1],d[2]*u[0]-d[0]*u[2],d[0]*u[1]-d[1]*u[0]];
 const s=R/1.24;for(let i=0;i<nv;i++){const x=P[3*i],Y=P[3*i+1],z=P[3*i+2];Q[3*i]=(x*u[0]+Y*u[1]+z*u[2])*s+R/2;Q[3*i+1]=(x*w[0]+Y*w[1]+z*w[2])*s+R/2;Q[3*i+2]=x*d[0]+Y*d[1]+z*d[2];}
 Z.fill(-9);T.fill(-1);
 for(let t=0;t<nt;t++){const A=I[3*t]*3,B=I[3*t+1]*3,C=I[3*t+2]*3,ax=Q[A],ay=Q[A+1],bx=Q[B],by=Q[B+1],cx=Q[C],cy=Q[C+1];const dd=(bx-ax)*(cy-ay)-(cx-ax)*(by-ay);if(Math.abs(dd)<1e-9)continue;
  const x0=Math.ceil(Math.min(ax,bx,cx)-.5),x1=Math.floor(Math.max(ax,bx,cx)-.5),y0=Math.ceil(Math.min(ay,by,cy)-.5),y1=Math.floor(Math.max(ay,by,cy)-.5);
  for(let yy=y0;yy<=y1;yy++)for(let xx=x0;xx<=x1;xx++){const px=xx+.5-ax,py=yy+.5-ay,e=(px*(cy-ay)-(cx-ax)*py)/dd,f=((bx-ax)*py-px*(by-ay))/dd;if(e<0||f<0||e+f>1)continue;const zz=Q[A+2]+(Q[B+2]-Q[A+2])*e+(Q[C+2]-Q[A+2])*f,q=yy*R+xx;if(zz>Z[q]){Z[q]=zz;T[q]=dd>0?t:-2;}}}
 for(let q=0;q<R*R;q++)if(T[q]>=0)see[T[q]]++;}
// vá chỗ sót: tam giác có hàng xóm cùng mặt đã thấy
const keep=new Uint8Array(nt);for(let t=0;t<nt;t++)keep[t]=see[t]>0?1:0;const E=new Map();
for(let t=0;t<nt;t++)for(let k=0;k<3;k++){const x=W[I[3*t+k]],y=W[I[3*t+(k+1)%3]],e=Math.min(x,y)*1e6+Math.max(x,y);const L=E.get(e);if(L)L.push(t);else E.set(e,[t]);}
const adj=Array.from({length:nt},()=>[]);for(const L of E.values())if(L.length==2){adj[L[0]].push(L[1]);adj[L[1]].push(L[0]);}
for(let r=0;r<8;r++){const s=keep.slice();for(let t=0;t<nt;t++)if(!keep[t]){let c=0;for(const q of adj[t])c+=keep[q];if(c>=2)s[t]=1;}keep.set(s);}
// bỏ mảng nhỏ rời
const lab=new Int32Array(nt).fill(-1),sz=[];for(let t=0;t<nt;t++)if(keep[t]&&lab[t]<0){const L=sz.length,st=[t];lab[t]=L;let c=0;while(st.length){const x=st.pop();c++;for(const q of adj[x])if(keep[q]&&lab[q]<0){lab[q]=L;st.push(q);}}sz.push(c);}
let k2=0;const out=new Uint8Array(nt);for(let t=0;t<nt;t++){if(!keep[t]||sz[lab[t]]<250)out[t]=1;else k2++;}
fs.writeFileSync(process.argv[3],out);console.log('giữ',k2,'/',nt,'mảng',sz.sort((a,b)=>b-a).slice(0,12).join(' '));
