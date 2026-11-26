<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="livreCourant" value="${apercu ? livre : emprunt.livre}"/>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="${empty sessionScope.langue ? 'fr' : sessionScope.langue}" dir="${sessionScope.langue eq 'ar' ? 'rtl' : 'ltr'}" data-theme="${sessionScope.theme eq 'dark' ? 'dark' : 'light'}">
<head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title><c:out value="${livreCourant.titre}"/> | Verdea</title>
<link rel="stylesheet" href="${ctx}/assets/app.css">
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
@media(max-width:600px){.reader-page{padding:12px}.reader-stage{padding:8px;min-height:55vh}}
</style>
</head>
<body class="reader-page">
<div class="reader-wrap" id="reader" data-context="${ctx}" data-preview="${apercu ? 'true' : 'false'}" data-loan="${apercu ? livre.id : emprunt.id}" data-total="${totalPages}" data-current="${currentPage}">
<header class="reader-top">
<div><p class="eyebrow">VERDEA · ${apercu ? 'APERÇU GRATUIT' : 'ESPACE DE LECTURE'}</p>
<h1><c:out value="${livreCourant.titre}"/><c:if test="${apercu}"><span class="reader-badge">${totalPages} premières pages</span></c:if></h1>
<p class="reader-sub">${apercu ? 'Aperçu des premières pages' : 'Lecture privée · votre progression et vos annotations sont enregistrées'}</p></div>
<nav class="reader-nav" aria-label="Navigation">
<c:choose>
<c:when test="${apercu}">
<a class="reader-back" href="${ctx}/favoris">Mes favoris</a>
</c:when>
<c:otherwise>
<form method="post" action="${ctx}/emprunts" onsubmit="return confirm('Retourner ce livre ? Vos surlignages et stickers seront supprimés.');">
<input type="hidden" name="action" value="retourner"><input type="hidden" name="empruntId" value="${emprunt.id}">
<button class="reader-back danger" type="submit">Retourner</button>
</form>
<a class="reader-back" href="${ctx}/emprunts">Mon panier</a>
</c:otherwise>
</c:choose>
</nav>
</header>
<main>
<c:if test="${not apercu}">
<div class="tools" id="tools" role="toolbar" aria-label="Annotations">
<span class="lbl">Surligner</span>
<button type="button" class="tool swatch" data-mode="hl" data-val="#ffe066" style="background:#ffe066" title="Surligneur jaune" aria-label="Surligneur jaune"></button>
<button type="button" class="tool swatch" data-mode="hl" data-val="#8fe388" style="background:#8fe388" title="Surligneur vert" aria-label="Surligneur vert"></button>
<button type="button" class="tool swatch" data-mode="hl" data-val="#ff9ec7" style="background:#ff9ec7" title="Surligneur rose" aria-label="Surligneur rose"></button>
<button type="button" class="tool swatch" data-mode="hl" data-val="#8fd3ff" style="background:#8fd3ff" title="Surligneur bleu" aria-label="Surligneur bleu"></button>
<span class="sep"></span><span class="lbl">Stickers</span>
<button type="button" class="tool" data-mode="st" data-val="&#x2B50;" title="Important">&#x2B50;</button>
<button type="button" class="tool" data-mode="st" data-val="&#x2764;&#xFE0F;" title="J'adore">&#x2764;&#xFE0F;</button>
<button type="button" class="tool" data-mode="st" data-val="&#x1F44D;" title="D'accord">&#x1F44D;</button>
<button type="button" class="tool" data-mode="st" data-val="&#x1F4A1;" title="Idée">&#x1F4A1;</button>
<button type="button" class="tool" data-mode="st" data-val="&#x2753;" title="Question">&#x2753;</button>
<button type="button" class="tool" data-mode="st" data-val="&#x2757;" title="À retenir">&#x2757;</button>
<span class="sep"></span>
<button type="button" class="tool" data-mode="erase" title="Gomme : cliquez sur une annotation pour la supprimer">&#x1F9FD; Gomme</button>
</div>
</c:if>
<div class="reader-stage"><div class="page-holder" id="holder"><img id="pageImage" alt="Page du livre" draggable="false"><div id="layer"></div></div></div>
<div class="reader-controls"><button type="button" id="prev">Précédente</button><span class="reader-progress" id="counter" aria-live="polite"></span><button type="button" id="next">Suivante</button></div>
<p class="reader-note">Les pages sont affichées dans Verdea. Le fichier PDF original n'est pas transmis au navigateur.<c:if test="${not apercu}"> Vos annotations sont effacées au retour du livre.</c:if></p>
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

 function renderNotes(){
   layer.textContent='';
   notes.filter(n=>n.page===page).forEach(n=>{
     const el=document.createElement('div'); el.dataset.id=n.id;
     if(n.type==='HIGHLIGHT'){ el.className='hl'; el.style.cssText='left:'+n.x+'%;top:'+n.y+'%;width:'+n.w+'%;height:'+n.h+'%;background:'+n.valeur; }
     else { el.className='st'; el.style.left=n.x+'%'; el.style.top=n.y+'%'; el.textContent=n.valeur; }
     layer.appendChild(el);
   });
 }
 function render(){
   img.src=preview ? ctx+'/apercu/page?livreId='+encodeURIComponent(loan)+'&page='+page : ctx+'/lecture/page?empruntId='+encodeURIComponent(loan)+'&page='+page+'&v='+Date.now();
   counter.textContent='Page '+page+' / '+total; if(avisPanel) avisPanel.classList.toggle('show', page>=total || avisPanel.dataset.pinned==='1'); prev.disabled=page<=1; next.disabled=page>=total;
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
   const tools=[...document.querySelectorAll('#tools .tool')];
   tools.forEach(b=>b.addEventListener('click',()=>{
     const same=b.classList.contains('on');
     tools.forEach(x=>x.classList.remove('on'));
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
