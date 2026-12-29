// La pagina iniziale di Stillset: la demo dell'allenamento e il passaggio dalla copertina al menu.
// L'HTML lo scrive home.py. I valori della demo arrivano da vals() e finiscono negli elementi con:
//   data-text="nome"           il testo
//   data-set-ATTR="... {nome}" l'attributo ATTR (con data-dyn sull'elemento)
//   data-if="nome"             mostra o nasconde
//   data-click, data-keydown   la funzione da chiamare

const LANGS = ['it', 'en', 'es', 'pt', 'de', 'fr']; // l'ordine dei testi qui sotto
const RUN = ['Corsa sul tapis roulant', 'Treadmill run', 'Correr en cinta', 'Corrida na esteira', 'Laufen auf dem Laufband', 'Course sur tapis'];
const SQUAT = ['Squat con bilanciere', 'Barbell squat', 'Sentadilla con barra', 'Agachamento com barra', 'Kniebeuge mit der Langhantel', 'Squat à la barre'];
const BLANK = LANGS.map(() => '');
const HERE = typeof document !== 'undefined' && document.currentScript.src;

class Page {
  setState(change) {
    this.state = { ...this.state, ...change };
    this.render();
  }

  bind() {
    this.collect();
    this.render();
    this.start();
  }

  collect() {
    const all = (s) => [...document.querySelectorAll(s)];
    this.texts = all('[data-text]');
    this.ifs = all('[data-if]');
    this.sets = all('[data-dyn]').flatMap((el) =>
      [...el.attributes].filter((a) => a.name.startsWith('data-set-')).map((a) => [el, a.name.slice(9), a.value]),
    );
    for (const type of ['click', 'keydown', 'pointerdown'])
      all('[data-' + type + ']').forEach((el) => el.addEventListener(type, (e) => this.now[el.dataset[type]](e)));
  }

  render() {
    const v = (this.now = this.vals());
    this.texts.forEach((el) => {
      const text = String(v[el.dataset.text]);
      if (el.textContent !== text) el.textContent = text;
    });
    this.ifs.forEach((el) => (el.hidden = !v[el.dataset.if]));
    this.sets.forEach(([el, name, model]) => {
      const value = model.replace(/\{(\w+)\}/g, (m, k) => v[k]);
      if (el.getAttribute(name) !== value) el.setAttribute(name, value);
    });
  }
}

// Un arco del cerchio della demo: da dove parte, in senso orario dall'alto, e quanto è lungo.
function arc(from, by) {
  by = Math.max(-6.28, Math.min(6.28, by)); // un giro intero comincerebbe dove finisce
  const at = (a) => (150 + 138 * Math.sin(a)).toFixed(2) + ' ' + (150 - 138 * Math.cos(a)).toFixed(2);
  return 'M' + at(from) + 'A138 138 0 ' + (Math.abs(by) > Math.PI ? 1 : 0) + ' ' + (by < 0 ? 0 : 1) + ' ' + at(from + by);
}

const MOST = 240; // secondi, il tempo più lungo che la demo lascia scegliere

