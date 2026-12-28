import type { Chapter, Loc, Poi } from '../data/types';

export const WORLD_W = 2400;
export const WORLD_H = 1500;
export const poiXY = (p: Poi) => ({ x: Math.max(110, Math.min(WORLD_W - 110, (p.x / 100) * WORLD_W)), y: Math.max(120, Math.min(WORLD_H - 90, (p.y / 100) * WORLD_H)) });

const GROUND: Record<Loc, { base: string; patch: string[]; }> = {
  persis: { base: '#8c8453', patch: ['#7c8a4a', '#a39060', '#6f7a44'] },
  ecbatana: { base: '#7d7566', patch: ['#6b6a5c', '#8d8571', '#5f6a55'] },
  sardis: { base: '#7f8a56', patch: ['#6c8a4a', '#8a9a60', '#74804a'] },
  babylon: { base: '#b59c68', patch: ['#a58b58', '#c2aa76', '#8f9a58'] },
  pasargadae: { base: '#86905a', patch: ['#78864e', '#9aa266', '#6e7d48'] },
  steppe: { base: '#9a9158', patch: ['#b0a468', '#8a8a4e', '#a39a5a'] },
};

function rng(seed: number) {
  let s = seed * 9301 + 49297;
  return () => ((s = (s * 16807) % 2147483647) - 1) / 2147483646;
}

function box(c: CanvasRenderingContext2D, x: number, y: number, w: number, h: number, d: number, front: string, top: string, side?: string) {
  // x,y = bottom-left of front face
  c.fillStyle = front; c.fillRect(x, y - h, w, h);
  c.fillStyle = top; c.beginPath(); c.moveTo(x, y - h); c.lineTo(x + d, y - h - d * 0.6); c.lineTo(x + w + d, y - h - d * 0.6); c.lineTo(x + w, y - h); c.closePath(); c.fill();
  if (side) { c.fillStyle = side; c.beginPath(); c.moveTo(x + w, y); c.lineTo(x + w + d, y - d * 0.6); c.lineTo(x + w + d, y - h - d * 0.6); c.lineTo(x + w, y - h); c.closePath(); c.fill(); }
  c.strokeStyle = 'rgba(0,0,0,.25)'; c.lineWidth = 1; c.strokeRect(x, y - h, w, h);
}

function shadow(c: CanvasRenderingContext2D, x: number, y: number, rx: number, ry: number) {
  c.fillStyle = 'rgba(0,0,0,.28)'; c.beginPath(); c.ellipse(x, y, rx, ry, 0, 0, 7); c.fill();
}

