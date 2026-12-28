"""Scrive la pagina iniziale del sito: index.html in inglese, it/index.html in italiano
e una cartella per ogni altra lingua (es, pt, de, fr).

en/index.html rimanda alla principale: era l'indirizzo della pagina inglese.

Uso: python3 home.py   (serve anche node, per i valori iniziali della demo)
I testi italiani sono qui sotto; EN contiene le coppie italiano/inglese. Se cambi una
frase italiana, cambia anche la sua riga in EN: se manca, lo script si ferma e la nomina.
Le altre lingue stanno in lingue.txt, una riga per ogni frase inglese di EN.
La parte che si muove sta in app.js, i colori e i caratteri in fondo a questo file.
"""
import hashlib, html, json, os, pathlib, re, subprocess

NOME = "Stillset"
SITO = "https://albertocolella.github.io/stillset/"
# "before" prima che l'app esca, "tester" per cercare chi la prova, "live" quando e' sul Play Store.
# Per "tester" bisogna prima collegare il modulo dell'email, che ora non invia niente.
FASE = "before"
# la scritta del marchio, uguale anche in build.py
LOGO='Still<span style="color:#58CBFF">set</span>'
G="font-family:'Space Grotesk',Inter,sans-serif"
PAD="padding-left:max(20px,calc((100% - 1160px) / 2));padding-right:max(20px,calc((100% - 1160px) / 2));box-sizing:border-box"
H2=f"margin:0;{G};font-weight:600;font-size:clamp(30px,4vw,46px);line-height:1.08;letter-spacing:-0.02em;text-wrap:balance"
MUTED="color:#B8C5D0"
CTA=f"display:inline-flex;align-items:center;justify-content:center;min-height:56px;padding:0 28px;border-radius:28px;font-weight:600;font-size:17px;text-decoration:none"
def ring(s): return f'''<svg width="{s}" height="{s}" viewBox="0 0 512 512" aria-hidden="true"><defs><linearGradient id="logo{str(s).strip('%')}" gradientUnits="userSpaceOnUse" x1="96" y1="96" x2="416" y2="416"><stop stop-color="#B5FFE0"></stop><stop offset=".5" stop-color="#45DEC6"></stop><stop offset="1" stop-color="#1F8FD0"></stop></linearGradient></defs><path d="M321 77.5 A190 190 0 1 1 134 110" fill="none" stroke="url(#logo{str(s).strip('%')})" stroke-width="62" stroke-linecap="round" pathLength="1000"></path></svg>'''
def btn(label,fn,icon,extra=""): return f'<button type="button" aria-label="{label}" onClick="{{{{ {fn} }}}}" style="width:56px;height:56px;flex:none;border-radius:50%;border:1px solid #172F41;background:#08141F;color:#F4F4F5;display:flex;align-items:center;justify-content:center;cursor:pointer;padding:0;{extra}">{icon}</button>'
prev='<svg width="20" height="20" viewBox="0 0 20 20" fill="currentColor" aria-hidden="true"><rect x="3" y="4" width="2.4" height="12" rx="1"></rect><path d="M17 4.6v10.8L7.5 10z"></path></svg>'
nxt='<svg width="20" height="20" viewBox="0 0 20 20" fill="currentColor" aria-hidden="true"><rect x="14.6" y="4" width="2.4" height="12" rx="1"></rect><path d="M3 4.6v10.8L12.5 10z"></path></svg>'
minus='<svg width="18" height="18" viewBox="0 0 18 18" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path d="M4 9h10"></path></svg>'
plus='<svg width="18" height="18" viewBox="0 0 18 18" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path d="M4 9h10M9 4v10"></path></svg>'
W="linear-gradient(90deg,#B5FFE0,#58CBFF)"
# le dodici tacche del cerchio mentre lo si gira, come nell'app
TACCHE=''.join(f'<path d="M150 30v{9 if i%3==0 else 5}" transform="rotate({i*30} 150 150)"></path>' for i in range(12))
# Le tre pose di ogni disegno, dall'inizio alla fine del movimento.
def anim():
    one=lambda e:''.join(f'<img class="fr posa{i}" src="/_blob/{e}{i}" alt="" style="position:absolute;inset:0;width:100%;height:100%;object-fit:contain">' for i in (1,2,3))
    return f'<sc-if value="{{{{ isCorsa }}}}" hint-placeholder-val="{{{{ true }}}}">{one("corsa")}</sc-if><sc-if value="{{{{ isSquat }}}}" hint-placeholder-val="{{{{ false }}}}">{one("squat")}</sc-if>'
