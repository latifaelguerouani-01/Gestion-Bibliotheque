<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="livreCourant" value="${apercu ? livre : emprunt.livre}"/>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="${empty sessionScope.langue ? 'fr' : sessionScope.langue}" dir="${sessionScope.langue eq 'ar' ? 'rtl' : 'ltr'}" data-theme="${sessionScope.theme eq 'dark' ? 'dark' : 'light'}">
<head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title><c:out value="${livreCourant.titreAffiche}"/> | Verdea</title>
<link rel="stylesheet" href="${ctx}/assets/app.css?v=9">
<style>
.reader-page{min-height:100vh;background:#f4f1e9;color:#24372d;padding:24px;box-sizing:border-box}
.reader-wrap{max-width:1120px;margin:0 auto}.reader-top{display:flex;justify-content:space-between;align-items:center;gap:16px;flex-wrap:wrap;margin-bottom:18px}
.reader-top h1{font-family:Georgia,serif;font-size:clamp(1.35rem,3vw,2rem);margin:4px 0}.reader-sub{color:#68766d;font-size:.9rem}
.reader-nav{display:flex;gap:10px;flex-wrap:wrap;align-items:center}.reader-nav form{margin:0}
.reader-back{border:0;border-radius:999px;padding:11px 18px;background:#244b39;color:#fff;font-weight:600;cursor:pointer;text-decoration:none;font-size:.95rem}.reader-back.alt{background:#fff;color:#244b39;border:1px solid #cfd8cf}.reader-back.danger{background:#fff0ed;color:#a64040;border:1px solid #f1d5cf}
.reader-badge{display:inline-block;background:#d49a42;color:#2b2c24;border-radius:999px;padding:3px 12px;font-size:.78rem;font-weight:700;margin-left:8px}
.tools{display:flex;gap:8px;flex-wrap:wrap;align-items:center;justify-content:center;background:#fffefa;border:1px solid #d7d0c3;border-radius:14px;padding:10px 14px;margin-bottom:14px}
.tools .sep{width:1px;height:26px;background:#d7d0c3;margin:0 4px}.tools .lbl{font-size:.78rem;color:#68766d;font-weight:600}
.tool{border:2px solid transparent;background:#f4f1e9;border-radius:10px;min-width:38px;height:38px;cursor:pointer;font-size:1.15rem;padding:0 8px;line-height:1}.tool:hover{background:#e9e4d6}.tool.on{border-color:#244b39;background:#e3efe6}
.tool.swatch{width:34px;min-width:34px;border-radius:50%;border:2px solid #fff;box-shadow:0 0 0 1px #cfc8b8}.tool.swatch.on{box-shadow:0 0 0 3px #244b39}
.reader-stage{background:#e6e1d6;border:1px solid #d7d0c3;border-radius:18px;padding:22px;min-height:62vh;display:flex;align-items:center;justify-content:center;box-shadow:0 12px 35px rgba(35,55,44,.08)}
.page-holder{position:relative;display:inline-block;line-height:0;max-width:100%}
.page-holder img{display:block;max-width:100%;max-height:72vh;object-fit:contain;box-shadow:0 8px 28px rgba(0,0,0,.16);background:white;user-select:none;-webkit-user-drag:none}
#layer{position:absolute;inset:0;overflow:hidden;touch-action:auto}
#layer.draw{cursor:crosshair;touch-action:none}#layer.stick{cursor:copy}#layer.erase{cursor:not-allowed}
.hl{position:absolute;mix-blend-mode:multiply;opacity:.6;pointer-events:none;border-radius:2px}
.st{position:absolute;transform:translate(-50%,-50%);font-size:clamp(20px,3.2vw,32px);line-height:1;pointer-events:none;filter:drop-shadow(0 1px 2px rgba(0,0,0,.35))}
#layer.erase .hl,#layer.erase .st{pointer-events:auto;outline:2px dashed #a64040;outline-offset:1px}
.reader-controls{display:flex;align-items:center;justify-content:center;gap:12px;flex-wrap:wrap;margin:18px 0}.reader-controls button{border:0;border-radius:999px;padding:11px 18px;background:#244b39;color:#fff;font-weight:600;cursor:pointer}.reader-controls button:disabled{opacity:.35;cursor:not-allowed}.reader-progress{font-variant-numeric:tabular-nums;color:#526257;min-width:110px;text-align:center}.reader-note{text-align:center;color:#788278;font-size:.82rem;margin-top:12px}
.reader-avis{display:none;max-width:640px;margin:22px auto 0;background:#fffefa;border:1px solid #d7d0c3;border-radius:18px;padding:22px 26px;box-shadow:0 12px 35px rgba(35,55,44,.08)}.reader-avis.show{display:block}.reader-avis h2{font-family:Georgia,serif;margin:0 0 4px;font-size:1.2rem}.reader-avis p{margin:0 0 12px;color:#68766d;font-size:.9rem}.reader-avis textarea{width:100%;box-sizing:border-box;border:1px solid #cfd8cf;border-radius:10px;padding:10px;font:inherit;margin-top:10px;background:#fff;color:#24372d}.reader-avis .ok{color:#245c3e;font-weight:600}.reader-avis .ko{color:#a64040;font-weight:600}.reader-avis button{margin-top:10px;border:0;border-radius:999px;padding:11px 18px;background:#244b39;color:#fff;font-weight:600;cursor:pointer}
[data-theme=dark] .reader-page{background:#14181a;color:#e6e9e4}[data-theme=dark] .reader-stage{background:#1d2326;border-color:#2f3a3a}[data-theme=dark] .tools,[data-theme=dark] .reader-avis{background:#1d2326;border-color:#2f3a3a;color:#e6e9e4}[data-theme=dark] .reader-sub,[data-theme=dark] .reader-note,[data-theme=dark] .reader-progress,[data-theme=dark] .reader-avis p,[data-theme=dark] .tools .lbl{color:#9aa49c}[data-theme=dark] .tool{background:#2a3235;color:#e6e9e4}[data-theme=dark] .tool.on{background:#2f5a47}[data-theme=dark] .reader-back.alt{background:#2a3235;color:#e6e9e4;border-color:#3a4648}[data-theme=dark] .reader-back.danger{background:#3a2522;border-color:#5a3732;color:#f0a79b}[data-theme=dark] .reader-avis textarea{background:#14181a;color:#e6e9e4;border-color:#3a4648}
.sticker-menu{position:relative}.tool.sticker-open{display:inline-flex;align-items:center;gap:6px;font-size:.85rem;font-weight:600}.sticker-open img{width:24px;height:24px;display:block}
.sticker-pop{position:absolute;top:calc(100% + 8px);left:50%;transform:translateX(-50%);z-index:30;width:min(340px,86vw);background:#fffefa;border:1px solid #d7d0c3;border-radius:14px;padding:10px;box-shadow:0 18px 40px rgba(35,55,44,.22)}.sticker-pop[hidden]{display:none}
.sticker-tabs{display:flex;gap:6px;flex-wrap:wrap;margin-bottom:8px}.sticker-tabs button{border:1px solid #d7d0c3;background:#f4f1e9;color:#24372d;border-radius:999px;padding:4px 12px;font-size:.78rem;font-weight:600;cursor:pointer}.sticker-tabs button.on{background:#244b39;border-color:#244b39;color:#fff}
.sticker-grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(56px,1fr));gap:6px;max-height:250px;overflow:auto}.sticker-grid button{border:2px solid transparent;background:transparent;border-radius:10px;padding:4px;cursor:pointer}.sticker-grid button:hover,.sticker-grid button:focus-visible{background:#e9e4d6}.sticker-grid button.on{border-color:#244b39;background:#e3efe6}.sticker-grid img{width:100%;aspect-ratio:1;object-fit:contain;display:block}
.st img{width:clamp(30px,4.8vw,52px);height:auto;display:block}
[data-theme=dark] .sticker-pop{background:#1d2326;border-color:#2f3a3a}[data-theme=dark] .sticker-tabs button{background:#2a3235;color:#e6e9e4;border-color:#3a4648}[data-theme=dark] .sticker-tabs button.on{background:#2f5a47;border-color:#2f5a47}[data-theme=dark] .sticker-grid button:hover,[data-theme=dark] .sticker-grid button:focus-visible{background:#2a3235}[data-theme=dark] .sticker-grid button.on{background:#2f5a47;border-color:#6fbf92}
@media(max-width:600px){.reader-page{padding:12px}.reader-stage{padding:8px;min-height:55vh}}
</style>
</head>
<body class="reader-page">
<div class="reader-wrap" id="reader" data-context="${ctx}" data-preview="${apercu ? 'true' : 'false'}" data-loan="${apercu ? livre.id : emprunt.id}" data-total="${totalPages}" data-current="${currentPage}" data-page-label="${t['reader.page']}" data-of-label="${t['reader.of']}" data-last-page-label="${t['reader.last.page']}" data-back-label="${t['reader.back']}" data-return-confirm="${t['reader.return.confirm']}" data-annotation-note="${t['reader.note']}" data-annotation-cleared="${t['reader.annotation.cleared']}">
<header class="reader-top">
<div><p class="eyebrow">VERDEA · ${apercu ? t['reader.preview'] : t['reader.space']}</p>
<h1><c:out value="${livreCourant.titreAffiche}"/><c:if test="${apercu}"><span class="reader-badge">${totalPages} ${t['reader.first.pages']}</span></c:if></h1>
<p class="reader-sub">${apercu ? t['reader.preview.description'] : t['reader.private.description']}</p></div>
<nav class="reader-nav" aria-label="${t['reader.navigation']}">
<c:choose>
<c:when test="${apercu}">
<a class="reader-back" href="${ctx}/favoris">${t['reader.favorites']}</a>
</c:when>
<c:otherwise>
<form method="post" action="${ctx}/emprunts" onsubmit="return confirm(document.getElementById('reader').dataset.returnConfirm+' '+document.getElementById('reader').dataset.annotationCleared);">
<input type="hidden" name="action" value="retourner"><input type="hidden" name="empruntId" value="${emprunt.id}">
<button class="reader-back danger" type="submit">${t['reader.return']}</button>
</form>
<a class="reader-back" href="${ctx}/emprunts">${t['reader.loans']}</a>
<a class="reader-back alt" href="${ctx}/quiz" target="_blank" rel="noopener">${t['reader.quiz']}</a>
</c:otherwise>
</c:choose>
</nav>
</header>
<main>
<c:if test="${not apercu}">
<div class="tools" id="tools" role="toolbar" aria-label="${t['reader.annotations']}">
<span class="lbl">${t['reader.highlight']}</span>
<button type="button" class="tool swatch" data-mode="hl" data-val="#ffe066" style="background:#ffe066" title="${t['reader.yellow']}" aria-label="${t['reader.yellow']}"></button>
<button type="button" class="tool swatch" data-mode="hl" data-val="#8fe388" style="background:#8fe388" title="${t['reader.green']}" aria-label="${t['reader.green']}"></button>
<button type="button" class="tool swatch" data-mode="hl" data-val="#ff9ec7" style="background:#ff9ec7" title="${t['reader.pink']}" aria-label="${t['reader.pink']}"></button>
<button type="button" class="tool swatch" data-mode="hl" data-val="#8fd3ff" style="background:#8fd3ff" title="${t['reader.blue']}" aria-label="${t['reader.blue']}"></button>
<span class="sep"></span>
<div class="sticker-menu">
<button type="button" class="tool sticker-open" id="stickerOpen" aria-haspopup="true" aria-expanded="false" title="${t['reader.choose.sticker']}"><img id="stickerCur" alt="" src="${ctx}/assets/stickers/verdea/star.svg"><span>${t['reader.stickers']}</span></button>
<div class="sticker-pop" id="stickerPop" hidden>
<div class="sticker-tabs" id="stickerTabs" role="tablist"></div>
<div class="sticker-grid" id="stickerGrid"></div>
</div>
</div>
<span class="sep"></span>
<button type="button" class="tool eraser-tool" data-mode="erase" title="${t['reader.eraser.hint']}"><svg viewBox="0 0 24 24"><path d="m7 16 8-8 5 5-8 8H7l-4-4 11-11a2.8 2.8 0 0 1 4 4"/><path d="m12 21 5-5"/></svg><span>${t['reader.eraser']}</span></button>
</div>
</c:if>
<div class="reader-stage"><div class="page-holder" id="holder"><img id="pageImage" alt="${t['reader.book.page']}" draggable="false"><div id="layer"></div></div></div>
<div class="reader-controls"><button type="button" id="prev">${t['reader.previous']}</button><span class="reader-progress" id="counter" aria-live="polite"></span><button type="button" id="next">${t['reader.next']}</button></div>
<p class="reader-note">${t['reader.note']}<c:if test="${not apercu}"> ${t['reader.annotation.cleared']}</c:if></p>
<c:if test="${not apercu}">
<section class="reader-avis ${not empty param.avis ? 'show' : ''}" id="avisPanel" data-pinned="${not empty param.avis ? '1' : '0'}">
<h2>${t['avis.reader.title']}</h2>
<p>${t['avis.reader.hint']}</p>
<c:if test="${param.avis eq 'ok'}"><p class="ok">${t['avis.thanks']}</p></c:if>
<c:if test="${param.avis eq 'erreur'}"><p class="ko">${t['avis.erreur']}</p></c:if>
<form method="post" action="${ctx}/avis">
<input type="hidden" name="livreId" value="${emprunt.livre.id}"><input type="hidden" name="empruntId" value="${emprunt.id}"><input type="hidden" name="retour" value="lecture">
<div class="star-rating">
<c:forEach begin="1" end="5" var="i"><c:set var="n" value="${6 - i}"/><input type="radio" id="rstar${n}" name="note" value="${n}" ${monAvis.note eq n ? 'checked' : ''} ${n eq 1 ? 'required' : ''}><label for="rstar${n}" title="${n}/5">&#9733;</label></c:forEach>
</div>
<textarea name="commentaire" rows="3" maxlength="2000" placeholder="${t['avis.placeholder']}"><c:out value="${monAvis.commentaire}"/></textarea>
<button type="submit">${empty monAvis ? t['avis.send'] : t['avis.update']}</button>
</form>
</section>
</c:if>
</main>
</div>
<script>
(() => {
 const root=document.getElementById('reader'); const ctx=root.dataset.context; const loan=root.dataset.loan; const preview=root.dataset.preview==='true';
 const total=Number(root.dataset.total); let page=Number(root.dataset.current)||1;
 const img=document.getElementById('pageImage'), counter=document.getElementById('counter'), layer=document.getElementById('layer');
 const prev=document.getElementById('prev'), next=document.getElementById('next'), avisPanel=document.getElementById('avisPanel');
 const form={'Content-Type':'application/x-www-form-urlencoded;charset=UTF-8'};
 let notes=[], mode=null, val=null, drag=null;
 let lastPulse=Date.now();
 function sendTime(seconds){
   if(preview || seconds<1) return;
   const body=new URLSearchParams({empruntId:loan,action:'tick',seconds:String(Math.min(45,seconds))}).toString();
   fetch(ctx+'/lecture/temps',{method:'POST',headers:form,body,credentials:'same-origin',keepalive:true}).catch(()=>{});
 }
 function flushTime(force=false){
   if(!force && document.visibilityState!=='visible'){lastPulse=Date.now();return;}
   const now=Date.now(),seconds=Math.floor((now-lastPulse)/1000);lastPulse=now;
   if(seconds>0) sendTime(seconds);
 }
 if(!preview){
   document.addEventListener('visibilitychange',()=>{if(document.visibilityState==='hidden')flushTime(true);else lastPulse=Date.now();});
   window.setInterval(()=>flushTime(false),30000);
   window.addEventListener('pagehide',()=>{
     flushTime(true);
     const body=new URLSearchParams({empruntId:loan,action:'end'});
     if(navigator.sendBeacon)navigator.sendBeacon(ctx+'/lecture/temps',body);
   });
 }
 function stickerSvg(key){
   if(typeof key==='string'&&/^[a-z0-9_-]+\/[a-z0-9_-]+\.(svg|png|webp|gif)$/.test(key)){return '<img alt="" draggable="false" src="'+ctx+'/assets/stickers/'+key+'">';}
   const paths={
     star:'<path d="m12 2 2.9 6 6.6.9-4.8 4.7 1.1 6.6L12 17.1l-5.8 3.1 1.1-6.6L2.5 8.9 9.1 8z"/>',
     heart:'<path d="M20.8 4.6a5.5 5.5 0 0 0-7.8 0L12 5.7l-1.1-1.1a5.5 5.5 0 0 0-7.8 7.8L12 21l8.8-8.6a5.5 5.5 0 0 0 0-7.8Z"/>',
     like:'<path d="M7 10v10H4V10h3Zm3 10h7.2a2 2 0 0 0 1.9-1.4l1.5-5A2 2 0 0 0 18.7 11H14l.7-3.1A2.4 2.4 0 0 0 12.4 5L8 11v7a2 2 0 0 0 2 2Z"/>',
     idea:'<path d="M9 18h6m-5 3h4m-2-19a7 7 0 0 0-4 12.7c.6.4 1 1 1 1.8h6c0-.8.4-1.4 1-1.8A7 7 0 0 0 12 2Z"/>',
     question:'<circle cx="12" cy="12" r="9"/><path d="M9.6 9a2.5 2.5 0 1 1 4.5 1.5c-1 1.1-2.1 1.3-2.1 3M12 17h.01"/>',
     important:'<path d="M12 3 22 20H2L12 3Z"/><path d="M12 9v5m0 3h.01"/>'
   };
   const legacy={'\u2b50':'star','\u2764\ufe0f':'heart','\ud83d\udc4d':'like','\ud83d\udca1':'idea','\u2753':'question','\u2757':'important'};
   const icon=paths[legacy[key]||key];
   return icon?'<svg viewBox="0 0 24 24" aria-hidden="true">'+icon+'</svg>':'';
 }
 function renderNotes(){
   layer.textContent='';
   notes.filter(n=>n.page===page).forEach(n=>{
     const el=document.createElement('div'); el.dataset.id=n.id;
     if(n.type==='HIGHLIGHT'){ el.className='hl'; el.style.cssText='left:'+n.x+'%;top:'+n.y+'%;width:'+n.w+'%;height:'+n.h+'%;background:'+n.valeur; }
     else { el.className='st'; el.style.left=n.x+'%'; el.style.top=n.y+'%'; el.innerHTML=stickerSvg(n.valeur); }
     layer.appendChild(el);
   });
 }
 function render(){
   img.src=preview ? ctx+'/apercu/page?livreId='+encodeURIComponent(loan)+'&page='+page : ctx+'/lecture/page?empruntId='+encodeURIComponent(loan)+'&page='+page+'&v='+Date.now();
   counter.textContent=root.dataset.pageLabel+' '+page+' '+root.dataset.ofLabel+' '+total; if(avisPanel) avisPanel.classList.toggle('show', page>=total || avisPanel.dataset.pinned==='1'); prev.disabled=page<=1; next.disabled=page>=total;
   if(!preview){
     renderNotes();
     const data=new URLSearchParams({empruntId:loan,page:String(page)});
     fetch(ctx+'/lecture',{method:'POST',headers:form,body:data.toString(),credentials:'same-origin'}).catch(()=>{});
   }
 }
 function go(d){const p=page+d; if(p>=1&&p<=total){page=p;render();}}
 prev.addEventListener('click',()=>go(-1)); next.addEventListener('click',()=>go(1));
 document.addEventListener('keydown',e=>{if(e.key==='ArrowLeft')go(-1);if(e.key==='ArrowRight')go(1);});
 img.addEventListener('contextmenu',e=>e.preventDefault());

 if(!preview){
   const tools=[...document.querySelectorAll('#tools .tool:not(.sticker-open)')];
   const stOpen=document.getElementById('stickerOpen'),stPop=document.getElementById('stickerPop'),stTabs=document.getElementById('stickerTabs'),stGrid=document.getElementById('stickerGrid'),stCur=document.getElementById('stickerCur');
   let packs=[],packIdx=0,stChosen=null;
   const closePop=()=>{stPop.hidden=true;stOpen.setAttribute('aria-expanded','false');};
   function fillGrid(){
     stGrid.textContent=''; const pk=packs[packIdx]; if(!pk) return;
     pk.files.forEach(f=>{const v=pk.pack+'/'+f,b=document.createElement('button'),im=document.createElement('img');
       b.type='button';b.title=f.replace(/\.[a-z]+$/,'').replace(/[-_]/g,' ');b.setAttribute('aria-label',b.title);if(v===stChosen)b.className='on';
       im.alt='';im.src=ctx+'/assets/stickers/'+v;b.appendChild(im);
       b.addEventListener('click',()=>{stChosen=v;mode='st';val=v;tools.forEach(x=>x.classList.remove('on'));stOpen.classList.add('on');stCur.src=im.src;layer.className='stick';closePop();});
       stGrid.appendChild(b);});
   }
   function fillTabs(){
     stTabs.textContent=''; if(packs.length<2) return;
     packs.forEach((pk,i)=>{const b=document.createElement('button');b.type='button';b.textContent=pk.pack.replace(/[-_]/g,' ');b.className=i===packIdx?'on':'';b.addEventListener('click',()=>{packIdx=i;fillTabs();fillGrid();});stTabs.appendChild(b);});
   }
   stOpen.addEventListener('click',e=>{e.stopPropagation();const open=stPop.hidden;stPop.hidden=!open;stOpen.setAttribute('aria-expanded',String(open));});
   document.addEventListener('click',e=>{if(!stPop.hidden&&!stPop.contains(e.target))closePop();});
   document.addEventListener('keydown',e=>{if(e.key==='Escape')closePop();});
   fetch(ctx+'/stickers',{credentials:'same-origin'}).then(r=>r.ok?r.json():[]).then(p=>{packs=p;if(packs.length&&packs[0].files.length)stCur.src=ctx+'/assets/stickers/'+packs[0].pack+'/'+packs[0].files[0];fillTabs();fillGrid();}).catch(()=>{});
   tools.forEach(b=>b.addEventListener('click',()=>{
     const same=b.classList.contains('on');
     tools.forEach(x=>x.classList.remove('on')); stOpen.classList.remove('on');
     if(same){mode=null;val=null;} else {b.classList.add('on');mode=b.dataset.mode;val=b.dataset.val;}
     layer.className=mode==='hl'?'draw':mode==='st'?'stick':mode==='erase'?'erase':'';
   }));
   const pos=e=>{const r=layer.getBoundingClientRect();return{x:Math.max(0,Math.min(100,(e.clientX-r.left)/r.width*100)),y:Math.max(0,Math.min(100,(e.clientY-r.top)/r.height*100))};};
   async function save(n){
     const p=new URLSearchParams({op:'add',empruntId:loan,page:String(n.page),type:n.type,valeur:n.valeur,x:String(n.x),y:String(n.y),w:String(n.w||0),h:String(n.h||0)});
     try{
       const r=await fetch(ctx+'/lecture/annotations',{method:'POST',headers:form,body:p.toString(),credentials:'same-origin'});
       if(!r.ok) return;
       n.id=(await r.json()).id; notes.push(n); renderNotes();
     }catch(_){}
   }
   layer.addEventListener('pointerdown',e=>{
     if(mode==='hl'){
       e.preventDefault(); layer.setPointerCapture(e.pointerId);
       const s=pos(e); const el=document.createElement('div'); el.className='hl'; el.style.background=val; layer.appendChild(el);
       drag={s,el,x:s.x,y:s.y,w:0,h:0};
     } else if(mode==='st'){
       const s=pos(e); save({page,type:'STICKER',valeur:val,x:+s.x.toFixed(2),y:+s.y.toFixed(2),w:0,h:0});
     } else if(mode==='erase'){
       const t=e.target.closest('[data-id]'); if(!t) return;
       const id=Number(t.dataset.id);
       fetch(ctx+'/lecture/annotations',{method:'POST',headers:form,credentials:'same-origin',body:new URLSearchParams({op:'delete',empruntId:loan,id:String(id)}).toString()})
         .then(r=>{if(r.ok){notes=notes.filter(n=>n.id!==id);renderNotes();}}).catch(()=>{});
     }
   });
   layer.addEventListener('pointermove',e=>{
     if(!drag) return; const c=pos(e);
     drag.x=Math.min(drag.s.x,c.x); drag.y=Math.min(drag.s.y,c.y); drag.w=Math.abs(c.x-drag.s.x); drag.h=Math.abs(c.y-drag.s.y);
     drag.el.style.cssText='left:'+drag.x+'%;top:'+drag.y+'%;width:'+drag.w+'%;height:'+drag.h+'%;background:'+val;
   });
   const end=()=>{
     if(!drag) return; const d=drag; drag=null; d.el.remove();
     if(d.w>=1&&d.h>=0.5) save({page,type:'HIGHLIGHT',valeur:val,x:+d.x.toFixed(2),y:+d.y.toFixed(2),w:+d.w.toFixed(2),h:+d.h.toFixed(2)});
   };
   layer.addEventListener('pointerup',end); layer.addEventListener('pointercancel',end);
   fetch(ctx+'/lecture/annotations?empruntId='+encodeURIComponent(loan),{credentials:'same-origin'})
     .then(r=>r.ok?r.json():[]).then(a=>{notes=a;renderNotes();}).catch(()=>{});
 }
 render();
})();
</script>
</body></html>
