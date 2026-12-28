// Kian Studios — procedural original music & sound (Web Audio). No samples, no copyrighted material.
import type { Mood } from './data/types';
import { SPEAKERS } from './data/world';

let ctx: AudioContext | null = null;
let master: GainNode, musicGain: GainNode, sfxGain: GainNode, reverb: ConvolverNode, reverbIn: GainNode;
let noiseBuf: AudioBuffer;
const vols = { master: 0.8, music: 0.6, sfx: 0.7, voice: 1, sfxOn: true, voiceOn: true };

export function initAudio() {
  if (ctx) {
    if (ctx.state === 'suspended') ctx.resume();
    return;
  }
  const AC = window.AudioContext || (window as unknown as { webkitAudioContext: typeof AudioContext }).webkitAudioContext;
  if (!AC) return;
  ctx = new AC();
  master = ctx.createGain();
  musicGain = ctx.createGain();
  sfxGain = ctx.createGain();
  reverb = ctx.createConvolver();
  reverbIn = ctx.createGain();
  reverbIn.gain.value = 0.55;
  // impulse response
  const len = ctx.sampleRate * 3.6;
  const ir = ctx.createBuffer(2, len, ctx.sampleRate);
  for (let c = 0; c < 2; c++) {
    const d = ir.getChannelData(c);
    for (let i = 0; i < len; i++) d[i] = (Math.random() * 2 - 1) * Math.pow(1 - i / len, 2.6);
  }
  reverb.buffer = ir;
  const wet = ctx.createGain();
  wet.gain.value = 0.7;
  reverbIn.connect(reverb);
  reverb.connect(wet);
  wet.connect(musicGain);
  musicGain.connect(master);
  sfxGain.connect(master);
  master.connect(ctx.destination);
  noiseBuf = ctx.createBuffer(1, ctx.sampleRate * 2, ctx.sampleRate);
  const nd = noiseBuf.getChannelData(0);
  for (let i = 0; i < nd.length; i++) nd[i] = Math.random() * 2 - 1;
  applyVolumes();
  if (pendingMood) playMusic(pendingMood);
}

function applyVolumes() {
  if (!ctx) return;
  master.gain.value = vols.master;
  musicGain.gain.value = vols.music * 0.9;
  sfxGain.gain.value = vols.sfxOn ? vols.sfx : 0;
}
export function setVolumes(v: Partial<typeof vols>) {
  Object.assign(vols, v);
  applyVolumes();
}

// ---------- Scale: Dastgah-e Shur flavour (D, E half-flat, F, G, A, Bb, C) ----------
const SCALE = [0, 150, 300, 500, 700, 800, 1000];
const BASE = 293.66; // D4
function fr(idx: number) {
  const oct = Math.floor(idx / 7);
  const d = ((idx % 7) + 7) % 7;
  return BASE * Math.pow(2, (SCALE[d] + oct * 1200) / 1200);
}

function noiseSrc() {
  const s = ctx!.createBufferSource();
  s.buffer = noiseBuf;
  s.loop = true;
  return s;
}

type Bus = GainNode;
function send(node: AudioNode, bus: Bus, wet = 0.4) {
  node.connect(bus);
  const g = ctx!.createGain();
  g.gain.value = wet;
  node.connect(g);
  g.connect(reverbIn);
}

function pluck(bus: Bus, t: number, f: number, vel = 0.3, dur = 2.2) {
  const c = ctx!;
  const o1 = c.createOscillator();
  const o2 = c.createOscillator();
  o1.type = 'triangle';
  o2.type = 'sine';
  o1.frequency.value = f;
  o2.frequency.value = f * 2.003;
  const lp = c.createBiquadFilter();
  lp.type = 'lowpass';
  lp.frequency.setValueAtTime(Math.min(f * 8, 7000), t);
  lp.frequency.exponentialRampToValueAtTime(f * 1.5, t + dur);
  const g = c.createGain();
  g.gain.setValueAtTime(0.0001, t);
  g.gain.exponentialRampToValueAtTime(vel, t + 0.006);
  g.gain.exponentialRampToValueAtTime(0.0008, t + dur);
  const g2 = c.createGain();
  g2.gain.value = 0.35;
  o1.connect(lp);
  o2.connect(g2);
  g2.connect(lp);
  lp.connect(g);
  send(g, bus, 0.5);
  o1.start(t);
  o2.start(t);
  o1.stop(t + dur + 0.1);
  o2.stop(t + dur + 0.1);
}