card=f'''<button type="button" class="apri" aria-label="{{{{ openLabel }}}}" onClick="{{{{ openDetail }}}}"><span class="figura"><span class="disegno">{anim()}</span><svg width="14" height="14" viewBox="0 0 14 14" fill="none" stroke="#F4F4F5" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true" style="position:absolute;right:5px;bottom:5px"><path d="M8.5 1.5h4v4M12.5 1.5l-4 4M5.5 12.5h-4v-4M1.5 12.5l4-4"></path></svg></span><span class="nota">{{{{ note }}}}</span></button>'''
detail=f'''<div class="dettaglio" role="dialog" aria-label="{{{{ exName }}}}" onKeyDown="{{{{ detailKey }}}}" style="position:absolute;inset:0;z-index:4;box-sizing:border-box;background:#050E17;padding:calc(18px + var(--su)) max(24px,calc(50% - 230px)) 24px;overflow-y:auto;overscroll-behavior:contain;clip-path:{{{{ clip }}}};visibility:{{{{ detailVis }}}};transition:clip-path .34s cubic-bezier(.2,.8,.2,1),visibility 0s linear {{{{ visDelay }}}}">
<div style="display:flex;align-items:center;margin-left:-10px"><button type="button" class="chiudi" aria-label="Chiudi" onClick="{{{{ closeDetail }}}}" style="width:44px;height:44px;flex:none;border:0;border-radius:50%;background:none;color:#F4F4F5;display:flex;align-items:center;justify-content:center;cursor:pointer;padding:0"><svg width="22" height="22" viewBox="0 0 22 22" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path d="M5 5l12 12M17 5L5 17"></path></svg></button><div style="flex:1;text-align:center;padding-right:34px;font-size:14px;font-weight:500;{MUTED}">{{{{ exHead }}}}</div></div>
<div style="position:relative;width:100%;aspect-ratio:1 / 1;box-sizing:border-box;margin-top:8px;border:1px solid #172F41;border-radius:24px;background:#08141F;overflow:hidden"><div style="position:absolute;inset:6%">{anim()}</div></div>
<div style="{G};font-weight:600;font-size:28px;line-height:1.15;margin-top:18px">{{{{ exName }}}}</div>
<div style="{MUTED};font-size:16px;margin-top:4px">{{{{ muscles }}}}</div>
<div style="font-weight:600;font-size:14px;margin-top:20px">Le tue note</div>
<p style="margin:4px 0 0;font-size:16px;line-height:1.5;color:#D3DBE2">{{{{ note }}}}</p>
</div>'''
def stat(v,t): return f'<div style="flex:1"><div style="{G};font-weight:600;font-size:30px;line-height:1.1;font-variant-numeric:tabular-nums">{v}</div><div style="{MUTED};font-size:14px;margin-top:2px">{t}</div></div>'
coppa='<svg width="24" height="24" viewBox="0 0 24 24" fill="#58CBFF" aria-hidden="true" style="flex:none"><path d="M19 5h-2V3H7v2H5a2 2 0 0 0-2 2v1a5 5 0 0 0 4.4 4.9A5 5 0 0 0 11 15.9V19H7v2h10v-2h-4v-3.1a5 5 0 0 0 3.6-3A5 5 0 0 0 21 8V7a2 2 0 0 0-2-2zM5 8V7h2v3.8A3 3 0 0 1 5 8zm14 0a3 3 0 0 1-2 2.8V7h2z"></path></svg>'
fine=f'''<sc-if value="{{{{ end }}}}" hint-placeholder-val="{{{{ false }}}}"><div class="fine" style="position:absolute;inset:0;z-index:1;box-sizing:border-box;background:#050E17;padding:76px max(24px,calc(50% - 230px)) 24px;display:flex;flex-direction:column;overflow-y:auto">
<div style="{G};font-weight:600;font-size:44px;line-height:1.05;letter-spacing:-0.02em" role="status">Fatto!</div>
<div style="{MUTED};font-size:16px;margin-top:6px">Gambe</div>
<div style="display:flex;gap:12px;margin-top:30px">{stat("{{ total }}","tempo")}{stat("2/2","esercizi")}{stat("3","serie")}</div>
<div style="display:flex;gap:12px;margin-top:28px;padding:12px 14px;border:1px solid rgb(69 222 198 / .5);border-radius:16px;background:#08141F">{coppa}<div><div style="font-weight:600;font-size:16px;line-height:1.4">{{{{ recordTitle }}}}</div><div style="{MUTED};font-size:15px;line-height:1.5;white-space:pre-line">{{{{ recordText }}}}</div></div></div>
<div style="flex:1 0 22px"></div>
<div style="{G};font-weight:600;font-size:24px;line-height:1.2">Un altro giro?</div>
<p style="{MUTED};margin:4px 0 16px;font-size:15px;line-height:1.5">Ricominci la routine da capo.</p>
<button type="button" class="giro" onClick="{{{{ again }}}}" style="height:56px;flex:none;border:0;border-radius:28px;background:linear-gradient(180deg,#3DBBFA,#1C9CE6);color:#02070C;font:600 17px Inter,sans-serif;cursor:pointer">Fai un altro giro</button>
<button type="button" class="termina" onClick="{{{{ finish }}}}" style="height:52px;flex:none;margin-top:10px;border:1px solid #21405A;border-radius:26px;background:none;color:#F4F4F5;font:600 16px Inter,sans-serif;cursor:pointer">Termina allenamento</button>
</div></sc-if><canvas class="coriandoli" aria-hidden="true" style="position:absolute;inset:0;z-index:3;width:100%;height:100%;pointer-events:none"></canvas>'''
espandi='<svg width="16" height="16" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M10 2h4v4M6 14H2v-4M14 10v4h-4M2 6V2h4"></path></svg>'
ics='<svg width="22" height="22" viewBox="0 0 22 22" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><path d="M5 5l12 12M17 5L5 17"></path></svg>'
cassa='<svg width="20" height="20" viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 7.5h2.8L10 4v12l-4.2-3.5H3z" fill="currentColor"></path>'
suono=f'''<button type="button" class="esci suono" aria-label="{{{{ soundLabel }}}}" onClick="{{{{ toggleSound }}}}"><sc-if value="{{{{ sound }}}}" hint-placeholder-val="{{{{ false }}}}">{cassa}<path d="M13 7.4a3.8 3.8 0 0 1 0 5.2M15.3 5a7 7 0 0 1 0 10"></path></svg></sc-if><sc-if value="{{{{ quiet }}}}" hint-placeholder-val="{{{{ true }}}}">{cassa}<path d="M13.2 8l4 4M17.2 8l-4 4"></path></svg></sc-if></button>'''
barra=lambda n: f'<div style="flex:1;height:5px;border-radius:3px;background:#102433;overflow:hidden"><div style="height:5px;border-radius:3px;background:{W};width:{{{{ bar{n} }}}}"></div></div>'
rip="width:44px;height:44px;border:0;background:#102433;"
def segno(k,ph,body): return f'<sc-if value="{{{{ {k} }}}}" hint-placeholder-val="{{{{ {ph} }}}}"><svg width="36" height="36" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true">{body}</svg></sc-if>'
principale='<sc-if value="{{ fresh }}" hint-placeholder-val="{{ true }}">{{ action }}</sc-if>'+segno("isDone","false",'<path d="M5 12.6l4.6 4.6L19.4 7.4" fill="none" stroke="currentColor" stroke-width="2.2"></path>')+segno("isPause","false",'<rect x="6.5" y="5" width="4" height="14" rx="1.2"></rect><rect x="13.5" y="5" width="4" height="14" rx="1.2"></rect>')+segno("isResume","false",'<path d="M8 5.6v12.8a.8.8 0 0 0 1.2.7l10.2-6.4a.8.8 0 0 0 0-1.4L9.2 4.9A.8.8 0 0 0 8 5.6z"></path>')
# "palco" riempie la sezione e, a tutto schermo, copre la pagina.
player=f'''<div class="palco {{{{ stage }}}}"><div role="group" aria-label="Prova della schermata di allenamento" class="telefono"><span class="camera" aria-hidden="true"></span>
<div class="cima"><sc-if value="{{{{ full }}}}" hint-placeholder-val="{{{{ false }}}}"><button type="button" class="tasto" onClick="{{{{ stop }}}}"><span aria-hidden="true" style="width:11px;height:11px;border-radius:2px;background:currentColor"></span>Stop</button></sc-if><div style="flex:1;display:flex;gap:6px;visibility:{{{{ baseVis }}}}">{barra(1)}{barra(2)}</div>{suono}<sc-if value="{{{{ full }}}}" hint-placeholder-val="{{{{ false }}}}"><button type="button" class="esci" aria-label="Chiudi" onClick="{{{{ closeFull }}}}">{ics}</button></sc-if><sc-if value="{{{{ inline }}}}" hint-placeholder-val="{{{{ true }}}}"><button type="button" class="tasto allarga" onClick="{{{{ openFull }}}}">{espandi}A tutto schermo</button></sc-if></div>
<div class="gioco" style="visibility:{{{{ baseVis }}}}">
<div class="lato es"><div class="titolo" aria-live="polite">{{{{ title }}}}</div>
<div style="{MUTED};font-size:16px;margin-top:4px">{{{{ sub }}}}</div>
{card}</div>
<div class="lato tempo"><div class="anello"><div class="cerchio">
<svg viewBox="0 0 300 300" aria-hidden="true" style="position:absolute;inset:0;width:100%;height:100%;overflow:visible"><defs><linearGradient id="gw" gradientUnits="userSpaceOnUse" x1="40" y1="40" x2="260" y2="260"><stop stop-color="#B5FFE0"></stop><stop offset=".5" stop-color="#45DEC6"></stop><stop offset="1" stop-color="#1F8FD0"></stop></linearGradient><linearGradient id="gr" gradientUnits="userSpaceOnUse" x1="40" y1="40" x2="260" y2="260"><stop stop-color="#DCCBFF"></stop><stop offset=".5" stop-color="#B69FFF"></stop><stop offset="1" stop-color="#7B5CFF"></stop></linearGradient><filter id="sfuma" x="-25%" y="-25%" width="150%" height="150%"><feGaussianBlur stdDeviation="10"></feGaussianBlur></filter></defs><circle class="alone-pausa {{{{ rest }}}}" cx="150" cy="150" r="138" fill="none" stroke="#B69FFF" stroke-width="23" filter="url(#sfuma)"></circle> <circle cx="150" cy="150" r="138" fill="#06111B" stroke="#102433" stroke-width="13"></circle><circle cx="150" cy="150" r="138" fill="none" stroke="{{{{ stroke }}}}" stroke-width="13" opacity="{{{{ whole }}}}"></circle><path d="{{{{ arc }}}}" fill="none" stroke="{{{{ stroke }}}}" stroke-width="13" stroke-linecap="round" opacity="{{{{ arcOn }}}}"></path><g opacity="{{{{ dial }}}}" stroke="#8496A4" stroke-width="2" stroke-linecap="round">{TACCHE}</g><circle cx="150" cy="12" r="{{{{ knob }}}}" fill="#FFFFFF" transform="rotate({{{{ turned }}}} 150 150)"></circle></svg>
<div style="position:absolute;inset:0;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:2px">
<div style="font-weight:600;font-size:max(16px,calc(var(--d) * .08));color:{{{{ phaseInk }}}}">{{{{ phase }}}}</div>
<div style="display:flex;align-items:center;justify-content:center;gap:10px"><sc-if value="{{{{ reps }}}}" hint-placeholder-val="{{{{ false }}}}">{btn("Una ripetizione in meno","less",minus,rip).replace("<button ",'<button class="meno" ')}</sc-if><div class="numero">{{{{ big }}}}</div><sc-if value="{{{{ reps }}}}" hint-placeholder-val="{{{{ false }}}}">{btn("Una ripetizione in più","more",plus,rip).replace("<button ",'<button class="piu" ')}</sc-if></div>
<div style="{MUTED};font-size:max(13px,calc(var(--d) * .065))">{{{{ under }}}}</div>
</div><sc-if value="{{{{ timed }}}}" hint-placeholder-val="{{{{ true }}}}"><svg class="gira" viewBox="0 0 300 300" role="slider" tabindex="0" aria-label="Tempo che manca" aria-valuemin="5" aria-valuemax="{{{{ most }}}}" aria-valuenow="{{{{ now }}}}" aria-valuetext="{{{{ big }}}}" onPointerDown="{{{{ grab }}}}" onKeyDown="{{{{ turnKey }}}}"><circle cx="150" cy="150" r="138" fill="none" stroke="transparent" stroke-width="56"></circle></svg></sc-if></div></div>
<div style="display:flex;justify-content:center"><div style="display:flex;align-items:center;gap:6px;padding:4px;border-radius:26px;background:#08141F;border:1px solid #172F41">{btn("{{ lessLabel }}","pillLess",minus,"width:42px;height:42px;border:0;background:#102433;")}<div style="min-width:78px;text-align:center;{G};font-weight:600;font-size:20px;font-variant-numeric:tabular-nums">{{{{ pill }}}}</div>{btn("{{ moreLabel }}","pillMore",plus,"width:42px;height:42px;border:0;background:#102433;")}</div></div>
<div class="poi" style="color:{{{{ thenInk }}}};font-size:15px;text-align:center;min-height:24px;margin-top:8px">{{{{ then }}}}</div>
<div class="comandi">{btn("Indietro","back",prev)}<button type="button" class="principale {{{{ look }}}}" aria-label="{{{{ action }}}}" onClick="{{{{ main }}}}">{principale}</button>{btn("Avanti","skip",nxt)}</div></div>
</div>
{fine}
{detail}
</div></div>'''
freccia='<svg width="12" height="12" viewBox="0 0 12 12" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M2.5 4.5L6 8l3.5-3.5"></path></svg>'
# %%NOME%%, %%SIGLA%% e %%LINK%% li riempie pagina(), che sa in che lingua e'
def menu_lingue(t): return f'<details class="lingue"><summary aria-label="Lingua: %%NOME%%">{t}{freccia}</summary><div class="elenco">%%LINK%%</div></details>'
def sif(k,body,ph): return f'<sc-if value="{{{{ {k} }}}}" hint-placeholder-val="{{{{ {ph} }}}}">{body}</sc-if>'
GH="https://github.com/albertocolella/stillset"
# un link semplice: niente script o immagini di Buy Me a Coffee, il sito non carica nulla da altri
CAFFE="https://buymeacoffee.com/albertocolella"
def big(t,h="#prova"): return f'<a href="{h}" style="{CTA};background:linear-gradient(180deg,#3DBBFA,#1C9CE6);color:#02070C">{t}</a>'
def form(i,label,action,dark=False):
    inp="background:#08141F;color:#F4F4F5;border:1px solid #5C707F" if not dark else "background:#FFFFFF;color:#02070C;border:1px solid #02070C"
    b="background:linear-gradient(180deg,#3DBBFA,#1C9CE6);color:#02070C" if not dark else "background:#02070C;color:#F4F4F5"
    note="#B8C5D0" if not dark else "#02070C"
    return f'''<sc-if value="{{{{ open }}}}" hint-placeholder-val="{{{{ true }}}}"><form onSubmit="{{{{ send }}}}" style="margin:0;max-width:500px"><label for="{i}" style="display:block;font-weight:600;font-size:16px;margin-bottom:8px">{label}</label><div style="display:flex;flex-wrap:wrap;gap:10px"><input id="{i}" type="email" required autocomplete="email" placeholder="nome@esempio.it" style="flex:1000 1 230px;min-width:0;height:56px;box-sizing:border-box;border-radius:28px;padding:0 22px;font:400 17px Inter,sans-serif;{inp}"><button type="submit" style="flex:1 0 auto;height:56px;border:0;border-radius:28px;padding:0 28px;font:600 17px Inter,sans-serif;cursor:pointer;{b}">{action}</button></div><p style="margin:12px 0 0;font-size:15px;color:{note}">Uso la tua email solo per questo, poi la cancello.</p></form></sc-if><sc-if value="{{{{ sent }}}}" hint-placeholder-val="{{{{ false }}}}"><p role="status" style="margin:0;font-weight:600;font-size:20px">Fatto. Ti scrivo appena è pronta.</p></sc-if>'''
