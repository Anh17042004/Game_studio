// Chuyển tiếp UDP có trễ và rơi gói để thử mạng yếu: node mang_xau.mjs cổng_nghe cổng_đích trễ_ms giật_ms rơi_phần_trăm
import dgram from 'node:dgram';
const [from,to,late,jit,drop]=process.argv.slice(2).map(Number);
const inn=dgram.createSocket('udp4'),out=dgram.createSocket('udp4');let who=null;
const go=(s,m,p,h)=>{if(Math.random()*100<drop)return;setTimeout(()=>s.send(m,p,h),late+Math.random()*jit)};
inn.on('message',(m,r)=>{who=r;go(out,m,to,'127.0.0.1')});out.on('message',m=>who&&go(inn,m,who.port,who.address));
inn.bind(from);setTimeout(()=>process.exit(0),115000);