function drawShape(c: CanvasRenderingContext2D, shape: NonNullable<Poi['shape']>, x: number, y: number, loc: Loc) {
  const stone = '#d9cdb0', stoneTop = '#efe5ca', stoneSide = '#b7aa8c';
  const brick = '#c49a62', brickTop = '#dcb783', brickSide = '#9a7444';
  switch (shape) {
    case 'tomb': {
      shadow(c, x + 20, y + 6, 150, 34);
      for (let i = 0; i < 6; i++) {
        const w = 210 - i * 22, h = 20 + (i < 3 ? 6 : 0);
        const yy = y - [0, 26, 52, 76, 98, 120][i];
        box(c, x - w / 2, yy, w, h, 22, i % 2 ? '#cfc3a5' : stone, stoneTop, stoneSide);
      }
      const cy = y - 140;
      box(c, x - 38, cy, 76, 52, 18, stone, stoneTop, stoneSide);
      c.fillStyle = stoneSide; c.beginPath(); c.moveTo(x - 46, cy - 52); c.lineTo(x, cy - 82); c.lineTo(x + 46, cy - 52); c.closePath(); c.fill();
      c.fillStyle = stone; c.beginPath(); c.moveTo(x - 42, cy - 52); c.lineTo(x, cy - 78); c.lineTo(x + 18, cy - 52); c.closePath(); c.fill();
      c.fillStyle = '#17120c'; c.fillRect(x - 8, cy - 26, 16, 26);
      break;
    }
    case 'columns': {
      shadow(c, x, y + 6, 150, 26);
      box(c, x - 130, y, 260, 12, 26, '#bdb398', '#d8cdb1', '#9a9078');
      for (let i = 0; i < 6; i++) {
        const cx = x - 110 + i * 44;
        c.fillStyle = '#d8ccae'; c.fillRect(cx - 7, y - 118, 14, 108);
        c.fillStyle = '#a79c82'; c.fillRect(cx - 4, y - 118, 4, 108);
        c.fillStyle = '#6f685a'; c.fillRect(cx - 12, y - 126, 24, 10); c.fillRect(cx - 11, y - 12, 22, 6);
      }
      break;
    }
    case 'gate': {
      shadow(c, x, y + 6, 150, 24);
      const babylon = loc === 'babylon';
      const f = babylon ? '#1f4a98' : stone, t = babylon ? '#3f6cc0' : stoneTop, s = babylon ? '#12306a' : stoneSide;
      box(c, x - 120, y, 70, 130, 22, f, t, s);
      box(c, x + 50, y, 70, 130, 22, f, t, s);
      c.fillStyle = f; c.fillRect(x - 55, y - 130, 110, 36);
      c.fillStyle = '#0c0a12'; c.beginPath(); c.moveTo(x - 38, y); c.lineTo(x - 38, y - 70); c.quadraticCurveTo(x, y - 106, x + 38, y - 70); c.lineTo(x + 38, y); c.closePath(); c.fill();
      if (babylon) { c.fillStyle = '#e0b866'; [-120, 50].forEach((ox) => [30, 70, 105].forEach((oy) => { c.fillRect(x + ox + 12, y - oy, 46, 8); })); }
      break;
    }
    case 'walls': {
      shadow(c, x, y + 8, 180, 36);
      if (loc === 'ecbatana') {
        const cols = ['#d9b24a', '#c8cdd2', '#d9792c', '#2b4fa0', '#8a2f5c', '#2b2b2b', '#f2efe6'];
        cols.forEach((col, i) => {
          const k = 7 - i;
          c.fillStyle = col; c.beginPath(); c.ellipse(x, y - i * 7, 40 + k * 22, 14 + k * 7, 0, 0, 7); c.fill();
          c.strokeStyle = 'rgba(0,0,0,.35)'; c.stroke();
        });
        c.fillStyle = '#d9b24a'; c.fillRect(x - 14, y - 62, 28, 30);
      } else {
        box(c, x - 150, y, 300, 56, 30, '#c2a272', '#ddc392', '#9d7e52');
        for (let i = 0; i < 10; i++) { c.fillStyle = '#c2a272'; c.fillRect(x - 148 + i * 30, y - 66, 16, 10); }
        box(c, x - 70, y - 30, 140, 50, 22, '#cdb080', '#e6cfa0', '#a78a5c');
      }
      break;
    }
    case 'ziggurat': {
      shadow(c, x, y + 8, 150, 28);
      for (let i = 0; i < 5; i++) { const w = 240 - i * 40; box(c, x - w / 2, y - i * 34, w, 34, 24, i % 2 ? brick : '#b78a52', brickTop, brickSide); }
      c.fillStyle = '#2b57a8'; c.fillRect(x - 24, y - 5 * 34 - 22, 48, 22);
      break;
    }
    case 'tent': {
      shadow(c, x, y + 6, 80, 16);
      c.fillStyle = '#c9b78f'; c.beginPath(); c.moveTo(x - 80, y); c.lineTo(x, y - 90); c.lineTo(x + 80, y); c.closePath(); c.fill();
      c.fillStyle = '#a99770'; c.beginPath(); c.moveTo(x, y - 90); c.lineTo(x + 80, y); c.lineTo(x + 20, y); c.closePath(); c.fill();
      c.fillStyle = '#3a2a1c'; c.beginPath(); c.moveTo(x - 14, y); c.lineTo(x, y - 40); c.lineTo(x + 14, y); c.closePath(); c.fill();
      break;
    }
    case 'hall': {
      shadow(c, x, y + 6, 140, 22);
      box(c, x - 110, y, 220, 70, 26, loc === 'babylon' ? '#c49a62' : stone, loc === 'babylon' ? brickTop : stoneTop, loc === 'babylon' ? brickSide : stoneSide);
      c.fillStyle = loc === 'babylon' ? '#2b57a8' : '#8a7a5a'; c.fillRect(x - 110, y - 78, 220, 8);
      c.fillStyle = '#19130d'; c.fillRect(x - 18, y - 46, 36, 46);
      [-80, -50, 50, 80].forEach((ox) => { c.fillStyle = 'rgba(0,0,0,.35)'; c.fillRect(x + ox - 6, y - 52, 12, 20); });
      break;
    }
    case 'tower': {
      shadow(c, x, y + 4, 60, 14);
      box(c, x - 36, y, 72, 150, 24, stone, stoneTop, stoneSide);
      c.fillStyle = '#19130d'; c.fillRect(x - 8, y - 110, 16, 26);
      for (let i = 0; i < 4; i++) { c.fillStyle = stone; c.fillRect(x - 36 + i * 20, y - 162, 12, 12); }
      break;
    }
    case 'hut': {
      shadow(c, x, y + 4, 60, 12);
      box(c, x - 40, y, 80, 44, 16, '#b8996a', '#cdb280', '#97794c');
      c.fillStyle = '#6b4e2e'; c.beginPath(); c.moveTo(x - 50, y - 44); c.lineTo(x + 8, y - 80); c.lineTo(x + 66, y - 52); c.lineTo(x + 40, y - 44); c.closePath(); c.fill();
      break;
    }
    case 'bridge': {
      c.fillStyle = '#6b4e2e'; c.fillRect(x - 90, y - 24, 180, 48);
      c.strokeStyle = '#3d2c1a'; c.lineWidth = 2;
      for (let i = 0; i < 12; i++) { c.beginPath(); c.moveTo(x - 90 + i * 16, y - 24); c.lineTo(x - 90 + i * 16, y + 24); c.stroke(); }
      c.fillStyle = '#4a3520'; c.fillRect(x - 92, y - 28, 184, 6); c.fillRect(x - 92, y + 22, 184, 6);
      break;
    }
  }
}

