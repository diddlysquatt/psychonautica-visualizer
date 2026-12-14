/* ================================ UI ================================= */
const $realmTag = $('#realmTag'), $realmName = $('#realmName');
let realmDimT = 0;
function announceRealm(ri) {
  const R = REALMS[ri];
  $realmName.textContent = R.name;
  $realmTag.classList.remove('enter', 'dim'); void $realmTag.offsetWidth; $realmTag.classList.add('enter');
  realmDimT = 3;
}
function markRealmChips(ri) { scnMark(ri); document.querySelectorAll('.realm-chip').forEach((b) => b.setAttribute('aria-pressed', String(Number(b.dataset.ri) === ri))); }
// Cards of realms still preparing in the background read 'loading' (or 'opens when ready' once clicked).
function markRealmStates() {
  document.querySelectorAll('.realm-chip').forEach((b) => {
    const R = REALMS[Number(b.dataset.ri)]; if (!R) return;
    const state = R.ready ? 'ready' : R.failed ? (R.phoneSkip ? 'skipped' : 'failed') : RP.want && RP.want.ri === Number(b.dataset.ri) ? 'queued' : (MOBILE && !R.P && PREPARE.mode !== 'full') ? 'later' : 'loading'; // MOBILE: 'later' = prepared on demand; 'skipped' = PHONE CRASH GUARD
    if (b.dataset.state !== state) { b.dataset.state = state; b.setAttribute('aria-disabled', String(state === 'failed')); b.title = b.dataset.tip + ({ loading: ' (loading)', queued: ' (opens when ready)', failed: ' (unavailable)', skipped: ' (temporarily skipped after a graphics problem, tap to retry)', later: '' }[state] || ''); }
  });
}
function buildRealmChips() {
  const host = $('#realmChips'); host.innerHTML = '';
  const descriptions={gate:'Neon chrysanthemum funnel',lattice:'Hyperbolic LED honeycombs',mandala:'Living jewelled mandala',klnn:'Kleinian curl architecture',boxx:'Infinite folded box city',cathedral:'Machine elves and recursive vaults',foam:'Porous fractal chambers'};
  REALMS.forEach((R, i) => {
    const b = document.createElement('button');
    b.className = 'realm-chip'; b.dataset.ri = i; b.setAttribute('aria-pressed', 'false');
    // v12: number and name only; the description is the hover tooltip
    b.innerHTML = '<b class="chip-state" aria-hidden="true"></b><small></small><span class="rc-name"></span>';
    b.querySelector('small').textContent = i + 1; b.querySelector('.rc-name').textContent = R.name;
    const description=descriptions[R.key]||R.description;
    b.dataset.tip = R.name + (description ? ': ' + description : '') + (i < 9 ? ' (' + (i + 1) + ')' : ''); b.title = b.dataset.tip;
    b.dataset.search=[R.name,R.key,description||''].join(' ').toLowerCase();
    const star = document.createElement('button'); star.className = 'fav'; star.textContent = '★'; star.title = 'Favourite (L)'; star.setAttribute('aria-label', 'Favourite ' + R.name);
    star.setAttribute('aria-pressed', String(S.favs.includes(R.key)));
    star.addEventListener('click', (e) => { e.stopPropagation(); toggleFavourite(R.key); });
    const pick = document.createElement('div'); pick.className = 'realm-pick'; pick.append(b, star);
    b.addEventListener('click', () => { if (RP.want) { RP.want = null; markRealmStates(); } if (R.phoneSkip) guardRetry(R); goRealm(i, 1.6); }); // the newest choice wins; a scene the phone guard skipped gets another try
    host.appendChild(pick);
  });
  if (D.cur) markRealmChips(D.nxt ? D.nxt.ri : D.cur.ri);
  markRealmStates();
}

let toastT = 0;
function toast(msg, ms) { if (document.body.classList.contains('vj-performing')) return; const t = $('#library')?.open ? $('#libToast') : $('#toast'); document.querySelectorAll('#toast.show,#libToast.show').forEach((el) => el.classList.remove('show')); t.textContent = msg; t.classList.add('show'); clearTimeout(toastT); toastT = setTimeout(() => t.classList.remove('show'), ms || 3800); }

