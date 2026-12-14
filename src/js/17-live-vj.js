/* Live / VJ. No MIDI access, device discovery or permission prompts at boot.
   The regular audio detector keeps running behind an optional performance grid. */
const VJ = (() => {
  const panel = $('#vj'), simulated = qs.get('vjtest') === '1';
  const supported = simulated || typeof navigator.requestMIDIAccess === 'function';
  const api = { live: false, performing: false, hold: false, black: false, tempo: 'audio', step, tap, blackout };
  const storeKey = 'hyperVisualizer.vj.midi.v1';
  const pads = {
    previous: 'prev scene', next: 'next scene', drop: 'drop', cycle: 'kaleidoscope',
    palette: 'palette', auto: 'auto show', in: 'zoom in', out: 'zoom out',
    hold: 'hold scene', blackout: 'blackout', tap: 'tap tempo'
  };
  const knobs = { dose: 'energy', zoom: 'zoom', speed: 'speed', bloom: 'glow', symmetry: 'fold count', autoKal: 'auto folds' };
  const ranges = { dose: 2, speed: 2.5, bloom: 1.6 };
  const steps = { symmetry: ['0','1','2','3','4','5','6','8','12','16'], autoKal: ['off','subtle','lots'] };
  const targets = new Map(), controls = new Map();
  const message = text => { $('#vjMessage').textContent = text; };
  const own = (obj, key) => Object.prototype.hasOwnProperty.call(obj, key);
  const pressed = (el, value) => el.setAttribute('aria-pressed', String(value));
  let access, port, learn = '', bindings = [], initialized = false, confirmClear = false;
  let lastDisplay = -Infinity, tapTimes = [], tapBpm = 0, tapBase = 0, lastBar = -1;
  // Realtime messages use the performance time origin. One quarter note is
  // 24 clocks. Anchor phase to received ticks, not to the render frame rate.
  const clock = { running: false, stopped: false, tick: -1, times: [], bpm: 0, last: null };
  function resetClock(stopped = false) {
    Object.assign(clock, { running: false, stopped, tick: -1, times: [], bpm: 0, last: null });
    lastBar = -1;
  }
  function realtime(status, time) {
    if (status === 0xfa) { resetClock(); clock.running = true; return; }
    if (status === 0xfc) { clock.running = false; clock.stopped = true; clock.last = null; clock.times = []; return; }
    if (status === 0xfb) { clock.running = true; clock.stopped = false; clock.last = null; clock.times = []; return; }
    if (status !== 0xf8 || clock.stopped) return;
    if (clock.last !== null && time - clock.last > 500) resetClock();
    clock.running = true;
    clock.tick++; clock.last = time;
    const times = clock.times;
    times.push(time);
    if (times.length > 25) times.shift();
    const span = time - times[0];
    if (times.length >= 7 && span > 0) {
      const bpm = (times.length-1)*60000/(24*span);
      if (bpm >= 25 && bpm <= 350) clock.bpm = bpm;
    }
  }
  function tempo(mode) {
    api.tempo = mode;
    $('#vjTempo').value = mode;
    tapTimes = []; tapBpm = 0; lastBar = -1; lastDisplay = -Infinity;
  }
  function tap() {
    if (api.tempo !== 'tap') tempo('tap');
    const now = performance.now();
    if (now - tapTimes.at(-1) > 2200) { tapTimes = []; tapBpm = 0; }
    tapTimes.push(now);
    if (tapTimes.length > 6) tapTimes.shift();
    if (tapTimes.length > 1) {
      const period = (now-tapTimes[0])/(tapTimes.length-1);
      if (period > 0) tapBpm = clamp(60000/period,30,300);
    } else tapBase = 0;
    tapBase = tapTimes.length === 1 ? 0 : tapBase + 1;
    lastDisplay = -Infinity;
  }
  function grid(now) {
    if (api.tempo === 'tap' && tapBpm) {
      return [tapBpm, tapBase + Math.max(0,now-tapTimes.at(-1))*tapBpm/60000];
    }
    if (api.tempo !== 'midi' || !clock.running || clock.last === null || !clock.bpm || now-clock.last > 500) return null;
    // Interpolate at most one tick. Missing messages cannot run away with the show.
    return [clock.bpm, clock.tick/24 + clamp((now-clock.last)*clock.bpm/60000,0,1/24)];
  }
  let sampleTime = 0, sampleFrames = 0;
  function publish(now) {
    const sync = grid(now);
    if (sync) {
      const [bpm, beat] = sync, bar = Math.floor(beat/4);
      F.bpm = bpm; F.conf = 1; F.beatClock = beat;
      F.beat = fract(beat); F.bar = fract(beat/4); F.barIndex = bar;
      F.onBar = F.onDownbeat = bar !== lastBar;
      lastBar = bar;
    }
    if (panel.open && $panel.classList.contains('open') && now-lastDisplay >= 200) {
      lastDisplay = now;
      if (!sampleTime || now-sampleTime >= 1000) {
        const frames = frameCount-sampleFrames;
        if (sampleTime && frames > 0) {
          const fps = frames*1000/(now-sampleTime);
          $('#vjFps').textContent = (fps < 1 ? '<1' : Math.round(fps))+' fps';
        }
        sampleTime = now; sampleFrames = frameCount;
      }
      const bpm = Math.round(F.bpm*10)/10;
      $('#vjBeat').textContent = sync ? bpm + ' bpm · locked' :
        api.tempo === 'midi' ? (clock.stopped ? 'stopped' : 'waiting for clock') + ' · using audio' :
        api.tempo === 'tap' ? 'tap at least twice · using audio' : (bpm ? bpm + ' bpm · audio' : 'following audio');
    }
  }

  // The device list only exists while a mixer stream is open. The meter
  // reads the existing analyser's post-trim waveform, never a speaker bus.
  let mixerStream = null, lastMeter = 0, meterPeak = 0, listing = 0;
  async function listInputs() {
    if (!mixerStream) return;
    const ticket = ++listing, picker = $('#vjInput');
    try {
      const devices = (await navigator.mediaDevices.enumerateDevices()).filter(d => d.kind === 'audioinput');
      if (!mixerStream || ticket !== listing) return;
      const id = mixerStream.getAudioTracks()[0]?.getSettings().deviceId;
      picker.replaceChildren(...devices.map((d,i) => new Option(d.label || 'Input '+(i+1),d.deviceId)));
      if (devices.some(d => d.deviceId === id)) picker.value = id;
      picker.disabled = !devices.length;
    } catch (_) { $('#vjInputStatus').textContent = 'Device list unavailable. Using the current input.'; }
  }
  function mixerChanged() {
    const stream = AU.mixerGain ? AU.stream : null;
    if (stream === mixerStream) return;
    mixerStream = stream;
    $('#vjMix').textContent = stream ? 'stop input' : 'start input';
    $('#vjSource').hidden = !stream;
    $('#vjInputStatus').textContent = stream ? 'Listening · no speaker monitoring' : 'Allow microphone access to select an input.';
    meterPeak = 0;
    $('#vjPeak').value = -60;
    const md = navigator.mediaDevices;
    if (stream) { md.addEventListener?.('devicechange',listInputs); listInputs(); }
    else { md.removeEventListener?.('devicechange',listInputs); $('#vjInput').replaceChildren(); }
  }
  async function startMixer(deviceId) {
    const button = $('#vjMix'), picker = $('#vjInput');
    button.disabled = picker.disabled = true;
    const ok = await AU.startCapture('mic',{deviceId, trim:+$('#vjTrim').value});
    button.disabled = picker.disabled = false;
    mixerChanged();
    if (!ok) {
      $('#vjInputStatus').textContent = mixerStream ? 'Switch failed. Previous input still active.' : 'No input. Check your device and microphone permission.';
      listInputs();
    }
  }
  function initMixer() {
    const trim = $('#vjTrim');
    $('#vjMix').onclick = () => {
      if (AU.mixerGain) { AU.stopAll(); updateTransport(); mixerChanged(); }
      else startMixer('');
    };
    $('#vjInput').onchange = e => startMixer(e.target.value);
    trim.oninput = () => {
      const db = +trim.value;
      $('#vjDb').textContent = (db>0?'+':'')+db+' dB';
      if (AU.mixerGain) AU.mixerGain.gain.setTargetAtTime(10**(db/20),AU.ctx.currentTime,.015);
      setFill(trim);
    };
    trim.oninput();
  }
  function meter(now) {
    if (mixerStream !== AU.stream) mixerChanged();
    if (!mixerStream || now-lastMeter < 65 || !panel.open || !$panel.classList.contains('open')) return;
    lastMeter = now;
    let peak = 0;
    for (const sample of AU.wv) peak = Math.max(peak,Math.abs(sample));
    meterPeak = Math.max(peak,meterPeak*.78);
    const db = Math.max(-60,Math.round(20*Math.log10(meterPeak)));
    $('#vjPeak').value = Math.min(0,db);
    $('#vjPeak').setAttribute('aria-valuetext',db+' dBFS');
  }

  // The projector is a muted consumer of the existing canvas. Never boot
  // another visualizer, and never start capture until an output is requested.
  let output = null;
  function endOutput(note = '', close = true) {
    if (!output) return;
    const {win,stream,timer} = output;
    output = null;
    clearInterval(timer);
    stream?.getTracks().forEach(track => track.stop());
    if (close && !win.closed) win.close();
    $('#vjWindow').textContent = 'open output window';
    $('#vjWindowStatus').textContent = note;
    $('#vjWindowStatus').hidden = !note;
  }
  function openOutput() {
    if (output) { endOutput(); return; }
    const status = $('#vjWindowStatus');
    status.hidden = false;
    let win;
    try { win = window.open('','_blank','popup,width=960,height=540'); } catch (_) { /* blocked */ }
    if (!win) { status.textContent = 'Allow pop-ups for this file to open the output.'; return; }
    const session = output = {win};
    const failure = () => {
      if (session === output) endOutput('Output unavailable. Use performance mode on the projector.');
    };
    try {
      const doc = win.document, video = session.video = doc.createElement('video');
      doc.title = 'Psychonautica · output';
      doc.body.style.cssText = 'margin:0;background:black;overflow:hidden;cursor:none';
      video.style.cssText = 'width:100vw;height:100vh;object-fit:contain;display:block;transition:opacity .35s ease';
      video.style.opacity = api.black ? '0' : '1';
      video.muted = video.playsInline = true;
      doc.body.append(video);
      const stream = session.stream = canvas.captureStream(60);
      const track = stream.getVideoTracks()[0];
      track.onended = failure;
      video.srcObject = stream;
      const fullscreen = () => {
        if (doc.fullscreenElement) doc.exitFullscreen().catch(()=>{});
        else doc.documentElement.requestFullscreen?.().catch(()=>{});
      };
      video.ondblclick = fullscreen;
      win.addEventListener('keydown',e => {
        if (e.repeat || e.metaKey || e.ctrlKey || e.altKey) return;
        if (e.key.toLowerCase() === 'f') fullscreen();
        if (e.key.toLowerCase() === 'j') blackout();
      });
      win.addEventListener('pagehide',() => { if (session === output) endOutput('',false); },{once:true});
      $('#vjWindow').textContent = 'close output window';
      status.textContent = 'Starting output…';
      const opened = performance.now();
      session.timer = setInterval(() => {
        if (win.closed) endOutput('',false);
        else if (video.readyState < 2 && performance.now()-opened > 12000) failure();
      },1000);
      video.play().then(() => {
        if (session === output) status.textContent = 'Move output to the projector. Double-click for fullscreen. Keep this tab visible.';
      },failure);
    } catch (_) { failure(); }
  }
  function aspect() {
    const value = $('#vjAspect').value, custom = value === 'custom';
    $('#vjRatio').hidden = !custom;
    const [w,h] = custom ? [$('#vjW').valueAsNumber,$('#vjH').valueAsNumber] : value.split(':').map(Number);
    if (custom && (![w,h].every(x => Number.isInteger(x) && x >= 1 && x <= 65535) || w/h > 64 || h/w > 64)) {
      const bad = !$('#vjW').valueAsNumber || !$('#vjW').validity.valid ? $('#vjW') : $('#vjH');
      bad.setCustomValidity('Use whole numbers from 1 to 65535, with a ratio between 1:64 and 64:1.');
      bad.reportValidity(); bad.setCustomValidity('');
      return;
    }
    document.body.classList.toggle('vj-framed',!!value);
    if (value) canvas.style.setProperty('--vj-ratio',w/h);
    else canvas.style.removeProperty('--vj-ratio');
  }
  function perform() {
    api.performing = !api.performing;
    if (api.performing) {
      setPanel(false);
      document.activeElement?.blur();
      $('#toast').classList.remove('show');
    }
    document.body.classList.toggle('vj-performing',api.performing);
    activity();
  }
  // Reserve a small corner even when a portrait image has wide black bars.
  let exitTouch = null, exitTimer;
  window.addEventListener('pointerdown',e => {
    if (!api.performing || e.pointerType !== 'touch' || !e.isPrimary || e.clientX > 84 || e.clientY > 84) return;
    e.preventDefault(); e.stopPropagation();
    exitTouch = e.pointerId;
    exitTimer = setTimeout(() => { if (api.performing) perform(); },750);
  },true);
  for (const name of ['pointerup','pointercancel']) window.addEventListener(name,e => {
    if (exitTouch !== e.pointerId) return;
    clearTimeout(exitTimer); exitTouch = null; e.stopPropagation();
  },true);
  window.addEventListener('pointermove',e => {
    if (exitTouch === e.pointerId && (e.clientX > 84 || e.clientY > 84)) clearTimeout(exitTimer);
  },true);
  function key(e) {
    if (!splashGone || OFF.on || PHONETEST.running || $('#help').open || $library.open || document.querySelector('dialog[open]')) return false;
    const k = e.key.toLowerCase();
    if (k === 'p' || (api.performing && k === 'escape')) { if (!e.repeat) perform(); }
    else if (k === 'j') { if (!e.repeat) blackout(); }
    else if (k === 'u') { if (!e.repeat) hold(); }
    else return api.performing && ['m','g','h','v','?','/','tab'].includes(k);
    return true;
  }
  api.key = key;
  function blackout() {
    api.black = !api.black;
    document.body.classList.add('vj-fade');
    document.body.classList.toggle('vj-black',api.black);
    if (output?.video) output.video.style.opacity = api.black ? '0' : '1';
    pressed($('#vjBlack'),api.black);
  }
  function hold() {
    api.hold = !api.hold;
    pressed($('#vjHold'), api.hold);
  }
  function trigger(key) {
    const ri = D.queue ? D.queue[0] : (D.nxt || D.cur)?.ri;
    if (key === 'hold') return hold();
    if (key === 'blackout') return blackout();
    if (key === 'tap') return tap();
    if (key === 'auto') { setAutoShow(!S.autoShow); refreshControls(); return; }
    if (ri == null) return;
    if (key.startsWith('scene/')) {
      const n = REALMS.findIndex(r => !r.gone && r.key === key.slice(6));
      if (n >= 0) goRealm(n,1.4);
      return;
    }
    switch (key) {
      case 'previous': case 'next': goRealm((ri + REALMS.length + (key === 'next' ? 1 : -1)) % REALMS.length,1.6); break;
      case 'cycle': targets.delete('symmetry'); cycleKaleido(); break;
      case 'drop': triggerDrop(true,api.hold); break;
      case 'palette':
        if (S.palette === 'auto') nextPalette(1.2);
        else { S.palette = String((Number(S.palette)+1)%PALETTES.length); touchSetting('palette'); refreshControls(); saveSettings(); }
        break;
      case 'in': case 'out':
        targets.delete('zoom'); AUTOZ.userT = TIME; zoomTo(PTR.zoomT * (key === 'in' ? 1.25 : .8)); break;
    }
  }
  function move(key, input) {
    const u = input/127;
    if (own(steps,key)) {
      // Fold counts are discrete. Only re-plan when the detent changes.
      const choices = steps[key], value = choices[Math.round(u*(choices.length-1))];
      if (key === 'autoKal' && S.symmetry !== 'auto') {
        S.symmetry = 'auto'; onSetting('symmetry');
      } else if (S[key] === value && (key !== 'symmetry' || !autoActive(key))) return;
      S[key] = value; touchSetting(key); onSetting(key); refreshControls(); saveSettings();
      return;
    }
    if (key === 'zoom') targets.set(key, ZOOM_MIN*Math.pow(ZOOM_MAX/ZOOM_MIN,u));
    else {
      if (key === 'bloom' && autoActive(key)) S[key] = shownSetting(key);
      touchSetting(key);
      targets.set(key, u*ranges[key]);
    }
  }
  function step(dt) {
    const now = performance.now();
    if (mixerStream) meter(now);
    if (api.tempo !== 'audio' || panel.open) publish(now);
    for (const [key,target] of targets) {
      const zoom = key === 'zoom', old = zoom ? PTR.zoomT : S[key];
      const settled = Math.abs(target-old) < .0005;
      const value = settled ? target : ease(old,target,dt,.075);
      if (zoom) { AUTOZ.userT = TIME; zoomTo(value); }
      else {
        S[key] = value;
        if (ctlRefs[key] && $panel.classList.contains('open')) ctlRefs[key]();
      }
      if (settled) { targets.delete(key); if (!zoom) saveSettings(); }
    }
  }
  const validAction = k => typeof k === 'string' && (own(pads,k) || own(knobs,k) ||
    (/^scene\/[a-z][a-z0-9]{1,23}$/.test(k) && REALMS.some(r => !r.gone && k === 'scene/'+r.key)));
  const inputId = b => b.kind+':'+b.channel+':'+b.number;
  const label = b => (b.kind === 'cc' ? 'cc' : 'n') + b.number + ' · ' + b.channel;
  const payload = () => ({format:'psychonautica-midi',version:1,bindings});
  function parse(text) {
    const file = JSON.parse(text);
    if (file?.format !== 'psychonautica-midi' || file.version !== 1 ||
        !Array.isArray(file.bindings) || file.bindings.length > 512) throw Error('Invalid MIDI map');
    const keys = new Set(), inputs = new Set();
    return file.bindings.map(b => {
      if (!b || typeof b.action !== 'string' || !(own(pads,b.action) || own(knobs,b.action) || /^scene\/[a-z][a-z0-9]{1,23}$/.test(b.action)) ||
          b.kind !== (own(knobs,b.action) ? 'cc' : 'note') ||
          !Number.isInteger(b.number) || b.number < 0 || b.number > 127 ||
          !Number.isInteger(b.channel) || b.channel < 1 || b.channel > 16 ||
          keys.has(b.action) || inputs.has(inputId(b))) throw Error('Invalid or duplicate MIDI mapping');
      keys.add(b.action); inputs.add(inputId(b));
      return {action:b.action,kind:b.kind,channel:b.channel,number:b.number};
    });
  }
  function refresh() {
    for (const [key,button] of controls) {
      const b = bindings.find(x => x.action === key);
      const caption = learn === key ? (own(knobs,key) ? 'move…' : 'press…') : b ? label(b) : '+';
      button.lastElementChild.textContent = caption;
      pressed(button,learn === key);
      button.setAttribute('aria-label','Learn '+(knobs[key] || pads[key])+(b ? ', '+label(b) : ''));
    }
    const scene = $('#vjNumber').value, b = bindings.find(x => x.action === scene);
    $('#vjScene').textContent = learn === scene ? 'press pad…' : b ? label(b) : 'learn scene';
    pressed($('#vjScene'), learn === scene);
    $('#vjClear').textContent = confirmClear ? 'confirm?' : 'clear all';
    $('#vjExport').disabled = $('#vjClear').disabled = bindings.length === 0;
  }
  function save(note) {
    try { localStorage.setItem(storeKey,JSON.stringify(payload())); }
    catch (_) { note += ' Storage blocked. Export to keep this map.'; }
    message(note); refresh();
  }
  function arm(key) {
    if (!port) { message('Connect a MIDI input first.'); $('#vjConnect').focus(); return; }
    if (!validAction(key)) return;
    confirmClear = false;
    learn = learn === key ? '' : key;
    message(learn ? (own(knobs,key) ? 'Move a knob' : 'Press a pad') + ' · select again to cancel.' : 'Learning cancelled.');
    refresh();
  }
  function receive(data, time) {
    if (!port || !splashGone || OFF.on || studioDialogOpen || PHONETEST.running) return;
    const [status,number,value] = data;
    if (status >= 0xf8) { realtime(status,time); return; }
    const op = status & 240, channel = 1+(status & 15);
    if (data.length !== 3 || !(op === 0xb0 || (op === 0x90 && value > 0))) return;
    const kind = op === 0xb0 ? 'cc' : 'note';
    const b = bindings.find(x => x.kind === kind && x.number === number && x.channel === channel);
    if (learn) {
      if ((kind === 'cc') !== own(knobs,learn)) return;
      const action = learn; learn = '';
      bindings = bindings.filter(x => x !== b && x.action !== action);
      bindings.push({action,kind,number,channel});
      save('Mapped '+label(bindings.at(-1))+' · '+bindings.length+' saved.');
      return; // learning a blackout must never black out the screen
    }
    if (!b) return;
    if (kind === 'cc') move(b.action,value);
    else trigger(b.action);
  }
  function selectPort(next) {
    if (port) {
      port.onmidimessage = null;
      port.close?.().catch(()=>{}); // release exclusive hardware ports on disconnect
    }
    port = next; learn = ''; confirmClear = false; targets.clear(); resetClock();
    if (port) port.onmidimessage = e => receive(e.data,e.timeStamp);
    message(port ? 'Select a target. Pads send notes, knobs send CC.' : access ? 'Waiting for a MIDI input…' : 'MIDI disconnected.');
    refresh();
  }
  function inputs() {
    const list = access ? [...access.inputs.values()].filter(x => x.state !== 'disconnected') : [];
    const picker = $('#vjPort');
    picker.replaceChildren(...list.map(p => new Option(p.name || 'MIDI input',p.id)));
    $('#vjPorts').hidden = !list.length;
    const selected = list.find(p => p.id === port?.id) || list[0];
    if (selected) picker.value = selected.id;
    if (!selected || selected !== port) selectPort(selected);
    $('#vjConnect').textContent = access ? 'disconnect' : 'connect MIDI';
  }
  async function connect() {
    const button = $('#vjConnect');
    if (access) { access.onstatechange = null; access = null; inputs(); return; }
    button.disabled = true;
    try {
      access = simulated ? {inputs:new Map([['test',{id:'test',name:'Test controller'}]])} :
        await navigator.requestMIDIAccess({sysex:false});
      access.onstatechange = inputs;
      inputs();
    } catch (_) { message('MIDI unavailable. Check controller access in your browser and retry.'); }
    finally { button.disabled = false; }
  }
  function scenes() {
    const list = $('#vjNumber'), previous = list.value;
    list.replaceChildren(...REALMS.flatMap((r,i) => r.gone ? [] : [new Option((i+1)+' · '+r.name,'scene/'+r.key)]));
    if (validAction(previous)) list.value = previous;
    refresh();
  }
  function initMidi() {
    $('#vjMidi').hidden = false;
    $('#vjTempo').add(new Option('MIDI clock','midi'));
    for (const [group,actions] of [['#vjPads',pads],['#vjKnobs',knobs]]) {
      for (const [key,name] of Object.entries(actions)) {
        const b = document.createElement('button');
        b.append(name,document.createElement('small')); b.onclick = () => arm(key);
        b.dataset.learn = key; controls.set(key,b); $(group).appendChild(b);
      }
    }
    $('#vjConnect').onclick = connect;
    $('#vjPort').onchange = e => selectPort(access.inputs.get(e.target.value));
    $('#vjScene').onclick = () => arm($('#vjNumber').value);
    $('#vjNumber').onfocus = scenes; // a pack may have been added while the section stayed open
    $('#vjNumber').onchange = () => { learn = ''; refresh(); };
    $('#vjClear').onclick = () => {
      learn = '';
      if (!confirmClear) { confirmClear = true; refresh(); message('Press confirm to clear all mappings.'); return; }
      bindings = []; confirmClear = false; targets.clear(); save('Mappings cleared.');
    };
    $('#vjExport').onclick = () => {
      const blob = new Blob([JSON.stringify(payload(),null,2)],{type:'application/json'});
      const link = document.createElement('a');
      link.href = URL.createObjectURL(blob); link.download = 'psychonautica-midi.json'; link.click();
      setTimeout(() => URL.revokeObjectURL(link.href),30000);
    };
    const file = $('#vjFile');
    $('#vjImport').onclick = () => file.click();
    file.onchange = async () => {
      const f = file.files[0]; file.value = '';
      if (!f) return;
      try {
        if (f.size > 131072) throw Error('File too large');
        const next = parse(await f.text());
        bindings = next; learn = ''; confirmClear = false; targets.clear();
        save(bindings.length+' mappings imported.');
      } catch (_) { message('Invalid MIDI map. Existing mappings unchanged.'); }
    };
    try { const text = localStorage.getItem(storeKey); if (text) bindings = parse(text); }
    catch (_) { message('Could not load saved MIDI maps. Import a JSON map to restore them.'); }
    if (simulated) {
      window.vjTest = {
        send(data,time=performance.now()) { port?.onmidimessage?.({data:new Uint8Array(data),timeStamp:time}); },
        grid, publish, step, map:payload, clock
      };
    }
  }
  panel.ontoggle = () => {
    if (panel.open) {
      sampleTime = 0; $('#vjFps').textContent = '';
      if (!initialized) {
        initialized = api.live = true;
        if (!MOBILE && !inShell && typeof canvas.captureStream === 'function') {
          $('#vjWindow').hidden = false;
          $('#vjWindow').onclick = openOutput;
          window.addEventListener('pagehide',() => endOutput());
        }
        $('#vjPerform').onclick = perform;
        $('#vjAspect').onchange = $('#vjW').onchange = $('#vjH').onchange = aspect;
        initMixer();
        if (supported) initMidi();
        $('#vjHold').onclick = hold; $('#vjBlack').onclick = blackout;
        $('#vjTempo').onchange = e => tempo(e.target.value);
        $('#vjTap').onclick = () => trigger('tap');
      }
      if (supported) scenes();
      panel.scrollIntoView({block:'start'});
    } else cancelLearn();
  };
  function cancelLearn() {
    if (learn || confirmClear) { learn = ''; confirmClear = false; refresh(); message('Learning cancelled.'); }
  }
  api.cancelLearn = cancelLearn;
  return api;
})();