def cta(): return sif("before",f'<p style="margin:0;font-weight:600;font-size:20px">Presto sul Play Store</p>',"true")+sif("tester",big("Prova l\'anteprima"),"false")+sif("live",big("Scarica da Google Play"),"false")
# strip
segs=[(45,"w"),(30,"r"),(45,"w"),(30,"r"),(40,"s"),(30,"r"),(40,"s"),(30,"r"),(40,"s")]
bars=''.join(f'<div style="flex:{d} 1 0;min-width:0;height:clamp(64px,9vw,112px);border-radius:8px;background:{dict(w="linear-gradient(135deg,#8DF2D8,#45DEC6 50%,#2FA9CF)",r="linear-gradient(135deg,#DCCBFF,#B69FFF 50%,#8F74FF)",s="#F4F4F5")[k]}"></div>' for d,k in segs)
tot=sum(d for d,_ in segs); acc=0; marks=[(0,"Inizia","left")]
for i,(d,k) in enumerate(segs):
    acc+=d
    if k=="s": marks.append((acc/tot*100,"Fatto","right" if i==8 else "c"))
def mark(p,t,a):
    tr={"left":"0","right":"-100%","c":"-50%"}[a]; al={"left":"flex-start","right":"flex-end","c":"center"}[a]
    return f'<div style="position:absolute;left:{p:.2f}%;top:0;transform:translateX({tr});display:flex;flex-direction:column;align-items:{al};gap:6px"><span style="font-weight:600;font-size:15px">{t}</span><span aria-hidden="true" style="width:2px;height:16px;background:#F4F4F5"></span></div>'
strip=f'<div style="position:relative;height:50px">{"".join(mark(*m) for m in marks)}</div><div style="display:flex;gap:3px">{bars}</div>'
key=''.join(f'<div style="flex:1 1 260px;display:flex;gap:14px;align-items:flex-start"><span aria-hidden="true" style="flex:none;width:18px;height:18px;border-radius:5px;margin-top:4px;background:{c}"></span><p style="margin:0;font-size:17px;line-height:1.55;{MUTED}"><strong style="color:#F4F4F5;font-weight:600">{a}</strong> {b}</p></div>' for c,a,b in [
 ("#58CBFF","Esercizi a tempo.","Il conto alla rovescia parte, finisce e passa al recupero <strong>da solo</strong>. Tu resta in posizione."),
 ("#B69FFF","Recuperi.","Riprendi fiato. Ti richiamano <strong>suono e vibrazione</strong> e, se hai messo via l\'app, una <strong>notifica</strong>."),
 ("#F4F4F5","Esercizi a ripetizioni.","Qui il ritmo lo dai tu. Correggi <strong>ripetizioni e peso</strong>, poi tocca la spunta.")])
def shot(src,alt,title,text): return f'<div style="flex:1 1 270px;max-width:380px;display:flex;flex-direction:column;gap:22px"><div class="schermata" style="overflow:hidden;border-radius:28px 28px 0 0;border:1px solid #172F41;border-bottom:0;box-sizing:border-box"><img src="/_blob/{src}" alt="{alt}" style="display:block;width:100%;height:auto"></div><div><h3 style="margin:0 0 6px;{G};font-weight:600;font-size:23px;line-height:1.2">{title}</h3><p style="margin:0;font-size:17px;line-height:1.55;{MUTED}">{text}</p></div></div>'
shots=shot("976f0cf35714272cba3fd4d0bcacd6c8","La settimana nell'app, con una routine per ogni giorno","La tua settimana","Scegli <strong>la tua routine per ogni giorno</strong>, per tutte le settimane o solo per questa.")+shot("a28957860336ac11356616f26713328e","La modifica di una routine, con tre esercizi","Le tue routine","Componi la tua scheda con <strong>900+ esercizi</strong>, nella tua lingua. Ne manca uno? Lo crei tu.")+shot("62370327f82beb2ac1bd3565afd7f3fe","Lo storico, con le ultime 16 settimane","I tuoi progressi","Il lunedì trovi il <strong>riepilogo</strong> della settimana passata, con <strong>i tuoi miglioramenti</strong>.")
def li(t): return f'<li style="padding:13px 0;border-top:1px solid #172F41;font-size:17px;line-height:1.45">{t}</li>'
UL="list-style:none;margin:22px 0 0;padding:0"
faq=''.join(f'<div style="flex:1 1 420px;max-width:560px"><h3 style="margin:0 0 6px;font-weight:600;font-size:19px;line-height:1.35">{q}</h3><p style="margin:0;font-size:17px;line-height:1.6;{MUTED}">{a}</p></div>' for q,a in [
 ("Mi dà un programma di allenamento?","No, <strong>la routine la decidi tu</strong>. L\'app ti guida mentre la segui."),
 ("Posso usarla a casa?","Sì. Trovi anche esercizi <strong>a corpo libero</strong>, con elastici, manubri e kettlebell."),
 ("C\'è per iPhone?","Per ora no, <strong>solo per Android</strong>."),
 ("Serve internet?","No. Ti alleni anche <strong>in modalità aereo</strong>."),
 ("Uso già un\'altra app. Perdo tutto?","No. <strong>Importi i tuoi dati</strong> da GymMane, Strong, Hevy, FitNotes o da un file CSV."),
 ("E se cambio telefono?","Esporti un file e lo ripristini sul telefono nuovo.")])