function flute(bus: Bus, t: number, f: number, dur: number, vol = 0.12) {
  const c = ctx!;
  const o = c.createOscillator();
  o.type = 'sine';
  o.frequency.value = f;
  const lfo = c.createOscillator();
  lfo.frequency.value = 5;
  const lg = c.createGain();
  lg.gain.value = f * 0.006;
  lfo.connect(lg);
  lg.connect(o.frequency);
  const n = noiseSrc();
  const bp = c.createBiquadFilter();
  bp.type = 'bandpass';
  bp.frequency.value = f * 2;
  bp.Q.value = 3;
  const ng = c.createGain();
  ng.gain.value = vol * 0.35;
  n.connect(bp);
  bp.connect(ng);
  const g = c.createGain();
  g.gain.setValueAtTime(0.0001, t);
  g.gain.linearRampToValueAtTime(vol, t + Math.min(0.5, dur * 0.35));
  g.gain.linearRampToValueAtTime(vol * 0.7, t + dur * 0.7);
  g.gain.linearRampToValueAtTime(0.0001, t + dur + 0.6);
  o.connect(g);
  ng.connect(g);
  send(g, bus, 0.7);
  o.start(t);
  lfo.start(t);
  n.start(t);
  o.stop(t + dur + 0.7);
  lfo.stop(t + dur + 0.7);
  n.stop(t + dur + 0.7);
}

function pad(bus: Bus, t: number, freqs: number[], dur: number, vol = 0.05) {
  const c = ctx!;
  freqs.forEach((f) => {
    [-7, 7].forEach((det) => {
      const o = c.createOscillator();
      o.type = 'sawtooth';
      o.frequency.value = f;
      o.detune.value = det;
      const lp = c.createBiquadFilter();
      lp.type = 'lowpass';
      lp.frequency.value = 700;
      const g = c.createGain();
      g.gain.setValueAtTime(0.0001, t);
      g.gain.linearRampToValueAtTime(vol, t + dur * 0.45);
      g.gain.linearRampToValueAtTime(0.0001, t + dur * 1.15);
      o.connect(lp);
      lp.connect(g);
      send(g, bus, 0.6);
      o.start(t);
      o.stop(t + dur * 1.2);
    });
  });
}

function drone(bus: Bus, t: number, f: number, dur: number, vol = 0.1) {
  const c = ctx!;
  const o = c.createOscillator();
  o.type = 'sawtooth';
  o.frequency.value = f;
  const o2 = c.createOscillator();
  o2.type = 'sine';
  o2.frequency.value = f;
  const lp = c.createBiquadFilter();
  lp.type = 'lowpass';
  lp.frequency.value = 260;
  const g = c.createGain();
  g.gain.setValueAtTime(0.0001, t);
  g.gain.linearRampToValueAtTime(vol, t + 1.2);
  g.gain.setValueAtTime(vol, t + dur - 0.3);
  g.gain.linearRampToValueAtTime(0.0001, t + dur + 1.2);
  o.connect(lp);
  o2.connect(g);
  lp.connect(g);
  send(g, bus, 0.25);
  o.start(t);
  o2.start(t);
  o.stop(t + dur + 1.3);
  o2.stop(t + dur + 1.3);
}

function daf(bus: Bus, t: number, kind: 'dum' | 'tak', vol = 0.3) {
  const c = ctx!;
  if (kind === 'dum') {
    const o = c.createOscillator();
    o.frequency.setValueAtTime(140, t);
    o.frequency.exponentialRampToValueAtTime(52, t + 0.18);
    const g = c.createGain();
    g.gain.setValueAtTime(vol, t);
    g.gain.exponentialRampToValueAtTime(0.001, t + 0.45);
    o.connect(g);
    send(g, bus, 0.35);
    o.start(t);
    o.stop(t + 0.5);
  } else {
    const n = noiseSrc();
    const hp = c.createBiquadFilter();
    hp.type = 'bandpass';
    hp.frequency.value = 2600;
    hp.Q.value = 1.2;
    const g = c.createGain();
    g.gain.setValueAtTime(vol * 0.7, t);
    g.gain.exponentialRampToValueAtTime(0.001, t + 0.09);
    n.connect(hp);
    hp.connect(g);
    send(g, bus, 0.3);
    n.start(t);
    n.stop(t + 0.12);
  }
}

type Note = [number, number, number]; // idx, beatOffset, beats
interface MoodCfg {
  bpm: number;
  phrases: Note[][];
  chords: number[][]; // idx lists (relative to D3 = idx-7)
  melody: 'pluck' | 'flute' | 'both';
  perc?: 'menu' | 'explore' | 'tension';
  arp?: number[];
  droneVol: number;
  padVol: number;
  melVol: number;
}

