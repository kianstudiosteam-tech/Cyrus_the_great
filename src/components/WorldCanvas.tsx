import { useEffect, useRef } from 'react';
import type { MutableRefObject } from 'react';
import type { Chapter, Poi } from '../data/types';
import { renderStatic, poiXY, WORLD_W, WORLD_H } from './worldArt';
import type { Settings } from '../store';
import { sfx } from '../audio';

export const lastPos: Record<number, { x: number; y: number }> = {};

interface Props {
  chapter: Chapter;
  settings: Settings;
  paused: boolean;
  quest: Set<string>;
  done: Set<string>;
  onNear: (p: Poi | null) => void;
  onInteract: (p: Poi) => void;
  dpad: MutableRefObject<{ x: number; y: number; sprint: boolean }>;
  cyrus: boolean;
}

const ROLE_COL = ['#7b3f3f', '#3f5f7b', '#5f7b3f', '#7b6a3f', '#5a3f7b', '#3f7b6f', '#8a5a2f'];
const hashStr = (s: string) => [...s].reduce((a, c) => (a * 31 + c.charCodeAt(0)) >>> 0, 7);

export default function WorldCanvas(props: Props) {
  const ref = useRef<HTMLCanvasElement>(null);
  const P = useRef(props);
  P.current = props;

  useEffect(() => {
    const cv = ref.current!;
    const ctx = cv.getContext('2d')!;
    const ch = props.chapter;
    const stat = renderStatic(ch);
    const pois = ch.pois.map((p) => ({ p, ...poiXY(p) }));
    const start = lastPos[ch.num] || { x: WORLD_W / 2, y: WORLD_H * 0.72 };
    const me = { x: start.x, y: start.y, vx: 0, vy: 0, face: 1, walk: 0 };
    const keys = new Set<string>();
    let target: { x: number; y: number } | null = null;
    let near: Poi | null = null;
    let raf = 0;
    let last = performance.now();
    let stepT = 0;
    let camX = 0, camY = 0;

    const resize = () => {
      const r = cv.getBoundingClientRect();
      const s = Math.min(window.devicePixelRatio || 1, 2) * Math.min(P.current.settings.resScale, 1.25);
      cv.width = Math.max(2, Math.floor(r.width * s));
      cv.height = Math.max(2, Math.floor(r.height * s));
    };
    resize();
    const ro = new ResizeObserver(resize);
    ro.observe(cv);

    const kd = (e: KeyboardEvent) => {
      if (P.current.paused) return;
      const k = P.current.settings.keys;
      keys.add(e.code);
      if (['ArrowUp', 'ArrowDown', 'ArrowLeft', 'ArrowRight', 'Space'].includes(e.code)) e.preventDefault();
      if ((e.code === k.interact || e.code === 'Enter') && near && !e.repeat) P.current.onInteract(near);
      target = null;
    };
    const ku = (e: KeyboardEvent) => keys.delete(e.code);
    window.addEventListener('keydown', kd);
    window.addEventListener('keyup', ku);

    const click = (e: MouseEvent) => {
      if (P.current.paused) return;
      const r = cv.getBoundingClientRect();
      const sc = Math.min(1, Math.max(0.7, r.width / 1100));
      const wx = camX + (e.clientX - r.left) / sc, wy = camY + (e.clientY - r.top) / sc;
      // click on a POI near the player → interact
      const hit = pois.find((q) => Math.hypot(q.x - wx, q.y - wy) < 60);
      if (hit && Math.hypot(hit.x - me.x, hit.y - me.y) < 130) { P.current.onInteract(hit.p); return; }
      target = { x: Math.max(20, Math.min(WORLD_W - 20, wx)), y: Math.max(20, Math.min(WORLD_H - 20, wy)) };
    };
    cv.addEventListener('click', click);

    const frame = (now: number) => {
      raf = requestAnimationFrame(frame);
      const dt = Math.min(0.05, (now - last) / 1000);
      last = now;
      const { settings, paused, dpad } = P.current;
      const K = settings.keys;
      const W = cv.width, H = cv.height;
      const r = cv.getBoundingClientRect();
      const cssW = r.width || 1;
      const zoom = Math.min(1, Math.max(0.7, cssW / 1100)) * (W / cssW);
      const vw = W / zoom, vh = H / zoom;

      // input
      let ix = 0, iy = 0;
      if (!paused) {
        if (keys.has(K.left) || keys.has('ArrowLeft')) ix -= 1;
        if (keys.has(K.right) || keys.has('ArrowRight')) ix += 1;
        if (keys.has(K.up) || keys.has('ArrowUp')) iy -= 1;
        if (keys.has(K.down) || keys.has('ArrowDown')) iy += 1;
        ix += dpad.current.x; iy += dpad.current.y;
        if (!ix && !iy && target) {
          const dx = target.x - me.x, dy = target.y - me.y, d = Math.hypot(dx, dy);
          if (d < 8) target = null; else { ix = dx / d; iy = dy / d; }
        }
      }
      const len = Math.hypot(ix, iy);
      const sprint = keys.has(K.sprint) || dpad.current.sprint;
      const sp = sprint ? 380 : 230;
      if (len > 0) {
        me.vx = (ix / len) * sp; me.vy = (iy / len) * sp;
        if (ix !== 0) me.face = ix > 0 ? 1 : -1;
        me.walk += dt * (sprint ? 14 : 10);
        stepT -= dt;
        if (stepT <= 0) { sfx('step'); stepT = sprint ? 0.22 : 0.34; }
      } else { me.vx = me.vy = 0; }
      me.x = Math.max(30, Math.min(WORLD_W - 30, me.x + me.vx * dt));
      me.y = Math.max(40, Math.min(WORLD_H - 20, me.y + me.vy * dt));
      lastPos[ch.num] = { x: me.x, y: me.y };

      // nearest
      let best: Poi | null = null, bd = 105;
      pois.forEach((q) => {
        const d = Math.hypot(q.x - me.x, q.y - me.y);
        const isItemGone = q.p.type === 'item' && P.current.done.has(q.p.id);
        if (d < bd && !isItemGone) { bd = d; best = q.p; }
      });
      if (best !== near) { near = best; P.current.onNear(near); }

      // camera
      camX += (Math.max(0, Math.min(WORLD_W - vw, me.x - vw / 2)) - camX) * Math.min(1, dt * 6);
      camY += (Math.max(0, Math.min(WORLD_H - vh, me.y - vh / 2)) - camY) * Math.min(1, dt * 6);
      if (vw > WORLD_W) camX = (WORLD_W - vw) / 2;
      if (vh > WORLD_H) camY = (WORLD_H - vh) / 2;

      // draw
      ctx.setTransform(1, 0, 0, 1, 0, 0);
      ctx.fillStyle = '#0a0813'; ctx.fillRect(0, 0, W, H);
      ctx.setTransform(zoom, 0, 0, zoom, -camX * zoom, -camY * zoom);
      ctx.drawImage(stat, 0, 0);
      const tNow = now / 1000;

      // dynamic entities sorted by y
      type E = { y: number; draw: () => void };
      const ents: E[] = [];
      pois.forEach((q) => {
        const { p } = q;
        const isDone = P.current.done.has(p.id);
        const isQuest = P.current.quest.has(p.id) && !isDone;
        if (p.type === 'npc') {
          ents.push({ y: q.y, draw: () => {
            const col = ROLE_COL[hashStr(p.role || p.name) % ROLE_COL.length];
            const bob = Math.sin(tNow * 2 + q.x) * 1.2;
            ctx.fillStyle = 'rgba(0,0,0,.3)'; ctx.beginPath(); ctx.ellipse(q.x, q.y + 2, 14, 5, 0, 0, 7); ctx.fill();
            ctx.fillStyle = col; ctx.beginPath(); ctx.roundRect(q.x - 10, q.y - 30 + bob, 20, 32, 6); ctx.fill();
            ctx.fillStyle = 'rgba(255,255,255,.18)'; ctx.fillRect(q.x - 10, q.y - 14 + bob, 20, 3);
            ctx.fillStyle = '#d9b48f'; ctx.beginPath(); ctx.arc(q.x, q.y - 38 + bob, 8, 0, 7); ctx.fill();
            ctx.fillStyle = '#2b2118'; ctx.beginPath(); ctx.arc(q.x, q.y - 41 + bob, 8, Math.PI, 0); ctx.fill();
          } });
        } else if (p.type === 'item' && !isDone) {
          ents.push({ y: q.y, draw: () => {
            const bob = Math.sin(tNow * 2.5 + q.x) * 5;
            const g = ctx.createRadialGradient(q.x, q.y - 22 + bob, 2, q.x, q.y - 22 + bob, 40);
            g.addColorStop(0, 'rgba(255,225,140,.9)'); g.addColorStop(1, 'rgba(255,200,90,0)');
            ctx.fillStyle = g; ctx.beginPath(); ctx.arc(q.x, q.y - 22 + bob, 40, 0, 7); ctx.fill();
            ctx.fillStyle = '#f0c75e'; ctx.strokeStyle = '#7a5a1a'; ctx.lineWidth = 2;
            ctx.beginPath(); ctx.moveTo(q.x, q.y - 40 + bob); ctx.lineTo(q.x + 12, q.y - 22 + bob); ctx.lineTo(q.x, q.y - 4 + bob); ctx.lineTo(q.x - 12, q.y - 22 + bob); ctx.closePath(); ctx.fill(); ctx.stroke();
            ctx.fillStyle = 'rgba(0,0,0,.25)'; ctx.beginPath(); ctx.ellipse(q.x, q.y + 4, 12, 4, 0, 0, 7); ctx.fill();
          } });
        } else if (p.type === 'place') {
          // ground ring
          ents.push({ y: q.y - 1000, draw: () => {
            if (!isDone) {
              ctx.strokeStyle = isQuest ? 'rgba(255,215,120,.85)' : 'rgba(255,240,200,.35)'; ctx.lineWidth = 3;
              ctx.setLineDash([10, 8]); ctx.beginPath(); ctx.ellipse(q.x, q.y + 24, 100 + Math.sin(tNow * 2) * 4, 30, 0, 0, 7); ctx.stroke(); ctx.setLineDash([]);
            }
          } });
        }
        // labels & quest markers (top layer)
        ents.push({ y: 1e6, draw: () => {
          const showLabel = near === p || isQuest;
          const ly = q.y - (p.type === 'place' ? (p.shape === 'tomb' ? 200 : p.shape === 'ziggurat' ? 190 : 150) : 62);
          if (isQuest) {
            const bob = Math.sin(tNow * 3) * 4;
            ctx.fillStyle = '#ffd36e'; ctx.strokeStyle = '#6a4a0a'; ctx.lineWidth = 2;
            ctx.beginPath(); ctx.moveTo(q.x, ly - 16 + bob); ctx.lineTo(q.x + 9, ly - 30 + bob); ctx.lineTo(q.x - 9, ly - 30 + bob); ctx.closePath(); ctx.fill(); ctx.stroke();
          }
          if (showLabel) {
            ctx.font = '600 15px Vazirmatn, Tahoma, sans-serif'; ctx.direction = 'rtl'; ctx.textAlign = 'center';
            const w = ctx.measureText(p.name).width + 18;
            ctx.fillStyle = 'rgba(10,8,19,.82)'; ctx.strokeStyle = 'rgba(224,184,102,.6)'; ctx.lineWidth = 1;
            ctx.beginPath(); ctx.roundRect(q.x - w / 2, ly - 44, w, 24, 6); ctx.fill(); ctx.stroke();
            ctx.fillStyle = isDone ? '#9fd6a0' : '#f5e3b0'; ctx.fillText(p.name, q.x, ly - 27);
          }
        } });
      });
      // player
      ents.push({ y: me.y, draw: () => {
        const moving = me.vx !== 0 || me.vy !== 0;
        const bob = moving ? Math.abs(Math.sin(me.walk)) * -4 : Math.sin(tNow * 2) * -1.5;
        ctx.fillStyle = 'rgba(0,0,0,.32)'; ctx.beginPath(); ctx.ellipse(me.x, me.y + 2, 16, 6, 0, 0, 7); ctx.fill();
        if (P.current.cyrus) {
          ctx.save(); ctx.translate(me.x, me.y + bob); ctx.scale(me.face, 1);
          ctx.fillStyle = '#c99a2e'; ctx.beginPath(); ctx.moveTo(-8, -30); ctx.lineTo(-18, 2); ctx.lineTo(4, 0); ctx.closePath(); ctx.fill();
          ctx.fillStyle = '#4b2a73'; ctx.beginPath(); ctx.roundRect(-11, -32, 22, 34, 6); ctx.fill();
          ctx.fillStyle = '#e0b866'; ctx.fillRect(-11, -18, 22, 4); ctx.fillRect(-11, -32, 22, 3);
          ctx.fillStyle = '#d9b48f'; ctx.beginPath(); ctx.arc(0, -41, 8.5, 0, 7); ctx.fill();
          ctx.fillStyle = '#2b2118'; ctx.beginPath(); ctx.arc(0, -43, 8.5, Math.PI, 0); ctx.fill();
          ctx.fillStyle = '#e0b866'; ctx.fillRect(-8, -51, 16, 5);
          ctx.restore();
        } else {
          const f = 0.8 + Math.sin(tNow * 6) * 0.08;
          const gl = ctx.createRadialGradient(me.x, me.y - 26 + bob, 2, me.x, me.y - 26 + bob, 52);
          gl.addColorStop(0, 'rgba(255,235,170,.95)'); gl.addColorStop(0.4, 'rgba(255,190,90,.45)'); gl.addColorStop(1, 'rgba(255,150,60,0)');
          ctx.fillStyle = gl; ctx.beginPath(); ctx.arc(me.x, me.y - 26 + bob, 52, 0, 7); ctx.fill();
          ctx.fillStyle = '#ffe9a8'; ctx.beginPath(); ctx.moveTo(me.x, me.y - 52 * f + bob); ctx.quadraticCurveTo(me.x + 14, me.y - 28 + bob, me.x, me.y - 8 + bob); ctx.quadraticCurveTo(me.x - 14, me.y - 28 + bob, me.x, me.y - 52 * f + bob); ctx.fill();
        }
      } });
      ents.sort((a, b) => a.y - b.y).forEach((e) => e.draw());

      // time-of-day tint
      ctx.setTransform(1, 0, 0, 1, 0, 0);
      const tint = { dawn: 'rgba(255,150,120,.12)', day: '', dusk: 'rgba(255,120,50,.17)', night: 'rgba(10,20,70,.45)' }[ch.tod];
      if (tint) { ctx.fillStyle = tint; ctx.fillRect(0, 0, W, H); }
      const vg = ctx.createRadialGradient(W / 2, H / 2, Math.min(W, H) * 0.35, W / 2, H / 2, Math.max(W, H) * 0.75);
      vg.addColorStop(0, 'rgba(0,0,0,0)'); vg.addColorStop(1, 'rgba(0,0,0,.5)');
      ctx.fillStyle = vg; ctx.fillRect(0, 0, W, H);

      // minimap
      const mw = Math.min(190, W * 0.22) , mh = mw * (WORLD_H / WORLD_W);
      const mx = 16, my = H - mh - 16, ms = mw / WORLD_W;
      ctx.fillStyle = 'rgba(10,8,19,.78)'; ctx.strokeStyle = 'rgba(224,184,102,.7)'; ctx.lineWidth = 2;
      ctx.fillRect(mx - 3, my - 3, mw + 6, mh + 6); ctx.strokeRect(mx - 3, my - 3, mw + 6, mh + 6);
      ctx.globalAlpha = 0.75; ctx.drawImage(stat, mx, my, mw, mh); ctx.globalAlpha = 1;
      pois.forEach((q) => {
        if (q.p.type === 'item' && P.current.done.has(q.p.id)) return;
        ctx.fillStyle = P.current.quest.has(q.p.id) && !P.current.done.has(q.p.id) ? '#ffd36e' : q.p.type === 'npc' ? '#7fb2ff' : q.p.type === 'item' ? '#f0a35e' : '#ffffff';
        ctx.beginPath(); ctx.arc(mx + q.x * ms, my + q.y * ms, 3.2, 0, 7); ctx.fill();
      });
      ctx.fillStyle = '#ff5a5a'; ctx.beginPath(); ctx.arc(mx + me.x * ms, my + me.y * ms, 4, 0, 7); ctx.fill();
      ctx.strokeStyle = 'rgba(255,255,255,.6)'; ctx.lineWidth = 1; ctx.strokeRect(mx + camX * ms, my + camY * ms, vw * ms, vh * ms);
    };
    raf = requestAnimationFrame(frame);
    return () => {
      cancelAnimationFrame(raf);
      ro.disconnect();
      window.removeEventListener('keydown', kd);
      window.removeEventListener('keyup', ku);
      cv.removeEventListener('click', click);
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [props.chapter.num]);

  return <canvas ref={ref} className="absolute inset-0 w-full h-full" style={{ cursor: 'pointer', touchAction: 'none' }} />;
}