A="color:#F4F4F5;text-decoration:none;font-size:16px;display:inline-flex;align-items:center;min-height:44px"
def row(n,d): return f'<tr role="row" style="display:flex;flex-wrap:wrap;gap:0 40px;padding:13px 0;border-top:1px solid #172F41"><th role="rowheader" scope="row" style="flex:1 1 300px;padding:0;text-align:left;font-weight:600;font-size:17px;line-height:1.45">{n}</th><td role="cell" style="flex:1.6 1 300px;padding:0;font-size:17px;line-height:1.45;{MUTED}">{d}</td></tr>'
def group(t,rows): return f'<tbody role="rowgroup" style="display:block;margin-top:44px"><tr role="row" style="display:block;padding-bottom:12px"><th role="columnheader" scope="rowgroup" style="padding:0;text-align:left;{G};font-weight:600;font-size:24px;line-height:1.2">{t}</th></tr>{"".join(row(*r) for r in rows)}</tbody>'
table='<table role="table" aria-describedby="legenda" style="display:block;width:100%;border-collapse:collapse">'+group("Mentre ti alleni",[
 ("Serie a tempo e recuperi","Partono e finiscono da soli, tu pensa a tenere duro"),
 ("Serie a ripetizioni","Correggi ripetizioni e peso, poi tocca la spunta"),
 ("Superserie e giri","Alterni due esercizi o ripeti tutta la routine"),
 ("Tipi di serie","Riscaldamento, a cedimento e drop set"),
 ("Avvisi","Suono, vibrazione e notifica se hai messo via l\'app"),
 ("Ultima volta e record","Sai sempre qual è il numero da battere"),
 ("Blocco dello schermo","Niente tocchi per sbaglio: resta attivo solo il pulsante principale"),
 ("Calorie stimate","Calcolate sul tuo peso e sul tempo attivo")])+group("Quando prepari le routine",[
 ("Settimana","Una routine per ogni giorno, per sempre o solo per questa settimana"),
 ("900+ esercizi","Con il nome in sei lingue"),
 ("Esercizi tuoi","Li crei con nome, muscolo e attrezzo"),
 ("Riscaldamento","Scegli la tua routine di riscaldamento e vale per tutti i giorni")])+group("Per vedere i progressi",[
 ("Storico","Tutti i tuoi allenamenti, con il calendario delle ultime settimane"),
 ("Riepilogo della settimana","Ogni lunedì, con i tuoi miglioramenti")])+group("Per i tuoi dati",[
 ("Importazione","Porti con te i dati da GymMane, Strong, Hevy, FitNotes o CSV"),
 ("Esportazione e ripristino","In un file, quando vuoi"),
 ("Health Connect","I tuoi allenamenti arrivano anche alle altre app di salute <strong>solo se lo vuoi</strong>")])+'</table>'