// v12: the controls drawer. One line per control, grouped into collapsible sections (open/closed state is remembered
// per viewer); each row's title attribute is its one-line hint. Rows whose key is in AUTO_KEYS carry a small badge while
// Auto Show is on: "auto" (the show is choosing; the row shows its live choice) or "manual" (the person took it over;
// click it to give it back).
const CONTROLS = [
  { sec: 'show', title: 'Show', open: true },
  { key: 'vibe', type: 'preset', label: 'Vibe', tip: 'A whole mood in one tap: Energy, Speed and the pace of the show', options: [
    ['chill', 'Chill', { dose: 0.7, speed: 0.7, warp: 0.4, trails: 0.5, colorSpeed: 0.4, chroma: 0.3, bloom: 0.7, switchBars: 64 }],
    ['trip', 'Trip', { dose: 1, speed: 1, warp: 0.55, trails: 0.6, colorSpeed: 0.6, chroma: 0.5, bloom: 0.8, switchBars: 32 }],
    ['insane', 'Insane', { dose: 1.8, speed: 1.5, warp: 1.2, trails: 0.85, colorSpeed: 1.5, chroma: 1, bloom: 1.15, switchBars: 16 }]] },
  { key: 'symmetry', type: 'select', label: 'Kaleidoscope', tip: 'Fold the image. Auto uses the folds each scene looks best with (K)', options: [['auto', 'Auto'], ['0', 'Off'], ['1', 'Left–right mirror'], ['2', 'Four-way mirror'], ['3', '3-fold'], ['4', '4-fold'], ['5', '5-fold'], ['6', '6-fold'], ['8', '8-fold'], ['12', '12-fold'], ['16', '16-fold']] },
  { key: 'autoKal', type: 'seg', label: 'Auto folds', str: true, tip: 'How much the Auto Show folds scenes into kaleidoscopes', options: [['off', 'Off'], ['subtle', 'Some'], ['lots', 'Lots']] },
  { key: 'autopilot', type: 'toggle', label: 'Autopilot', tip: 'Move to the next scene on phrases and drops (A)' },
  { key: 'favMode', type: 'seg', label: 'Play', str: true, tip: 'Star scenes below (or press L) to play only your favourites', options: [['all', 'All'], ['favs', '★ Favs']] },
  { sec: 'realms', title: 'Realms', open: true, el: '#grp-realms' },
  { sec: 'feel', title: 'Feel' },
  { key: 'dose', type: 'range', label: 'Energy', min: 0, max: 2, step: 0.01, fmt: (v) => Math.round(v * 100) + '%', tip: 'How hard scenes react to the music (+ and -)' },
  { key: 'reactivity', type: 'range', label: 'Beat pickup', min: 0.3, max: 2.5, step: 0.01, fmt: (v) => v.toFixed(2) + 'x', tip: 'How readily beats and hits are heard in the music, and how far scenes swing with them' },
  { key: 'flashes', type: 'range', label: 'Flashes', min: 0, max: 1, step: 0.01, fmt: (v) => Math.round(v * 100) + '%', tip: 'Flash, kick zoom and snare spin strength. Lower it if flashes are uncomfortable' },
  { key: 'speed', type: 'range', label: 'Speed', min: 0, max: 2.5, step: 0.01, fmt: (v) => v.toFixed(2) + 'x', tip: 'How fast scenes travel and animate' },
  { key: 'motionSmooth', type: 'range', label: 'Smoothness', min: 0, max: 1, step: 0.01, fmt: (v) => Math.round(v * 100) + '%', tip: 'Low snaps to every hit, high glides' },
  { sec: 'look', title: 'Look' },
  { key: 'palette', type: 'select', label: 'Palette', tip: 'Auto morphs with the music (C)', options: [['auto', 'Auto']].concat(PALETTES.map((p, i) => [String(i), p.name])) },
  // the dial is quadratic (fine control near still colours, up to 6x at the end); the default 0.6x sits near a third
  { key: 'colorSpeed', type: 'range', label: 'Colour flow', min: 0, max: 1, step: 0.002, map: (x) => +(6 * x * x).toFixed(3), unmap: (v) => Math.sqrt(clamp(v, 0, 6) / 6), fmt: (v) => (+v).toFixed(2) + 'x', tip: 'How fast colours drift and palettes change' },
  { key: 'saturation', type: 'range', label: 'Saturation', min: 0, max: 1.6, step: 0.01, fmt: (v) => Math.round(v * 100) + '%', tip: '0 is black and white' },
  { key: 'trails', type: 'range', label: 'Trails', min: 0, max: 1, step: 0.01, fmt: (v) => Math.round(v * 100) + '%', tip: 'Glowing streaks behind moving light' },
  { key: 'warp', type: 'range', label: 'Warp', min: 0, max: 1.5, step: 0.01, fmt: (v) => Math.round(v * 100) + '%', tip: 'Liquid heat-haze flow that breathes with the bass' },
  { key: 'bloom', type: 'range', label: 'Glow', min: 0, max: 1.6, step: 0.01, fmt: (v) => Math.round(v * 100) + '%', tip: 'Light bleeding around bright shapes' },
  { key: 'chroma', type: 'range', label: 'Prism', min: 0, max: 1.5, step: 0.01, fmt: (v) => Math.round(v * 100) + '%', tip: 'Prism colour split toward the edges' },
  { sec: 'journey', title: 'Journey' },
  { key: 'journeyMinutes', type: 'select', label: 'No repeats for', tip: 'How long before any scene comes back. Quick tour moves on every scene length', options: [[60, 'One hour'], [120, 'Two hours'], [0, 'Quick tour']] },
  { key: 'switchBars', type: 'seg', label: 'Length', options: [[8, '8'], [16, '16'], [32, '32'], [64, '64']], suffix: 'bars', tip: 'Bars a scene stays before the next phrase change' },
  { key: 'transition', type: 'select', label: 'Transition', tip: 'How one scene turns into the next', options: [['auto', 'Auto']].concat(TRANS) },
  { key: 'transTime', type: 'range', label: 'Blend time', min: 0.3, max: 3, step: 0.01, fmt: (v) => (+v).toFixed(2) + 'x', tip: 'Longer blends scenes for longer' },
  { sec: 'display', title: 'Display' },
  { key: 'perf', type: 'preset', label: 'Quality', tip: MOBILE ? 'Saver: battery and phones. Balanced: adaptive. Max: strong GPUs' : 'Saver: battery. Balanced: adaptive. Max: sharpest picture; holds your screen\'s full resolution and lets the frame rate go as low as about 30 a second on heavy scenes', options: [
    ['saver', 'Saver', { quality: 'low', detail: 0.75 }], ['balanced', 'Balanced', { quality: 'auto', detail: 1 }], ['max', 'Max', { quality: MOBILE ? 'high' : 'max', detail: 1.5 }]] }, // ENGINE v26: max
  { key: 'quality', type: 'select', label: 'Resolution', tip: 'Auto and Max adapt to the frame rate. Max, Native and above also add real detail; the fixed steps above Native ask far more of the GPU. Changing tier rebuilds the scenes in the background', groups: [[MOBILE ? 'Adapts to keep it smooth' : 'Adapts to your PC', [['auto', 'Auto']].concat(MOBILE ? [] : [['max', 'Max']])],
    ['Fixed, lighter than your screen', [['low', 'Low'], ['medium', 'Medium'], ['high', 'High']]],
    // MOBILE: on a phone only Native of the heavy steps (the bigger ones are for recordings on strong PCs and can stall a phone's GPU)
    MOBILE ? ['Full screen resolution (heavy on a phone)', [['ultra', 'Native']]] : ['Fixed, extra detail (heavy)', [['ultra', 'Native'], ['cinema', 'Cinema 1.5x'], ['insane', 'Insane 2x'], ['extreme', 'Extreme 3x'], ['offline', 'Offline 4x']]]] },
  { key: 'detail', type: 'range', label: 'Detail', min: 0.5, max: MOBILE ? 3 : 16, step: 0.25, fmt: (v) => (+v).toFixed(2) + 'x', tip: 'Extra fine pattern and ornament, in the scenes that have it. It multiplies the detail the Resolution step already adds (Native doubles it); the line below shows the result' },
  { key: 'hud', type: 'toggle', label: 'Beat monitor', tip: 'Tempo, beat and spectrum (V)' },
  { type: 'status', label: 'Actual render size' }
];
// v16: essentials remain visible; only the advanced tools use a disclosure.
{
 const byKey=new Map(CONTROLS.filter(c=>c.key).map(c=>[c.key,c]));
 const vibe=byKey.get('vibe');vibe.tip='Five levels of visual energy. Scene duration stays exactly as you choose.';
 vibe.options.unshift(['drift','Drift',{dose:.45,speed:.5,warp:.15,trails:.35,colorSpeed:.25,chroma:.15,bloom:.5}]);
 vibe.options.splice(3,0,['vivid','Vivid',{dose:1.4,speed:1.2,warp:.8,trails:.7,colorSpeed:1,chroma:.7,bloom:1}]);
 vibe.options.forEach(o=>delete o[2].switchBars);
 const symmetry=byKey.get('symmetry');symmetry.tip='Off shows the original scene. Automatic folds each scene only into the patterns that suit it, on musical moments; a number holds that pattern.';symmetry.options[0]=['auto','Automatic'];
 const folds=byKey.get('autoKal');folds.label='Folds';folds.tip='How often Automatic folds a scene into a kaleidoscope';
 const favMode=byKey.get('favMode');favMode.label='Scenes shown';favMode.tip='All scenes, or only the ones you starred (L)';
 const basics=[vibe,
  {key:'sceneDuration',type:'select',label:'Time per scene',tip:'Time before moving to a different scene. Each full cycle visits every scene once.',options:[[30,'30 seconds'],[60,'1 minute'],[90,'90 seconds'],[120,'2 minutes'],[180,'3 minutes'],[300,'5 minutes'],['bars','Musical bars…'],[0,'Stay on this scene']]},
  {...byKey.get('switchBars'),label:'Musical length',tip:'One bar is four beats. At 120 BPM: 8 bars ≈16s, 16 ≈32s, 32 ≈64s, 64 ≈128s.'},
  {key:'cameraMode',type:'seg',str:true,label:'Framing',tip:'Tour shows each scene wide, with short visits closer and further out. Hold keeps your own zoom, even when the scene changes.',options:[['tour','Tour'],['hold','Hold zoom']]},
  symmetry,folds,byKey.get('palette'),byKey.get('perf')];
 // 2026-11-26: Resolution, Detail and the render size line form "Advanced quality", a small group that opens from a toggle
 // beside Quality (closed by default, so the panel is no taller). Quality's buttons show which preset these two match.
 const perf=byKey.get('perf');perf.tip='Saver: battery. Balanced: adapts to keep it smooth. Max: '+(MOBILE?'strong phones':'sharpest picture; holds your screen\'s full resolution and lets the frame rate go as low as about 30 a second on heavy scenes')+'. "advanced" beside it sets Resolution and Detail yourself';
 perf.pressed=(v,vals)=>{const [q,d]=qualityNow();return q===vals.quality&&Math.abs(d-vals.detail)<1e-6;};
 const quality=[byKey.get('quality'),byKey.get('detail'),CONTROLS.find(c=>c.type==='status')];
 const used=new Set(basics.map(c=>c.key).concat(['quality','detail']));used.add('favMode');
 const advanced=CONTROLS.filter(c=>!c.sec&&c.type!=='status'&&!used.has(c.key)&&!['autoKal','autopilot','journeyMinutes'].includes(c.key));
 CONTROLS.splice(0,CONTROLS.length,{sec:'music',title:'',open:true,el:'#grp-music'},{sec:'show',title:'show',open:true},...basics,{sec:'quality',title:'Advanced quality',note:'For strong PCs and for recordings. Saver, Balanced and Max set these two for you; set them yourself and Quality shows your choice instead.',open:false,fold:true},...quality,{sec:'realms',title:'Scenes',open:true,el:'#grp-realms'},favMode,{sec:'advanced',title:'motion, effects & transitions',open:false},...advanced);
}
const ctlRefs = {}, autoTags = {};
function setFill(input) { const mn = +input.min, mx = +input.max; input.style.setProperty('--fill', ((input.value - mn) / (mx - mn) * 100) + '%'); }
// what a control shows: the Auto Show's live choice while it owns the setting, else the person's own value
const shownSetting = (k) => (AUTO_KEYS.includes(k) && autoActive(k) ? E[k] : S[k]);
// a person's change to an Auto setting takes it over at once (autoUpdate would also notice on the next frame)
function touchSetting(k) { if (AUTO_KEYS.includes(k)) { AUTO.seen[k] = S[k]; if (S.autoShow && !AUTO.manual.has(k)) setAutoManual(k, true); } }
function markAutoTag(k) {
  const t = autoTags[k]; if (!t) return;
  const on = !!S.autoShow, man = AUTO.manual.has(k);
  t.hidden = !on; t.dataset.state = man ? 'manual' : 'auto';
  t.textContent = man ? 'manual ↺' : 'auto';
  t.title = man ? 'You set this. Click to give it back to the Auto Show' : 'Chosen by the Auto Show. Change it to take it over';
  t.setAttribute('aria-label', man ? 'Manual. Give ' + k + ' back to the Auto Show' : 'Chosen by the Auto Show');
  t.disabled = !man;
}
// open/closed state of the groups: a per-viewer convenience (every access guarded; defaults when storage is blocked)
const GROUPS_KEY = 'hyperVisualizer.v12.groups';
function readGroups() { try { const o = JSON.parse(localStorage.getItem(GROUPS_KEY) || '{}'); return o && typeof o === 'object' ? o : {}; } catch (e) { return {}; } }
function saveGroups(sec, open) { try { const o = readGroups(); o[sec] = open; localStorage.setItem(GROUPS_KEY, JSON.stringify(o)); } catch (e) { /* storage blocked */ } }
function buildControls() {
  const root = $('#ctlHost'), saved = readGroups(); root.innerHTML = '';
  let host = root;
  CONTROLS.forEach((c) => {
    if (c.fold) { // a small group opened by a toggle in the row above it (Advanced quality: #qMore beside Quality)
      const g = document.createElement('section'); g.className = 'p-group q-group'; g.id = 'grp-' + c.sec;
      const h = document.createElement('h3'), note = document.createElement('p'), body = document.createElement('div');
      h.textContent = c.title; note.className = 'q-note'; note.textContent = c.note; body.className = 'g-body'; g.append(h, note, body);
      g.hidden = !(c.sec in saved ? !!saved[c.sec] : !!c.open);
      root.appendChild(g); host = body; return;
    }
    if (c.sec) {
      let g = c.el ? $(c.el) : null;
      if (!g) {
        g = document.createElement('details'); g.className = 'p-group'; g.id = 'grp-' + c.sec; g.dataset.sec = c.sec;
        const sum = document.createElement('summary'); sum.textContent = c.title;
        const body = document.createElement('div'); body.className = 'g-body'; g.append(sum, body);
      }
      if(c.sec!=='advanced'){
        const flat=document.createElement('section');flat.className='p-group flat-group';flat.id='grp-'+c.sec;
        if(c.title){const title=document.createElement('h3');title.textContent=c.title;flat.appendChild(title);}
        flat.appendChild(g.querySelector('.g-body'));g.remove();g=flat;
      }
      g.open = c.sec in saved ? !!saved[c.sec] : !!c.open;
      g.addEventListener('toggle', () => saveGroups(c.sec, g.open));
      root.appendChild(g); host = g.querySelector('.g-body'); return;
    }
    if (c.type === 'status') { const d = document.createElement('p'); d.id = 'renderInfo'; d.className = 'render-info'; d.setAttribute('aria-label', c.label); host.appendChild(d); return; }
    const row = document.createElement('div'); row.className = 'ctl t-' + c.type; row.dataset.key = c.key;
    const id = 'ctl-' + c.key;
    const head = document.createElement('div'); head.className = 'ctl-head';
    const lab = document.createElement('label'); lab.textContent = c.label; lab.htmlFor = id; head.appendChild(lab);
    if (AUTO_KEYS.includes(c.key)) {
      const tag = document.createElement('button'); tag.type = 'button'; tag.className = 'auto-tag'; autoTags[c.key] = tag;
      tag.addEventListener('click', () => { setAutoManual(c.key, false); refreshControls(); toast(c.label + ': back to auto'); });
      head.appendChild(tag);
    }
    row.appendChild(head);
    let el;
    const changed = () => { touchSetting(c.key); saveSettings(); onSetting(c.key); };
    if (c.type === 'range') {
      const out = document.createElement('output'); out.htmlFor = id;
      el = document.createElement('input'); el.type = 'range'; el.id = id; el.min = c.min; el.max = c.max; el.step = c.step;
      // c.map/c.unmap: a perceptual dial position <-> the stored setting (identity for most controls)
      const toS = c.map || ((x) => x), toEl = c.unmap || ((v) => v);
      el.addEventListener('input', () => { S[c.key] = toS(+el.value); out.textContent = c.fmt(S[c.key]); setFill(el); changed(); markAutoTag(c.key); });
      ctlRefs[c.key] = () => { const v = shownSetting(c.key); if (document.activeElement !== el || !autoActive(c.key)) el.value = toEl(v); out.textContent = c.fmt(v); setFill(el); markAutoTag(c.key); };
      row.append(el, out);
    } else if (c.type === 'toggle') {
      el = document.createElement('button'); el.className = 'switch'; el.id = id; el.setAttribute('role', 'switch');
      el.addEventListener('click', () => { S[c.key] = !shownSetting(c.key); ctlRefs[c.key](); changed(); markAutoTag(c.key); });
      ctlRefs[c.key] = () => { el.setAttribute('aria-checked', String(!!shownSetting(c.key))); markAutoTag(c.key); };
      row.appendChild(el);
    } else if (c.type === 'select') {
      el = document.createElement('select'); el.id = id;
      const opt = (to, [v, t]) => { const o = document.createElement('option'); o.value = v; o.textContent = t; to.appendChild(o); };
      if (c.groups) c.groups.forEach(([label, list]) => { const g = document.createElement('optgroup'); g.label = label; list.forEach((x) => opt(g, x)); el.appendChild(g); });
      else c.options.forEach((x) => opt(el, x));
      el.addEventListener('change', () => { S[c.key] = el.value; changed(); markAutoTag(c.key); });
      ctlRefs[c.key] = () => { el.value = String(shownSetting(c.key)); markAutoTag(c.key); };
      row.appendChild(el);
    } else if (c.type === 'preset') {
      el = document.createElement('div'); el.className = 'seg'; el.id = id; el.setAttribute('role', 'group'); el.setAttribute('aria-label', c.label);
      c.options.forEach(([v, t, vals]) => {
        const b = document.createElement('button'); b.textContent = t; b.dataset.v = v; b._vals = vals;
        b.addEventListener('click', () => { applyPreset(c.key, v, vals); saveSettings(); refreshControls(); toast(c.label + ': ' + t); });
        el.appendChild(b);
      });
      // c.pressed: a preset that shows what the settings it sets really are (Quality), else the remembered choice
      ctlRefs[c.key] = () => { el.querySelectorAll('button').forEach((b) => b.setAttribute('aria-pressed', String(c.pressed ? c.pressed(b.dataset.v, b._vals) : S[c.key] === b.dataset.v))); if (c.key === 'perf') markQuality(); };
      row.appendChild(el);
    } else if (c.type === 'seg') {
      const out = document.createElement('output');
      el = document.createElement('div'); el.className = 'seg'; el.id = id; el.setAttribute('role', 'group'); el.setAttribute('aria-label', c.label);
      c.options.forEach(([v, t]) => {
        const b = document.createElement('button'); b.textContent = t; b.dataset.v = v; b.setAttribute('aria-label', t + ' ' + (c.suffix || ''));
        b.addEventListener('click', () => { S[c.key] = v; ctlRefs[c.key](); changed(); markAutoTag(c.key); });
        el.appendChild(b);
      });
      // the output shows a value only when it is not one of the buttons (the Auto Show's realm lengths: 24, 40, 48 ...)
      ctlRefs[c.key] = () => {
        const v = shownSetting(c.key); let hit = false;
        el.querySelectorAll('button').forEach((b) => { const on = c.str ? b.dataset.v === String(v) : Number(b.dataset.v) === Number(v); hit = hit || on; b.setAttribute('aria-pressed', String(on)); });
        out.textContent = c.suffix && !hit ? v + ' ' + c.suffix : ''; markAutoTag(c.key);
      };
      row.append(el, out);
    }
    if (c.tip) row.title = c.tip;
    // MOBILE: a touch screen never shows the hover hint; tapping the control's name shows it under the row instead
    if (MOBILE && c.tip) {
      const tip = document.createElement('p'); tip.className = 'ctl-tip'; tip.textContent = c.tip; row.appendChild(tip);
      lab.addEventListener('click', (e) => { e.preventDefault(); row.classList.toggle('tip-open'); });
    }
    host.appendChild(row);
    if (c.key === 'perf') addQualityToggle(head);
    ctlRefs[c.key]();
  });
  markQuality();
}
/* Quality and Advanced quality (2026-11-26). Quality's buttons light up only when Resolution and Detail are what that
   preset sets; otherwise none is lit and the toggle beside "Quality" names the person's own choice ("Native",
   "Auto · 2x"). Picking a preset sets both, and the group shows them. Nothing is stored differently (S.perf stays). */