function tree(c: CanvasRenderingContext2D, x: number, y: number, r: number, kind: 'round' | 'cypress' | 'palm', tone: number) {
  shadow(c, x + r * 0.3, y + 4, r * 0.9, r * 0.35);
  if (kind === 'palm') {
    c.strokeStyle = '#5a4630'; c.lineWidth = 6; c.beginPath(); c.moveTo(x, y); c.quadraticCurveTo(x + 6, y - r * 1.2, x, y - r * 2); c.stroke();
    c.strokeStyle = '#3f7a35'; c.lineWidth = 5;
    for (let a = 0; a < 7; a++) { const ang = (a / 7) * Math.PI * 2; c.beginPath(); c.moveTo(x, y - r * 2); c.quadraticCurveTo(x + Math.cos(ang) * r * 0.8, y - r * 2 - 14, x + Math.cos(ang) * r * 1.3, y - r * 2 + Math.sin(ang) * 10 + 8); c.stroke(); }
  } else if (kind === 'cypress') {
    c.fillStyle = `hsl(115 ${28 + tone * 10}% ${18 + tone * 8}%)`; c.beginPath(); c.moveTo(x - r * 0.45, y); c.quadraticCurveTo(x - r * 0.5, y - r * 1.6, x, y - r * 2.6); c.quadraticCurveTo(x + r * 0.5, y - r * 1.6, x + r * 0.45, y); c.closePath(); c.fill();
  } else {
    c.fillStyle = '#4a3825'; c.fillRect(x - 3, y - r * 0.8, 6, r * 0.8);
    c.fillStyle = `hsl(${85 + tone * 30} ${30 + tone * 12}% ${24 + tone * 10}%)`; c.beginPath(); c.arc(x, y - r * 1.2, r, 0, 7); c.fill();
    c.fillStyle = 'rgba(255,255,255,.08)'; c.beginPath(); c.arc(x - r * 0.3, y - r * 1.5, r * 0.5, 0, 7); c.fill();
  }
}