ending=f'''<section id="prova" class="tappa banda" style="{PAD};background:{{{{ endBg }}}};color:{{{{ endFg }}}}">{sif("tester",f'<h2 style="{H2};font-size:clamp(38px,5.6vw,68px);line-height:1">Cerco 12 persone per provarla</h2><p style="margin:22px 0 30px;font-size:19px;max-width:600px">Prima di arrivare sul Play Store, {{{{ nome }}}} ha bisogno di qualcuno che ci si alleni per due settimane. Serve un telefono Android. Lascia la tua email e ti mando il link.</p>'+form("email-tester","La tua email","Voglio provarla",True),"false")}{sif("live",f'<h2 style="{H2}">Il prossimo allenamento, con {{{{ nome }}}}</h2><p style="margin:16px 0 28px;font-size:18px;{MUTED}">Per Android, gratis.</p>'+big("Scarica da Google Play"),"false")}</section>'''
body=f'''<div style="background:#02070C;color:#F4F4F5;font-family:Inter,system-ui,sans-serif;font-size:17px;line-height:1.55;overflow-x:clip">
<section id="copertina" class="copertina" style="position:relative;height:100vh;height:100svh;min-height:520px;box-sizing:border-box;padding:24px 20px 76px;display:flex;flex-direction:column;align-items:center;justify-content:center;text-align:center;overflow:hidden">
<div class="alone" aria-hidden="true" style="position:absolute;left:50%;top:38%;width:min(130vw,820px);aspect-ratio:1 / 1;transform:translate(-50%,-50%);background:radial-gradient(closest-side,rgb(69 222 198 / .13),rgb(31 143 208 / .05) 55%,transparent)"></div>
<div class="ombra-cerchio" aria-hidden="true" style="width:clamp(170px,46vw,270px);line-height:0">{ring("100%")}</div>
<div class="ombra-nome" aria-hidden="true" style="{G};font-weight:600;font-size:clamp(68px,19vw,150px);line-height:1;letter-spacing:-0.03em;margin-top:clamp(14px,3vw,26px)">{LOGO}</div>
<div class="frase" style="position:absolute;z-index:11;top:10px;right:max(20px,calc((100% - 1160px) / 2))">{menu_lingue("%%NOME%%")}</div>
<p class="frase" style="position:relative;margin:clamp(16px,3vw,26px) 0 0;font-size:clamp(18px,2.4vw,23px);line-height:1.45;max-width:31em;color:#D3DBE2;text-wrap:balance">L\'app <strong>open source</strong> per Android che ti guida mentre ti alleni: <strong>scheda, timer e recuperi</strong>, in palestra o a casa.</p>
<a href="#inizio" onClick="{{{{ goDown }}}}" class="frase" style="position:absolute;left:50%;bottom:18px;transform:translateX(-50%);display:inline-flex;align-items:center;gap:8px;min-height:44px;padding:0 14px;color:#F4F4F5;text-decoration:none;font-size:16px">Scorri <svg width="16" height="16" viewBox="0 0 16 16" fill="none" stroke="#58CBFF" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M8 2v12M3 9l5 5 5-5"></path></svg></a>
</section>
<header class="menu" style="{PAD};position:sticky;top:0;z-index:10;background:#02070C;padding-top:10px;padding-bottom:10px;display:flex;align-items:center;justify-content:space-between;gap:16px"><a href="#copertina" style="{G};font-weight:600;font-size:23px;line-height:1;letter-spacing:-0.03em;color:#F4F4F5;text-decoration:none;display:inline-flex;align-items:center;gap:10px;min-height:44px"><span class="marchio-cerchio" style="display:block;line-height:0;transform-origin:0 0">{ring(28)}</span><span class="marchio-nome" style="display:block;transform-origin:0 0">{LOGO}</span></a><nav aria-label="Principale" style="display:flex;column-gap:clamp(14px,2vw,26px)"><a href="#demo" style="{A}">Demo</a><a href="#come" class="solo-largo" style="{A}">Come funziona</a><a href="#funzioni" style="{A}">Funzioni</a><a href="#domande" class="solo-largo" style="{A}">Domande</a>{menu_lingue("%%SIGLA%%")}</nav></header>
<main>
<section id="inizio" class="tappa" style="{PAD}"><h1 style="margin:0;{G};font-weight:600;font-size:clamp(46px,min(8.4vw,15svh),124px);line-height:.98;letter-spacing:-0.035em;text-wrap:balance;max-width:9.5em">Tu ti alleni. Il timer va avanti da solo.</h1><p style="margin:clamp(20px,3.4svh,34px) 0;font-size:clamp(19px,1.7vw,23px);line-height:1.5;max-width:30em;{MUTED}">Con {{{{ nome }}}} segui <strong>la tua routine</strong>, in palestra o a casa. Vedi un esercizio, una serie e un pulsante alla volta. Tu pensa solo ad allenarti.</p><div style="display:flex;flex-wrap:wrap;align-items:center;gap:14px 26px"><button type="button" onClick="{{{{ startFull }}}}" style="{CTA};border:0;background:linear-gradient(180deg,#3DBBFA,#1C9CE6);color:#02070C;font-family:inherit;cursor:pointer">Prova la demo</button>{cta()}</div><p style="margin:18px 0 0;font-size:16px;{MUTED}"><strong>Niente abbonamento, niente account, niente pubblicità.</strong> Gratis e open source.</p></section>
<section id="demo" class="tappa" aria-label="Demo">{player}</section>
<section id="come" class="tappa" style="{PAD};background:#08141F"><h2 style="{H2}">Ti bastano quattro tocchi per tutto l\'allenamento</h2><p style="margin:16px 0 clamp(18px,3.4svh,36px);font-size:18px;max-width:620px;{MUTED}">Due serie di plank e tre di squat durano circa cinque minuti e mezzo. Ecco le uniche volte in cui tocchi lo schermo.</p>{strip}<div style="display:flex;margin-top:12px;font-size:16px;{MUTED}"><span style="flex:150 1 0">Plank, 2 × 45 s</span><span style="flex:180 1 0">Goblet squat, 3 × 10</span></div><div style="display:flex;flex-wrap:wrap;gap:clamp(12px,2svh,24px) 44px;margin-top:clamp(20px,3.6svh,44px)">{key}</div></section>
<section id="settimana" class="tappa" style="{PAD}"><h2 style="{H2};margin-bottom:clamp(24px,4.5svh,44px)">Prepari la tua settimana una volta sola</h2><div style="display:flex;flex-wrap:wrap;gap:48px 36px;justify-content:center">{shots}</div></section>
<section id="dati" class="tappa banda" style="{PAD};background:{{{{ bandBg }}}};color:{{{{ bandFg }}}};flex-flow:row wrap;align-items:center;align-content:center;gap:24px 72px"><div style="flex:1 1 400px"><h2 style="{H2};font-size:clamp(44px,6.4vw,92px);line-height:1;letter-spacing:-0.03em">I tuoi dati restano sul telefono</h2></div><div style="flex:1 1 400px"><p style="margin:0;font-size:20px;line-height:1.5;max-width:500px">Non devi creare un account e <strong>nessuno raccoglie i tuoi allenamenti</strong>. <strong>Li esporti in un file quando vuoi, gratis</strong>.</p><a href="#privacy" style="color:{{{{ bandFg }}}};font-weight:600;font-size:18px;display:inline-flex;align-items:center;min-height:44px;margin-top:10px;text-decoration:underline;text-underline-offset:4px">Leggi l\'informativa privacy</a></div></section>
<section id="funzioni" class="tappa" style="{PAD}"><h2 style="{H2}">Tutta l\'app è gratis</h2><p id="legenda" style="margin:16px 0 0;font-size:18px;max-width:640px;{MUTED}">Niente abbonamento, niente acquisti, niente pubblicità.</p>{table}<div style="display:flex;flex-wrap:wrap;align-items:center;justify-content:space-between;gap:20px 40px;margin-top:56px;padding:24px;border:1px solid #172F41;border-radius:24px;background:#08141F"><div style="flex:1 1 300px"><h3 style="margin:0 0 6px;{G};font-weight:600;font-size:23px;line-height:1.2">{{{{ nome }}}} ti è utile?</h3><p style="margin:0;font-size:17px;line-height:1.55;{MUTED}">La sviluppo nel tempo libero, senza pubblicità né abbonamenti. Un caffè non sblocca niente, l\'app è già completa, ma mi farebbe davvero piacere.</p></div>{big("Offrimi un caffè",CAFFE)}</div></section>
<section id="domande" class="tappa" style="{PAD};background:#08141F"><h2 style="{H2};margin-bottom:36px">Domande</h2><div style="display:flex;flex-wrap:wrap;gap:34px 40px">{faq}</div></section>
{sif("ending",ending,"false")}
</main>
<footer id="privacy" style="{PAD};padding-top:22px;padding-bottom:30px;border-top:1px solid #172F41;display:flex;flex-wrap:wrap;justify-content:space-between;gap:4px 28px"><span style="display:inline-flex;align-items:center;min-height:44px;font-size:16px;{MUTED}"><span>{{{{ nome }}}} è open source, licenza Apache 2.0.</span></span><div style="display:flex;flex-wrap:wrap;column-gap:26px"><a href="#privacy" style="{A}">Informativa privacy</a><a href="#avvertenze" style="{A}">Avvertenze</a><a href="{CAFFE}" style="{A}">Offrimi un caffè</a><a href="{GH}" aria-label="Il codice su GitHub" title="Il codice su GitHub" style="{A};justify-content:center;min-width:44px;margin-right:-10px"><svg width="24" height="24" viewBox="0 0 16 16" fill="currentColor" aria-hidden="true"><path d="M8 0C3.58 0 0 3.58 0 8c0 3.54 2.29 6.53 5.47 7.59.4.07.55-.17.55-.38 0-.19-.01-.82-.01-1.49-2.01.37-2.53-.49-2.69-.94-.09-.23-.48-.94-.82-1.13-.28-.15-.68-.52-.01-.53.63-.01 1.08.58 1.23.82.72 1.21 1.87.87 2.33.66.07-.52.28-.87.51-1.07-1.78-.2-3.64-.89-3.64-3.95 0-.87.31-1.59.82-2.15-.08-.2-.36-1.02.08-2.12 0 0 .67-.21 2.2.82.64-.18 1.32-.27 2-.27s1.36.09 2 .27c1.53-1.04 2.2-.82 2.2-.82.44 1.1.16 1.92.08 2.12.51.56.82 1.27.82 2.15 0 3.07-1.87 3.75-3.65 3.95.29.25.54.73.54 1.48 0 1.07-.01 1.93-.01 2.2 0 .21.15.46.55.38A8.01 8.01 0 0 0 16 8c0-4.42-3.58-8-8-8z"></path></svg></a></div><p style="flex:1 0 100%;margin:6px 0 0;font-size:14px;{MUTED}">Disegni degli esercizi © 2026 Alberto Colella, tutti i diritti riservati.</p></footer>
</div>'''
EN=[
('"Tempo che manca"','"Time left"'),
("L'app <strong>open source</strong> per Android che ti guida mentre ti alleni: <strong>scheda, timer e recuperi</strong>, in palestra o a casa.","The <strong>open source</strong> Android app that guides you while you train: <strong>routines, timer and rests</strong>, at the gym or at home."),
(">Scorri <",">Scroll <"),
('aria-label="Principale"','aria-label="Main"'),(">Come funziona<",">How it works<"),(">Funzioni<",">Features<"),(">Domande<",">Questions<"),
('aria-label="Lingua: ','aria-label="Language: '),(">Plank, 2 × 45 s<",">Plank, 2 × 45 s<"),(">Goblet squat, 3 × 10<",">Goblet squat, 3 × 10<"),
("Tu ti alleni. Il timer va avanti da solo.","You train. The timer runs itself."),
("Con {{ nome }} segui <strong>la tua routine</strong>, in palestra o a casa. Vedi un esercizio, una serie e un pulsante alla volta. Tu pensa solo ad allenarti.","{{ nome }} takes you through <strong>your own routine</strong>, at the gym or at home. One exercise, one set and one button at a time. All you have to do is train."),
("Presto sul Play Store","Coming soon to the Play Store"),
("<strong>Niente abbonamento, niente account, niente pubblicità.</strong> Gratis e open source.","<strong>No subscription, no account, no ads.</strong> Free and open source."),
(">Prova la demo<",">Try the demo<"),("A tutto schermo<","Full screen<"),
("Prova della schermata di allenamento","Workout screen demo"),
("Una ripetizione in meno","One rep less"),("Una ripetizione in più","One rep more"),('"Indietro"','"Back"'),('"Avanti"','"Next"'),('"Chiudi"','"Close"'),(">Le tue note<",">Your notes<"),
(">Fatto!<",">Done!<"),(">Gambe<",">Legs<"),(">tempo<",">time<"),(">esercizi<",">exercises<"),(">serie<",">sets<"),
("Un altro giro?","One more round?"),("Ricominci la routine da capo.","Start the routine again."),("Fai un altro giro","Do another round"),("Termina allenamento","End workout"),
("Ti bastano quattro tocchi per tutto l'allenamento","Four taps get you through the whole workout"),
("Due serie di plank e tre di squat durano circa cinque minuti e mezzo. Ecco le uniche volte in cui tocchi lo schermo.","Two sets of planks and three of squats take about five and a half minutes. These are the only times you touch the screen."),
(">Inizia<",">Start<"),(">Fatto<",">Done<"),
("Esercizi a tempo.","Timed exercises."),("Il conto alla rovescia parte, finisce e passa al recupero <strong>da solo</strong>. Tu resta in posizione.","The countdown starts, ends and moves on to the rest <strong>by itself</strong>. You just hold the position."),
("Recuperi.","Rests."),("Riprendi fiato. Ti richiamano <strong>suono e vibrazione</strong> e, se hai messo via l'app, una <strong>notifica</strong>.","Catch your breath. <strong>Sound and vibration</strong> call you back and, if you've put the app away, so does a <strong>notification</strong>."),
("Esercizi a ripetizioni.","Rep exercises."),("Qui il ritmo lo dai tu. Correggi <strong>ripetizioni e peso</strong>, poi tocca la spunta.","Here you set the pace. Adjust <strong>reps and weight</strong>, then tap the check mark."),
("Prepari la tua settimana una volta sola","Plan your week just once"),
("La settimana nell'app, con una routine per ogni giorno","The week in the app, with a routine for each day"),("La modifica di una routine, con tre esercizi","Editing a routine with three exercises"),("Lo storico, con le ultime 16 settimane","The history, with the last 16 weeks"),
(">La tua settimana<",">Your week<"),("Scegli <strong>la tua routine per ogni giorno</strong>, per tutte le settimane o solo per questa.","Pick <strong>your routine for each day</strong>, for every week or just this one."),
(">Le tue routine<",">Your routines<"),("Componi la tua scheda con <strong>900+ esercizi</strong>, nella tua lingua. Ne manca uno? Lo crei tu.","Build your plan from <strong>900+ exercises</strong>, in your language. One missing? Create it yourself."),
(">I tuoi progressi<",">Your progress<"),("Il lunedì trovi il <strong>riepilogo</strong> della settimana passata, con <strong>i tuoi miglioramenti</strong>.","Every Monday you get a <strong>recap</strong> of the past week, with <strong>your improvements</strong>."),
("I tuoi dati restano sul telefono","Your data stays on your phone"),("Non devi creare un account e <strong>nessuno raccoglie i tuoi allenamenti</strong>. <strong>Li esporti in un file quando vuoi, gratis</strong>.","There's no account to create and <strong>nobody collects your workouts</strong>. <strong>Export them to a file whenever you like, for free</strong>."),("Leggi l'informativa privacy","Read the privacy policy"),
("Tutta l'app è gratis","The whole app is free"),
("Niente abbonamento, niente acquisti, niente pubblicità.","No subscription, no purchases, no ads."),
("{{ nome }} ti è utile?","Is {{ nome }} useful to you?"),("La sviluppo nel tempo libero, senza pubblicità né abbonamenti. Un caffè non sblocca niente, l'app è già completa, ma mi farebbe davvero piacere.","I build it in my spare time, with no ads and no subscriptions. A coffee unlocks nothing, the app is already complete, but I'd really appreciate it."),(">Offrimi un caffè<",">Buy me a coffee<"),
("Mentre ti alleni","While you train"),("Quando prepari le routine","When you plan your routines"),("Per vedere i progressi","To see your progress"),("Per i tuoi dati","For your data"),
("Serie a tempo e recuperi","Timed sets and rests"),("Partono e finiscono da soli, tu pensa a tenere duro","They start and end by themselves, you just hang in there"),
("Serie a ripetizioni","Rep sets"),("Correggi ripetizioni e peso, poi tocca la spunta","Adjust reps and weight, then tap the check mark"),
("Superserie e giri","Supersets and rounds"),("Alterni due esercizi o ripeti tutta la routine","Alternate two exercises or repeat the whole routine"),
("Tipi di serie","Set types"),("Riscaldamento, a cedimento e drop set","Warm-up, to failure and drop set"),
(">Avvisi<",">Alerts<"),("Suono, vibrazione e notifica se hai messo via l'app","Sound, vibration and a notification if you've put the app away"),
("Ultima volta e record","Last time and records"),("Sai sempre qual è il numero da battere","You always know the number to beat"),
("Blocco dello schermo","Screen lock"),("Niente tocchi per sbaglio: resta attivo solo il pulsante principale","No accidental taps: only the main button stays active"),
("Calorie stimate","Estimated calories"),("Calcolate sul tuo peso e sul tempo attivo","Based on your weight and active time"),
(">Settimana<",">Week<"),("Una routine per ogni giorno, per sempre o solo per questa settimana","A routine for each day, for good or just for this week"),
(">900+ esercizi<",">900+ exercises<"),("Con il nome in sei lingue","With names in six languages"),
("Esercizi tuoi","Your own exercises"),("Li crei con nome, muscolo e attrezzo","Create them with a name, muscle and equipment"),
(">Riscaldamento<",">Warm-up<"),("Scegli la tua routine di riscaldamento e vale per tutti i giorni","Pick your warm-up routine and it applies to every day"),
(">Storico<",">History<"),("Tutti i tuoi allenamenti, con il calendario delle ultime settimane","All your workouts, with a calendar of recent weeks"),
("Riepilogo della settimana","Weekly recap"),("Ogni lunedì, con i tuoi miglioramenti","Every Monday, with your improvements"),
(">Importazione<",">Import<"),("Porti con te i dati da GymMane, Strong, Hevy, FitNotes o CSV","Bring your data from GymMane, Strong, Hevy, FitNotes or CSV"),
("Esportazione e ripristino","Export and restore"),("In un file, quando vuoi","To a file, whenever you like"),
("I tuoi allenamenti arrivano anche alle altre app di salute <strong>solo se lo vuoi</strong>","Your workouts reach your other health apps too, <strong>only if you want</strong>"),
("Mi dà un programma di allenamento?","Does it give me a workout plan?"),("No, <strong>la routine la decidi tu</strong>. L'app ti guida mentre la segui.","No, <strong>you choose the routine</strong>. The app guides you through it."),
("Posso usarla a casa?","Can I use it at home?"),("Sì. Trovi anche esercizi <strong>a corpo libero</strong>, con elastici, manubri e kettlebell.","Yes. You'll also find <strong>bodyweight</strong>, band, dumbbell and kettlebell exercises."),
("C'è per iPhone?","Is there an iPhone version?"),("Per ora no, <strong>solo per Android</strong>.","Not for now, <strong>Android only</strong>."),
("Serve internet?","Do I need internet?"),("No. Ti alleni anche <strong>in modalità aereo</strong>.","No. You can train <strong>in airplane mode</strong>."),
("Uso già un'altra app. Perdo tutto?","I already use another app. Will I lose everything?"),("No. <strong>Importi i tuoi dati</strong> da GymMane, Strong, Hevy, FitNotes o da un file CSV.","No. <strong>Import your data</strong> from GymMane, Strong, Hevy, FitNotes or a CSV file."),
("E se cambio telefono?","What if I change phones?"),("Esporti un file e lo ripristini sul telefono nuovo.","Export a file and restore it on the new phone."),
("Prova l'anteprima","Try the preview"),("Scarica da Google Play","Get it on Google Play"),
("Cerco 12 persone per provarla","I'm looking for 12 people to try it"),("Prima di arrivare sul Play Store, {{ nome }} ha bisogno di qualcuno che ci si alleni per due settimane. Serve un telefono Android. Lascia la tua email e ti mando il link.","Before it reaches the Play Store, {{ nome }} needs people to train with it for two weeks. You need an Android phone. Leave your email and I'll send you the link."),
(">La tua email<",">Your email<"),("nome@esempio.it","name@example.com"),(">Voglio provarla<",">I want to try it<"),("Uso la tua email solo per questo, poi la cancello.","I'll only use your email for this, then delete it."),("Fatto. Ti scrivo appena è pronta.","Done. I'll write to you as soon as it's ready."),
("Il prossimo allenamento, con {{ nome }}","Your next workout, with {{ nome }}"),("Per Android, gratis.","For Android, free."),
("{{ nome }} è open source, licenza Apache 2.0.","{{ nome }} is open source, Apache 2.0 licence."),("Informativa privacy","Privacy policy"),("Avvertenze","Safety notice"),("Il codice su GitHub","The code on GitHub"),
("Disegni degli esercizi © 2026 Alberto Colella, tutti i diritti riservati.","Exercise drawings © 2026 Alberto Colella, all rights reserved."),
]
# codice: (nome, sigla, valore di lang)
LINGUE={"en":("English","EN","en"),"it":("Italiano","IT","it"),"es":("Español","ES","es"),"pt":("Português","PT","pt-BR"),"de":("Deutsch","DE","de"),"fr":("Français","FR","fr")}