const QUALITY_NAMES = { auto: 'Auto', low: 'Low', medium: 'Medium', high: 'High', max: 'Max', ultra: 'Native', cinema: 'Cinema 1.5x', insane: 'Insane 2x', extreme: 'Extreme 3x', offline: 'Offline 4x' };
// what the engine renders with: the Auto Show's choice (Auto, 1x) while it owns the setting, else the person's own
function qualityNow() { return [autoActive('quality') ? 'auto' : String(S.quality), autoActive('detail') ? 1 : Number(S.detail)]; }
const fmtDetail = (d) => String(+(+d).toFixed(2)) + 'x';
function qualitySummary() {
  const [q, d] = qualityNow(), c = CONTROLS.find((x) => x.key === 'perf'), p = c && c.options.find((o) => c.pressed(o[0], o[2]));
  return p ? p[1] : (QUALITY_NAMES[q] || q) + (Math.abs(d - 1) > 1e-6 ? ' · Detail ' + fmtDetail(d) : '');
}
function addQualityToggle(head) {
  const t = document.createElement('button'); t.type = 'button'; t.id = 'qMore'; t.className = 'q-more'; t.setAttribute('aria-controls', 'grp-quality');
  t.addEventListener('click', () => { const g = $('#grp-quality'); if (!g) return; g.hidden = !g.hidden; saveGroups('quality', !g.hidden); markQuality(); if (!g.hidden) g.scrollIntoView({ block: 'nearest' }); });
  head.appendChild(t);
}
function markQuality() {
  const t = $('#qMore'), g = $('#grp-quality'); if (!t || !g) return;
  const c = CONTROLS.find((x) => x.key === 'perf'), [q, d] = qualityNow(), preset = c.options.some((o) => c.pressed(o[0], o[2]));
  t.textContent = preset ? 'advanced' : (QUALITY_NAMES[q] || q) + (Math.abs(d - 1) > 1e-6 ? ' · ' + fmtDetail(d) : '');
  t.dataset.custom = preset ? '' : '1'; t.setAttribute('aria-expanded', String(!g.hidden));
  t.title = (preset ? 'Advanced quality: Resolution and Detail' : 'Your own quality: Resolution ' + (QUALITY_NAMES[q] || q) + ', Detail ' + fmtDetail(d)) + (g.hidden ? ' (show)' : ' (hide)');
  t.setAttribute('aria-label', 'Advanced quality' + (preset ? '' : ', now ' + t.textContent));
}
// presets: Vibe and Performance. With Auto Show on, Vibe sets only Energy and Speed and flavours the show
// (S.vibe scales its effects and realm length); Performance's Balanced hands resolution and detail back to Auto.
function applyPreset(key, v, vals) {
  S[key] = v;
  if (key === 'vibe' && S.autoShow) { S.dose = vals.dose; S.speed = vals.speed; return; }
  if (key === 'perf' && v === 'balanced' && S.autoShow) { Object.assign(S, vals); ['quality', 'detail'].forEach((k) => setAutoManual(k, false)); onSetting('quality'); return; }
  Object.assign(S, vals); Object.keys(vals).forEach(touchSetting);
  if ('quality' in vals) { renderSettingsChosen = true; onSetting('quality'); }
}
// the Auto Show switch (panel hero + top bar pill), its manual summary and "give everything back"
function markAutoShow() {
  const on = !!S.autoShow, n = AUTO.manual.size;
  document.querySelectorAll('[data-autoshow]').forEach((b) => b.setAttribute('aria-pressed', String(on)));
  const st = $('#autoState'); if (st) st.textContent = on ? 'on' : 'off';
  const back = $('#autoAllBack'); if (back) {back.hidden=!(on&&n);back.title='Return '+n+' custom effect settings to Auto Show';}
  document.body.classList.toggle('auto-show', on);
}
AUTO.listeners.push(() => { markAutoShow(); Object.keys(autoTags).forEach(markAutoTag); });
function refreshControls() { $('#liveFold').textContent = 'Kaleidoscope · ' + foldLabel(S.symmetry); Object.keys(ctlRefs).forEach((k) => ctlRefs[k]()); markAutoShow();
 rowVisibility();
}
// rows that only apply in one state stay out of the way otherwise (v21: also at start-up, and the Folds amount)
function rowVisibility(){
 const row=document.querySelector('[data-key="switchBars"]');if(row)row.hidden=S.sceneDuration!=='bars';
 const fr=document.querySelector('[data-key="autoKal"]');if(fr)fr.hidden=S.symmetry!=='auto';
}
function toggleFavourite(key) {
  const on = !S.favs.includes(key); S.favs = on ? S.favs.concat([key]) : S.favs.filter((k) => k !== key); saveSettings();
  document.querySelectorAll('.realm-chip').forEach((b) => { const R = REALMS[Number(b.dataset.ri)]; if (R && R.key === key) { b.nextElementSibling.setAttribute('aria-pressed', String(on)); } });
  const R = REALMS.find((x) => x.key === key); toast((R ? R.name : key) + (on ? ' is a favourite' : ' is no longer a favourite'));
}
document.querySelectorAll('[data-autoshow]').forEach((b) => b.addEventListener('click', () => { setAutoShow(!S.autoShow); refreshControls(); }));
$('#autoAllBack').addEventListener('click', () => { setAutoShow(true, true); refreshControls(); toast('Every setting is back in the Auto Show'); });
function onSetting(k) {
  if(k==='sceneDuration'||k==='switchBars'){D.realmTime=0;D.realmBars=0;refreshControls();}
  if(k==='cameraMode'){AUTOZ.dur=0;AUTOZ.q.length=0;AUTOZ.armed=null;AUTOZ.kind='';PTR.zoomT=PTR.zoom;ZOOMS.v=0;AUTOZ.key=null;AUTOZ.visit=null;AUTOZ.userT=-1e9;}
  if(k==='symmetry'&&S.symmetry==='auto'){setAutoManual('symmetry',false);}
  if(k==='symmetry'){if(D.cur&&!D.nxt)D.cur.kal=autoKalPlan(D.cur);}

  if (k === 'quality' || k === 'detail') { renderSettingsChosen = true; if (ctlRefs.perf) ctlRefs.perf(); }
  if (k === 'hud') $('#hud').hidden = !S.hud;
  if (k === 'quality') { Q.realmScale = REALMS.map(() => null); Q.lastScale = MOBILE ? MOBILE_START_BUDGET : AUTO_START; Q.lastRi = Q.sampleRi = -1; Q.failedRequest = null; }
  if (k === 'palette' && S.palette === 'auto') nextPalette(2);
  if (k === 'favMode' && D.cur) { D.bag = []; refillRealmBag(D.cur.ri); D.upcoming = null; } // the new playlist starts now
  if (k === 'autoKal' && D.cur && !D.nxt) D.cur.kal = autoKalPlan(D.cur);
}