export function renderStatic(ch: Chapter): HTMLCanvasElement {
  const cv = document.createElement('canvas');
  cv.width = WORLD_W; cv.height = WORLD_H;
  const c = cv.getContext('2d')!;
  const r = rng(ch.num * 17 + 3);
  const G = GROUND[ch.loc];
  c.fillStyle = G.base; c.fillRect(0, 0, WORLD_W, WORLD_H);
  for (let i = 0; i < 260; i++) {
    c.fillStyle = G.patch[Math.floor(r() * G.patch.length)]; c.globalAlpha = 0.18 + r() * 0.2;
    c.beginPath(); c.ellipse(r() * WORLD_W, r() * WORLD_H, 60 + r() * 220, 40 + r() * 140, r() * 3, 0, 7); c.fill();
  }
  c.globalAlpha = 1;
  // water
  const water: [number, number][] = [];
  const addWater = (pts: [number, number][], w: number) => {
    c.lineCap = 'round'; c.lineJoin = 'round';
    c.strokeStyle = 'rgba(60,40,20,.35)'; c.lineWidth = w + 14; strokeCurve(c, pts);
    c.strokeStyle = '#3f7d96'; c.lineWidth = w; strokeCurve(c, pts);
    c.strokeStyle = 'rgba(160,215,235,.45)'; c.lineWidth = w * 0.45; strokeCurve(c, pts);
    pts.forEach((p) => water.push(p));
  };
  switch (ch.loc) {
    case 'persis': addWater([[-50, 900], [500, 1000], [1000, 880], [1600, 1050], [2450, 940]], 46); break;
    case 'sardis': addWater([[300, -50], [500, 400], [380, 800], [700, 1200], [640, 1550]], 70); break;
    case 'babylon': addWater([[-50, 1060], [600, 1140], [1200, 1030], [1800, 1160], [2450, 1080]], 140); break;
    case 'pasargadae': addWater([[-50, 560], [600, 640], [1300, 520], [2450, 600]], 34); break;
    case 'steppe': addWater([[-50, 1260], [700, 1180], [1500, 1290], [2450, 1200]], 110); break;
    case 'ecbatana': addWater([[1900, -50], [1780, 400], [1900, 900], [1760, 1550]], 32); break;
  }
  // roads: nearest-neighbour chain
  const pts = ch.pois.map((p) => poiXY(p));
  const order: number[] = [0];
  while (order.length < pts.length) {
    const last = pts[order[order.length - 1]];
    let best = -1, bd = 1e9;
    pts.forEach((p, i) => { if (!order.includes(i)) { const d = Math.hypot(p.x - last.x, p.y - last.y); if (d < bd) { bd = d; best = i; } } });
    order.push(best);
  }
  c.strokeStyle = 'rgba(214,190,134,.55)'; c.lineWidth = 30; c.lineCap = 'round'; c.lineJoin = 'round';
  strokeCurve(c, order.map((i) => [pts[i].x, pts[i].y] as [number, number]));
  c.strokeStyle = 'rgba(120,96,56,.25)'; c.lineWidth = 4; strokeCurve(c, order.map((i) => [pts[i].x, pts[i].y] as [number, number]));
  // garden channels at Pasargadae
  if (ch.loc === 'pasargadae') {
    c.strokeStyle = 'rgba(120,190,220,.7)'; c.lineWidth = 8;
    for (let i = 0; i < 4; i++) { c.beginPath(); c.moveTo(500 + i * 380, 560); c.lineTo(500 + i * 380, 1020); c.stroke(); }
    c.beginPath(); c.moveTo(450, 800); c.lineTo(1900, 800); c.stroke();
  }
  // decor
  const nearPoi = (x: number, y: number, d: number) => pts.some((p) => Math.hypot(p.x - x, p.y - y) < d);
  const nearWater = (x: number, y: number) => ch.loc !== 'ecbatana' ? false : false || water.some((w) => Math.hypot(w[0] - x, w[1] - y) < 90);
  const items: { y: number; draw: () => void }[] = [];
  const count = 190;
  for (let i = 0; i < count; i++) {
    const x = r() * WORLD_W, y = r() * WORLD_H;
    if (nearPoi(x, y, 150) || nearWater(x, y) || isOnCurve(x, y, water, ch.loc)) continue;
    const t = r();
    const kind: 'round' | 'cypress' | 'palm' = ch.loc === 'babylon' ? 'palm' : ch.loc === 'steppe' ? 'round' : t < 0.3 ? 'cypress' : 'round';
    if (ch.loc === 'steppe' && t > 0.25) {
      items.push({ y, draw: () => { c.strokeStyle = 'rgba(80,90,30,.6)'; c.lineWidth = 2; for (let k = 0; k < 5; k++) { c.beginPath(); c.moveTo(x + k * 4, y); c.lineTo(x + k * 4 + (k - 2) * 2, y - 14 - k % 3 * 3); c.stroke(); } } });
    } else if (ch.loc === 'ecbatana' && t > 0.45) {
      items.push({ y, draw: () => { shadow(c, x + 6, y + 6, 26, 9); c.fillStyle = '#6d6a62'; c.beginPath(); c.moveTo(x - 24, y + 4); c.lineTo(x - 12, y - 26); c.lineTo(x + 14, y - 30); c.lineTo(x + 28, y + 2); c.closePath(); c.fill(); c.fillStyle = '#8a867c'; c.beginPath(); c.moveTo(x - 12, y - 26); c.lineTo(x + 14, y - 30); c.lineTo(x + 4, y - 8); c.closePath(); c.fill(); } });
    } else {
      const rad = 20 + r() * 20, tone = r();
      items.push({ y, draw: () => tree(c, x, y, rad, kind, tone) });
    }
  }
  // structures sorted by y
  ch.pois.forEach((p) => { if (p.type === 'place' && p.shape) { const q = poiXY(p); items.push({ y: q.y, draw: () => drawShape(c, p.shape!, q.x, q.y + 10, ch.loc) }); } });
  items.sort((a, b) => a.y - b.y).forEach((it) => it.draw());
  return cv;
}