def legge_lingue():
    righe={}
    for r in (pathlib.Path(__file__).parent/"lingue.txt").read_text().splitlines():
        if not r or r.startswith("#"): continue
        en,*altre=r.split("|")
        assert len(altre)==4,r
        righe[en]=dict(zip(("es","pt","de","fr"),altre))
    inglesi={en for _,en in EN}
    assert not righe.keys()-inglesi,("righe di troppo in lingue.txt",righe.keys()-inglesi)
    return righe

def traduci(lingua,righe):
    if lingua=="it": return body
    coppie={}
    for it,en in EN:
        if lingua=="en": coppie[it]=en; continue
        assert en in righe,("manca in lingue.txt",en)
        testo=righe[en][lingua]
        # in francese ? ! : ; non vanno mai a capo da soli
        coppie[it]=re.sub(r" ([?!:;])","\u00a0\\1",testo) if lingua=="fr" else testo
    usate=set()
    def una(m): usate.add(m[0]); return coppie[m[0]]
    # tutte insieme, le piu' lunghe per prime: una frase gia' tradotta non si tocca piu'
    fatto=re.sub("|".join(re.escape(a) for a in sorted(coppie,key=len,reverse=True)),una,body)
    assert not coppie.keys()-usate,("non trovate nella pagina",coppie.keys()-usate)
    return fatto