/* transport */
const $play = $('#playBtn'), $prev = $('#prevBtn'), $next = $('#nextBtn'), $seek = $('#seek');
const PLAY_SVG = '<path d="M8 5v14l11-7z"/>', PAUSE_SVG = '<path d="M7 5h4v14H7zm6 0h4v14h-4z"/>', STOP_SVG = '<path d="M6 6h12v12H6z"/>';
function fmtTime(s) { if (!isFinite(s) || s < 0) s = 0; const m = Math.floor(s / 60); return m + ':' + String(Math.floor(s % 60)).padStart(2, '0'); }
function updateTransport() {
  const mode = AU.mode;
  const picker = $('#sourcePicker');
  picker.options[0].textContent = ({file:'Files',mic:'Mic',tab:'PC audio',visual:'Silent'})[mode] || 'Source'; picker.value = '';
  const currentSource = Array.from(picker.options).find((option) => option.value === mode);
  picker.querySelector('[data-current]')?.removeAttribute('data-current');
  if (currentSource) currentSource.dataset.current = '';
  const icon = $('#playIcon');
  const multi = mode === 'file' && AU.list.length > 1;
  $prev.disabled = !multi; $next.disabled = !multi;
  $seek.disabled = mode !== 'file' || AU.loading;
  if (mode !== 'file' || AU.loading) { $seek.value = 0; setFill($seek); }
  else if (isFinite(AU.pl.duration)) { $('#tDur').textContent = fmtTime(AU.pl.duration); $('#tCur').textContent = fmtTime(AU.pl.currentTime); }
  if (mode === 'file') {
    const tr = AU.list[AU.idx];
    $('#trackName').textContent = tr ? tr.name : 'Track';
    $('#srcLabel').textContent = (MUSIC.key === 'all' ? '' : MUSIC.label(MUSIC.key) + ' · ') + (AU.idx + 1) + ' / ' + AU.list.length;
    $play.disabled = AU.loading;
    icon.innerHTML = AU.pl.paused ? PLAY_SVG : PAUSE_SVG;
    $play.setAttribute('aria-label', AU.pl.paused ? 'Play' : 'Pause');
  } else if (mode === 'visual') { // silent mode: no sound, a built-in beat drives the picture
    $('#trackName').textContent = AU.list.length ? 'Silent mode' : 'Silent mode · no music yet';
    $('#srcLabel').textContent = 'no sound';
    $play.disabled = false; icon.innerHTML = STOP_SVG; $play.setAttribute('aria-label', 'Stop silent mode'); $('#tDur').textContent = 'loop';
  } else if (mode === 'mic' || mode === 'tab') {
    $('#trackName').textContent = mode === 'mic' ? 'Microphone input' : 'Shared audio' + (AU.captureLabel ? ': ' + AU.captureLabel : '');
    $('#srcLabel').textContent = 'Live';
    $play.disabled = false; icon.innerHTML = STOP_SVG; $play.setAttribute('aria-label', 'Stop listening');
  } else {
    const n = AU.list.length;
    $('#trackName').textContent = n ? 'Your music · ' + n + (n > 1 ? ' songs' : ' song') : 'No music yet';
    $('#srcLabel').textContent = n ? 'press play' : MOBILE ? 'Add songs with Files' : 'Drop audio files anywhere'; // MOBILE: a phone cannot drop files
    $play.disabled = false; icon.innerHTML = PLAY_SVG; $play.setAttribute('aria-label', 'Play');
    $('#tCur').textContent = '0:00'; $('#tDur').textContent = '0:00';
  }
  $('#trackName').title = $('#trackName').textContent;
  // no music yet: a small invitation in the dock (it fades with the rest of the interface while the show runs)
  const invite = !AU.list.length && (mode === 'visual' || mode === 'none');
  $('#srcInvite').hidden = !invite; $('#srcLabel').hidden = invite;
  renderQueue(); renderSplashMusic();
}
// the line under "enter": what pressing it will do
function renderSplashMusic() {
  const el = $('#spMusic'); if (!el) return;
  const n = AU.list.length;
  el.textContent = SAVED_MUSIC.state === 'loading' ? 'loading your music…' : n ? 'play ' + MUSIC.label(MUSIC.key) + ' · ' + n + (n > 1 ? ' songs' : ' song') : 'no music yet · enter in silent mode';
}
// "enter" (and Space on the enter screen): his music if there is any, else the bundled song if one is ever added, else
// the picture in silent mode with an invitation to add music. The click itself unlocks sound (AU.init inside it).
function enterShow() {
  stoneRing?.press();
  if (MOBILE) LOST.intent = 'enter';
  AU.init();
  Promise.resolve(SAVED_MUSIC.ready).then(() => startWhenReady(() => {
    hideSplash();
    if (AU.mode !== 'none') return; // something already started (a drop, the mic)
    if (AU.list.length) { AU.playIndex(AU.idx >= 0 ? AU.idx : S.plShuffle ? Math.floor(Math.random() * AU.list.length) : 0, true); return; }
    const song = bundledSong();
    if (song) AU.addFiles([song], { keep: false }); else startSilent(true);
  }));
}
function startSilent(invite) {
  AU.startVisual();
  if (invite) toast('Silent mode · add songs in the music library', 3600);
}
function togglePlay() {
  if (AU.ctx && AU.ctx.state === 'suspended') AU.ctx.resume();
  const m = AU.mode;
  if (m === 'file') { if (AU.loading) return; if (AU.pl.paused) AU.pl.play().catch(() => {}); else AU.pl.pause(); }
  else if (m === 'mic' || m === 'tab' || m === 'visual') { AU.stopAll(); updateTransport(); }
  else if (AU.list.length) AU.playIndex(AU.idx < 0 ? 0 : AU.idx);
  else startSilent(false);
}
function chooseSource(src) {
  if (src === 'visual') { if (AU.mode === 'visual') { AU.stopAll(); updateTransport(); } else AU.startVisual(); }
  else if (src === 'file') $('#fileInput').click();
  else AU.startCapture(src);
}
$play.addEventListener('click', togglePlay);
$prev.addEventListener('click', () => AU.nextTrack(-1));
$next.addEventListener('click', () => AU.nextTrack(1));
$seek.addEventListener('input', () => { if (AU.mode === 'file' && isFinite(AU.pl.duration)) AU.pl.currentTime = $seek.value / 1000 * AU.pl.duration; });
$('#volume').value = S.volume; setFill($('#volume'));
$('#volume').addEventListener('input', (e) => { S.volume = +e.target.value; setFill(e.target); if (AU.out) AU.out.gain.value = S.volume; saveSettings(); });
/* Credit icons, shared by the drawer and the enter screen. */
const ICON = {
  coffee: '<path d="M4 9h13v1.500h1.200a2.800 2.800 0 0 1 0 5.600H16.400A5 5 0 0 1 12 19H9a5 5 0 0 1-5-5zm13 3.300v2h1.200a1 1 0 0 0 0-2zM7 3.500h1.500V7H7zm3.250 0h1.500V7h-1.500zm3.250 0H15V7h-1.500zM3 20.500h15V22H3z"/>',
  github: '<path d="M12 .297c-6.630 0-12 5.373-12 12 0 5.303 3.438 9.800 8.205 11.385.600.113.820-.258.820-.577 0-.285-.010-1.040-.015-2.040-3.338.724-4.042-1.610-4.042-1.610C4.422 18.070 3.633 17.700 3.633 17.700c-1.087-.744.084-.729.084-.729 1.205.084 1.838 1.236 1.838 1.236 1.070 1.835 2.809 1.305 3.495.998.108-.776.417-1.305.760-1.605-2.665-.300-5.466-1.332-5.466-5.930 0-1.310.465-2.380 1.235-3.220-.135-.303-.540-1.523.105-3.176 0 0 1.005-.322 3.300 1.230.960-.267 1.980-.399 3-.405 1.020.006 2.040.138 3 .405 2.280-1.552 3.285-1.230 3.285-1.230.645 1.653.240 2.873.120 3.176.765.840 1.230 1.910 1.230 3.220 0 4.610-2.805 5.625-5.475 5.920.420.360.810 1.096.810 2.220 0 1.606-.015 2.896-.015 3.286 0 .315.210.690.825.570C20.565 22.092 24 17.592 24 12.297c0-6.627-5.373-12-12-12"/>',
  shroom: '<path fill-rule="evenodd" d="M12 2.500c-5.200 0-9.500 3.700-9.500 8 0 .800.600 1.300 1.400 1.300h16.200c.800 0 1.400-.500 1.400-1.300 0-4.300-4.300-8-9.500-8zM8.200 6.300a1.500 1.500 0 1 1 0 3 1.500 1.500 0 0 1 0-3zm6-1.300a1.900 1.900 0 1 1 0 3.800 1.900 1.900 0 0 1 0-3.800zM9.300 13.300h5.400l.900 6.300c.200 1.100-.600 1.900-1.700 1.900h-3.800c-1.100 0-1.900-.800-1.700-1.900z"/>'
};
const svgIcon = (name) => '<svg viewBox="0 0 24 24" aria-hidden="true">' + ICON[name] + '</svg>';
// Only build visible rows while the library is open. The player remains on
// its current collection while the listener browses, searches or edits.
const PL = { key: 'all', tab: 'all', rev: -1, limit: 80, editing: false, rows: [], built: false };
const $library = $('#library');
function browseMusic(key, tab) {
  PL.key = key;
  PL.tab = tab || (key === 'all' ? 'all' : key.startsWith('a:') ? 'albums' : 'playlists');
  PL.editing = false;
  PL.limit = 80;
  $('#libSearch').value = '';
  renderQueue(true);
  $('#plList').scrollTop = 0;
}
function toggleLibrary() {
  if ($library.open) { $library.close(); return; }
  $library.showModal();
  browseMusic(MUSIC.key);
}
function editMusic(action, track) {
  const dialog = $('#musicEdit'), form = $('#editForm'), name = $('#editName'), list = $('#editList');
  const p = MUSIC.playlist(PL.key), add = action === 'add', create = action === 'new';
  const titles = { new: 'new playlist', rename: 'rename playlist', add: 'add to playlist', delete: 'delete playlist?', clear: 'clear library?', remove: 'remove song?' };
  $('#editTitle').textContent = titles[action];
  const note = $('#editNote');
  note.textContent = action === 'clear' ? 'Remove every song from this browser and empty all playlists?'
    : action === 'delete' ? 'Delete “' + p.name + '”? Your songs stay in the library.'
    : action === 'remove' ? 'Remove “' + track.name + '” from this browser and all playlists?'
    : add ? track.name : '';
  note.hidden = !note.textContent;
  list.hidden = !add;
  list.replaceChildren();
  if (add) {
    for (const entry of MUSIC.playlists) {
      const has = entry.ids.includes(track.id);
      const opt = new Option(entry.name + (has ? ' · added' : ''), entry.key);
      opt.disabled = has;
      list.add(opt);
    }
    list.add(new Option('+ new playlist', ''));
    list.selectedIndex = [...list.options].findIndex((o) => !o.disabled);
  }
  name.value = action === 'rename' ? p.name : '';
  name.oninput = () => name.setCustomValidity('');
  list.onchange = () => {
    name.hidden = !(create || action === 'rename' || (add && !list.value));
    name.required = !name.hidden;
    name.disabled = name.hidden;
    name.setCustomValidity('');
  };
  list.onchange();
  const ok = $('#editSave');
  ok.textContent = ({ new: 'create', rename: 'save', add: 'add', remove: 'remove', clear: 'clear library', delete: 'delete' })[action];
  ok.classList.toggle('danger', !add && name.hidden);
  form.onsubmit = (e) => {
    e.preventDefault();
    const value = name.value.trim();
    if (!name.hidden && (!value || MUSIC.playlists.some((x) => (action !== 'rename' || x !== p) && x.name.toLowerCase() === value.toLowerCase()))) {
      name.setCustomValidity(value ? 'That name is already in use.' : 'Enter a playlist name.');
      name.reportValidity(); return;
    }
    dialog.close();
    if (action === 'clear') { AU.clearList(); browseMusic('all'); return; }
    if (action === 'remove') { MUSIC.remove(track); return; }
    if (action === 'delete') {
      MUSIC.playlists.splice(MUSIC.playlists.indexOf(p), 1);
      MUSIC.changed();
      browseMusic(MUSIC.playlists[0]?.key || 'all');
      return;
    }
    if (action === 'rename') { p.name = value; MUSIC.changed(); return; }
    let target = MUSIC.playlist(list.value);
    if (!target) {
      target = { key: 'p:' + crypto.getRandomValues(new Uint32Array(2)).join('-'), name: value, ids: [] };
      MUSIC.playlists.push(target);
    }
    if (add) {
      if (!target.ids.includes(track.id)) target.ids.push(track.id);
      toast('Added to ' + target.name);
    }
    MUSIC.changed();
    if (create) { browseMusic(target.key); $('#plMembers').click(); }
  };
  dialog.showModal();
  if (!name.hidden) { name.focus(); name.select(); }
  else (add ? list : $('#editCancel')).focus();
}
function buildQueueTools() {
  if (PL.built) return;
  PL.built = true;
  $('#libBtn').onclick = $('#panelLibrary').onclick = toggleLibrary;
  $('#libClose').onclick = () => $library.close();
  $('#editCancel').onclick = () => $('#musicEdit').close();
  $('#plShuffle').onclick = () => { S.plShuffle = !S.plShuffle; AU.bag = null; saveSettings(); renderQueue(); };
  $('#plRepeat').onclick = () => { S.plRepeat = { all: 'one', one: 'off', off: 'all' }[S.plRepeat]; saveSettings(); renderQueue(); };
  $('#plFolder').onclick = () => $('#folderInput').click();
  $('#plAdd').onclick = $('#panelAdd').onclick = () => $('#fileInput').click();
  $('#plNew').onclick = () => editMusic('new');
  $('#plRename').onclick = () => editMusic('rename');
  $('#plDelete').onclick = () => editMusic('delete');
  $('#plClear').onclick = () => editMusic('clear');
  const moveSet = (d) => {
    const sets = MUSIC.playlists, i = sets.indexOf(MUSIC.playlist(PL.key));
    if (i < 0 || !sets[i + d]) return;
    sets.splice(i + d, 0, sets.splice(i, 1)[0]);
    SAVED_MUSIC.order();
    renderQueue(true);
    $('#libSelect').focus();
  };
  $('#plUp').onclick = () => moveSet(-1);
  $('#plDown').onclick = () => moveSet(1);
  for (const b of $library.querySelectorAll('[data-tab]')) b.onclick = () => browseMusic('', b.dataset.tab);
  $('#libSelect').onchange = (e) => browseMusic(e.target.value);
  $('#libSearch').oninput = () => { PL.limit = 80; renderQueue(true); $('#plList').scrollTop = 0; };
  $('#libMore').onclick = () => {
    const first = PL.limit;
    PL.limit += 80;
    renderQueue(true);
    $('#plList').children[first]?.querySelector('button').focus();
  };
  $('#plMembers').onclick = () => {
    PL.editing = !PL.editing;
    $('#libSearch').value = '';
    PL.limit = 80;
    renderQueue(true);
  };
  const play = (track) => {
    if (!track || !AU.init()) return;
    const key = PL.key;
    startWhenReady(() => { hideSplash(); MUSIC.sync(key, track); });
  };
  $('#libPlay').onclick = () => play(MUSIC.tracks(PL.key)[0]);
  $('#libPause').onclick = togglePlay;
  $('#libCurrent').onclick = () => {
    browseMusic(MUSIC.key);
    if (AU.idx >= PL.limit) { $('#libSearch').value = AU.cur.name; renderQueue(true); }
    $('#plList .now button')?.focus();
  };
  const ol = $('#plList');
  function move(from, to) {
    const a = PL.rows[from], b = PL.rows[to];
    if (!a || !b || a === b) return;
    const tracks = MUSIC.tracks(PL.key);
    if (to >= PL.limit) PL.limit += 80;
    MUSIC.move(PL.key, tracks.indexOf(a), tracks.indexOf(b));
    ol.children[to]?.querySelector('button').focus();
  }
  ol.onclick = (e) => {
    const li = e.target.closest('li'), button = e.target.closest('button');
    if (!li || !button) return;
    const i = +li.dataset.i, track = PL.rows[i], p = MUSIC.playlist(PL.key);
    if (button.dataset.d) { move(i, i + Number(button.dataset.d)); return; }
    if (button.classList.contains('pl-plus')) { editMusic('add', track); return; }
    const remove = button.classList.contains('pl-x');
    if (p && (remove || PL.editing)) {
      const at = p.ids.indexOf(track.id);
      if (at < 0) p.ids.push(track.id); else p.ids.splice(at, 1);
      MUSIC.changed();
      (ol.children[i] || ol.lastElementChild)?.querySelector('button').focus({ preventScroll: true });
    } else if (remove) editMusic('remove', track);
    else play(track);
  };
  let from = -1;
  const resetDrag = () => {
    from = -1;
    ol.querySelectorAll('.dragging,.drop-before,.drop-after').forEach((li) => li.classList.remove('dragging', 'drop-before', 'drop-after'));
  };
  ol.ondragstart = (e) => {
    const li = e.target.closest('li[draggable=true]');
    if (!li) return;
    from = +li.dataset.i;
    li.classList.add('dragging');
    e.dataTransfer.effectAllowed = 'move';
    e.dataTransfer.setData('text/plain', li.textContent);
  };
  ol.ondragover = (e) => {
    const li = e.target.closest('li');
    if (from < 0 || !li) return;
    e.preventDefault();
    ol.querySelectorAll('.drop-before,.drop-after').forEach((x) => x.classList.remove('drop-before', 'drop-after'));
    li.classList.add(+li.dataset.i > from ? 'drop-after' : 'drop-before');
  };
  ol.ondrop = (e) => {
    if (from < 0) return;
    e.preventDefault(); e.stopPropagation();
    const li = e.target.closest('li'), i = from;
    resetDrag();
    if (li) move(i, +li.dataset.i);
  };
  ol.ondragend = resetDrag;
  $('#srcInvite').addEventListener('click', (e) => { const b = e.target.closest('[data-src]'); if (b) chooseSource(b.dataset.src); });
  const fav = $('#ctl-favMode'), favRow = document.querySelector('[data-key="favMode"]'), sh = document.querySelector('#grp-realms h3');
  if (fav && favRow && sh) { const w = document.createElement('span'); w.className = 'h-tools'; fav.title = favRow.title; w.appendChild(fav); sh.appendChild(w); favRow.hidden = true; }
}
function renderMusicRows() {
  const sel = $('#libSelect'), albums = PL.tab === 'albums', playlists = PL.tab === 'playlists';
  const sets = albums ? [...new Set(MUSIC.all.map((t) => t.album))].sort((a, b) => a.localeCompare(b)).map((name) => ({ name, key: 'a:' + name }))
    : playlists ? MUSIC.playlists : [];
  for (const b of $library.querySelectorAll('[data-tab]')) b.setAttribute('aria-pressed', String(PL.tab === b.dataset.tab));
  $('#libSets').hidden = !sets.length;
  sel.replaceChildren();
  for (const s of sets) sel.add(new Option(s.name, s.key));
  sel.setAttribute('aria-label', albums ? 'Choose album' : 'Choose playlist');
  PL.key = sets.some((s) => s.key === PL.key) ? PL.key : sets[0]?.key || (PL.tab === 'all' ? 'all' : '');
  sel.value = PL.key;
  const p = MUSIC.playlist(PL.key), at = sets.indexOf(p);
  for (const id of ['#plRename', '#plDelete', '#plUp', '#plDown', '#plMembers']) $(id).hidden = !p;
  $('#plUp').disabled = at <= 0; $('#plDown').disabled = at === sets.length - 1;
  if (!p) PL.editing = false;
  const tracks = MUSIC.tracks(PL.key), q = $('#libSearch').value.trim().toLowerCase();
  const rows = PL.rows = (PL.editing ? MUSIC.all : tracks).filter((t) => !q || (t.name + ' ' + t.album).toLowerCase().includes(q));
  $('#libActions').hidden = !PL.key;
  $('#libPlay').textContent = albums ? 'play album' : p ? 'play playlist' : 'play all';
  $('#libPlay').disabled = !tracks.length || PL.editing;
  $('#plMembers').textContent = PL.editing ? 'done' : 'edit songs';
  $('#plMembers').setAttribute('aria-pressed', String(PL.editing));
  $('#plCount').textContent = PL.editing ? 'choose songs · ' + tracks.length + ' selected' :
    (q ? rows.length + ' matches · ' : '') + tracks.length + (tracks.length === 1 ? ' song' : ' songs');
  $('#plClear').hidden = !MUSIC.all.length || PL.tab !== 'all';
  $('#libMore').hidden = rows.length <= PL.limit;
  const empty = $('#plEmpty');
  empty.hidden = !!rows.length;
  empty.textContent = q ? 'no matches in this collection' : playlists && !p ? 'choose + new playlist to start one'
    : p && !PL.editing ? 'choose edit songs to fill this playlist' : MOBILE ? 'choose + songs to add music' : 'drop songs or folders anywhere';
  const frag = document.createDocumentFragment(), members = new Set(p?.ids);
  rows.slice(0, PL.limit).forEach((t, i) => {
    const li = document.createElement('li');
    li.dataset.i = i; li.draggable = !PL.editing && !q && rows.length > 1;
    const button = (cls, text, label) => {
      const b = document.createElement('button');
      b.className = cls; b.textContent = text; b.title = label;
      b.setAttribute('aria-label', label);
      li.append(b); return b;
    };
    const main = button('pl-t', '', (PL.editing ? 'Toggle ' : 'Play ') + t.name + ' · ' + t.album);
    const title = document.createElement('span'), sub = document.createElement('small');
    title.textContent = t.name; sub.textContent = t.album;
    main.append(title, sub);
    if (PL.editing) main.setAttribute('aria-pressed', String(members.has(t.id)));
    else {
      if (li.draggable) {
        const up = button('pl-mv', '↑', 'Move up · ' + t.name), down = button('pl-mv', '↓', 'Move down · ' + t.name);
        up.dataset.d = -1; down.dataset.d = 1; up.disabled = i === 0; down.disabled = i === rows.length - 1;
      }
      button('pl-plus', '+', 'Add to playlist · ' + t.name);
      button('pl-x', '×', (p ? 'Remove from playlist · ' : 'Remove from library · ') + t.name);
    }
    frag.append(li);
  });
  const focusedRow = document.activeElement.closest('#plList li');
  const activeButton = document.activeElement.className;
  $('#plList').replaceChildren(frag);
  if (focusedRow) {
    const li = $('#plList').children[+focusedRow.dataset.i] || $('#plList').lastElementChild;
    (li?.getElementsByClassName(activeButton)[0] || li?.firstChild || $('#libClose')).focus({ preventScroll: true });
  }
}
function renderQueue(force) {
  buildQueueTools();
  const n = MUSIC.all.length;
  $('#panelLibrary').textContent = 'music library' + (n ? ' · ' + n : '');
  renderMusicStore();
  if (!$library.open) return;
  if (force || PL.rev !== AU.rev) { PL.rev = AU.rev; renderMusicRows(); }
  const current = AU.mode === 'file' && AU.cur;
  const old = $('#plList li.now');
  if (old) { old.classList.remove('now'); old.firstChild.removeAttribute('aria-current'); }
  const li = current && !PL.editing && $('#plList').children[PL.rows.indexOf(current)];
  if (li) { li.classList.add('now'); li.firstChild.setAttribute('aria-current', 'true'); }
  $('#libPlayer').hidden = !current;
  if (current) {
    $('#libPause').textContent = AU.pl.paused ? 'play' : 'pause';
    $('#libPause').disabled = AU.loading;
    $('#libCurrent').textContent = MUSIC.label(MUSIC.key) + '  ·  ' + current.name;
  }
  $('#plShuffle').setAttribute('aria-pressed', String(S.plShuffle));
  $('#plRepeat').setAttribute('aria-pressed', String(S.plRepeat !== 'off'));
  $('#plRepeat').textContent = 'repeat ' + S.plRepeat;
}
// the songs kept from earlier visits join the list before anything plays (a slow or stuck storage never holds "enter" up long)
SAVED_MUSIC.restored = SAVED_MUSIC.restore();
SAVED_MUSIC.ready = Promise.race([SAVED_MUSIC.restored, new Promise((r) => setTimeout(r, 3000))]);
// the files of a drop, with dropped folders walked (their own order is kept through the path)
function gatherDrop(dt) {
  const entries = Array.from(dt.items || []).map((it) => (it.kind === 'file' && it.webkitGetAsEntry ? it.webkitGetAsEntry() : null)).filter(Boolean);
  if (!entries.some((en) => en.isDirectory)) return Promise.resolve(Array.from(dt.files || []));
  const out = [];
  const walk = (en, dir) => new Promise((done) => {
    if (out.length >= 5000) { done(); return; }
    if (en.isFile) en.file((f) => { try { f._path = dir + f.name; } catch (e) { /* a plain name then */ } out.push(f); done(); }, () => done());
    else if (en.isDirectory) { const rd = en.createReader(); const more = () => rd.readEntries((batch) => { if (!batch.length) { done(); return; } Promise.all(batch.map((b) => walk(b, dir + en.name + '/'))).then(more); }, () => done()); more(); }
    else done();
  });
  return Promise.all(entries.map((en) => walk(en, ''))).then(() => out);
}
// credit and links: controls footer and enter screen
function buildCredit() {
  const ok = (u) => typeof u === 'string' && /^https:\/\/[^\s"'<>]+$/.test(u);
  document.querySelectorAll('[data-by]').forEach((el) => { el.innerHTML = svgIcon('shroom') + 'by Stoned Ape'; });
  document.querySelectorAll('[data-links]').forEach((el) => {
    el.textContent = '';
    for (const [url, icon, label] of [[SUPPORT_URL, 'coffee', 'Buy me a coffee (or some compute)'], [REPO_URL, 'github', 'Source on GitHub']]) {
      if (!ok(url)) continue;
      const a = document.createElement('a'); a.href = url; a.target = '_blank'; a.rel = 'noopener'; a.title = label; a.setAttribute('aria-label', label); a.innerHTML = svgIcon(icon); el.appendChild(a);
    }
    el.hidden = !el.children.length;
  });
}
buildCredit();
function startFiles(files) { const saved=Array.from(files).filter(f=>/^audio\//.test(f.type)||/\.(mp3|wav|ogg|oga|m4a|aac|flac|opus|webm)$/i.test(f.name));if(!saved.length){toast(MOBILE?'Those are not audio files. Choose MP3, WAV, OGG, M4A or FLAC songs.':'Drop an audio file to begin.');return;}AU.init();startWhenReady(() => { AU.addFiles(saved); hideSplash(); if ($library.open) browseMusic('all'); }); }
$('#fileInput').addEventListener('change', (e) => { if (e.target.files && e.target.files.length) startFiles(e.target.files); e.target.value = ''; });
$('#folderInput').addEventListener('change', (e) => { if (e.target.files && e.target.files.length) startFiles(e.target.files); e.target.value = ''; });

/* panel, help, view */
const $panel = $('#panel');
function setPanel(open) {
  if (open && VJ.performing) return;
  if (!open) VJ.cancelLearn();
  const wasOpen = $panel.classList.contains('open');
  if (open && document.body.classList.contains('minimal')) setMinimal(false);
  $panel.classList.toggle('open', open);
  $panel.inert = !open;
  const toggle = $('#guiToggleButton');
  toggle.setAttribute('aria-expanded', String(open));
  toggle.setAttribute('aria-label', open ? 'Close controls' : 'Open controls');
  if (open && !wasOpen) $('#autoShowBtn').focus({ preventScroll: true });
  else if (!open && wasOpen && splashGone) toggle.focus({ preventScroll: true });
}
$('#guiToggleButton').addEventListener('click', () => setPanel(!$panel.classList.contains('open')));
$('#panelClose').addEventListener('click', () => setPanel(false));
function toggleHelp(force) {
  const h = $('#help');
  if (force ?? !h.open) { h.hidden = false; h.showModal(); }
  else h.close();
}
$('#help').onclose = () => { if (!$('#help').open) $('#help').hidden = true; };
$('#helpClose').onclick = () => toggleHelp(false);
$('#vjGuide').href = REPO_URL + '/blob/HEAD/docs/VJ.md';
$('#makeGuide').href = REPO_URL + '/blob/HEAD/docs/MAKE-A-SCENE.md';
$('#makeRepo').href = REPO_URL;
for (const dialog of [$('#help'), $library]) {
  dialog.addEventListener('click', (e) => {
    const r = dialog.getBoundingClientRect();
    if (e.target === dialog && (e.clientX < r.left || e.clientX > r.right || e.clientY < r.top || e.clientY > r.bottom)) dialog.close();
  });
}
$('#helpBtn').addEventListener('click', () => toggleHelp());
$('#panelHelpBtn').addEventListener('click', () => toggleHelp(true));
const HIDE_HINT = { n: 0 };
function setMinimal(on) {
  const was = document.body.classList.contains('minimal');
  document.body.classList.toggle('minimal', on); $('#minimalToggleBtn').setAttribute('aria-pressed', String(on)); $('#minimalToggleBtn').setAttribute('aria-label', on ? 'Show interface' : 'Hide interface'); if (on) setPanel(false);
  // v21: the reminder shows the first two times in a session only, and for 60% of the usual time
  if (on && !was && splashGone && HIDE_HINT.n++ < 2) toast(PTR.touch || MOBILE ? 'Tap the top or bottom edge to bring the controls back' : 'Press H or click the top or bottom edge to bring the controls back', 2300);
}
$('#minimalToggleBtn').addEventListener('click', () => setMinimal(!document.body.classList.contains('minimal')));
function toggleFullscreen() {
  const d = document;
  if (d.fullscreenElement || d.webkitFullscreenElement) { (d.exitFullscreen || d.webkitExitFullscreen).call(d); return; }
  const el = d.documentElement, req = el.requestFullscreen || el.webkitRequestFullscreen;
  // MOBILE: iPhone Safari has no element fullscreen and embeds may forbid it; hide the interface instead
  const fallback = () => { if (MOBILE) { setMinimal(true); toast('Fullscreen is not available here (iPhone Safari and embedded pages). The interface is hidden instead; tap to bring it back. Share > Add to Home Screen gives a full-screen view.'); } else toast('Fullscreen is not available here.'); };
  if (!req) { fallback(); return; }
  try { const r = req.call(el); if (r && r.catch) r.catch(fallback); } catch (e) { fallback(); }
}
$('#fsBtn').addEventListener('click', toggleFullscreen);
/* recording: the canvas plus the audio exactly as heard, encoded by the browser (MP4 where supported, else WebM) */
/* Recording owns each canvas capture; the audio destination is shared across takes. */
const REC = { mr: null, dest: null, session: null, t0: 0 };
function toggleRecord() {
  if (REC.session) {
    const take = REC.session;
    if (take.stopping) return;
    take.stopping = true;
    try { if (take.mr.state !== 'inactive') take.mr.stop(); }
    catch (e) { take.error = e; take.finish(false); }
    return;
  }
  if (!canvas.captureStream || !window.MediaRecorder) { toast('Recording is not supported in this browser.'); return; }
  const take = { vs: null, mr: null, srcs: [], audioTracks: [], dest: null, chunks: [], error: null, finished: false, stopping: false, timer: null, t0: performance.now() };
  const errorText = (e) => String((e && (e.message || e.name)) || 'The encoder stopped unexpectedly.');
  take.finish = (save = true) => {
    if (take.finished) return;
    take.finished = true;
    if (take.timer) clearTimeout(take.timer);
    take.srcs.forEach((n) => { try { n.disconnect(take.dest); } catch (e) { /* already disconnected */ } });
    if (take.vs) take.vs.getTracks().forEach((t) => t.stop());
    take.audioTracks.forEach((t) => t.stop());
    // Never stop REC.dest's audio track: it feeds subsequent recordings too.
    if (REC.session === take) { REC.session = null; REC.mr = null; $('#recBtn').setAttribute('aria-pressed', 'false'); }
    const bytes = take.chunks.reduce((n, c) => n + c.size, 0);
    if (!save || !bytes) {
      toast(take.error ? 'Recording failed: ' + errorText(take.error) : 'Recording stopped without video data.');
      return;
    }
    let url;
    try {
      const blob = new Blob(take.chunks, { type: take.mr.mimeType || take.type || 'video/webm' });
      const a = document.createElement('a'), d = new Date();
      url = URL.createObjectURL(blob); a.href = url;
      a.download = 'viszualizerrr-' + d.toISOString().slice(0, 19).replace(/[:T]/g, '-') + (take.error ? '-partial' : '') + (/mp4/.test(blob.type) ? '.mp4' : '.webm');
      document.body.appendChild(a); a.click(); a.remove();
      setTimeout(() => URL.revokeObjectURL(url), 120000);
      toast(take.error ? 'Recording stopped early: ' + errorText(take.error) + ' Saved the available partial video.' : 'Saved ' + Math.round((performance.now() - take.t0) / 1000) + ' s of video.');
    } catch (e) {
      if (url) URL.revokeObjectURL(url);
      toast('Could not save the recording: ' + errorText(e));
    }
  };
  REC.session = take;
  try {
    // Create a silent audio track now so sources started later remain in this take.
    const audioReady = AU.init();
    take.vs = canvas.captureStream(60);
    const tracks = take.vs.getVideoTracks().slice();
    if (audioReady && AU.ctx) {
      if (!REC.dest || REC.dest.context !== AU.ctx) REC.dest = AU.ctx.createMediaStreamDestination();
      take.dest = REC.dest;
      [AU.look, AU.captureMix].forEach((n) => { if (n) { n.connect(take.dest); take.srcs.push(n); } });
      // Clones belong to this take, so even a failed encoder cannot retain a live shared track.
      take.dest.stream.getAudioTracks().forEach((t) => { const owned = t.clone(); take.audioTracks.push(owned); tracks.push(owned); });
    }
    take.type = ['video/mp4;codecs=avc1.640034,mp4a.40.2', 'video/mp4', 'video/webm;codecs=vp9,opus', 'video/webm;codecs=vp8,opus', 'video/webm'].find((t) => MediaRecorder.isTypeSupported(t)) || '';
    const mr = take.mr = new MediaRecorder(new MediaStream(tracks), Object.assign(take.type ? { mimeType: take.type } : {}, { videoBitsPerSecond: clamp(W * H * 30 * 0.14, 8e6, 160e6), audioBitsPerSecond: 320000 }));
    mr.ondataavailable = (e) => { if (!take.finished && e.data && e.data.size) take.chunks.push(e.data); };
    mr.onstop = () => take.finish();
    mr.onerror = (e) => {
      take.error = (e && e.error) || new Error('The encoder stopped unexpectedly.');
      take.stopping = true;
      // The error event is followed by final data and stop; retain any usable data.
      // A bounded fallback still releases capture resources if an implementation omits stop.
      take.timer = setTimeout(() => take.finish(), 3000);
      try { if (mr.state !== 'inactive') mr.stop(); } catch (ignored) { /* final error/stop events may already be queued */ }
    };
    REC.mr = mr; REC.t0 = take.t0;
    mr.start(1000);
    $('#recBtn').setAttribute('aria-pressed', 'true');
    toast(audioReady ? 'Recording. Press X or the red button again to stop and save.' : 'Recording video only; audio is unavailable. Press X to stop and save.');
  } catch (e) {
    take.error = e;
    // Some implementations can allocate the encoder before start throws.
    try { if (take.mr && take.mr.state !== 'inactive') take.mr.stop(); } catch (ignored) { /* failed start */ }
    take.finish(false);
  }
}

$('#recBtn').addEventListener('click', toggleRecord);
$('#reseedBtn').addEventListener('click', () => reseed());
$('#resetBtn').addEventListener('click', () => { const vol = S.volume, favs = S.favs; Object.assign(S, DEFAULTS, { volume: vol, favs, autoManual: [] }); setAutoShow(true, true); saveSettings(); refreshControls(); onSetting('hud'); onSetting('quality'); toast('Controls reset'); });
function reseed() { if (D.cur) goRealm(D.nxt ? D.nxt.ri : D.cur.ri, 1.2, viewVisitStyle('mutate'), true); }

/* splash */
// Keep the original cut, surface grain and bevels independent of the animation.
function drawStones(g) {
  const random = mulberry(517), tau = 2 * Math.PI;
  const tile = document.createElement('canvas');
  tile.width = tile.height = 128;
  const ctx = tile.getContext('2d'), grain = ctx.createImageData(128, 128);
  for (let i = 0; i < grain.data.length; i += 4) {
    const value = random() > .77 ? 175 : 0;
    grain.data[i] = grain.data[i + 1] = grain.data[i + 2] = value;
    grain.data[i + 3] = random() * 44;
  }
  ctx.putImageData(grain, 0, 0);
  // Bake fine striations into the reusable grain instead of clipping each slab.
  for (let i = 0; i < 42; i++) {
    const x = random() * 128, y = random() * 128;
    ctx.beginPath(); ctx.moveTo(x, y); ctx.lineTo(x - 8, y + .7); ctx.lineTo(x - 28, y + random() * 6 - 3);
    ctx.fillStyle = i % 2 ? '#0b101332' : '#c9dbc30e'; ctx.fill();
  }
  const stone = g.createPattern(tile, 'repeat');
  const ring = (r, color, w = 1, a = 0, b = tau) => {
    g.beginPath(); g.arc(0, 0, r, a, b); g.strokeStyle = color; g.lineWidth = w; g.stroke();
  };
  const polygon = (points, color) => {
    g.beginPath();
    for (const p of points) g.lineTo(p[0], p[1]);
    g.closePath(); g.fillStyle = color; g.fill();
  };
  const diamond = (r, w, h, color) => polygon([[r - h, 0], [r, -w], [r + h, 0], [r, w]], color);
  const glow = g.createRadialGradient(0, 0, 80, 0, 0, 248);
  glow.addColorStop(0, '#030506'); glow.addColorStop(.32, '#17201f'); glow.addColorStop(1, '#07090a00');
  g.fillStyle = glow; g.fillRect(-250, -250, 500, 500);
  ring(222, '#8da6a12e', .8); ring(229, '#a998781f', .7);
  for (let i = 0; i < 120; i++) {
    g.fillStyle = i % 5 ? '#98968942' : '#dac19670';
    g.fillRect(219, -.45, i % 5 ? 3 : 9, .9);
    if (!(i % 30)) diamond(230, 3, 8, '#c4ad82');
    g.rotate(tau / 120);
  }
  const slabs = (count, inner, outer, offset) => {
    for (let i = 0; i < count; i++) {
      const a = tau * (i + offset) / count, k = Math.tan(Math.PI / count);
      const l = inner + random() * 3, r = outer - random() * 6 + (i % 6 ? 0 : 6);
      const u = k * l - 1.6, v = k * r - 2, chip = 1 + random() * 4;
      const edge = [[l, -u+2],[l+2, -u],[r-8,-v+1],[r-chip,-v+1],[r,-v+chip],[r+.7,1],[r-1,v-4],[r-5,v],
        [r-13,v-2],[l+14,u+1.6],[l+12,u-.6],[l+10,u+1],[l+2,u],[l,u-3]];
      const light = .5 - .5 * Math.sin(a + .55);
      const tone = Math.floor(21 + 29 * light + random() * 15);
      const slate = (m) => 'rgb(' + [tone * m, (tone + 5) * m, (tone + 7) * m].join(',') + ')';
      g.save(); g.rotate(a);
      const face = g.createLinearGradient(l, -u, r, v);
      face.addColorStop(0, slate(.45)); face.addColorStop(.25, slate(.82));
      face.addColorStop(.68, slate(.61)); face.addColorStop(1, slate(.92));
      polygon(edge.map(([x,y]) => [x - 6, y]), '#070808');
      polygon(edge, face);
      g.fillStyle = stone; g.fill();
      const inset = (x,y) => [x + (x < (l+r)/2 ? 2 : -2), y * .87];
      const bright = slate(1.78), mid = slate(1.25);
      for (const [j, [x,y]] of edge.entries()) {
        const [dx,dy] = edge[(j + 1) % edge.length];
        const sun = ((dx-x)*Math.cos(a+.55) - (dy-y)*Math.sin(a+.55))/Math.hypot(dx-x,dy-y);
        polygon([[x,y],[dx,dy],inset(dx,dy),inset(x,y)], sun > .57 ? bright : sun > 0 ? mid : '#06090bb0');
      }
      if (inner < 110) {
        const gold = 'rgba(210,185,140,' + (.27+.36*light) + ')';
        ring(124, '#080b0c', 2.3, -Math.PI/count+.02, Math.PI/count-.02);
        ring(124, gold, .65, -Math.PI/count+.02, Math.PI/count-.02);
        if (!(i % 3)) {
          diamond(155, 5, 14, '#101414'); diamond(155, 3.8, 12, gold); diamond(155, 2.5, 9, '#121819');
          g.fillStyle = gold; g.fillRect(132, -.5, 46, 1);
        } else diamond(155, 1.6, 3, gold);
      }
      g.restore();
    }
  };
  slabs(36, 187, 213, .5);
  slabs(24, 99, 182, 0);
  ring(92, '#c7ac7a5e', .8);
  ring(88, '#a9c8be35', .6);
  for (let i = 0; i < 4; i++) {
    g.rotate(tau / 4);
    diamond(90, 2.5, 5, '#cfb385');
    ring(82, '#bda47888', 1, -.1, .1);
  }
}
// One visible canvas. Bake the masonry and the coloured glass separately into a
// private atlas. All dimensions below are in the stone cutter's 500-unit space,
// with 20 extra units of clearance for light. No work in the WebGL pipeline.
function makeStoneRing() {
  if (studioWorker) return null;
  const canvas = $('#stones'), button = canvas.closest('button');
  const motion = window.matchMedia('(prefers-reduced-motion: reduce)');
  const side = MOBILE ? 540 : 810, scale = side / 540;
  canvas.width = side; canvas.height = side*3;
  const ink = canvas.getContext('2d', { willReadFrequently: true });
  if (!ink) return null;
  const tau = 2 * Math.PI, sin = Math.sin, cos = Math.cos, random = mulberry(812);
  const colors = ['#5cfbea','#4cc8ff','#9962ff','#f357cf','#ffba59','#caff71'];
  const tones = [0,1,2,3,3,2,1,0,5,4,3,2];
  const tone = i => tones[i % tones.length];
  const center = y => ink.setTransform(scale, 0, 0, scale, side/2, side/2+y);
  const line = (path, color, w) => { ink.lineWidth = w; ink.strokeStyle = color; ink.stroke(path); };
  const fill = (path, color) => { ink.fillStyle = color; ink.fill(path); };
  const light = (x, y, r, color, strength) => {
    const m = ink.createRadialGradient(x,y,0,x,y,r);
    m.addColorStop(0, color + strength); m.addColorStop(1, color + '00');
    ink.fillStyle = m; ink.fillRect(x-r,y-r,r*2,r*2);
  };
  center(0);
  drawStones(ink);
  // A faint undercurrent between the small outer blocks and the longer keys.
  // The radial joints are staggered by half a block in the two courses.
  for (let i = 0; i < 36; i++) {
    ink.save(); ink.rotate(i*tau/36);
    const color = colors[tone(Math.round(i*2/3))];
    light(188,0,22,color,'26');
    ink.fillStyle = color + '88'; ink.fillRect(186,-.65,23,1.3);
    ink.restore();
  }
  for (let i = 0; i < 24; i++) {
    ink.save(); ink.rotate((i+.5)*tau/24);
    const color = colors[tone(i)], vein = new Path2D();
    // Split along the grain, leaving most of each weathered face in shadow.
    vein.moveTo(101,0);
    for (let j = 1; j <= 16; j++) {
      const x = 101+j*5, y = (random()-.5)*2.2;
      vein.lineTo(x,y);
      if ((j+i)%6 === 0) {
        const d = random() > .5 ? 1 : -1;
        vein.lineTo(x+2,d*3); vein.lineTo(x+1,d*5); vein.lineTo(x+6,d*(6+random()*5)); vein.moveTo(x,y);
      }
    }
    line(vein,color+'17',5); line(vein,color+'88',.86);
    ink.restore();
  }

  // Two interlacing loops per facet. Dark cuts between the lit edges keep
  // the glass legible at phone size, including when the band is moving.
  center(side);
  ink.lineJoin = ink.lineCap = 'round';
  const leaf = new Path2D('M-31 2 Q-12 0 0 -17 Q12 0 31 2 Q10 2 0 12 Q-10 2 -31 2Z');
  const eye = new Path2D('M-18 1 Q-7 -2 0 -11 Q7 -2 18 1 Q7 3 0 9 Q-7 3 -18 1Z');
  const gem = new Path2D('M-8 0 Q-2 -2 0 -7 Q2 -2 8 0 Q2 2 0 6 Q-2 2 -8 0Z');
  const braid = new Path2D('M-30 1 C-18 -12 -10 -2 0 -17 C10 -2 18 -12 30 1');
  const bow = new Path2D('M-30 0 Q-16 15 0 6 Q16 15 30 0');
  const lace = new Path2D('M-30 2 C-18 -16 -10 -5 0 -23 C10 -5 18 -16 30 2 M-29 2 Q0 25 29 2');
  const curl = new Path2D('M-27 -1 C-18 -17 -7 -12 -11 -7 C-14 -5 -17 -9 -14 -10 M27 -1 C18 -17 7 -12 11 -7 C14 -5 17 -9 14 -10');
  const facet = i => { center(side); ink.rotate(i*tau/24); ink.translate(0,-230); };
  for (let i = 0; i < 24; i++) {
    facet(i);
    const c = colors[tone(i)];
    ink.save(); ink.scale(1.55,1);
    light(0,0,39,c,'46');
    light(0,10,31,c,'39');
    ink.restore();
    line(leaf,c+'22',9); line(braid,c+'33',5);
  }
  for (let i = 0; i < 24; i++) {
    facet(i);
    const c = colors[tone(i)], accent = colors[[3,0,1,4,3,0][tone(i)]];
    // Alternate high and low points along the outer lace.
    const high = i%2===0;
    line(lace,high ? '#f9cd82bb' : c+'bb',.8);
    if (high) {
      line(curl,'#191021',2.3); line(curl,'#fbd99e',.85);
      ink.fillStyle='#ffeeaf';
      ink.fillRect(-.55,-26,1.1,7); ink.fillRect(-2,-23.75,4,1.3);
    } else ink.scale(1,.81);
    const enamel = ink.createLinearGradient(0,-17,0,12);
    enamel.addColorStop(0,c); enamel.addColorStop(.42,c+'68'); enamel.addColorStop(.85,'#0a071d'); enamel.addColorStop(1,accent);
    fill(leaf,enamel);
    line(bow,'#09071b',4.5); line(bow,accent,2); line(bow,'#fff2b7aa',.65);
    line(leaf,c,1.5); line(braid,'#0a071b',3.7); line(braid,c,1.9); line(braid,'#fffcec',.64);
    fill(eye,'#0b081e'); line(eye,accent,1.35);
    if (high) {
      fill(gem,c); line(gem,c+'55',3);
    } else {
      line(gem,'#ffda81',1.15);
      ink.fillStyle=c; ink.fillRect(-1.55,-3.8,3.1,7.6);
    }
    ink.fillStyle='#fff9dc'; ink.fillRect(-1.1,-2.8,2.2,5.6);
    ink.beginPath(); ink.arc(0,-19,1.2,0,tau); ink.fill();
    for (const d of [-1,1]) {
      ink.fillStyle = c; ink.fillRect(13*d-1,-10,2,2);
      ink.fillStyle = '#ffe2a0'; ink.fillRect(20*d-.7,-9,1.4,1.4);
    }
  }
  // Three layers in one local image. The browser can turn the glass and fade
  // the opening without rasterising the rock or filtering each joint per frame.
  const halo = c => {
    const m = ink.createRadialGradient(0,0,0,0,0,1);
    m.addColorStop(0,'#fffde7'); m.addColorStop(.09,c+'ee');
    m.addColorStop(.24,c+'92'); m.addColorStop(.56,c+'30'); m.addColorStop(1,c+'00');
    return m;
  };
  const lights = colors.concat('#ffe1a0').map(halo);
  const glow = (i,x,y,w,h,alpha) => {
    ink.save();
    ink.translate(x,y); ink.scale(w,h);
    ink.globalAlpha=alpha; ink.fillStyle=lights[i]; ink.fillRect(-1,-1,2,2);
    ink.restore();
  };
  ink.globalCompositeOperation='lighter';
  for (let i=0; i<24; i++) {
    const a=(i+.5)*tau/24, c=tone(i);
    center(0); ink.rotate(a);
    glow(c,143,0,72,9,.37);
    glow(c,101,0,15,9,.4);
    if (!(i%3)) {
      center(0); ink.rotate(i*tau/24);
      glow(6,155,0,22,5,.58);
      glow(6,155,0,5,2,.85);
    }
    center(side*2); ink.rotate(a);
    glow(c,154,0,83,12,1);
    glow(c,190,0,78,22,.77);
    glow(6,139,0,69,4.4,1);
    glow(6,145,0,76,2.8,.8);
    ink.fillStyle='#fff6dcd9'; ink.fillRect(97,-.65,88,1.3);
    glow(c,85,0,19,7,.88);
  }
  center(side*2);
  glow(0,0,0,264,264,1); glow(6,0,0,236,85,.86); glow(6,0,0,259,8,.94);
  glow(0,0,0,240,240,.46);
  // Eclipse the centre so the lettering stays legible at the height of the glow.
  ink.globalCompositeOperation='source-over';
  const eclipse = ink.createRadialGradient(0,0,0,0,0,72);
  eclipse.addColorStop(0,'#08071c'); eclipse.addColorStop(.56,'#091529');
  eclipse.addColorStop(.81,'#122341'); eclipse.addColorStop(.89,'#1b7778d0');
  eclipse.addColorStop(.95,'#bfffee88'); eclipse.addColorStop(1,'#bfffee00');
  ink.fillStyle=eclipse; ink.fillRect(-74,-74,148,148);
  ink.lineWidth=1.5; ink.strokeStyle='#defff6';
  ink.beginPath(); ink.arc(0,0,66,0,tau); ink.stroke();
  ink.strokeStyle='#fff0b8';
  for (let i=0; i<8; i++) {
    const a=i*tau/8;
    ink.strokeStyle='#fff0b8'; ink.lineWidth=1.5;
    ink.beginPath(); ink.arc(0,0,71,a+.08,a+tau/8-.08); ink.stroke();
    ink.strokeStyle='#ffdc8dd9'; ink.lineWidth=.9;
    ink.beginPath(); ink.arc(0,0,174,a+.08,a+.73); ink.stroke();
    ink.strokeStyle=colors[tone(i*3)]; ink.lineWidth=1.3;
    ink.beginPath(); ink.arc(0,0,163,a-.18,a+.39); ink.stroke();
  }
  // A high-resolution PNG can exceed the browser's CSS variable size limit.
  // toBlob snapshots the pixels before the resize below. Keep only a local URL.
  let imageURL;
  canvas.toBlob(blob => {
    if (!blob || done) return;
    imageURL=URL.createObjectURL(blob);
    button.style.setProperty('--stone-image','url("'+imageURL+'")');
  });

  // Reuse the same canvas for just the moving lights, at a lower resolution.
  const size=MOBILE ? 324 : 486, k=size/540, mid=size/2;
  canvas.width=canvas.height=size;
  const g=ink;
  const dust = Array.from({length:40}, () => {
    const a=random()*tau, r=95+random()*153;
    return [cos(a)*r,sin(a)*r,random(),1.1+random()*1.7];
  });
  // Pre-turn each streak to its own joint. At runtime these are small 1:1
  // copies rather than repeated rotated gradient fills.
  const radius=Math.ceil(35*k), cell=radius*2;
  const sparks=document.createElement('canvas');
  sparks.width=8*cell; sparks.height=7*cell;
  const pen=sparks.getContext('2d', { willReadFrequently: true });
  for (let i=0; i<50; i++) {
    const slot=i%24, angle=(slot+.5)*tau/24, x=(i%8)*cell+radius, y=(i>>3)*cell+radius;
    pen.setTransform(1,0,0,1,x,y); pen.rotate(angle);
    if (i<24) pen.scale(35*k,6*k);
    else if (i<48) pen.scale(18*k,8*k);
    else pen.scale(16*k,16*k);
    pen.fillStyle=lights[i<48 ? tone(slot) : i===48 ? 6 : 0]; pen.fillRect(-1,-1,2,2);
  }
  function spark(i,x,y,alpha) {
    if (alpha<=.01) return;
    g.globalAlpha=alpha;
    g.drawImage(sparks,(i%8)*cell,(i>>3)*cell,cell,cell,
      Math.round(mid+x*k)-radius,Math.round(mid+y*k)-radius,cell,cell);
  }
  function paint(t, gather) {
    g.resetTransform(); g.clearRect(0,0,size,size);
    const breath=.5+.5*sin(1.37*t);
    // Sparks follow the channels in the stone. The crest of each wave arrives
    // at the inner lip, then moves further in when the button has focus.
    for (let i=0; i<24; i++) {
      const a=(i+.5)*tau/24, dx=cos(a), dy=sin(a);
      const wave=.5+.5*sin(2.1*t-3*a);
      const u=(t*.31+i*.375)%1, r=184-87*u;
      spark(i,r*dx,r*dy,sin(Math.PI*u)*(.65+.35*wave));
      if (gather>.01) {
        const q=100-27*gather+sin(a*4+t*2)*3;
        spark(i+24,q*dx,q*dy,gather*(.6+.4*wave));
      }
    }
    // Counter-rotating highlights skim the outer braid.
    for (let i=0; i<12; i++) {
      const a=i*tau/12-t*.09, w=.5+.5*cos(24*(a-.048*t)), r=228+10*w;
      spark(i%3?48:49,r*cos(a),r*sin(a),.24+.76*w);
    }
    const r=91-19*gather;
    for (let i=0; i<8; i++) {
      const a=i*tau/8-t*.17;
      spark(i%2?49:48,r*cos(a),r*sin(a),.38+.61*gather);
    }
    g.setTransform(k,0,0,k,mid,mid);
    for (let i=0; i<8; i++) {
      const a=i*tau/8, start=a-.17*t;
      g.strokeStyle=colors[tone(i*3)]; g.globalAlpha=.32+.24*breath+.4*gather;
      g.lineWidth=1+gather;
      g.beginPath(); g.arc(0,0,r,start,start+.56); g.stroke();
      if (gather>.01) {
        const b=a+.14*t;
        g.strokeStyle='#ffd986'; g.lineWidth=1; g.globalAlpha=.87*gather;
        g.beginPath(); g.arc(0,0,r+11,b,b+.65); g.stroke();
      }
    }
    g.fillStyle='#ffebb2';
    for (const [x,y,start,s] of dust) {
      const u=(start+t*(.09+s*.035))%1;
      const px=x+4*sin(u*tau+start*8), py=y+20-42*u;
      if (px*px+py*py<76*76) continue;
      g.globalAlpha=.83*sin(u*Math.PI); g.fillRect(px,py,s,s);
    }
  }

  let frame = 0, last = 0, time = 0, focus = 0, pressed = false, over = false, done = false;
  function animate(now) {
    if (done || pressed) return;
    frame = requestAnimationFrame(animate);
    if (now-last < 31) return;
    const dt = Math.min(.09,(now-last)/1000);
    last=now; time+=dt;
    const active = over || button.matches(':focus-visible');
    focus += ((active ? 1 : 0)-focus)*(1-Math.exp(-dt*5.5));
    paint(time,focus);
  }
  function resume() {
    cancelAnimationFrame(frame);
    if (done || pressed || document.hidden) return;
    if (motion.matches || PHONETEST.on) paint(0,0);
    else { last=performance.now(); frame=requestAnimationFrame(animate); }
  }
  const hover = e => { over = e.type==='pointerenter' && e.pointerType!=='touch'; };
  button.addEventListener('pointerenter',hover);
  button.addEventListener('pointerleave',hover);
  motion.addEventListener('change',resume);
  document.addEventListener('visibilitychange',resume);
  paint(0,0);
  if (!motion.matches && !PHONETEST.on) resume();
  return {
    press() {
      if (done || pressed) return;
      // No canvas draws competing with shader preparation. Only the cached
      // light layer expands, with the audio gesture and startup running now.
      pressed=true;
      cancelAnimationFrame(frame);
      button.classList.add('opening');
    },
    stop() {
      done=true;
      cancelAnimationFrame(frame);
      button.removeEventListener('pointerenter',hover);
      button.removeEventListener('pointerleave',hover);
      motion.removeEventListener('change',resume);
      document.removeEventListener('visibilitychange',resume);
      sparks.width=sparks.height=1;
    },
    release() {
      button.style.removeProperty('--stone-image');
      if (imageURL) URL.revokeObjectURL(imageURL);
      canvas.width=canvas.height=1;
    }
  };
}
const stoneRing = makeStoneRing();


const $splash = $('#splash');
let splashGone = false;
function hideSplash() { if (splashGone) return; splashGone = true; stoneRing?.stop(); document.body.classList.add('started'); $('#dock').inert = false; $('#tools').inert = false; $realmTag.inert = false; $splash.inert = true; $splash.classList.add('gone'); setTimeout(() => {
    $splash.hidden = true;
    stoneRing?.release();
  }, reduceMotion ? 0 : 520); lastActivity = TIME;
  if (MOBILE && !OFF.on) { keepAwake(true); setTimeout(() => { if (!$('#toast').classList.contains('show')) toast('Swipe: scenes · tap: kaleidoscope · tap top or bottom: controls · pinch: zoom'); }, 1200); } }
/* MOBILE: keep the screen awake while the visualizer runs (Screen Wake Lock API; embeds may refuse it), re-acquired
   when the page becomes visible again. Audio is resumed on return and on any touch (iOS 'interrupted' state too). */
const WAKE = { lock: null, want: false, busy: false };
async function keepAwake(on) {
  WAKE.want = on;
  if (!on) { try { if (WAKE.lock) await WAKE.lock.release(); } catch (e) { /* already released */ } WAKE.lock = null; return; }
  if (WAKE.lock || WAKE.busy || !navigator.wakeLock || document.visibilityState !== 'visible') return;
  WAKE.busy = true;
  try { const l = await navigator.wakeLock.request('screen'); WAKE.lock = l; l.addEventListener('release', () => { if (WAKE.lock === l) WAKE.lock = null; }); }
  catch (e) { WAKE.lock = null; } finally { WAKE.busy = false; }
}
function resumeAudio() { const c = AU.ctx; if (c && c.state !== 'running' && c.state !== 'closed') { try { const r = c.resume(); if (r && r.catch) r.catch(() => {}); } catch (e) { /* not allowed yet */ } } }
if (MOBILE) {
  document.addEventListener('visibilitychange', () => { if (document.visibilityState === 'visible') { resumeAudio(); if (WAKE.want) keepAwake(true); } });
  ['touchend', 'click'].forEach((ev) => window.addEventListener(ev, () => { resumeAudio(); if (WAKE.want && !WAKE.lock) keepAwake(true); }, { passive: true }));
}
document.querySelectorAll('[data-start]').forEach((b) => b.addEventListener('click', () => {
  const k = b.dataset.start;
  if (k === 'file') { $('#fileInput').click(); AU.init(); return; }
  AU.init();
  if (k === 'enter') { enterShow(); return; }
  if (k === 'visual') { startWhenReady(() => { hideSplash(); AU.startVisual(); }); return; } // MOBILE: silent mode
  // Display/tab capture requires the original user gesture, so the permission request begins within this click.
  const ready=AU.startCapture(k);
  // MOBILE: a refused/blocked mic still opens the visuals, in silent mode (the toast says why)
  ready.then(ok=>{if(ok)startWhenReady(hideSplash);else if(MOBILE)startWhenReady(()=>{hideSplash();if(AU.mode==='none')AU.startVisual();});});
}));
function startWhenReady(start) { if(glReady)start(); else { pendingStart=start; prepareVisualizer(); } }
function addRenderRestore() { if (hadHeavySettings) {
  const restore=document.createElement('button');restore.className='sp-link';restore.id='restoreRenderSettings';
  restore.textContent='Previous quality: '+(QUALITY_NAMES[previousRenderSettings.quality]||previousRenderSettings.quality)+', Detail '+fmtDetail(previousRenderSettings.detail)+' · restore after entering';
  restore.addEventListener('click',()=>{ if(!glReady || !splashGone)return; Object.assign(S,previousRenderSettings);saveSettings();refreshControls();onSetting('quality');restore.remove(); });
  const pr = document.querySelector('[data-key="perf"]'); if (pr) pr.after(restore); else $('#ctlHost').appendChild(restore);
} }
const $safe = $('#safeBtn');
function markSafe() { $safe.setAttribute('aria-pressed', String(S.flashes <= 0.2)); $safe.textContent = S.flashes <= 0.2 ? 'reduced' : 'reduce'; }
$safe.addEventListener('click', () => {
  if (S.flashes > 0.2) { S.flashes = 0.12; S.chroma = Math.min(S.chroma, 0.25); S.dose = Math.min(S.dose, 0.8); }
  else { S.flashes = DEFAULTS.flashes; S.chroma = DEFAULTS.chroma; S.dose = DEFAULTS.dose; }
  saveSettings(); refreshControls(); markSafe();
});

/* HUD */
const hudCtx = $('#hudSpec').getContext('2d');
const $beats = Array.from(document.querySelectorAll('#hudBeats i'));
function drawHud() {
  const c = hudCtx, w = 456, h = 104;
  c.clearRect(0, 0, w, h);
  const bars = 64, bw = w / bars;
  for (let i = 0; i < bars; i++) {
    const v = specBytes[Math.floor(i * NB / bars)] / 255;
    const hue = 300 - i / bars * 220;
    c.fillStyle = 'hsl(' + hue + ',95%,' + (45 + v * 25) + '%)';
    const bh = Math.max(2, v * (h - 8));
    c.fillRect(i * bw + 1, h - bh, bw - 2, bh);
  }
  c.fillStyle = 'rgba(255,255,255,' + (0.15 + F.kick * 0.8) + ')';
  c.fillRect(0, 0, w * F.kick, 4);
  $('#hudBpm').textContent = (F.bpm && F.conf > 0.15 ? Math.round(F.bpm) : '---') + ' BPM';
  const bi = Math.floor(F.bar * 4);
  $beats.forEach((b, i) => b.classList.toggle('on', i === bi && F.beat < 0.5));
  const st = $('#hudState');
  let label = F.silent ? 'IDLE' : 'LISTENING', hot = false;
  if (!F.silent) { if (F.drop > 0.3) { label = 'DROP'; hot = true; } else if (F.build > 0.25) { label = 'BUILD ' + Math.round(F.build * 100) + '%'; hot = true; } else if (F.breakdown > 0.5) label = 'BREAKDOWN'; }
  st.textContent = label; st.classList.toggle('hot', hot);
}

/* idle-hide of the interface */
let lastActivity = 0;
function uiTick(dt) {
  if (frameCount % 15 === 0) {
    const info = $('#renderInfo'), eff = effectiveDetail(), ready = REALMS.filter((R) => R.ready).length;
    if (info) info.textContent = RW + ' × ' + RH + ' scene' + (RW < W ? ' (sharpened upscale to ' + W + ' × ' + H + ')' : '') + ' · ' + baseDetail().toFixed(2) + 'x detail'
      + (eff < baseDetail() - 0.005 ? ' (running ' + eff.toFixed(2) + 'x to keep the frame rate)' : '') + ' · ' + (E.quality === 'max' && !OFF.on && !MOBILE ? maxInfo() : E.quality === 'auto' && !OFF.on ? 'adaptive' : 'fixed') // ENGINE v26, v27: maxInfo()
      + (GPU_TEST.text ? ' · GPU colour self-test: ' + GPU_TEST.text : '') // ADRENO FIX
      + (Q.limit ? ' · ' + Q.limit : '') + (Q.error ? ' · ' + Q.error : '') + (ready < REALMS.length && !realmsSettled() ? ' · preparing scenes ' + ready + ' / ' + REALMS.length : '');
    markRealmStates();
    if ($panel.classList.contains('open') && S.autoShow) AUTO_KEYS.forEach((k) => { if (ctlRefs[k] && autoActive(k)) ctlRefs[k](); }); // v10: show the Auto Show's live choices
  }
  if (realmDimT > 0) { realmDimT -= dt; if (realmDimT <= 0) $realmTag.classList.add('dim'); }
  const playing = AU.mode !== 'none';
  const idleFor = document.body.classList.contains('clean-embed-mode') ? 1.8 : 3.5;
  const calm = splashGone && playing && TIME - lastActivity > idleFor && !$panel.classList.contains('open') && $('#help').hidden && !$library.open;
  document.body.classList.toggle('calm', calm);
  if (AU.mode === 'file' && !AU.loading && AU.pl && isFinite(AU.pl.duration)) {
    if (frameCount % 10 === 0) { $('#tCur').textContent = fmtTime(AU.pl.currentTime); $('#tDur').textContent = fmtTime(AU.pl.duration); if (document.activeElement !== $seek) { $seek.value = Math.round(AU.pl.currentTime / AU.pl.duration * 1000); setFill($seek); } }
  }
  if (S.hud && frameCount % 2 === 0) drawHud();
  if (frameCount % 30 === 0) $('#bpmTag').textContent = (F.bpm && F.conf > 0.25 && !F.silent) ? Math.round(F.bpm) + ' BPM' : '';
}

