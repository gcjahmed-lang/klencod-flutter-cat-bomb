<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>قنبلة القط</title>
<style>
*{box-sizing:border-box}
body{margin:0;font-family:sans-serif;color:#fff;text-align:center;min-height:100vh;overflow-x:hidden;
background:radial-gradient(circle at 50% 0,#8e5bff,#241243 68%)}
header{display:flex;justify-content:space-between;align-items:center;padding:10px 12px}
.pill{background:#0007;padding:6px 13px;border-radius:20px;border:1px solid #fff4;font-weight:bold}
button{font-size:17px;padding:12px 26px;margin:4px;border:0;border-radius:30px;font-weight:bold;color:#5b2a00;
background:linear-gradient(#ffe082,#ffb300);box-shadow:0 5px 0 #b26a00;cursor:pointer}
button:active{transform:translateY(4px);box-shadow:none}
button:disabled{background:#888;box-shadow:none;color:#ddd}
.iconBtn{width:50px;height:50px;padding:0;border-radius:50%;font-size:22px;background:#ffffff2b;color:#fff;box-shadow:none;border:2px solid #fff6}
#login{position:fixed;inset:0;z-index:20;text-align:center;
background:radial-gradient(circle at 50% 0,#8e5bff,#241243 68%)}
#login .logo{font-size:110px;margin-top:70px;animation:bob .8s infinite alternate}
#login h1{font-size:42px;margin:6px;text-shadow:0 4px 0 #0006}
.speaking{box-shadow:0 0 0 5px #69f0ae,0 0 26px #69f0ae!important}
#stage{position:relative;height:330px}
.opp{position:absolute;width:100px;z-index:3}
.opp .face{font-size:43px;width:76px;height:76px;line-height:76px;margin:auto;border-radius:50%;
background:linear-gradient(#ffe3f3,#ff9ed2);border:4px solid #fff;box-shadow:0 4px 14px #0008}
.opp.turn .face{border-color:#ffc107;box-shadow:0 0 26px #ffc107;animation:bob .6s infinite alternate}
@keyframes bob{from{transform:translateY(0)}to{transform:translateY(-7px)}}
.opp b{display:block;text-shadow:0 2px 4px #000}
.opp small{background:#0008;padding:2px 9px;border-radius:12px}
.bubble{position:absolute;bottom:108%;right:50%;transform:translateX(50%);background:#fff;color:#333;
padding:5px 11px;border-radius:14px;font-size:14px;font-weight:bold;white-space:nowrap;display:none;z-index:6}
#o1{right:1%;top:122px}#o2{left:50%;transform:translateX(-50%);top:8px}#o3{left:1%;top:122px}
#table{position:absolute;left:50%;top:108px;transform:translateX(-50%);width:80%;max-width:440px;height:190px;
background:radial-gradient(ellipse at 50% 32%,#ffb3e2,#9d4dff 78%);border:6px solid #ffd1ec;border-radius:50%;
box-shadow:0 18px 34px #000a,inset 0 0 42px #fff6;display:flex;align-items:center;justify-content:space-evenly}
#table:before,#table:after{content:"";position:absolute;top:-36px;border:23px solid transparent;border-bottom:44px solid #ffb3e2;z-index:-1}
#table:before{right:40px;transform:rotate(18deg)}
#table:after{left:40px;transform:rotate(-18deg)}
.pile{font-size:54px;filter:drop-shadow(0 6px 6px #0007);cursor:pointer}
.pile small{display:block;font-size:14px;font-weight:bold;background:#0007;border-radius:12px;padding:2px 8px}
#cat{font-size:64px;animation:bob .8s infinite alternate}
#msg{font-size:18px;font-weight:bold;min-height:52px;padding:6px 16px 0;text-shadow:0 2px 5px #000}
#hand{display:flex;justify-content:center;padding:18px 4px 6px;min-height:138px}
.card{width:72px;height:108px;margin:0 -11px;border-radius:13px;padding:7px 3px;cursor:pointer;color:#fff;
border:3px solid #fff;box-shadow:0 8px 16px #000a;transition:.18s;transform-origin:bottom center}
.card .ic{font-size:36px;display:block}
.card b{font-size:13px}
.card.sel{transform:translateY(-25px) scale(1.1)!important;border-color:#ffc107;z-index:5}
#chat{position:fixed;bottom:10px;right:10px;width:185px;text-align:right;font-size:13px;z-index:4;pointer-events:none}
#chat div{background:#0008;border-radius:12px;padding:5px 10px;margin-top:5px}
#modal{position:fixed;inset:0;background:#000a;display:none;align-items:center;justify-content:center;z-index:10}
#modalBox{background:linear-gradient(#6a3df0,#3b1d7a);border:3px solid #ffd1ec;border-radius:24px;padding:24px 18px;width:88%;max-width:360px}
#boom{position:fixed;inset:0;display:none;align-items:center;justify-content:center;font-size:135px;background:#f4433699;z-index:9;animation:shake .12s infinite}
@keyframes shake{25%{transform:translate(6px,-4px)}75%{transform:translate(-6px,4px)}}
.heart{position:fixed;bottom:90px;font-size:30px;z-index:8;animation:fly 2.2s ease-out forwards;pointer-events:none}
@keyframes fly{to{transform:translateY(-330px) rotate(40deg);opacity:0}}
</style>
</head>
<body>

<div id="login">
  <div class="logo">🐱💣</div>
  <h1>قنبلة القط</h1>
  <p>سجل دخولك والعب على طول، ومتتفجرش!</p>
  <button onclick="googleLogin()" style="width:82%;max-width:340px;padding:16px;font-size:19px;background:#fff;color:#333;box-shadow:0 5px 0 #bbb">
    🔵 تسجيل الدخول بجوجل
  </button>
</div>

<header>
  <span class="pill">😺 أحمد</span>
  <span class="pill">🪙 <span id="coins">500</span></span>
  <button class="iconBtn" onclick="startGame()">🔄</button>
</header>

<div id="stage">
  <div class="opp" id="o1"></div>
  <div class="opp" id="o2"></div>
  <div class="opp" id="o3"></div>
  <div id="table">
    <div class="pile" onclick="if(!drawBtn.disabled)myDraw()">🂠<small>الكومة <span id="deckN"></span></small></div>
    <div id="cat">😼</div>
    <div class="pile" id="last">✨<small>ابدأ اللعب</small></div>
  </div>
</div>

<div id="msg"></div>
<div id="hand"></div>
<button id="playBtn" onclick="myPlay()">▶️ العب</button>
<button id="drawBtn" onclick="myDraw()">🃏 اسحب</button>
<button class="iconBtn" id="micBtn" onclick="toggleMic()">🎤</button>
<button class="iconBtn" onclick="gift()">🎁</button>

<div id="chat"></div>
<div id="boom">💥</div>
<div id="modal"><div id="modalBox"><h3 id="modalTitle"></h3><div id="modalBtns"></div></div></div>

<script>
const CARDS={
 'نبوءة':{ic:'🔮',bg:'linear-gradient(#7b4dff,#4527a0)'},
 'تخطي':{ic:'⏭️',bg:'linear-gradient(#29b6f6,#0277bd)'},
 'خلط':{ic:'🔀',bg:'linear-gradient(#66bb6a,#2e7d32)'},
 'معروف':{ic:'🙏',bg:'linear-gradient(#ffa726,#e65100)'},
 'هجوم':{ic:'⚔️',bg:'linear-gradient(#ec407a,#880e4f)'},
 'لا':{ic:'🚫',bg:'linear-gradient(#78909c,#263238)'},
 'إبطال':{ic:'🧯',bg:'linear-gradient(#ef5350,#b71c1c)'},
 'قط ناري':{ic:'💣',bg:'linear-gradient(#424242,#000)'},
 'قط تاكو':{ic:'🌮',bg:'linear-gradient(#d4e157,#827717)'},
 'قط بطيخ':{ic:'🍉',bg:'linear-gradient(#66bb6a,#c62828)'},
 'قط قوس قزح':{ic:'🌈',bg:'linear-gradient(#ab47bc,#29b6f6)'},
 'قط بطاطس':{ic:'🥔',bg:'linear-gradient(#bcaaa4,#5d4037)'},
 'قط لحية':{ic:'🧔',bg:'linear-gradient(#8d6e63,#3e2723)'}
};
const CATS=['قط تاكو','قط بطيخ','قط قوس قزح','قط بطاطس','قط لحية'];
const NAMES=['أحمد','محمد','سارة','علي'];
const FACES=['😺','🦊','🐰','🐼'];
const TALK=['يا رب ما اسحبش القنبلة 😱','حاسس إنها على الوش 💣','العب بسرعة يلا 😂','عندي لا، خلي بالك 🚫','مين هيتفجر الأول؟ 👀'];
let players,deck,turn,selected,last,busy,drawsNeeded,coins=500;
const rnd=n=>Math.floor(Math.random()*n);
const shuffle=a=>{for(let i=a.length-1;i>0;i--){let j=rnd(i+1);[a[i],a[j]]=[a[j],a[i]]}return a};
const wait=ms=>new Promise(r=>setTimeout(r,ms));
const rep=(c,n)=>Array(n).fill(c);

let AC;
function beep(f,d=.15,type='sine'){
  try{AC=AC||new(window.AudioContext||window.webkitAudioContext)();
  const o=AC.createOscillator(),g=AC.createGain();
  o.type=type;o.frequency.value=f;g.gain.setValueAtTime(.16,AC.currentTime);
  g.gain.exponentialRampToValueAtTime(.001,AC.currentTime+d);
  o.connect(g).connect(AC.destination);o.start();o.stop(AC.currentTime+d);}catch(e){}
}
const sndPlay=()=>{beep(660,.12);setTimeout(()=>beep(880,.14),90)};

function googleLogin(){
  sndPlay();
  document.getElementById('login').style.display='none';
  chat('النظام','أهلًا أحمد 👋 سجلت دخولك بجوجل');
  msg('💬 أهلًا أحمد! دورك، العب أو اسحب');
}

let micStream=null;
async function toggleMic(){
  if(micStream){
    micStream.getTracks().forEach(t=>t.stop());
    micStream=null;
    micBtn.textContent='🎤';
    micBtn.classList.remove('speaking');
    chat('أحمد','قفلت المايك 🔇');
    return;
  }
  try{
    micStream=await navigator.mediaDevices.getUserMedia({audio:true});
    micBtn.textContent='🔴';
    chat('أحمد','فتحت المايك 🎤 اتكلم وشوف المؤشر');
    const ctx=new(window.AudioContext||window.webkitAudioContext)();
    const analyser=ctx.createAnalyser();
    ctx.createMediaStreamSource(micStream).connect(analyser);
    const data=new Uint8Array(analyser.frequencyBinCount);
    (function check(){
      if(!micStream)return;
      analyser.getByteFrequencyData(data);
      const vol=data.reduce((a,b)=>a+b,0)/data.length;
      micBtn.classList.toggle('speaking',vol>18);
      requestAnimationFrame(check);
    })();
  }catch(e){
    chat('النظام','المايك اترفض، اسمح بيه من المتصفح 🎤');
  }
}

function ask(title,options){
  return new Promise(res=>{
    document.getElementById('modalTitle').textContent=title;
    const box=document.getElementById('modalBtns');
    box.innerHTML='';
    options.forEach(o=>{
      const b=document.createElement('button');
      b.textContent=o;
      b.onclick=()=>{document.getElementById('modal').style.display='none';res(o)};
      box.appendChild(b);
    });
    document.getElementById('modal').style.display='flex';
  });
}
function startGame(){
  players=NAMES.map((name,i)=>({name,face:FACES[i],hand:[],alive:true}));
  let pool=shuffle([
    ...rep('هجوم',4),...rep('تخطي',4),...rep('معروف',4),...rep('خلط',4),
    ...rep('نبوءة',5),...rep('لا',5),
    ...CATS.flatMap(c=>rep(c,4)),
    ...rep('إبطال',2)
  ]);
  players.forEach(p=>{
    p.hand.push('إبطال');
    for(let i=0;i<7;i++)p.hand.push(pool.pop());
  });
  deck=shuffle([...pool,...rep('قط ناري',3)]);
  turn=0;selected=null;last='';busy=false;drawsNeeded=1;
  document.getElementById('cat').textContent='😼';
  document.getElementById('chat').innerHTML='';
  chat('النظام','بدأت اللعبة 🎉 كل واحد معاه 8 كروت');
  msg('💬 دورك! العب كروت زي ما تحب، وفي الآخر اسحب');
  render();
}
function msg(t){document.getElementById('msg').textContent=t}
function chat(name,t){
  const c=document.getElementById('chat');
  c.innerHTML+=`<div><b>${name}:</b> ${t}</div>`;
  while(c.children.length>3)c.firstChild.remove();
}
function bubble(i,t){
  const b=document.querySelector('#o'+i+' .bubble');
  if(!b)return;b.textContent=t;b.style.display='block';
  setTimeout(()=>b.style.display='none',2400);
}
function render(){
  document.getElementById('coins').textContent=coins;
  document.getElementById('deckN').textContent=deck.length;
  document.getElementById('last').innerHTML=last?
    CARDS[last].ic+'<small>'+last+'</small>':'✨<small>ابدأ اللعب</small>';
  players.slice(1).forEach((p,i)=>{
    const el=document.getElementById('o'+(i+1));
    const old=el.querySelector('.bubble');
    el.className='opp'+(turn===i+1?' turn':'');
    el.innerHTML=`<div class="bubble"></div><div class="face">${p.alive?p.face:'💀'}</div><b>${p.name}</b><small>${p.alive?'🃏 '+p.hand.length:'طلع بره'}</small>`;
    if(old&&old.style.display==='block'){
      const b=el.querySelector('.bubble');b.textContent=old.textContent;b.style.display='block';
    }
  });
  const n=players[0].hand.length;
  document.getElementById('hand').innerHTML=players[0].hand.map((c,i)=>{
    const rot=(i-(n-1)/2)*6;
    return `<div class="card ${selected===i?'sel':''}" style="background:${CARDS[c].bg};transform:rotate(${rot}deg)" onclick="selected=${i};beep(520,.07);render()"><span class="ic">${CARDS[c].ic}</span><b>${c}</b></div>`;
  }).join('');
  const my=turn===0&&players[0].alive&&!busy;
  playBtn.disabled=!my||selected===null;
  drawBtn.disabled=!my;
}
function nextAlive(f){let i=f;do{i=(i+1)%4}while(!players[i].alive);return i}
function richest(except){
  return players.filter(p=>p.alive&&p!==except&&p.hand.length)
    .sort((a,b)=>b.hand.length-a.hand.length)[0];
}
async function winner(){
  const a=players.filter(p=>p.alive);
  if(a.length===1){
    msg('🏆🎉 '+a[0].name+' كسب اللعبة!');
    document.getElementById('cat').textContent='👑';
    if(a[0]===players[0]){coins+=200;[523,659,784,1046].forEach((f,i)=>setTimeout(()=>beep(f,.22),i*150))}
    render();
    await wait(1600);
    await ask('🏆 '+a[0].name+' كسب! تلعب تاني؟',['🔄 جولة تانية']);
    startGame();
    return true;
  }
  return false;
}
async function draw(p){
  beep(440,.12,'triangle');
  const c=deck.pop();
  if(c==='قط ناري'){
    const d=p.hand.indexOf('إبطال');
    if(d>-1){
      p.hand.splice(d,1);last='إبطال';render();
      msg('💣 '+p.name+' سحب القط الناري وأبطله! 🧯');beep(980,.25);
      await wait(700);
      if(p===players[0]){
        const where=await ask('💣 تحط القنبلة فين في الكومة؟',['على الوش 😈','في النص','تحت خالص','عشوائي']);
        if(where.startsWith('على'))deck.push(c);
        else if(where==='في النص')deck.splice(Math.floor(deck.length/2),0,c);
        else if(where.startsWith('تحت'))deck.unshift(c);
        else deck.splice(rnd(deck.length+1),0,c);
        chat('أحمد','رجعت القنبلة للكومة 😏');
      }else deck.splice(rnd(deck.length+1),0,c);
    }else{
      p.alive=false;beep(70,.7,'sawtooth');
      msg('💥 بوووم! '+p.name+' انفجر وطلع بره!');
      chat('النظام','💥 '+p.name+' انفجر!');
      const b=document.getElementById('boom');b.style.display='flex';
      await wait(1150);b.style.display='none';
    }
  }else{p.hand.push(c);msg('🃏 '+p.name+' سحب كارت')}
  render();
}
async function playCard(p,card){
  sndPlay();last=card;
  if(CATS.includes(card)){
    p.hand.splice(p.hand.indexOf(card),1);
    p.hand.splice(p.hand.indexOf(card),1);
    const t=richest(p);
    if(t&&t.hand.length)p.hand.push(t.hand.splice(rnd(t.hand.length),1)[0]);
    msg('🐱🐱 '+p.name+' لعب جوز '+card+' وسرق كارت من '+(t?t.name:''));
    render();return null;
  }
  p.hand.splice(p.hand.indexOf(card),1);
  if(card==='خلط'){shuffle(deck);msg('🔀 '+p.name+' خلط الكومة')}
  else if(card==='نبوءة')msg(p===players[0]?'🔮 اللي جاي: '+deck.slice(-3).reverse().join(' ، '):'🔮 '+p.name+' شاف اللي جاي');
  else if(card==='معروف'){
    const t=richest(p);
    if(t&&t.hand.length){
      const weak=t.hand.find(c=>CATS.includes(c))||t.hand[rnd(t.hand.length)];
      t.hand.splice(t.hand.indexOf(weak),1);p.hand.push(weak);
      msg('🙏 '+t.name+' ادى كارت لـ '+p.name);
    }
  }
  else if(card==='تخطي'){msg('⏭️ '+p.name+' تخطى');render();return 'skip'}
  else if(card==='هجوم'){msg('⚔️ '+p.name+' هاجم! اللي بعده يلعب دورين');render();return 'attack'}
  render();return null;
}
async function maybeNope(bot,card){
  if(!players[0].alive||!players[0].hand.includes('لا'))return false;
  if(!['هجوم','معروف'].includes(card)&&!CATS.includes(card))return false;
  const ans=await ask('🚫 '+bot.name+' لعب '+card+'! تستخدم كارت لا؟',['🚫 لا!','سيبه يعدي']);
  if(ans==='سيبه يعدي')return false;
  players[0].hand.splice(players[0].hand.indexOf('لا'),1);
  last='لا';msg('🚫 قلت لا! اتلغى لعب '+bot.name);beep(300,.25,'square');render();
  await wait(900);
  if(bot.hand.includes('لا')&&Math.random()<.4){
    bot.hand.splice(bot.hand.indexOf('لا'),1);
    msg('🚫 '+bot.name+' قال لا على اللا بتاعتك! اللعب هيكمل');
    chat(bot.name,'لا على لا 😎');render();await wait(1000);
    return false;
  }
  return true;
}
async function botsLoop(){
  busy=true;render();
  while(turn!==0&&players[0].alive){
    const bot=players[turn];
    let ended=false,nextDraws=1;
    while(!ended&&bot.alive){
      await wait(1300);
      if(Math.random()<.4){const t=TALK[rnd(TALK.length)];bubble(turn,t);chat(bot.name,t)}
      const pair=CATS.find(c=>bot.hand.filter(x=>x===c).length>=2);
      const playable=bot.hand.filter(c=>!['إبطال','لا'].includes(c)&&!CATS.includes(c));
      let card=null;
      if(pair&&Math.random()<.7)card=pair;
      else if(playable.length&&Math.random()<.55)card=playable[rnd(playable.length)];
      if(card){
        const noped=await maybeNope(bot,card);
        if(noped){
          bot.hand.splice(bot.hand.indexOf(card),1);
          if(CATS.includes(card))bot.hand.splice(bot.hand.indexOf(card),1);
          last=card;render();
        }else{
          const r=await playCard(bot,card);
          await wait(1000);
          if(r==='skip'){
            drawsNeeded--;
            if(drawsNeeded<=0)ended=true;
            else msg('⏭️ لسه على '+bot.name+' دور كمان');
          }
          if(r==='attack'){nextDraws=drawsNeeded+1;ended=true}
        }
        if(ended)break;
        continue;
      }
      await draw(bot);await wait(700);
      drawsNeeded--;
      if(drawsNeeded<=0)ended=true;
      else msg('⚔️ لسه على '+bot.name+' سحبة كمان');
      if(await winner()){busy=false;return}
    }
    if(await winner()){busy=false;return}
    drawsNeeded=nextDraws;
    turn=nextAlive(turn);render();
  }
  busy=false;
  if(players[0].alive)msg(drawsNeeded>1?'⚔️ اتهاجمت! عليك '+drawsNeeded+' أدوار':'💬 دورك! العب أو اسحب');
  render();
}
async function myDraw(){
  busy=true;render();
  await draw(players[0]);await wait(700);
  drawsNeeded--;busy=false;
  if(await winner())return;
  if(drawsNeeded>0){msg('⚔️ لسه عليك دور كمان، العب أو اسحب');render();return}
  drawsNeeded=1;turn=nextAlive(turn);render();
  botsLoop();
}
async function myPlay(){
  const card=players[0].hand[selected];
  if(card==='إبطال'){msg('🧯 الإبطال بيشتغل لما تسحب القط الناري');return}
  if(card==='لا'){msg('🚫 اللا بتتلعب لما حد يلعب ضدك');return}
  if(CATS.includes(card)&&players[0].hand.filter(c=>c===card).length<2){
    msg('🐱 كارت القط لازم جوزين زيه عشان تسرق');return;
  }
  selected=null;
  const r=await playCard(players[0],card);
  if(r==='skip'){
    drawsNeeded--;await wait(800);
    if(drawsNeeded>0){msg('⏭️ لسه عليك دور كمان');render();return}
    drawsNeeded=1;turn=nextAlive(turn);render();botsLoop();
  }
  if(r==='attack'){
    const nd=drawsNeeded+1;await wait(800);
    drawsNeeded=nd;turn=nextAlive(turn);render();botsLoop();
  }
}
function gift(){
  if(coins<10){msg('🪙 عملاتك خلصت!');return}
  coins-=10;render();sndPlay();
  for(let i=0;i<14;i++){
    const h=document.createElement('div');
    h.className='heart';h.textContent=['❤️','💖','🌹','✨'][rnd(4)];
    h.style.left=(15+rnd(70))+'%';h.style.animationDelay=(i*.09)+'s';
    document.body.appendChild(h);setTimeout(()=>h.remove(),2600);
  }
  chat('أحمد','بعت هدية 🎁');
  setTimeout(()=>bubble(1+rnd(3),'شكرًا على الهدية ❤️'),900);
}
startGame();
</script>
</body>
</html>