CSS = """@font-face{font-family:Inter;src:url(RADICEfonts/inter.woff2) format("woff2");font-weight:100 900;font-display:swap}
@font-face{font-family:"Space Grotesk";src:url(RADICEfonts/space-grotesk.woff2) format("woff2");font-weight:300 700;font-display:swap}
html{background:#02070C;color-scheme:dark;-webkit-text-size-adjust:100%}
[hidden]{display:none!important}
.js .ombra-cerchio,.js .ombra-nome{visibility:hidden}
body{margin:0;background:#02070C}
html{scroll-padding-top:64px}
strong{font-weight:600;color:#F4F4F5}
.banda strong{color:inherit}
.tappa{min-height:calc(100svh - 64px);box-sizing:border-box;display:flex;flex-direction:column;justify-content:center;padding-top:clamp(36px,6svh,88px);padding-bottom:clamp(36px,6svh,88px)}
#demo{padding:0;background:#050E17;height:calc(100svh - 64px);min-height:540px}
#domande{min-height:calc(100svh - 230px)}
.schermata{aspect-ratio:4/5}
@media (min-width:900px){.schermata{aspect-ratio:auto;height:clamp(240px,calc(100svh - 410px),440px)}}
.palco{height:100%;background:#050E17}
.palco.pieno{position:fixed;inset:0;z-index:50;height:auto}
.telefono{--su:0px;position:relative;overflow:hidden;width:100%;height:100%;box-sizing:border-box;display:flex;flex-direction:column;padding:calc(10px + var(--su)) 20px 20px;container:gioco / size}
.camera{display:none}
.lingue{position:relative}
.lingue summary{list-style:none;display:inline-flex;align-items:center;gap:6px;min-height:44px;color:#F4F4F5;font-weight:600;font-size:16px;cursor:pointer}
.lingue summary::-webkit-details-marker{display:none}
.lingue[open] summary svg{transform:rotate(180deg)}
.elenco{position:absolute;right:-8px;top:100%;z-index:3;min-width:150px;padding:6px;border:1px solid #172F41;border-radius:16px;background:#08141F;box-shadow:0 16px 40px rgb(0 0 0 / .5)}
.elenco a{display:flex;align-items:center;min-height:44px;padding:0 14px;border-radius:10px;color:#F4F4F5;font-size:16px;font-weight:500;text-decoration:none}
.elenco a:hover{background:#102433}
.elenco a[aria-current]{color:#58CBFF}
.dettaglio{border-radius:inherit}
/* Dove c'e' spazio la demo sta dentro un telefono, e lo schermo intero non serve.
   Misura 360 x 780, come un telefono vero; app.js lo ingrandisce o riduce quanto basta. */
@media (min-width:700px) and (min-height:500px){
#demo{background:radial-gradient(closest-side,rgb(69 222 198 / .11),rgb(31 143 208 / .04) 55%,transparent) center / min(1100px,100%) 130% no-repeat}
.palco{display:flex;align-items:center;justify-content:center;background:none}
.telefono{--su:18px;flex:none;width:360px;height:780px;border-radius:44px;background:#050E17;box-shadow:0 0 0 9px #102433,0 0 0 10px #21405A,0 40px 90px rgb(0 0 0 / .6)}
.camera{display:block;position:absolute;z-index:5;top:11px;left:50%;width:12px;height:12px;margin-left:-6px;border-radius:50%;background:#000;box-shadow:0 0 0 1px #172F41}
.allarga{display:none!important}
}
.cima{position:relative;z-index:2;display:flex;align-items:center;gap:10px;min-height:44px}
.tasto,.esci{display:inline-flex;align-items:center;justify-content:center;gap:9px;min-height:44px;border-radius:22px;border:1px solid #172F41;background:#08141F;color:#F4F4F5;font:500 15px Inter,sans-serif;padding:0 16px;cursor:pointer}
.esci{width:44px;padding:0;flex:none}
.allarga svg{color:#58CBFF}
.tasto{flex:none;white-space:nowrap}
.gioco{flex:1;min-height:0;display:flex;flex-direction:column;width:100%;max-width:460px;margin:0 auto}
.lato{min-width:0;min-height:0;display:flex;flex-direction:column}
.tempo{flex:1}
.titolo{font-family:'Space Grotesk',Inter,sans-serif;font-weight:600;font-size:30px;line-height:1.15;margin-top:10px}
.apri{display:flex;align-items:center;gap:12px;width:100%;box-sizing:border-box;margin-top:12px;padding:8px;border:1px solid #172F41;border-radius:18px;background:#08141F;color:#D3DBE2;font:400 14px/1.45 Inter,sans-serif;text-align:left;cursor:pointer}
.figura{position:relative;flex:none;width:76px;height:76px;border-radius:12px;background:#102433;overflow:hidden}
.disegno{position:absolute;inset:6px}
.anello{flex:1;min-height:130px;margin:14px 0 12px;display:grid;place-items:center;container:anello / size}
.cerchio{--d:min(100cqw,100cqh,430px);position:relative;width:var(--d);height:var(--d)}
/* il cerchio si gira con il dito, con il mouse o con le frecce */
.gira{position:absolute;inset:0;width:100%;height:100%;overflow:visible;pointer-events:none;border-radius:50%}
.gira circle{pointer-events:stroke;cursor:grab;touch-action:none}
.gira:active circle{cursor:grabbing}
.gira:focus{outline:none}
.gira:focus-visible{outline:3px solid #B69FFF;outline-offset:12px}
.numero{font-family:'Space Grotesk',Inter,sans-serif;font-weight:600;font-size:calc(var(--d) * .3);line-height:1.1;letter-spacing:-0.03em;font-variant-numeric:tabular-nums}
@container anello (max-height:225px){.meno,.piu{position:absolute!important;top:calc(50% - 22px)}.meno{right:calc(100% + 14px)}.piu{left:calc(100% + 14px)}}
.comandi{min-height:72px;display:flex;align-items:center;justify-content:space-between;width:100%;max-width:360px;margin:10px auto 0}
.principale{min-width:150px;height:64px;border-radius:32px;border:0;background:#F4F4F5;color:#02070C;font:600 19px Inter,sans-serif;cursor:pointer;padding:0 26px}
/* come nell'app: azzurro appena sfumato "tocca a te", bianco la pausa, lilla per riprendere */
.principale.tocca{background:linear-gradient(180deg,#3DBBFA,#1C9CE6)}
/* La spunta arriva piano, con gli stessi tempi dell'app: si vede da 3 secondi, si tocca da 5. */
.arriva{animation:arriva 2s 3s ease-in backwards}
@keyframes arriva{0%{opacity:0;pointer-events:none}99%{pointer-events:none}}
/* in pausa l'alone attorno al cerchio respira, con lo stesso ritmo dell'app */
.alone-pausa{opacity:0}
@media (prefers-reduced-motion:no-preference){.alone-pausa.respira{animation:respira 1.4s ease-in-out infinite alternate}}
@keyframes respira{to{opacity:.6}}
.principale.simbolo{min-width:0;width:72px;height:72px;border-radius:50%;padding:0;display:flex;align-items:center;justify-content:center}
.principale.ferma{background:#B69FFF}
@container gioco (max-height:640px){.figura{width:56px;height:56px}.principale{height:56px}.principale.simbolo{width:60px;height:60px}.comandi{min-height:60px}.titolo{font-size:26px;margin-top:8px}}
@container gioco (max-height:400px){.poi{display:none}.anello{margin:0 0 8px}}
@container gioco (min-width:700px){
.gioco{flex-direction:row;gap:clamp(32px,6cqw,88px);max-width:none;padding-top:6px}
.lato{flex:1 1 0}
.titolo{font-size:clamp(28px,7cqh,60px);line-height:1.05}
.apri{flex:1;min-height:0;flex-direction:column;align-items:stretch;gap:0;padding:0;border-radius:28px;overflow:hidden;font-size:17px}
.figura{width:auto;height:auto;flex:1;min-height:0;border-radius:0;background:#08141F}
.disegno{inset:5% 8%}
.nota{padding:14px 20px 18px}
}
/* L'apertura, come all'avvio dell'app: schermo nero, l'anello si disegna, poi appare il resto. */
.marchio-cerchio path{stroke-dasharray:1000;stroke-dashoffset:0;animation:riempi 1.1s .2s cubic-bezier(.45,0,.55,1) backwards}
@keyframes riempi{0%{stroke-dashoffset:1000;opacity:0}1%{opacity:1}}
.marchio-nome,.frase,.alone{animation:appari .8s 1.5s ease backwards}
@keyframes appari{from{opacity:0}}
@media (max-width:600px){.solo-largo{display:none!important}}
@media (max-width:380px){.allarga{font-size:14px;padding:0 12px}}
@media (prefers-reduced-motion:reduce){.marchio-cerchio path,.marchio-nome,.frase,.alone{animation:none}}
.aperta :is(.marchio-cerchio path,.marchio-nome,.frase,.alone){animation:none}
::selection{background:#58CBFF;color:#02070C}
input::placeholder{color:#A2B1BD}
.fr{opacity:0}
.posa1{opacity:1}
@keyframes posa1{0%{opacity:1}25%,100%{opacity:0}}
@keyframes posa2{0%{opacity:0}25%{opacity:1}50%{opacity:0}75%,100%{opacity:1}}
@keyframes posa3{0%{opacity:0}50%{opacity:1}75%,100%{opacity:0}}
@media (prefers-reduced-motion:no-preference){
.fr{animation:2.4s step-end infinite}
.posa1{animation-name:posa1}
.posa2{animation-name:posa2}
.posa3{animation-name:posa3}
}
@media (prefers-reduced-motion:reduce){.dettaglio{transition:none!important}}
.apri:hover{border-color:#5C707F!important}
a:focus-visible,summary:focus-visible,button:focus-visible,input:focus-visible{outline:3px solid #B69FFF;outline-offset:3px}
"""