function strokeCurve(c: CanvasRenderingContext2D, pts: [number, number][]) {
  c.beginPath();
  c.moveTo(pts[0][0], pts[0][1]);
  for (let i = 1; i < pts.length - 1; i++) {
    const mx = (pts[i][0] + pts[i + 1][0]) / 2, my = (pts[i][1] + pts[i + 1][1]) / 2;
    c.quadraticCurveTo(pts[i][0], pts[i][1], mx, my);
  }
  const l = pts[pts.length - 1];
  c.lineTo(l[0], l[1]);
  c.stroke();
}

function isOnCurve(x: number, y: number, water: [number, number][], loc: Loc) {
  const w = loc === 'babylon' ? 140 : loc === 'steppe' ? 120 : loc === 'sardis' ? 100 : 70;
  // approximate by checking proximity to polyline segments
  for (let i = 0; i < water.length - 1; i++) {
    const [x1, y1] = water[i], [x2, y2] = water[i + 1];
    const dx = x2 - x1, dy = y2 - y1;
    const t = Math.max(0, Math.min(1, ((x - x1) * dx + (y - y1) * dy) / (dx * dx + dy * dy || 1)));
    if (Math.hypot(x - (x1 + dx * t), y - (y1 + dy * t)) < w) return true;
  }
  return false;
}