const MOODS: Record<Mood, MoodCfg> = {
  menu: {
    bpm: 58, droneVol: 0.1, padVol: 0.05, melVol: 0.3, melody: 'both', perc: 'menu',
    chords: [[0, 2, 4], [0, 3, 4], [-2, 0, 2], [0, 2, 4]],
    phrases: [
      [[4, 0, 1.5], [5, 1.5, 0.5], [4, 2, 1], [3, 3, 1], [2, 4, 1.5], [1, 5.5, 0.5], [0, 6, 2]],
      [[7, 0, 2], [6, 2, 1], [5, 3, 1], [4, 4, 2], [3, 6, 1], [4, 7, 1]],
      [[0, 0, 1], [2, 1, 1], [4, 2, 1], [7, 3, 2], [6, 5, 1], [4, 6, 2]],
      [[5, 0, 1], [4, 1, 1], [3, 2, 1], [2, 3, 1], [1, 4, 2], [0, 6, 2]],
    ],
  },
  explore: {
    bpm: 80, droneVol: 0.06, padVol: 0.03, melVol: 0.24, melody: 'pluck', perc: 'explore', arp: [0, 2, 4, 2, 0, 2, 4, 7],
    chords: [[0, 2, 4], [0, 3, 5], [-1, 1, 3], [0, 2, 4]],
    phrases: [
      [[4, 0, 1], [5, 1, 0.5], [4, 1.5, 0.5], [2, 2, 1], [3, 3, 1], [2, 4, 1], [1, 5, 1], [0, 6, 2]],
      [[7, 0, 1], [6, 1, 1], [4, 2, 1], [5, 3, 1], [4, 4, 2], [2, 6, 2]],
      [[2, 0, 0.5], [4, 0.5, 0.5], [7, 1, 1], [6, 2, 1], [4, 3, 1], [3, 4, 2]],
    ],
  },
  story: {
    bpm: 50, droneVol: 0.07, padVol: 0.05, melVol: 0.26, melody: 'both',
    chords: [[0, 2, 4], [-2, 0, 2], [0, 3, 5], [-1, 1, 4]],
    phrases: [
      [[4, 0, 2], [3, 2, 2], [2, 4, 2], [0, 6, 2]],
      [[7, 0, 3], [5, 3, 1], [4, 4, 2], [3, 6, 2]],
      [[2, 0, 2], [4, 2, 2], [3, 4, 1], [1, 5, 1], [0, 6, 2]],
    ],
  },
  tension: {
    bpm: 92, droneVol: 0.12, padVol: 0.04, melVol: 0.3, melody: 'pluck', perc: 'tension',
    chords: [[-7, -5, -3], [-7, -4, -2], [-8, -6, -4], [-7, -5, -3]],
    phrases: [
      [[0, 0, 0.5], [0, 0.5, 0.5], [1, 1, 1], [0, 2, 1], [-1, 3, 1], [0, 4, 2], [2, 6, 2]],
      [[2, 0, 1], [1, 1, 1], [0, 2, 1], [1, 3, 1], [2, 4, 2], [3, 6, 2]],
      [[4, 0, 1], [3, 1, 0.5], [2, 1.5, 0.5], [1, 2, 1], [0, 3, 1], [-1, 4, 4]],
    ],
  },
  ending: {
    bpm: 40, droneVol: 0.08, padVol: 0.06, melVol: 0.3, melody: 'both',
    chords: [[0, 2, 4], [-2, 0, 3], [-1, 1, 3], [-3, -1, 0]],
    phrases: [
      [[4, 0, 2], [3, 2, 2], [2, 4, 2], [1, 6, 2]],
      [[7, 0, 3], [6, 3, 1], [5, 4, 2], [4, 6, 2]],
      [[2, 0, 2], [1, 2, 2], [0, 4, 4]],
    ],
  },
};

let curMood: Mood | null = null;
let pendingMood: Mood | null = null;
let bus: Bus | null = null;
let timer: number | undefined;
let nextT = 0;
let bar = 0;
let seed = 1;
const rnd = () => ((seed = (seed * 16807) % 2147483647) - 1) / 2147483646;