class Demo extends Page {
  constructor() {
    super();
    const squat = ['squat', 'squat', 'sentadilla', 'agachamento', 'Kniebeuge', 'squat'];
    const rest = (next) => ({
      k: 'rest',
      ex: 1,
      len: 10,
      title: ['Respira', 'Breathe', 'Respira', 'Respire', 'Durchatmen', 'Respire'],
      sub: ['Tra poco: ', 'Coming up: ', 'Enseguida: ', 'Em seguida: ', 'Gleich: ', 'Bientôt\u00a0: '].map((t, i) => t + next[i]),
      then: ['Poi: ', 'Next: ', 'Después: ', 'Depois: ', 'Danach: ', 'Ensuite\u00a0: '].map((t, i) => t + squat[i]),
    });
    const reps = (set) => ({
      k: 'reps',
      ex: 1,
      set,
      title: SQUAT,
      sub: [`Serie ${set} di 2`, `Set ${set} of 2`, `Serie ${set} de 2`, `Série ${set} de 2`, `Satz ${set} von 2`, `Série ${set} sur 2`],
      then: [
        'Fai 10 ripetizioni, poi tocca la spunta',
        'Do 10 reps, then tap the check mark',
        'Haz 10 repeticiones y toca la marca de verificación',
        'Faça 10 repetições e toque no sinal de visto',
        'Mach 10 Wiederholungen, dann tippe auf das Häkchen',
        'Fais 10 répétitions, puis touche la coche',
      ],
    });
    this.steps = [
      {
        k: 'work',
        ex: 0,
        len: 10,
        title: RUN,
        sub: LANGS.map(() => '1 × 10 s'),
        then: [
          'Poi: recupero, in automatico',
          'Next: rest, automatically',
          'Después: descanso, automático',
          'Depois: descanso, automático',
          'Danach: Pause, automatisch',
          'Ensuite\u00a0: repos, automatique',
        ],
      },
      rest(squat.map((t) => t + ', 2 × 10')),
      reps(1),
      rest([', serie 2', ', set 2', ', serie 2', ', série 2', ', Satz 2', ', série 2'].map((t, i) => squat[i] + t)),
      reps(2),
      { k: 'end', ex: 1, title: BLANK, sub: BLANK, then: BLANK },
    ];
    const still = typeof matchMedia === 'function' && matchMedia('(prefers-reduced-motion: reduce)').matches;
    this.still = still;
    this.state = {
      lang: typeof document !== 'undefined' ? document.documentElement.lang.slice(0, 2) : process.env.LINGUA,
      i: 0,
      left: 10,
      past: 0, // del secondo che sta passando, da 0 a 1: il cerchio si riempie senza scatti
      run: false, // la fa partire Inizia
      reps: 10,
      kg: 40,
      wait: false, // la spunta arriva piano, ma non se si torna indietro a una serie
      lens: {},
      sets: {},
      fill: 0, // quanto del cerchio ha riempito Fatto
      detail: false,
      box: [150, 24, 480, 24],
      wasRun: false,
      full: false,
      sound: true, // accesi, ma il browser li lascia sentire solo dopo un tocco
    };
  }
  start() {
    this.flow();
    this.load();
    this.draw = () => {
      cancelAnimationFrame(this.f);
      this.f = requestAnimationFrame(() => this.cover());
    };
    document.addEventListener('scroll', this.draw, true);
    document.addEventListener('click', (e) => {
      this.origin = null; // un tocco su un link del menu può saltare più tappe
      this.shutMenus(e.target);
      // Il primo tocco sulla demo, di solito Inizia, prepara i bip, se nessuno li ha tolti.
      if (this.state.sound && !this.audio && e.target.closest('#demo')) this.setSound(true);
      const a = e.target.closest('a[hreflang]');
      if (!a || e.ctrlKey || e.metaKey || e.shiftKey || e.altKey) return;
      e.preventDefault();
      try {
        localStorage.setItem('lingua', a.hreflang); // per la prossima visita, vedi SCEGLI in home.py
      } catch (err) {}
      this.speak(a.href, true);
    });
    window.addEventListener('popstate', () => {
      if (location.pathname !== this.path) this.speak(location.href);
    });
    this.path = location.pathname;
    this.fit();
    window.addEventListener('resize', () => {
      this.fit();
      this.draw();
      if (performance.now() < (this.backUntil || 0)) this.toDemo();
      else this.settle();
    });
    ['fullscreenchange', 'webkitfullscreenchange'].forEach((t) =>
      document.addEventListener(t, () => {
        if (!document.fullscreenElement && !document.webkitFullscreenElement) this.close();
      }),
    );
    if (document.fonts) document.fonts.ready.then(this.draw);
    this.on = [
      ['touchstart', this.touch],
      ['touchmove', this.drag],
      ['wheel', this.wheel],
      ['keydown', this.key],
      ['scroll', this.settle],
    ].map(([t, f]) => [t, f.bind(this)]);
    this.on.forEach(([t, f]) => document.addEventListener(t, f, { capture: true, passive: false }));
    this.cover();
    this.late = setTimeout(this.draw, 300);
  }
  // Le tappe della pagina. Ognuna va da "from", con l'inizio sotto il menu, a "to", con la fine
  // in fondo allo schermo: dentro si scorre liberi, tra una e l'altra basta un gesto.
  stops() {
    const el = document.scrollingElement,
      y = el.scrollTop,
      view = el.clientHeight,
      max = el.scrollHeight - view,
      menu = document.querySelector('.menu').offsetHeight;
    const all = [...document.querySelectorAll('.copertina, .tappa')];
    return all.map((s, i) => {
      const b = s.getBoundingClientRect(),
        from = Math.min(max, Math.round(b.top + y - (i ? menu : 0)));
      return { from, to: i === all.length - 1 ? max : Math.max(from, Math.min(max, Math.round(b.bottom + y - view))) };
    });
  }
  // Dove porta un gesto verso il basso o verso l'alto; null se lì si scorre liberi.
  target(down) {
    const y = document.scrollingElement.scrollTop,
      all = this.stops(),
      i = all.findLastIndex((s) => s.from <= y + 2);
    if (i < 0) return null;
    if (down) return y >= all[i].to - 2 && i < all.length - 1 ? all[i + 1].from : null;
    if (y > all[i].to + 2) return all[i].to;
    return y <= all[i].from + 2 && i ? all[i - 1].to : null;
  }
  // Tra due tappe, cioè con un pezzo dell'una e un pezzo dell'altra.
  between() {
    const y = document.scrollingElement.scrollTop,
      s = this.stops().findLast((x) => x.from <= y + 2);
    return !!s && y > s.to + 2;
  }
  // Fermo quando la demo copre la pagina, con lo zoom e per chi ha chiesto meno animazioni.
  native() {
    return this.still || this.state.full || (window.visualViewport && visualViewport.scale > 1.05);
  }
  glide(to, then) {
    const el = document.scrollingElement,
      from = el.scrollTop;
    if (this.moving || to === null) return;
    if (Math.abs(to - from) < 1) return then?.();
    if (this.still) {
      el.scrollTop = to;
      return;
    }
    this.moving = true;
    let t0;
    const step = (now) => {
      t0 = t0 ?? now;
      const n = Math.min(1, (now - t0) / 850);
      el.scrollTop = from + (to - from) * (n < 0.5 ? 4 * n * n * n : 1 - Math.pow(2 - 2 * n, 3) / 2);
      if (n < 1) requestAnimationFrame(step);
      else {
        this.moving = false;
        this.landed = now;
        then?.();
      }
    };
    requestAnimationFrame(step);
  }
  // Dentro il dettaglio e, se non ci sta tutta, dentro la schermata finale scorre il browser.
  inside(el) {
    const end = el.closest && el.closest('.fine');
    return end ? end.scrollHeight > end.clientHeight + 1 : !!(el.closest && el.closest('.dettaglio'));
  }
  touch(e) {
    const t = e.touches[0];
    this.finger = e.touches.length === 1 ? { x: t.clientX, y: t.clientY } : null;
    // La tappa da cui parte il gesto, vedi arrive().
    const y = document.scrollingElement.scrollTop;
    this.origin = this.moving ? null : this.stops().findLastIndex((s) => s.from <= y + 2);
  }
  drag(e) {
    if (this.turn) return e.cancelable && e.preventDefault(); // gira il cerchio, non la pagina
    const inside = this.inside(e.target);
    if (this.state.full && !inside && e.cancelable) e.preventDefault();
    if (this.native() || inside) return;
    if (this.moving) {
      if (e.cancelable) e.preventDefault();
      return;
    }
    const f = this.finger;
    if (!f || !e.cancelable) return;
    const d = f.y - e.touches[0].clientY;
    if (!d || Math.abs(e.touches[0].clientX - f.x) > Math.abs(d)) return;
    // Il primo movimento decide: se qui si scorre liberi, il resto del gesto è del browser.
    const to = this.target(d > 0);
    if (to === null) {
      this.finger = null;
      return;
    }
    e.preventDefault();
    if (Math.abs(d) > 6) {
      this.finger = null;
      this.glide(to);
    }
  }
  wheel(e) {
    if (e.ctrlKey) return;
    const inside = this.inside(e.target);
    if (this.state.full && !inside) return e.preventDefault();
    if (this.native() || inside || !e.deltaY) return;
    const now = performance.now(),
      size = Math.abs(e.deltaY),
      fresh = now - (this.rolled || 0) > 180,
      // L'inerzia del touchpad cala; una rotella che continua a girare no.
      again = size >= 40 && size >= this.size;
    this.rolled = now;
    this.size = size;
    if (this.moving || (!fresh && now - (this.landed || 0) < 700)) return e.preventDefault();
    const to = this.target(e.deltaY > 0);
    if (to === null) return;
    e.preventDefault();
    if (fresh || again || this.between()) this.glide(to);
  }
  key(e) {
    if (e.key === 'Escape') {
      const menu = this.shutMenus(null);
      if (menu) return menu.querySelector('summary').focus({ preventScroll: true });
    }
    if (this.state.full) {
      if (e.key === 'Escape' && !this.state.detail) this.close();
      return;
    }
    const down = /^(ArrowDown|PageDown)$/.test(e.key) || (e.key === ' ' && !e.shiftKey),
      up = /^(ArrowUp|PageUp)$/.test(e.key) || (e.key === ' ' && e.shiftKey);
    if ((!down && !up) || this.native() || this.state.detail) return;
    if (e.target.closest('[role=slider]') || /^(INPUT|TEXTAREA)$/.test(e.target.tagName) || (e.key === ' ' && /^(BUTTON|A)$/.test(e.target.tagName))) return;
    const to = this.target(down);
    if (to === null && !this.moving) return;
    e.preventDefault();
    this.glide(to);
  }
  // In una tappa più alta dello schermo il dito scorre libero, ma il suo slancio non salta la
  // tappa dopo: appena passa il confine si ferma lì, all'inizio della tappa nuova.
  arrive(y) {
    if (!(this.origin >= 0) || this.origin === null || this.moving || this.native()) return;
    const all = this.stops(),
      s = all[this.origin],
      to = y > s.to + 2 ? all[this.origin + 1]?.from : y < s.from - 2 ? all[this.origin - 1]?.to : undefined;
    if (to === undefined) return;
    this.origin = null;
    const html = document.documentElement;
    html.style.overflow = 'hidden'; // ferma lo slancio del browser
    this.glide(to, () => (html.style.overflow = ''));
  }
  // Se lo scorrimento si ferma tra due tappe (barra laterale, inerzia), si completa da solo.
  settle() {
    const y = document.scrollingElement.scrollTop;
    if (y !== this.y) this.down = y > (this.y || 0);
    this.y = y;
    this.arrive(y);
    clearTimeout(this.idle);
    if (this.moving) return;
    this.idle = setTimeout(() => {
      if (!this.native() && this.between()) this.glide(this.target(this.down));
    }, 140);
  }
  // Cambia lingua senza ricaricare: prende i testi dall'altra pagina e resta nello stesso punto,
  // demo compresa. Se qualcosa non va, apre l'altra pagina come un link normale.
  async speak(url, push) {
    let page;
    try {
      const r = await fetch(url);
      if (!r.ok) throw new Error(r.status);
      page = new DOMParser().parseFromString(await r.text(), 'text/html');
      if (!page.querySelector('.copertina')) throw new Error('altra pagina');
    } catch (err) {
      location.href = url;
      return;
    }
    const el = document.scrollingElement,
      y = el.scrollTop,
      before = this.stops(),
      i = Math.max(
        0,
        before.findLastIndex((s) => s.from <= y + 2),
      ),
      place = ['.copertina', 'footer', '.menu'].find((s) => document.activeElement.closest(s + ' a[hreflang]')) || '.menu';
    if (push) history.pushState(null, '', url);
    this.path = location.pathname;
    const html = document.documentElement;
    html.lang = page.documentElement.lang;
    html.classList.add('aperta'); // l'apertura non riparte da capo
    document.title = page.title;
    for (const s of ['meta[name="description"]', 'link[rel="canonical"]'])
      document.head.querySelector(s).replaceWith(page.head.querySelector(s));
    document.body.replaceChildren(...[...page.body.childNodes].filter((n) => n.nodeName !== 'SCRIPT'));
    this.collect();
    this.setState({ lang: html.lang.slice(0, 2) });
    this.fit();
    const after = this.stops()[i];
    el.scrollTop = Math.min(after.to, after.from + y - before[i].from);
    this.cover();
    document.querySelector(place + ' :is(summary, a[aria-current])').focus({ preventScroll: true });
  }
  // Chiude il menu delle lingue, tranne quello che contiene "keep". Dice se ce n'era uno aperto.
  shutMenus(keep) {
    const open = [...document.querySelectorAll('.lingue[open]')].filter((m) => !m.contains(keep));
    open.forEach((m) => (m.open = false));
    return open[0];
  }
  // Dove la demo non copre la pagina: computer e tablet.
  framed() {
    return matchMedia('(min-width:700px) and (min-height:500px)').matches;
  }
  // Il telefono disegnato, cornice compresa, è alto 800: qui lo adatto alla sezione.
  fit() {
    const room = document.getElementById('demo').clientHeight - 40;
    document.querySelector('.telefono').style.zoom = this.framed() ? Math.min(1.1, room / 800).toFixed(3) : '';
  }
  toDemo() {
    const d = document.getElementById('demo'),
      el = document.scrollingElement;
    el.scrollTop += d.getBoundingClientRect().top - document.querySelector('.menu').offsetHeight;
  }
  // La demo copre la pagina; dove il browser lo permette spariscono anche le sue barre.
  // Safari su iPhone non lo permette: lì la demo riempie la finestra.
  open(e, fresh) {
    const stage = document.querySelector('.palco');
    this.opener = e.currentTarget;
    this.setState({ full: true });
    this.draw(); // rifà il conto di "hold": da qui la demo si vede sempre
    if (this.state.sound) this.setSound(true);
    this.others(true);
    if (fresh) this.reset();
    const ask = stage.requestFullscreen || stage.webkitRequestFullscreen;
    if (ask) {
      try {
        Promise.resolve(ask.call(stage, { navigationUI: 'hide' })).catch(() => {});
      } catch (err) {} // resta la demo grande quanto la finestra
    }
    setTimeout(() => stage.querySelector('.principale').focus({ preventScroll: true }), 60);
  }
  close() {
    if (!this.state.full) return;
    this.setState({ full: false, detail: false });
    this.others(false);
    this.draw();
    if (document.fullscreenElement || document.webkitFullscreenElement)
      (document.exitFullscreen || document.webkitExitFullscreen).call(document);
    // Le barre del browser tornano un attimo dopo e cambiano le misure.
    this.backUntil = performance.now() + 900;
    this.toDemo();
    setTimeout(() => {
      this.toDemo();
      const b = document.querySelector('.allarga');
      b.focus({ preventScroll: true });
    }, 350);
  }
  // Si torna alla pagina, con la demo ferma all'inizio.
  quit() {
    this.close();
    this.reset();
    this.setState({ run: false });
  }
  others(off) {
    const demo = document.getElementById('demo');
    document.querySelectorAll('.copertina, .menu, .tappa, footer').forEach((el) => {
      if (el !== demo) el.inert = off;
    });
  }
  reset() {
    // Tutto insieme: la schermata finale non può restare senza serie da mostrare.
    this.setState({ i: 0, left: this.steps[0].len, past: 0, reps: 10, run: true, fill: 0, lens: {}, sets: {}, kg: 40, detail: false });
  }
  // Il marchio del menu parte grande nella copertina e scorrendo torna al suo posto in alto.
  cover() {
    const q = (c) => document.querySelector(c);
    const box = q('.copertina'),
      menu = q('.menu');
    if (!box || !menu) return;
    const b = box.getBoundingClientRect(),
      m = menu.getBoundingClientRect();
    const p = Math.max(0, Math.min(1, -b.top / b.height));
    // Chi scorre subito non aspetta la fine dell'apertura.
    if (p > 0.02) document.documentElement.classList.add('aperta');
    // Il timer della demo parte quando la demo si vede.
    const d = q('#demo').getBoundingClientRect();
    this.hold = !this.state.full && (d.top > innerHeight * 0.4 || d.bottom < innerHeight * 0.6);
    document.querySelectorAll('.frase').forEach((el) => {
      el.style.opacity = Math.max(0, 1 - p * 5);
      el.style.visibility = p > 0.2 ? 'hidden' : 'visible';
    });
    q('.alone').style.opacity = 1 - p;
    const soft = (x) => {
      const n = Math.max(0, Math.min(1, x));
      return n * n * (3 - 2 * n);
    };
    const mix = (x, y, n) => x + (y - x) * n;
    const ring = q('.marchio-cerchio'),
      name = q('.marchio-nome');
    ring.style.transform = name.style.transform = 'none';
    if (p >= 1) return;
    const r0 = q('.ombra-cerchio').getBoundingClientRect(),
      n0 = q('.ombra-nome').getBoundingClientRect();
    const r1 = ring.getBoundingClientRect(),
      n1 = name.getBoundingClientRect();
    // Prima cerchio e nome si rimpiccioliscono uno sopra l'altro, poi il nome gli si mette a fianco.
    const a = soft(p / 0.75),
      right = soft((p - 0.55) / 0.25),
      up = soft((p - 0.75) / 0.25);
    const put = (el, home, x, y, k) => {
      el.style.transform = 'translate(' + (x - home.left) + 'px,' + (y - home.top) + 'px) scale(' + k + ')';
    };
    put(ring, r1, mix(r0.left, r1.left, a), mix(r0.top - b.top, r1.top - m.top, a), mix(r0.height / r1.height, 1, a));
    const under = r1.bottom - m.top + 8;
    put(
      name,
      n1,
      mix(n0.left, r1.left, a) + (n1.left - r1.left) * right,
      mix(n0.top - b.top, under, a) + (n1.top - m.top - under) * up,
      mix(n0.height / n1.height, 1, a),
    );
  }
  // Gli stessi coriandoli dell'app: uno scoppio dall'angolo in basso a sinistra.
  burst(phone, count) {
    const cv = phone.querySelector('.coriandoli');
    if (this.still || !cv) return;
    const w = phone.clientWidth,
      h = phone.clientHeight,
      d = Math.min(3, window.devicePixelRatio || 1),
      g = cv.getContext('2d');
    cv.width = w * d;
    cv.height = h * d;
    const colors = ['#58CBFF', '#B5FFE0', '#1F8FD0', '#B69FFF', '#DCCBFF', '#F4F4F5'],
      R = Math.random;
    const all = Array.from({ length: count }, () => ({
      a: 0.15 + R() * 0.75,
      v: 1.2 + Math.pow(R(), 0.7) * 1.8,
      s: (R() - 0.5) * 14,
      r: R() * Math.PI,
      c: colors[Math.floor(R() * 6)],
      o: 0.75 + R() * 0.25,
      q: R() < 0.5,
      w: R() * 0.08,
    }));
    let t0;
    const step = (now) => {
      t0 = t0 ?? now;
      const n = Math.min(1, (now - t0) / 2600);
      g.setTransform(d, 0, 0, d, 0, 0);
      g.clearRect(0, 0, w, h);
      if (n >= 1) return;
      all.forEach((o) => {
        const t = Math.max(0, (n - o.w) / (1 - o.w)) * 2.6;
        if (!t) return;
        const far = (o.v * Math.max(h, w * 0.75) * (1 - Math.exp(-3 * t))) / 3;
        g.save();
        g.globalAlpha = o.o * (n < 0.7 ? 1 : 1 - (n - 0.7) / 0.3);
        g.fillStyle = o.c;
        g.translate(-10 + Math.sin(o.a) * far + 10 * t, h + 10 - Math.cos(o.a) * far + 0.05 * h * t * t);
        g.rotate(o.r + o.s * t);
        if (o.q) g.fillRect(-5, -2.5, 10, 5);
        else {
          g.beginPath();
          g.arc(0, 0, 3, 0, 7);
          g.fill();
        }
        g.restore();
      });
      this.c = requestAnimationFrame(step);
    };
    cancelAnimationFrame(this.c);
    this.c = requestAnimationFrame(step);
  }
  len(i) {
    return this.state.lens[i] ?? this.steps[i].len;
  }
  // La demo finisce sempre con un record, anche per chi non tocca niente: la serie migliore di squat
  // e, se la corsa è stata allungata, anche quella.
  records(sets) {
    const best = Object.values(sets).sort((a, b) => b.kg - a.kg || b.reps - a.reps)[0],
      L = this.L(),
      out = [SQUAT[L] + ' · ' + this.kilos(best.kg) + ' × ' + best.reps];
    if (this.len(0) > this.steps[0].len) out.unshift(RUN[L] + ' · ' + this.clock(this.len(0)));
    return out;
  }
  // Il posto della lingua di adesso negli elenchi di testi.
  L() {
    return LANGS.indexOf(this.state.lang);
  }
  clock(n) {
    return Math.floor(n / 60) + ':' + String(n % 60).padStart(2, '0');
  }
  kilos(n) {
    return (this.state.lang === 'en' ? String(n) : String(n).replace('.', ',')) + ' kg';
  }
  // Fatto, come nell'app: il cerchio si riempie in fretta di verde, resta pieno un attimo e si va avanti.
  // Intanto la demo non prende altri tocchi, così un doppio tocco conta una serie sola.
  done(e) {
    const phone = e.currentTarget.closest('.telefono');
    if (this.still) return this.next(phone);
    let t0;
    const step = (now) => {
      if (!this.state.fill) return; // nel frattempo la demo è ricominciata
      t0 = t0 ?? now;
      const n = (now - t0) / 450;
      if (n < 4 / 3) {
        this.setState({ fill: Math.max(0.001, Math.min(1, n)) });
        requestAnimationFrame(step);
      } else this.next(phone);
    };
    this.setState({ fill: 0.001 });
    requestAnimationFrame(step);
  }
  next(phone) {
    const st = this.state,
      i = st.i;
    const sets = this.steps[i].k === 'reps' ? { ...st.sets, [i]: { reps: st.reps, kg: st.kg } } : st.sets;
    this.setState({ sets });
    this.go(i + 1);
    if (this.steps[i + 1] && this.steps[i + 1].k === 'end') {
      setTimeout(() => {
        this.burst(phone, 130);
        const b = phone.querySelector('.giro');
        if (b) b.focus({ preventScroll: true });
      }, 60);
    }
  }
  // I disegni si muovono piano come nell'app: avanti e indietro, più lenti dove girano,
  // o sempre in avanti se le pose sono un giro intero, come la corsa. Finché le pose
  // non sono arrivate, e per chi ha chiesto meno animazioni, resta l'immagine ferma della pagina.
  load() {
    if (this.still) return;
    this.drawings = [];
    for (const [name, cycle] of [['corsa', 1600], ['squat', 4000]])
      fetch(new URL('img/disegno-' + name + '.json', HERE))
        .then((r) => r.json())
        .then(({ pose, loop }) => {
          for (const box of document.querySelectorAll('[data-disegno=' + name + ']')) {
            const ns = 'http://www.w3.org/2000/svg',
              svg = document.createElementNS(ns, 'svg'),
              path = document.createElementNS(ns, 'path');
            svg.setAttribute('viewBox', '0 0 512 512');
            svg.append(path);
            box.replaceChildren(svg);
            this.drawings.push({ box, path, pose, loop, cycle });
          }
        })
        .catch(() => {});
  }
  pose(now) {
    if (this.hold) return;
    for (const { box, path, pose, loop, cycle } of this.drawings || []) {
      if (box.closest('[hidden]')) continue;
      const t = (now / cycle) % 1,
        way = 1 - Math.abs(1 - 2 * t),
        d = pose[loop ? Math.floor(t * pose.length) : Math.round(((1 - Math.cos(way * Math.PI)) / 2) * (pose.length - 1))];
      if (path.getAttribute('d') !== d) path.setAttribute('d', d);
    }
  }
  // Il tempo va avanti a ogni fotogramma; con la pagina nascosta il browser non ne disegna, e sta fermo.
  flow() {
    let before;
    const step = (now) => {
      const passed = Math.min(0.25, (now - (before ?? now)) / 1000);
      before = now;
      this.pose(now);
      if (this.state.run && this.steps[this.state.i].len && !this.hold && !this.turn) {
        const past = this.state.past + passed;
        if (past < 1) this.setState({ past });
        else {
          this.setState({ past: past - 1 });
          this.tick();
        }
      }
      requestAnimationFrame(step);
    };
    requestAnimationFrame(step);
  }
  tick() {
    const s = this.steps[this.state.i];
    const left = this.state.left - 1;
    if (left > 0) {
      this.setState({ left });
      if (left <= 3 && s.k === 'rest') this.beep('tick');
    } else {
      this.beep('end');
      this.go(this.state.i + 1);
    }
  }
  // I suoni dell'app: uno corto negli ultimi tre secondi di recupero, uno lungo
  // quando un tempo finisce.
  // Partono solo dopo un tocco sulla demo: prima il browser li bloccherebbe.
  setSound(on) {
    this.setState({ sound: on });
    if (!on) return;
    const Audio = window.AudioContext || window.webkitAudioContext;
    if (!Audio) return;
    if (!this.audio) {
      this.audio = new Audio();
      this.sounds = {};
      for (const name of ['tick', 'end'])
        fetch(new URL('suoni/' + name + '.wav', HERE))
          .then((r) => r.arrayBuffer())
          .then((b) => this.audio.decodeAudioData(b, (d) => (this.sounds[name] = d)))
          .catch(() => {}); // senza suono la demo va avanti lo stesso
    }
    this.audio.resume();
  }
  beep(name) {
    const sound = this.state.sound && this.sounds && this.sounds[name];
    if (!sound) return;
    const s = this.audio.createBufferSource();
    s.buffer = sound;
    s.connect(this.audio.destination);
    s.start();
  }
  // Il cerchio si gira come nell'app: il punto segue il dito, indietro per avere più tempo, 5 secondi
  // ogni trenta gradi, avanti per averne meno. Con così pochi secondi in avanti ogni tacca ne vale uno.
  // Finché lo si tiene il tempo sta fermo; un tocco e basta non cambia niente.
  grab(e) {
    if (e.button || this.turn || this.state.fill) return;
    const ring = e.currentTarget,
      i = this.state.i,
      from = this.state.left,
      angle = (p) => {
        const b = ring.getBoundingClientRect();
        return Math.atan2(p.clientY - b.top - b.height / 2, p.clientX - b.left - b.width / 2);
      };
    const notch = Math.PI / 6,
      short = from <= 20,
      start = angle(e) + Math.PI / 2; // da quando il cerchio è in alto, in senso orario
    let last = angle(e),
      sum = 0,
      turning = false;
    const move = (p) => {
      if (p.pointerId !== e.pointerId || this.state.i !== i) return;
      const a = angle(p);
      sum += Math.atan2(Math.sin(a - last), Math.cos(a - last));
      last = a;
      if (!turning && Math.abs(sum) < 0.14) return; // un dito fermo trema un po'
      turning = true;
      const most = short ? from - 1 : Math.round(from / 5) - 1;
      sum = Math.max((-(MOST - from) / 5) * notch, Math.min(most * notch, sum));
      const n = Math.round(sum / notch);
      this.time(!n ? from : n > 0 && short ? from - n : Math.round(from / 5) * 5 - n * 5, 1);
      this.setState({ turned: { start, sum, change: this.state.left - from } });
    };
    const end = (p) => {
      if (p.pointerId !== e.pointerId) return;
      this.turn = null;
      for (const [t, f] of on) window.removeEventListener(t, f);
      this.setState({ turned: null });
    };
    const on = [
      ['pointermove', move],
      ['pointerup', end],
      ['pointercancel', end],
    ];
    for (const [t, f] of on) window.addEventListener(t, f);
    this.turn = on;
  }
  // Quanto manca adesso; il tempo già passato resta quello.
  time(left, least = 5) {
    const st = this.state;
    left = Math.max(least, Math.min(MOST, left));
    if (left !== st.left) this.setState({ left, past: 0, lens: { ...st.lens, [st.i]: this.len(st.i) + left - st.left } });
  }
  go(i) {
    const n = Math.max(0, Math.min(this.steps.length - 1, i));
    this.setState({ i: n, left: this.len(n) || 0, past: 0, reps: 10, run: true, fill: 0, wait: n > this.state.i });
  }
  vals() {
    const st = this.state,
      s = this.steps[st.i],
      reps = s.k === 'reps',
      end = s.k === 'end';
    const len = this.len(st.i),
      clock = this.clock,
      rec = end ? this.records(st.sets) : [];
    const fresh = !st.run && !st.i && st.left === len && !st.past,
      paused = !st.run && !fresh && !reps && !end;
    // Mentre il cerchio si riempie i pulsanti non fanno niente.
    const free = (f) => (e) => st.fill || f(e);
    const part = end ? 1 : reps ? st.fill * st.fill * (3 - 2 * st.fill) : len ? (len - st.left + (this.still ? 0 : st.past)) / len : 0;
    const turn = st.turned;
    const shift = (n, e) => {
      const left = Math.max(0, st.left + n);
      this.setState({ left, lens: { ...st.lens, [st.i]: len + left - st.left } });
      if (!left) this.go(st.i + 1);
    };
    const done = (n) => this.steps.slice(0, st.i).filter((x, i) => x.ex === n && x.k !== 'rest').length;
    const L = this.L(),
      ex = s.ex;
    const X = [
      {
        name: RUN[L],
        muscles: ['Quadricipiti, polpacci', 'Quads, calves', 'Cuádriceps, gemelos', 'Quadríceps, panturrilhas', 'Quadrizeps, Waden', 'Quadriceps, mollets'][L],
        note: [
          'Schiena dritta e passi corti. Trova un ritmo che riesci a tenere.',
          'Stay tall, take short steps. Find a pace you can hold.',
          'Espalda recta y pasos cortos. Busca un ritmo que puedas mantener.',
          'Costas retas e passos curtos. Ache um ritmo que você consiga manter.',
          'Aufrecht bleiben, kurze Schritte. Finde ein Tempo, das du halten kannst.',
          'Dos droit, petits pas. Trouve un rythme que tu peux tenir.',
        ][L],
      },
      {
        name: SQUAT[L],
        muscles: ['Quadricipiti, glutei', 'Quads, glutes', 'Cuádriceps, glúteos', 'Quadríceps, glúteos', 'Quadrizeps, Gesäß', 'Quadriceps, fessiers'][L],
        note: [
          'Piedi larghi quanto le spalle. Schiena dritta e talloni a terra.',
          'Feet shoulder-width apart. Back straight, heels on the floor.',
          'Pies a la anchura de los hombros. Espalda recta y talones en el suelo.',
          'Pés na largura dos ombros. Costas retas e calcanhares no chão.',
          'Füße schulterbreit. Rücken gerade, Fersen am Boden.',
          'Pieds à largeur d\'épaules. Dos droit, talons au sol.',
        ][L],
      },
    ][ex];
    const shut = (el) => {
      const w = el.closest('.telefono');
      this.setState({ detail: false, run: st.wasRun });
      setTimeout(() => w.querySelector('.apri').focus({ preventScroll: true }), 60);
    };
    return {
      reps,
      isCorsa: ex === 0,
      isSquat: ex === 1,
      exName: X.name,
      muscles: X.muscles,
      note: X.note,
      exHead: [
        `Esercizio ${ex + 1} di 2, in pausa`,
        `Exercise ${ex + 1} of 2, paused`,
        `Ejercicio ${ex + 1} de 2, en pausa`,
        `Exercício ${ex + 1} de 2, em pausa`,
        `Übung ${ex + 1} von 2, pausiert`,
        `Exercice ${ex + 1} sur 2, en pause`,
      ][L],
      openLabel: ['Apri il dettaglio di ', 'Open the details of ', 'Abrir los detalles de ', 'Abrir os detalhes de ', 'Details öffnen: ', 'Ouvrir le détail\u00a0: '][L] + X.name,
      goDown: (e) => {
        e.preventDefault();
        this.glide(this.target(true));
      },
      full: st.full,
      sound: st.sound,
      quiet: !st.sound,
      soundLabel: st.sound ? ['Togli i bip', 'Turn beeps off', 'Quitar los pitidos', 'Desligar os bipes', 'Töne aus', 'Couper les bips'][L] : ['Attiva i bip', 'Turn beeps on', 'Activar los pitidos', 'Ligar os bipes', 'Töne an', 'Activer les bips'][L],
      toggleSound: () => {
        this.setSound(!st.sound);
      },
      inline: !st.full,
      stage: st.full ? 'pieno' : '',
      startFull: (e) => {
        // Sul computer la demo resta nella pagina, dentro il telefono.
        if (!this.framed()) return this.open(e, true);
        this.reset();
        if (this.state.sound) this.setSound(true);
        const d = this.stops()[2].from;
        this.glide(d);
      },
      openFull: (e) => this.open(e, end),
      closeFull: () => this.close(),
      stop: () => this.quit(),
      // "Termina allenamento": la demo è finita, si va alla sezione dopo.
      finish: () => {
        const wait = st.full ? 500 : 0; // prima tornano le barre del browser, vedi close()
        this.quit();
        setTimeout(() => {
          this.backUntil = 0;
          const next = [...document.querySelectorAll('.copertina, .tappa')].findIndex((s) => s.id === 'demo') + 1;
          this.glide(this.stops()[next].from);
        }, wait);
      },
      baseVis: end ? 'hidden' : 'visible',
      clip: st.detail ? 'inset(0px 0px 0px 0px round 0px)' : 'inset(' + st.box.map((n) => n + 'px').join(' ') + ' round 18px)',
      detailVis: st.detail ? 'visible' : 'hidden',
      visDelay: st.detail ? '0s' : '.34s',
      openDetail: (e) => {
        if (st.fill) return;
        const b = e.currentTarget,
          w = b.closest('.telefono'),
          r = b.getBoundingClientRect(),
          o = w.getBoundingClientRect();
        const box = [r.top - o.top, o.right - r.right, o.bottom - r.bottom, r.left - o.left].map((n) =>
          Math.round((n * w.offsetWidth) / o.width),
        );
        this.setState({ box, detail: true, wasRun: st.run, run: false });
        setTimeout(() => w.querySelector('.chiudi').focus({ preventScroll: true }), 60);
      },
      closeDetail: (e) => shut(e.currentTarget),
      detailKey: (e) => {
        if (e.key === 'Escape') shut(e.currentTarget);
      },
      title: s.title[L],
      sub: s.sub[L],
      then: s.then[L],
      thenInk: reps ? '#F4F4F5' : '#B8C5D0',
      // in pausa cerchio, scritta e pulsante sono azzurri, come nel recupero
      rest: paused ? 'respira' : '',
      phaseInk: paused ? '#B69FFF' : reps || s.k === 'work' ? '#58CBFF' : '#F4F4F5',
      phase: (paused
        ? ['In pausa', 'Paused', 'En pausa', 'Em pausa', 'Pausiert', 'En pause']
        : {
            // il verbo dell'esercizio, come nell'app
            work: ['Corri', 'Run', 'Corre', 'Corra', 'Lauf', 'Cours'],
            rest: ['Recupero', 'Rest', 'Descanso', 'Descanso', 'Pause', 'Repos'],
            reps: ['Spingi', 'Push', 'Empuja', 'Empurre', 'Drück', 'Pousse'],
            end: BLANK,
          }[s.k])[L],
      big: end ? '3/3' : reps ? String(st.reps) : clock(st.left),
      under: end ? '' : turn ? (turn.change < 0 ? '−' : '+') + (Math.abs(turn.change) < 60 ? Math.abs(turn.change) + ' s' : clock(Math.abs(turn.change))) : reps ? ['obiettivo 10', 'target 10', 'objetivo 10', 'meta 10', 'Ziel 10', 'objectif 10'][L] : ['di ', 'of ', 'de ', 'de ', 'von ', 'sur '][L] + clock(len || 0),
      stroke: turn && turn.sum > 0 ? '#5C6E7C' : s.k === 'rest' || paused ? 'url(#gr)' : 'url(#gw)',
      arc: turn ? arc(turn.start, turn.sum % (2 * Math.PI)) : arc(0, part * 2 * Math.PI),
      arcOn: turn || part > 0 ? '1' : '0',
      whole: turn && Math.abs(turn.sum) >= 2 * Math.PI ? '.45' : '0', // il giro già fatto resta sotto
      dial: turn ? '1' : '0',
      // il punto bianco dice dove si è e che il cerchio si gira
      timed: !!len,
      knob: !len ? 0 : turn ? 17 : 5,
      turned: (((turn ? turn.start + turn.sum : part * 2 * Math.PI) * 180) / Math.PI).toFixed(2),
      most: MOST,
      now: st.left,
      grab: (e) => {
        e.preventDefault();
        e.currentTarget.focus({ preventScroll: true });
        this.grab(e);
      },
      turnKey: (e) => {
        const n = { ArrowUp: 5, ArrowRight: 5, ArrowDown: -5, ArrowLeft: -5 }[e.key];
        if (!n) return;
        e.preventDefault();
        this.time(st.left + n);
      },
      bar1: Math.min(100, done(0) * 100) + '%',
      bar2: Math.min(100, done(1) * 50) + '%',
      end,
      recordTitle: rec.length > 1 ? rec.length + [' nuovi record', ' new records', ' nuevos récords', ' novos recordes', ' neue Rekorde', ' nouveaux records'][L] : ['Nuovo record', 'New record', 'Nuevo récord', 'Novo recorde', 'Neuer Rekord', 'Nouveau record'][L],
      recordText: rec.join('\n'),
      total: clock(this.steps.reduce((n, x, i) => n + (x.k === 'end' ? 0 : x.k === 'reps' ? 10 : this.len(i)), 0)),
      pill: reps ? this.kilos(st.kg) : '5 s',
      lessLabel: reps ? ['Meno peso', 'Less weight', 'Menos peso', 'Menos peso', 'Weniger Gewicht', 'Moins de poids'][L] : ['5 secondi in meno', '5 seconds less', '5 segundos menos', '5 segundos a menos', '5 Sekunden weniger', '5 secondes de moins'][L],
      moreLabel: reps ? ['Più peso', 'More weight', 'Más peso', 'Mais peso', 'Mehr Gewicht', 'Plus de poids'][L] : ['5 secondi in più', '5 seconds more', '5 segundos más', '5 segundos a mais', '5 Sekunden mehr', '5 secondes de plus'][L],
      pillLess: free(() => (reps ? this.setState({ kg: Math.max(20, st.kg - 2.5) }) : shift(-5))),
      pillMore: free(() => (reps ? this.setState({ kg: st.kg + 2.5 }) : shift(5))),
      again: () => this.reset(),
      action: (reps
        ? ['Fatto', 'Done', 'Hecho', 'Feito', 'Fertig', 'Fait']
        : st.run
          ? ['Pausa', 'Pause', 'Pausa', 'Pausar', 'Pause', 'Pause']
          : fresh
            ? ['Inizia', 'Start', 'Empezar', 'Começar', 'Starten', 'Commencer']
            : ['Riprendi', 'Resume', 'Seguir', 'Continuar', 'Fortsetzen', 'Reprendre'])[L],
      // Inizia è scritto; durante l'allenamento i comandi al centro sono simboli.
      fresh,
      isDone: reps,
      isPause: !reps && st.run,
      isResume: paused,
      look: reps ? 'simbolo tocca' + (st.wait ? ' arriva' : '') : fresh ? 'tocca' : paused ? 'simbolo ferma' : 'simbolo',
      main: free((e) => (reps ? this.done(e) : this.setState({ run: !st.run }))),
      back: free(() => this.go(st.i - 1)),
      skip: free((e) => this.next(e.currentTarget.closest('.telefono'))),
      less: free(() => this.setState({ reps: Math.max(1, st.reps - 1) })),
      more: free(() => this.setState({ reps: st.reps + 1 })),
    };
  }
}

if (typeof module !== 'undefined')
  module.exports = Demo; // home.py legge da qui i valori iniziali
else {
  document.documentElement.classList.add('js');
  new Demo().bind();
}