IMG = {
    "976f0cf35714272cba3fd4d0bcacd6c8": "settimana.jpg", "a28957860336ac11356616f26713328e": "routine.jpg", "62370327f82beb2ac1bd3565afd7f3fe": "storico.jpg",
    **{f"{e}{i}": f"disegno-{e}-{i}.svg" for e in ("corsa", "squat") for i in (1, 2, 3)},
}
QUI = pathlib.Path(__file__).parent
# cambia quando cambia app.js, cosi' il browser non tiene quello vecchio
VERSIONE = hashlib.sha256((QUI / "app.js").read_bytes()).hexdigest()[:8]
SI = {FASE, "open"} | ({"ending"} if FASE != "before" else set())
NO = {"before", "tester", "live", "ending", "open", "sent"} - SI
COLORI = {"bandBg": "linear-gradient(135deg,#8DF2D8,#45DEC6 45%,#2FA9CF)", "bandFg": "#02070C", "endBg": "#02070C", "endFg": "#F4F4F5"}
if FASE == "tester":
    COLORI = {"bandBg": "#08141F", "bandFg": "#F4F4F5", "endBg": "#58CBFF", "endFg": "#02070C"}
TESTA = {
    "it": ("Stillset, l'app open source per allenarti", "App Android open source che ti guida mentre ti alleni: scheda, timer e recuperi, in palestra o a casa. Senza abbonamento, account o pubblicità."),
    "en": ("Stillset, the open source workout app", "Open source Android app that guides you while you train: routines, timer and rests, at the gym or at home. No subscription, no account, no ads."),
    "es": ("Stillset, la app de código abierto para entrenar", "App de código abierto para Android que te guía mientras entrenas: rutinas, temporizador y descansos, en el gimnasio o en casa. Sin suscripción, sin cuenta y sin publicidad."),
    "pt": ("Stillset, o app de código aberto para treinar", "App de código aberto para Android que guia você enquanto treina: rotinas, timer e descansos, na academia ou em casa. Sem assinatura, sem conta e sem anúncios."),
    "de": ("Stillset, die Open-Source-App fürs Training", "Open-Source-App für Android, die dich durchs Training führt: Routinen, Timer und Pausen, im Studio oder zu Hause. Ohne Abo, ohne Konto, ohne Werbung."),
    "fr": ("Stillset, l'app open source pour t'entraîner", "App Android open source qui te guide pendant l'entraînement\u00a0: routines, minuteur et repos, à la salle ou à la maison. Sans abonnement, sans compte et sans publicité."),
}


ALTERNATE = "\n".join(f'<link rel="alternate" hreflang="{l}" href="{SITO}{"" if k == "en" else k + "/"}">' for k, (_, _, l) in LINGUE.items())


def valori(lingua):
    codice = "const D=require('./app.js');console.log(JSON.stringify(new D().vals()))"
    return json.loads(subprocess.check_output(["node", "-e", codice], cwd=QUI, env={**os.environ, "LINGUA": lingua}))


# Chi apre l'indirizzo principale va alla pagina nella lingua del telefono o del computer, se c'e',
# a meno che ne abbia scelta un'altra dal sito (app.js ricorda la scelta).
SCEGLI = """<script>
(function () {
  var lingua = null;
  try { lingua = localStorage.getItem("lingua"); } catch (e) {}
  lingua = (lingua || navigator.language || "").slice(0, 2).toLowerCase();
  if (["it", "es", "pt", "de", "fr"].indexOf(lingua) >= 0) location.replace(lingua + "/" + location.hash);
})();
</script>
"""


def pagina(corpo, lingua):
    radice = "" if lingua == "en" else "../"
    v = valori(lingua)
    t = corpo
    # condizioni: quelle fisse si risolvono qui, le altre diventano data-if
    dentro = re.compile(r'<sc-if value="\{\{ (\w+) \}\}"[^>]*>((?:(?!<sc-if)[\s\S])*?)</sc-if>')
    def se(m):
        if m[1] in NO: return ""
        if m[1] in SI: return m[2]
        return f'<div data-if="{m[1]}" style="display:contents"{"" if v[m[1]] else " hidden"}>{m[2]}</div>'
    while dentro.search(t): t = dentro.sub(se, t)
    # dentro un pulsante servono span
    t = re.sub(r"<button[\s\S]*?</button>", lambda m: re.sub(r'<div data-if([\s\S]*?)</div>', r'<span data-if\1</span>', m[0]), t)
    # lingua, indirizzi e immagini
    link = "".join(f'<a href="{(radice + ("" if k == "en" else k + "/")) or "./"}" lang="{l}" hreflang="{l}"{" aria-current=\'page\'" if k == lingua else ""}>{n}</a>' for k, (n, _, l) in LINGUE.items())
    t = t.replace("%%LINK%%", link).replace("%%NOME%%", LINGUE[lingua][0]).replace("%%SIGLA%%", LINGUE[lingua][1])
    t = t.replace('href="#avvertenze"', f'href="{radice}{"notices/" if lingua == "en" else f"notices-{lingua}/"}"')
    t = t.replace('href="#privacy"', f'href="{radice}{"privacy/" if lingua == "en" else f"privacy-{lingua}/"}"')
    def foto(m):
        nome = IMG[m[1]]
        misura = f' loading="lazy" width="{FOTO[nome][0]}" height="{FOTO[nome][1]}"' if nome in FOTO else ""
        if nome in FOTO and lingua != "it": nome = nome.replace(".jpg", f"-{lingua}.jpg")
        return f'src="{radice}img/{nome}"{misura}'
    t = re.sub(r'src="/_blob/(\w+)"', foto, t)
    # parti fisse
    for k, x in {"nome": NOME, **COLORI}.items(): t = t.replace("{{ %s }}" % k, x)
    t = re.sub(r' on(Click|KeyDown|PointerDown|Submit)="\{\{ (\w+) \}\}"', lambda m: f' data-{m[1].lower()}="{m[2]}"', t)
    # attributi e testi della demo
    def tag(m):
        s = m[0]
        if "{{" not in s: return s
        def attr(a):
            if "{{" not in a[2]: return a[0]
            ora = re.sub(r"\{\{ (\w+) \}\}", lambda k: html.escape(str(v[k[1]])), a[2])
            return f'{a[1]}="{ora}" data-set-{a[1]}="{re.sub(r"[{]{2} ([a-zA-Z0-9]+) [}]{2}", r"{\1}", a[2])}"'
        return re.sub(r'([\w-]+)="([^"]*)"', attr, s).replace(" ", " data-dyn ", 1)
    t = re.sub(r"<[a-zA-Z][^<>]*>", tag, t)
    t = re.sub(r"\{\{ (\w+) \}\}", lambda m: f'<span data-text="{m[1]}">{html.escape(str(v[m[1]]))}</span>', t)
    titolo, frase = TESTA[lingua]
    qui = SITO + ("" if lingua == "en" else lingua + "/")
    return f"""<!DOCTYPE html>
<html lang="{LINGUE[lingua][2]}">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
{SCEGLI if lingua == "en" else ""}<title>{titolo}</title>
<meta name="description" content="{frase}">
<link rel="canonical" href="{qui}">
{ALTERNATE}
<link rel="alternate" hreflang="x-default" href="{SITO}">
<meta property="og:type" content="website">
<meta property="og:title" content="{titolo}">
<meta property="og:description" content="{frase}">
<meta property="og:url" content="{qui}">
<meta property="og:image" content="{SITO}img/anteprima{"" if lingua == "en" else "-" + lingua}.png">
<meta name="twitter:card" content="summary_large_image">
<meta name="theme-color" content="#02070C">
<link rel="icon" href="{radice}img/icona.svg" type="image/svg+xml">
<link rel="preload" href="{radice}fonts/space-grotesk.woff2" as="font" type="font/woff2" crossorigin>
<style>
{CSS.replace("RADICE", radice)}</style>
</head>
<body>
{t}
<script src="{radice}app.js?v={VERSIONE}"></script>
</body>
</html>
"""


# le schermate dell'app: nome.jpg in italiano, nome-en.jpg in inglese e cosi' via
FOTO = {'settimana.jpg': (720, 1568), 'routine.jpg': (720, 830), 'storico.jpg': (720, 1568)}
RIMANDO = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>Stillset</title>
<link rel="canonical" href="{SITO}">
<meta http-equiv="refresh" content="0;url=../">
<script>location.replace("../" + location.hash)</script>
</head>
<body><a href="../">Stillset</a></body>
</html>
"""
RIGHE = legge_lingue()
PAGINE = {("" if k == "en" else k + "/") + "index.html": pagina(traduci(k, RIGHE), k) for k in LINGUE}
for nome, testo in {**PAGINE, "en/index.html": RIMANDO}.items():
    (QUI / nome).parent.mkdir(exist_ok=True)
    (QUI / nome).write_text(testo)
    print("scritta", nome)