function scheduleBar(m: MoodCfg, b: Bus, t: number, barIdx: number) {
  const beat = 60 / m.bpm;
  const barDur = beat * 4;
  // drone
  if (barIdx % 2 === 0) {
    drone(b, t, fr(-14), barDur * 2, m.droneVol);
    drone(b, t, fr(-10), barDur * 2, m.droneVol * 0.5);
  }
  // pad
  const chord = m.chords[Math.floor(barIdx / 2) % m.chords.length];
  if (barIdx % 2 === 0) pad(b, t, chord.map((i) => fr(i - 7)), barDur * 2, m.padVol);
  // percussion
  if (m.perc === 'menu') {
    daf(b, t, 'dum', 0.28);
    daf(b, t + beat * 2, 'tak', 0.14);
    daf(b, t + beat * 3, 'tak', 0.1);
    if (barIdx % 4 === 3) {
      daf(b, t + beat * 3.5, 'tak', 0.1);
      daf(b, t + beat * 2.5, 'dum', 0.14);
    }
  } else if (m.perc === 'explore') {
    daf(b, t, 'dum', 0.18);
    daf(b, t + beat * 1.5, 'tak', 0.08);
    daf(b, t + beat * 2, 'dum', 0.12);
    daf(b, t + beat * 3, 'tak', 0.08);
  } else if (m.perc === 'tension') {
    [0, 1.5, 2, 3].forEach((o, i) => daf(b, t + beat * o, i % 2 === 0 ? 'dum' : 'tak', i === 0 ? 0.36 : 0.2));
    if (barIdx % 2 === 1) daf(b, t + beat * 3.5, 'dum', 0.2);
  }
  // arpeggio
  if (m.arp) {
    m.arp.forEach((i, k) => {
      const root = chord[0];
      pluck(b, t + (beat / 2) * k, fr(i + root), 0.07 + (k % 2 === 0 ? 0.03 : 0), 1.4);
    });
  }
  // melody — every 2 bars; leave gaps
  if (barIdx % 2 === 0 && (m.perc !== 'menu' || barIdx % 4 !== 0 || barIdx > 0) && rnd() > 0.12) {
    const ph = m.phrases[Math.floor(rnd() * m.phrases.length)];
    ph.forEach(([idx, off, d]) => {
      const f = fr(idx);
      const tt = t + off * beat;
      const dur = d * beat;
      if (m.melody === 'pluck' || m.melody === 'both') pluck(b, tt, f, m.melVol * (0.8 + rnd() * 0.3), Math.max(1.6, dur + 1.2));
      if (m.melody === 'flute' || (m.melody === 'both' && barIdx % 4 === 2)) flute(b, tt, f * 0.5 * 2, dur * 0.95, 0.07);
    });
  }
  return barDur;
}

function tick() {
  if (!ctx || !curMood || !bus) return;
  const m = MOODS[curMood];
  while (nextT < ctx.currentTime + 0.8) {
    const d = scheduleBar(m, bus, nextT, bar);
    nextT += d;
    bar++;
  }
  timer = window.setTimeout(tick, 250);
}

export function playMusic(mood: Mood | null) {
  pendingMood = mood;
  if (!ctx) return;
  if (mood === curMood) return;
  const c = ctx;
  if (bus) {
    const old = bus;
    old.gain.cancelScheduledValues(c.currentTime);
    old.gain.setValueAtTime(old.gain.value, c.currentTime);
    old.gain.linearRampToValueAtTime(0, c.currentTime + 2.5);
    setTimeout(() => old.disconnect(), 5000);
  }
  if (timer) clearTimeout(timer);
  curMood = mood;
  if (!mood) {
    bus = null;
    return;
  }
  bus = c.createGain();
  bus.gain.setValueAtTime(0, c.currentTime);
  bus.gain.linearRampToValueAtTime(1, c.currentTime + 2.5);
  bus.connect(musicGain);
  bar = 0;
  seed = 7 + Math.floor(Math.random() * 1000);
  nextT = c.currentTime + 0.2;
  tick();
}

// ---------- Ambience ----------
let amb: { src: AudioBufferSourceNode; g: GainNode } | null = null;
const AMB: Record<string, [number, number]> = { persis: [520, 0.05], ecbatana: [380, 0.06], sardis: [820, 0.04], babylon: [1000, 0.045], pasargadae: [460, 0.05], steppe: [300, 0.08] };
export function setAmbience(loc: string | null) {
  if (!ctx) return;
  if (amb) {
    const a = amb;
    a.g.gain.linearRampToValueAtTime(0, ctx.currentTime + 1);
    setTimeout(() => { try { a.src.stop(); } catch { /* */ } }, 1200);
    amb = null;
  }
  if (!loc || !AMB[loc]) return;
  const [f, v] = AMB[loc];
  const src = noiseSrc();
  const bp = ctx.createBiquadFilter();
  bp.type = 'bandpass';
  bp.frequency.value = f;
  bp.Q.value = 0.7;
  const lfo = ctx.createOscillator();
  lfo.frequency.value = 0.13;
  const lg = ctx.createGain();
  lg.gain.value = f * 0.4;
  lfo.connect(lg);
  lg.connect(bp.frequency);
  const g = ctx.createGain();
  g.gain.setValueAtTime(0, ctx.currentTime);
  g.gain.linearRampToValueAtTime(v, ctx.currentTime + 2);
  src.connect(bp);
  bp.connect(g);
  g.connect(sfxGain);
  src.start();
  lfo.start();
  amb = { src, g };
}

