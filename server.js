const express=require('express');
const http=require('http');
const WebSocket=require('ws');
const fs=require('fs');
const path=require('path');
const app=express();
app.use(express.json({limit:'10mb'}));
app.use(express.static(path.join(__dirname,'public')));
const server=http.createServer(app);
const wss=new WebSocket.Server({server});
const SAVE=path.join(__dirname,'world-save.json');
let world=fs.existsSync(SAVE)?JSON.parse(fs.readFileSync(SAVE,'utf8')):{updatedAt:new Date().toISOString(),players:{},events:[]};
function persist(){world.updatedAt=new Date().toISOString();fs.writeFileSync(SAVE,JSON.stringify(world,null,2));}
wss.on('connection',ws=>{
 ws.send(JSON.stringify({type:'world_snapshot',world}));
 ws.on('message',raw=>{try{const msg=JSON.parse(raw);
  if(msg.type==='player_update'&&msg.playerId){world.players[msg.playerId]={...msg.player,updatedAt:new Date().toISOString()};for(const peer of wss.clients)if(peer!==ws&&peer.readyState===WebSocket.OPEN)peer.send(JSON.stringify({type:'player_update',playerId:msg.playerId,player:world.players[msg.playerId]}));persist();}
  if(msg.type==='world_event'){world.events.unshift({...msg.event,at:new Date().toISOString()});world.events=world.events.slice(0,500);for(const peer of wss.clients)if(peer.readyState===WebSocket.OPEN)peer.send(JSON.stringify(msg));persist();}
 }catch{ws.send(JSON.stringify({type:'error',message:'Invalid message'}));}});
});
app.get('/api/health',(req,res)=>res.json({ok:true,players:wss.clients.size,updatedAt:world.updatedAt}));
app.get('/api/world',(req,res)=>res.json(world));
app.post('/api/world',(req,res)=>{world={...world,...req.body};persist();res.json({ok:true,updatedAt:world.updatedAt});});
const port=process.env.PORT||3000;
server.listen(port,()=>console.log('ПОСЛЕДНИЕ 100 000 0.3.0 BETA: http://localhost:'+port));
