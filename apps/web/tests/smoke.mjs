import {spawn} from 'node:child_process';
import assert from 'node:assert/strict';
import {cpSync} from 'node:fs';
const origin='http://127.0.0.1:3029';
cpSync('public','.next/standalone/public',{recursive:true});
cpSync('.next/static','.next/standalone/.next/static',{recursive:true});
const server=spawn(process.execPath,['.next/standalone/server.js'],{env:{...process.env,SITE_URL:origin,PORT:'3029',HOSTNAME:'127.0.0.1'},stdio:['ignore','pipe','pipe']});
let log='';server.stdout.on('data',c=>{log+=c});server.stderr.on('data',c=>{log+=c});
try{
 let ready=false;for(let n=0;n<80;n++){try{if((await fetch(origin+'/healthz')).ok){ready=true;break}}catch{}await new Promise(r=>setTimeout(r,250))}assert.ok(ready,'Server failed to start: '+log);
 for(const [path,text] of [['/login','Bom ter você aqui.'],['/cadastro','Seu próximo capítulo.'],['/recuperar-senha','Vamos recuperar seu acesso.']]){const r=await fetch(origin+path);assert.equal(r.status,200,path);assert.ok((await r.text()).includes(text),path+' missing UI')}
 for(const path of ['/painel','/painel/preview','/painel/conta','/painel/publicacao','/design-system','/redefinir-senha']){const r=await fetch(origin+path,{redirect:'manual'});assert.equal(r.status,307,path);assert.ok(r.headers.get('location')?.includes('/login'),path+' was not protected')}
 assert.equal((await fetch(origin+'/api/health')).status,200);
 assert.equal((await fetch(origin+'/brand/hitori.svg')).status,200);
 const html=await (await fetch(origin+'/login')).text();const css=html.match(/href="([^\"]+\.css[^\"]*)"/);assert.ok(css,'Missing stylesheet');assert.equal((await fetch(origin+css[1].replaceAll('&amp;','&'))).status,200);
 assert.equal((await fetch(origin+'/api/uploads',{method:'POST',headers:{Origin:'https://evil.example'}})).status,403);
 assert.equal((await fetch(origin+'/api/uploads',{method:'POST',headers:{Origin:origin}})).status,401);
 console.log('Smoke checks passed: auth screens, protected pages, branding, health and upload authorization.');
}finally{server.kill('SIGTERM');await new Promise(resolve=>{if(server.exitCode!==null)return resolve();server.once('exit',resolve);setTimeout(()=>{server.kill('SIGKILL');resolve()},5000).unref()})}