// ---------- SFX ----------
export type Sfx = 'click' | 'hover' | 'pickup' | 'success' | 'build' | 'coin' | 'page' | 'error' | 'step';
export function sfx(name: Sfx) {
  if (!ctx || !vols.sfxOn) return;
  const t = ctx.currentTime;
  const c = ctx;
  const blip = (f: number, d: number, type: OscillatorType, v: number, at = 0) => {
    const o = c.createOscillator();
    o.type = type;
    o.frequency.value = f;
    const g = c.createGain();
    g.gain.setValueAtTime(0.0001, t + at);
    g.gain.exponentialRampToValueAtTime(v, t + at + 0.01);
    g.gain.exponentialRampToValueAtTime(0.0001, t + at + d);
    o.connect(g);
    g.connect(sfxGain);
    o.start(t + at);
    o.stop(t + at + d + 0.05);
  };
  switch (name) {
    case 'click': blip(520, 0.1, 'triangle', 0.18); blip(780, 0.12, 'sine', 0.08, 0.02); break;
    case 'hover': blip(660, 0.05, 'sine', 0.04); break;
    case 'pickup': blip(fr(2), 0.4, 'triangle', 0.2); blip(fr(4), 0.45, 'triangle', 0.2, 0.1); blip(fr(7), 0.6, 'triangle', 0.2, 0.2); break;
    case 'success': [0, 2, 4, 7].forEach((i, k) => blip(fr(i), 0.8, 'triangle', 0.2, k * 0.12)); break;
    case 'build': daf(sfxGain, t, 'dum', 0.4); daf(sfxGain, t + 0.15, 'tak', 0.25); blip(200, 0.2, 'square', 0.05, 0.1); break;
    case 'coin': blip(1400, 0.15, 'triangle', 0.14); blip(1900, 0.22, 'triangle', 0.12, 0.07); break;
    case 'page': {
      const n = noiseSrc();
      const bp = c.createBiquadFilter();
      bp.type = 'bandpass';
      bp.frequency.value = 2000;
      const g = c.createGain();
      g.gain.setValueAtTime(0.0001, t);
      g.gain.linearRampToValueAtTime(0.1, t + 0.08);
      g.gain.linearRampToValueAtTime(0.0001, t + 0.3);
      n.connect(bp); bp.connect(g); g.connect(sfxGain);
      n.start(t); n.stop(t + 0.35);
      break;
    }
    case 'error': blip(150, 0.25, 'sawtooth', 0.1); break;
    case 'step': daf(sfxGain, t, 'tak', 0.05); break;
  }
}

// ---------- Voice (browser speech synthesis; Persian voice must be installed on the device) ----------
let faVoice: SpeechSynthesisVoice | null = null;
function findVoice() {
  if (typeof speechSynthesis === 'undefined') return null;
  const vs = speechSynthesis.getVoices();
  faVoice = vs.find((v) => v.lang.toLowerCase().startsWith('fa')) || null;
  return faVoice;
}
if (typeof speechSynthesis !== 'undefined') {
  speechSynthesis.onvoiceschanged = () => findVoice();
}
export function voiceAvailable() {
  return !!(faVoice || findVoice());
}
export function speak(text: string, who: string) {
  if (!vols.voiceOn || typeof speechSynthesis === 'undefined') return false;
  speechSynthesis.cancel();
  const v = faVoice || findVoice();
  if (!v) return false;
  const u = new SpeechSynthesisUtterance(text);
  u.voice = v;
  u.lang = v.lang;
  const sp = SPEAKERS[who] || SPEAKERS.narr;
  u.pitch = sp.pitch;
  u.rate = sp.rate;
  u.volume = Math.min(1, vols.voice * vols.master);
  speechSynthesis.speak(u);
  return true;
}
export function stopSpeak() {
  if (typeof speechSynthesis !== 'undefined') speechSynthesis.cancel();
}
