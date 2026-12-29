import { useEffect, useRef } from 'react';
import type { MutableRefObject } from 'react';
import * as THREE from 'three';
import type { Chapter, Poi } from '../data/types';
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

const WORLD_W = 24;
const WORLD_D = 15;
const point = (p: Poi) => ({ x: (p.x / 100) * WORLD_W - WORLD_W / 2, z: (p.y / 100) * WORLD_D - WORLD_D / 2 });
const hash = (s: string) => [...s].reduce((a, c) => (a * 31 + c.charCodeAt(0)) >>> 0, 17);
const groundColors: Record<string, string> = {
  persis: '#8c8453', ecbatana: '#777467', sardis: '#788657',
  babylon: '#b59c68', pasargadae: '#82905a', steppe: '#99905a',
};

function mat(color: string, roughness = 0.92) {
  return new THREE.MeshStandardMaterial({ color, roughness, metalness: 0.02 });
}
function addBox(parent: THREE.Group, x: number, y: number, z: number, w: number, h: number, d: number, material: THREE.Material) {
  const mesh = new THREE.Mesh(new THREE.BoxGeometry(w, h, d), material);
  mesh.position.set(x, y + h / 2, z);
  mesh.castShadow = false; mesh.receiveShadow = true; parent.add(mesh);
  return mesh;
}
function makeTree(x: number, z: number, kind: 'round' | 'cypress' | 'palm', tone: number, materials: THREE.Material[]) {
  const g = new THREE.Group(); g.position.set(x, 0, z);
  const trunk = new THREE.Mesh(new THREE.CylinderGeometry(0.07, 0.11, 0.8, 5), materials[0]);
  trunk.position.y = 0.4; g.add(trunk);
  if (kind === 'cypress') {
    for (let i = 0; i < 3; i++) {
      const crown = new THREE.Mesh(new THREE.ConeGeometry(0.42 - i * 0.07, 1.15, 6), materials[1 + tone % 2]);
      crown.position.y = 1.0 + i * 0.48; g.add(crown);
    }
  } else if (kind === 'palm') {
    const crown = new THREE.Group(); crown.position.y = 2.0;
    for (let i = 0; i < 7; i++) {
      const a = i * Math.PI * 2 / 7;
      const leaf = new THREE.Mesh(new THREE.BoxGeometry(0.12, 0.06, 1.15), materials[1 + tone % 2]);
      leaf.position.set(Math.sin(a) * 0.48, -0.08, Math.cos(a) * 0.48);
      leaf.rotation.y = a; leaf.rotation.x = -0.22; crown.add(leaf);
    }
    g.add(crown);
  } else {
    const crown = new THREE.Mesh(new THREE.IcosahedronGeometry(0.72, 1), materials[1 + tone % 2]);
    crown.position.y = 1.25; crown.scale.set(1, 0.92, 1); g.add(crown);
    const highlight = new THREE.Mesh(new THREE.IcosahedronGeometry(0.38, 1), materials[2]);
    highlight.position.set(-0.2, 1.48, -0.15); g.add(highlight);
  }
  return g;
}

function makeBuilding(p: Poi, x: number, z: number, loc: string, materials: THREE.Material[]) {
  const g = new THREE.Group(); g.position.set(x, 0, z);
  const stone = materials[3], roof = loc === 'babylon' ? materials[5] : materials[4];
  const blue = materials[5];
  switch (p.shape) {
    case 'tomb':
      for (let i = 0; i < 5; i++) addBox(g, 0, i * 0.24, 0, 2.4 - i * 0.28, 0.24, 1.8 - i * 0.2, stone);
      addBox(g, 0, 1.2, 0, 0.9, 0.8, 0.9, stone);
      const cap = new THREE.Mesh(new THREE.ConeGeometry(0.7, 0.55, 4), roof); cap.position.y = 2.05; cap.rotation.y = Math.PI / 4; g.add(cap);
      break;
    case 'columns':
      addBox(g, 0, 0, 0, 3.2, 0.18, 1.3, stone);
      addBox(g, 0, 2.25, 0, 3.3, 0.22, 1.35, roof);
      for (let i = 0; i < 7; i++) {
        const col = new THREE.Mesh(new THREE.CylinderGeometry(0.11, 0.14, 2.05, 8), stone);
        col.position.set(-1.35 + i * 0.45, 1.18, 0); g.add(col);
      }
      break;
    case 'gate':
      addBox(g, -1.05, 0, 0, 0.75, 2.3, 0.8, roof);
      addBox(g, 1.05, 0, 0, 0.75, 2.3, 0.8, roof);
      addBox(g, 0, 2.05, 0, 2.8, 0.45, 0.85, roof);
      addBox(g, 0, 0, 0, 1.25, 1.25, 0.25, mat('#21180f'));
      if (loc === 'babylon') for (let i = 0; i < 4; i++) addBox(g, -1.05, 0.3 + i * 0.45, 0.42, 0.5, 0.12, 0.08, blue);
      break;
    case 'walls':
      addBox(g, 0, 0, 0, 3.6, 1.0, 0.8, stone);
      for (let i = 0; i < 8; i++) addBox(g, -1.55 + i * 0.44, 1.0, 0, 0.22, 0.28, 0.8, roof);
      break;
    case 'ziggurat':
      for (let i = 0; i < 5; i++) addBox(g, 0, i * 0.35, 0, 3.4 - i * 0.52, 0.36, 2.6 - i * 0.4, i % 2 ? roof : stone);
      break;
    case 'tent': {
      const tent = new THREE.Mesh(new THREE.ConeGeometry(1.25, 1.65, 4), mat('#bca77d'));
      tent.position.y = 0.82; tent.rotation.y = Math.PI / 4; g.add(tent); break;
    }
    case 'hall':
      addBox(g, 0, 0, 0, 2.8, 1.45, 1.8, stone);
      addBox(g, 0, 1.45, 0, 3.0, 0.18, 2.0, roof);
      addBox(g, 0, 0, 0.92, 0.55, 1.0, 0.08, mat('#24190e'));
      break;
    case 'tower':
      addBox(g, 0, 0, 0, 1.0, 2.6, 1.0, stone);
      addBox(g, 0, 2.6, 0, 1.2, 0.22, 1.2, roof);
      break;
    case 'hut':
      addBox(g, 0, 0, 0, 1.25, 0.85, 1.15, roof);
      const hutRoof = new THREE.Mesh(new THREE.ConeGeometry(1.0, 0.75, 4), materials[4]);
      hutRoof.position.y = 1.15; hutRoof.rotation.y = Math.PI / 4; g.add(hutRoof); break;
    case 'bridge':
      addBox(g, 0, 0.12, 0, 3.0, 0.16, 0.9, mat('#765332'));
      for (let i = 0; i < 9; i++) addBox(g, -1.35 + i * 0.34, 0.28, 0, 0.06, 0.12, 0.9, mat('#4e3822'));
      break;
  }
  g.traverse(o => { if (o instanceof THREE.Mesh) { o.castShadow = false; o.receiveShadow = true; } });
  return g;
}

function makePerson(cyrus: boolean, color: string) {
  const g = new THREE.Group();
  const robe = mat(color), skin = mat('#d7ad8a'), dark = mat('#35271d'), gold = mat('#d9ad4e');
  const body = new THREE.Mesh(new THREE.CylinderGeometry(0.2, 0.34, 0.92, 7), robe);
  body.position.y = 0.9; g.add(body);
  const head = new THREE.Mesh(new THREE.SphereGeometry(0.22, 8, 6), skin);
  head.position.y = 1.52; g.add(head);
  const hair = new THREE.Mesh(new THREE.SphereGeometry(0.225, 8, 5, 0, Math.PI * 2, 0, Math.PI * 0.55), dark);
  hair.position.y = 1.58; g.add(hair);
  const sash = new THREE.Mesh(new THREE.BoxGeometry(0.48, 0.09, 0.08), cyrus ? gold : mat('#b9a17c'));
  sash.position.set(0, 0.92, 0.25); g.add(sash);
  const armL = new THREE.Group(), armR = new THREE.Group();
  armL.position.set(-0.25, 1.18, 0); armR.position.set(0.25, 1.18, 0);
  for (const [pivot, sign] of [[armL, -1], [armR, 1]] as const) {
    const arm = new THREE.Mesh(new THREE.CylinderGeometry(0.075, 0.09, 0.58, 6), robe);
    arm.position.set(sign * 0.015, -0.27, 0); pivot.add(arm);
    const hand = new THREE.Mesh(new THREE.SphereGeometry(0.075, 6, 5), skin);
    hand.position.set(sign * 0.015, -0.58, 0.015); pivot.add(hand);
    g.add(pivot);
  }
  const legL = new THREE.Group(), legR = new THREE.Group();
  legL.position.set(-0.13, 0.48, 0); legR.position.set(0.13, 0.48, 0);
  for (const pivot of [legL, legR]) {
    const leg = new THREE.Mesh(new THREE.CylinderGeometry(0.085, 0.095, 0.48, 6), dark);
    leg.position.y = -0.2; pivot.add(leg); g.add(pivot);
  }
  if (cyrus) {
    const crown = new THREE.Mesh(new THREE.CylinderGeometry(0.19, 0.23, 0.14, 8), gold);
    crown.position.y = 1.77; g.add(crown);
    const cape = new THREE.Mesh(new THREE.BoxGeometry(0.58, 0.88, 0.12), mat('#7b3028'));
    cape.position.set(0, 0.9, -0.22); g.add(cape);
    const hem = new THREE.Mesh(new THREE.BoxGeometry(0.48, 0.06, 0.14), gold);
    hem.position.set(0, 0.49, -0.22); g.add(hem);
  }
  g.userData.limbs = { armL, armR, legL, legR };
  return g;
}

export default function WorldCanvas(props: Props) {
  const hostRef = useRef<HTMLDivElement>(null);
  const mapRef = useRef<HTMLCanvasElement>(null);
  const P = useRef(props); P.current = props;

  useEffect(() => {
    const host = hostRef.current;
    if (!host) return;
    let renderer: THREE.WebGLRenderer;
    try {
      renderer = new THREE.WebGLRenderer({ antialias: false, alpha: false, powerPreference: 'low-power' });
    } catch {
      host.dataset.webgl = 'failed';
      const fallback = document.createElement('div');
      fallback.className = 'absolute inset-0 flex items-center justify-center bg-[#17150f] p-8 text-center text-[#f3dfb2]';
      fallback.textContent = 'مرورگر یا دستگاه شما شتاب‌دهی گرافیکی WebGL را فعال نکرده است. لطفاً در تنظیمات مرورگر، شتاب‌دهی سخت‌افزاری را فعال کنید.';
      host.appendChild(fallback);
      return;
    }
    host.dataset.webgl = 'ready';
    renderer.outputColorSpace = THREE.SRGBColorSpace;
    renderer.toneMapping = THREE.ACESFilmicToneMapping;
    renderer.toneMappingExposure = 1.12;
    renderer.domElement.className = 'absolute inset-0 h-full w-full';
    renderer.domElement.style.touchAction = 'none';
    host.prepend(renderer.domElement);

    const scene = new THREE.Scene();
    const base = groundColors[props.chapter.loc] || '#8b8058';
    scene.background = new THREE.Color('#a9a08b');
    scene.fog = new THREE.Fog('#a9a08b', 18, 38);
    const aspect = Math.max(1, host.clientWidth) / Math.max(1, host.clientHeight);
    const viewH = 14.5;
    const camera = new THREE.OrthographicCamera(-viewH * aspect / 2, viewH * aspect / 2, viewH / 2, -viewH / 2, 0.1, 100);
    camera.position.set(0, 17, 18); camera.lookAt(0, 0, 0);

    scene.add(new THREE.HemisphereLight('#fff0d4', '#62533a', 2.0));
    const sun = new THREE.DirectionalLight('#ffe3b1', 2.0); sun.position.set(-8, 16, 8); scene.add(sun);
    const fill = new THREE.DirectionalLight('#b7c8e8', 0.55); fill.position.set(8, 8, -8); scene.add(fill);

    const groundMat = mat(base);
    const ground = new THREE.Mesh(new THREE.PlaneGeometry(WORLD_W, WORLD_D), groundMat);
    ground.rotation.x = -Math.PI / 2; ground.position.y = -0.04; ground.receiveShadow = true; scene.add(ground);

    const materials = [
      mat('#59432b'), mat('#355a32'), mat('#496d39'), mat('#cfc3a5'),
      mat('#d9c49b'), mat('#24518b'), mat('#9b7447'),
    ];
    // Deterministic terrain variation: low-poly scrub, stones and local vegetation.
    let seed = props.chapter.num * 71 + 13;
    const rand = () => { seed = (seed * 1664525 + 1013904223) >>> 0; return seed / 4294967296; };
    for (let i = 0; i < 150; i++) {
      const x = rand() * (WORLD_W - 1) - WORLD_W / 2 + 0.5;
      const z = rand() * (WORLD_D - 1) - WORLD_D / 2 + 0.5;
      const tint = new THREE.Mesh(new THREE.CircleGeometry(0.35 + rand() * 0.9, 7), mat(i % 3 ? '#a89a68' : '#68764a'));
      tint.rotation.x = -Math.PI / 2; tint.position.set(x, 0.006, z); scene.add(tint);
    }
    // A river is represented as broad, gently segmented water; no expensive shader effects.
    const riverMat = new THREE.MeshStandardMaterial({ color: '#477f91', roughness: 0.32, metalness: 0.08 });
    const riverPoints: Record<string, [number, number][]> = {
      persis: [[-13, 2.0], [-5, 1.3], [3, 2.2], [13, 1.5]],
      sardis: [[-6, -8], [-5, -2], [-6, 2], [-4, 8]],
      babylon: [[-13, 2.8], [-5, 2.2], [4, 3.0], [13, 2.4]],
      pasargadae: [[-13, -1.5], [-5, -1.0], [4, -1.8], [13, -1.3]],
      steppe: [[-13, 4.5], [-4, 4.0], [4, 4.8], [13, 4.2]],
      ecbatana: [[6, -8], [5, -2], [6, 2], [5, 8]],
    };
    const rp = riverPoints[props.chapter.loc] || [];
    for (let i = 0; i < rp.length - 1; i++) {
      const a = new THREE.Vector3(rp[i][0], 0.015, rp[i][1]);
      const b = new THREE.Vector3(rp[i + 1][0], 0.015, rp[i + 1][1]);
      const dx = b.x - a.x, dz = b.z - a.z, len = Math.hypot(dx, dz);
      const water = new THREE.Mesh(new THREE.BoxGeometry(len + 0.15, 0.025, props.chapter.loc === 'babylon' ? 1.8 : 0.65), riverMat);
      water.position.set((a.x + b.x) / 2, 0.015, (a.z + b.z) / 2); water.rotation.y = -Math.atan2(dz, dx); scene.add(water);
    }

    const pois = props.chapter.pois.map(p => ({ p, ...point(p) }));
    // Roads link the settlements and landmarks into one continuous explorable region.
    const roadMat = mat('#b6a078');
    for (let i = 1; i < pois.length; i++) {
      const a = pois[i - 1], b = pois[i];
      const dx = b.x - a.x, dz = b.z - a.z, len = Math.hypot(dx, dz);
      const road = new THREE.Mesh(new THREE.BoxGeometry(len, 0.025, 0.72), roadMat);
      road.position.set((a.x + b.x) / 2, 0.012, (a.z + b.z) / 2);
      road.rotation.y = -Math.atan2(dz, dx); scene.add(road);
    }

    const obstacles: { x: number; z: number; r: number }[] = [];
    pois.forEach(({ p, x, z }) => {
      if (p.type === 'place' && p.shape) {
        scene.add(makeBuilding(p, x, z, props.chapter.loc, materials));
        obstacles.push({ x, z, r: p.shape === 'walls' ? 1.35 : 1.05 });
      }
    });
    const treeMats = [mat('#5d452e'), mat('#365b35'), mat('#52713c'), mat('#78904a')];
    for (let i = 0; i < 105; i++) {
      const x = rand() * 22 - 11, z = rand() * 13 - 6.5;
      if (pois.some(q => Math.hypot(q.x - x, q.z - z) < 1.5)) continue;
      if (rp.length && Math.abs(z - rp[0][1]) < (props.chapter.loc === 'babylon' ? 1.2 : 0.5)) continue;
      const kind = props.chapter.loc === 'babylon' ? 'palm' : props.chapter.loc === 'steppe' ? 'round' : rand() < 0.42 ? 'cypress' : 'round';
      const tree = makeTree(x, z, kind, Math.floor(rand() * 3), treeMats);
      const scale = 0.72 + rand() * 0.58; tree.scale.setScalar(scale); scene.add(tree);
      obstacles.push({ x, z, r: 0.42 * scale });
    }

    const npcGroups = new Map<string, THREE.Group>();
    const itemGroups = new Map<string, THREE.Group>();
    const questMarkers = new Map<string, THREE.Group>();
    pois.forEach(({ p, x, z }) => {
      const marker = new THREE.Group(); marker.position.set(x, 0, z);
      const ring = new THREE.Mesh(new THREE.TorusGeometry(0.62, 0.035, 5, 24), new THREE.MeshBasicMaterial({ color: '#f4ca70' }));
      ring.rotation.x = Math.PI / 2; ring.position.y = 0.055; marker.add(ring);
      const pin = new THREE.Mesh(new THREE.ConeGeometry(0.16, 0.38, 5), new THREE.MeshBasicMaterial({ color: '#ffe2a0' }));
      pin.position.y = 2.0; marker.add(pin); scene.add(marker); questMarkers.set(p.id, marker);
      if (p.type === 'npc') {
        const npc = makePerson(false, ['#8b4b37', '#42617b', '#6b7545', '#826a45'][hash(p.id) % 4]);
        npc.position.set(x, 0, z); npc.userData.homeX = x; npc.userData.homeZ = z; npc.userData.phase = (hash(p.id) % 628) / 100; scene.add(npc); npcGroups.set(p.id, npc);
      }
      if (p.type === 'item') {
        const item = new THREE.Group(); item.position.set(x, 0.55, z);
        const gem = new THREE.Mesh(new THREE.OctahedronGeometry(0.28, 0), mat('#f4c65e', 0.3));
        gem.position.y = 0.25; item.add(gem);
        const halo = new THREE.Mesh(new THREE.TorusGeometry(0.42, 0.025, 5, 20), new THREE.MeshBasicMaterial({ color: '#ffe6a0' }));
        halo.rotation.x = Math.PI / 2; item.add(halo); scene.add(item); itemGroups.set(p.id, item);
      }
    });

    const start = lastPos[props.chapter.num] || { x: 0, y: 3.25 };
    const player = makePerson(P.current.cyrus, P.current.cyrus ? '#263d4f' : '#b28a52');
    player.position.set(start.x, 0, start.y); scene.add(player);
    const target = new THREE.Vector3(start.x, 0, start.y);
    const keys = new Set<string>();
    const raycaster = new THREE.Raycaster();
    const plane = new THREE.Plane(new THREE.Vector3(0, 1, 0), 0);
    const pointer = new THREE.Vector2();
    let near: Poi | null = null, raf = 0, last = performance.now(), stepT = 0, walk = 0;
    let lastMap = 0;

    let appliedQuality = '', appliedScale = -1;
    const resize = () => {
      const w = Math.max(1, host.clientWidth), h = Math.max(1, host.clientHeight);
      const quality = P.current.settings.quality === 'low' ? 0.65 : P.current.settings.quality === 'high' ? 1 : 0.82;
      appliedQuality = P.current.settings.quality; appliedScale = P.current.settings.resScale;
      renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 1.25) * quality * Math.min(P.current.settings.resScale, 1.1));
      renderer.setSize(w, h, false);
      const a = w / h;
      camera.left = -viewH * a / 2; camera.right = viewH * a / 2;
      camera.top = viewH / 2; camera.bottom = -viewH / 2; camera.updateProjectionMatrix();
    };
    resize();
    const ro = new ResizeObserver(resize); ro.observe(host);
    const keydown = (e: KeyboardEvent) => {
      if (P.current.paused) return;
      keys.add(e.code);
      if (['ArrowUp', 'ArrowDown', 'ArrowLeft', 'ArrowRight', 'Space'].includes(e.code)) e.preventDefault();
      if ((e.code === P.current.settings.keys.interact || e.code === 'Enter') && near && !e.repeat) P.current.onInteract(near);
      target.set(player.position.x, 0, player.position.z);
    };
    const keyup = (e: KeyboardEvent) => keys.delete(e.code);
    const click = (e: PointerEvent) => {
      if (P.current.paused) return;
      const r = renderer.domElement.getBoundingClientRect();
      pointer.set(((e.clientX - r.left) / r.width) * 2 - 1, -((e.clientY - r.top) / r.height) * 2 + 1);
      raycaster.setFromCamera(pointer, camera);
      const hit = new THREE.Vector3();
      if (!raycaster.ray.intersectPlane(plane, hit)) return;
      const poi = pois.find(q => Math.hypot(q.x - hit.x, q.z - hit.z) < 0.55);
      if (poi && Math.hypot(poi.x - player.position.x, poi.z - player.position.z) < 1.55) P.current.onInteract(poi.p);
      else target.set(THREE.MathUtils.clamp(hit.x, -11.5, 11.5), 0, THREE.MathUtils.clamp(hit.z, -7, 7));
    };
    renderer.domElement.addEventListener('pointerdown', click);
    window.addEventListener('keydown', keydown); window.addEventListener('keyup', keyup);

    const map = mapRef.current;
    const drawMap = (now: number) => {
      if (!map || now - lastMap < 100) return; lastMap = now;
      const c = map.getContext('2d'); if (!c) return;
      const w = map.width, h = map.height;
      c.clearRect(0, 0, w, h); c.fillStyle = '#7d8657'; c.fillRect(0, 0, w, h);
      c.strokeStyle = 'rgba(72,133,158,.95)'; c.lineWidth = Math.max(3, w * 0.045); c.lineCap = 'round'; c.beginPath();
      rp.forEach((v, i) => { const x = (v[0] + WORLD_W / 2) / WORLD_W * w, y = (v[1] + WORLD_D / 2) / WORLD_D * h; if (i === 0) c.moveTo(x, y); else c.lineTo(x, y); }); c.stroke();
      pois.forEach(q => {
        if (q.p.type === 'item' && P.current.done.has(q.p.id)) return;
        c.fillStyle = P.current.quest.has(q.p.id) && !P.current.done.has(q.p.id) ? '#ffd36e' : q.p.type === 'npc' ? '#9ec9ff' : q.p.type === 'item' ? '#f0a35e' : '#eee0bd';
        c.beginPath(); c.arc((q.x + WORLD_W / 2) / WORLD_W * w, (q.z + WORLD_D / 2) / WORLD_D * h, 2.5, 0, Math.PI * 2); c.fill();
      });
      c.fillStyle = '#e75b4b'; c.beginPath();
      c.arc((player.position.x + WORLD_W / 2) / WORLD_W * w, (player.position.z + WORLD_D / 2) / WORLD_D * h, 3.8, 0, Math.PI * 2); c.fill();
    };

    const frame = (now: number) => {
      raf = requestAnimationFrame(frame);
      const dt = Math.min(0.04, (now - last) / 1000); last = now;
      const settings = P.current.settings;
      if (settings.quality !== appliedQuality || settings.resScale !== appliedScale) resize();
      let ix = 0, iz = 0;
      if (!P.current.paused) {
        if (keys.has(settings.keys.left) || keys.has('ArrowLeft')) ix -= 1;
        if (keys.has(settings.keys.right) || keys.has('ArrowRight')) ix += 1;
        if (keys.has(settings.keys.up) || keys.has('ArrowUp')) iz -= 1;
        if (keys.has(settings.keys.down) || keys.has('ArrowDown')) iz += 1;
        ix += P.current.dpad.current.x; iz += P.current.dpad.current.y;
        if (ix || iz) target.set(player.position.x, 0, player.position.z);
        else {
          const dx = target.x - player.position.x, dz = target.z - player.position.z, d = Math.hypot(dx, dz);
          if (d > 0.12) { ix = dx / d; iz = dz / d; }
        }
      }
      const len = Math.hypot(ix, iz);
      const inputStrength = Math.min(1, len);
      const moving = len > 0.12;
      const sprint = keys.has(settings.keys.sprint) || P.current.dpad.current.sprint;
      const speed = sprint ? 5.3 : 3.35;
      if (moving) {
        const nx = THREE.MathUtils.clamp(player.position.x + ix / len * speed * dt * inputStrength, -11.55, 11.55);
        const nz = THREE.MathUtils.clamp(player.position.z + iz / len * speed * dt * inputStrength, -7.05, 7.05);
        const blocked = obstacles.some(o => Math.hypot(nx - o.x, nz - o.z) < o.r + 0.28);
        if (!blocked) player.position.set(nx, 0, nz);
        else {
          const slideX = !obstacles.some(o => Math.hypot(nx - o.x, player.position.z - o.z) < o.r + 0.28);
          const slideZ = !obstacles.some(o => Math.hypot(player.position.x - o.x, nz - o.z) < o.r + 0.28);
          if (slideX) player.position.x = nx; if (slideZ) player.position.z = nz;
        }
        player.rotation.y = Math.atan2(ix, iz);
        walk += dt * (sprint ? 13 : 9);
        stepT -= dt; if (stepT <= 0) { sfx('step'); stepT = sprint ? 0.28 : 0.42; }
      }
      player.position.y = moving ? Math.abs(Math.sin(walk)) * 0.07 : Math.sin(now * 0.0018) * 0.015;
      const limbs = player.userData.limbs as { armL: THREE.Group; armR: THREE.Group; legL: THREE.Group; legR: THREE.Group };
      const swing = moving ? Math.sin(walk) * 0.48 : 0;
      limbs.armL.rotation.x = swing; limbs.armR.rotation.x = -swing;
      limbs.legL.rotation.x = -swing * 0.72; limbs.legR.rotation.x = swing * 0.72;
      lastPos[props.chapter.num] = { x: player.position.x, y: player.position.z };
      let best: Poi | null = null, bestD = 1.45;
      pois.forEach(q => {
        if (q.p.type === 'item' && P.current.done.has(q.p.id)) return;
        const d = Math.hypot(q.x - player.position.x, q.z - player.position.z);
        if (d < bestD) { bestD = d; best = q.p; }
      });
      if (best !== near) { near = best; P.current.onNear(near); }
      npcGroups.forEach((g) => {
        const phase = g.userData.phase as number;
        const homeX = g.userData.homeX as number;
        const homeZ = g.userData.homeZ as number;
        const distanceToPlayer = Math.hypot(player.position.x - g.position.x, player.position.z - g.position.z);
        const curious = distanceToPlayer < 3.2 && distanceToPlayer > 1.75;
        const wander = now * 0.00022 + phase;
        const patrolX = homeX + Math.sin(wander) * 0.24;
        const patrolZ = homeZ + Math.cos(wander * 0.73) * 0.18;
        const nextX = distanceToPlayer <= 1.75 ? g.position.x : curious ? player.position.x - (player.position.x - g.position.x) / distanceToPlayer * 1.75 : patrolX;
        const nextZ = distanceToPlayer <= 1.75 ? g.position.z : curious ? player.position.z - (player.position.z - g.position.z) / distanceToPlayer * 1.75 : patrolZ;
        const moveFactor = Math.min(1, dt * (curious ? 0.75 : 1.8));
        g.position.x += (nextX - g.position.x) * moveFactor;
        g.position.z += (nextZ - g.position.z) * moveFactor;
        g.position.y = Math.sin(now * 0.0015 + phase) * 0.025;
        const engaging = distanceToPlayer < 3.2;
        g.rotation.y = engaging
          ? Math.atan2(player.position.x - g.position.x, player.position.z - g.position.z)
          : Math.atan2(Math.cos(wander) * 0.24, -Math.sin(wander * 0.73) * 0.13);
        const parts = g.userData.limbs as { armL: THREE.Group; armR: THREE.Group };
        const gesture = engaging ? Math.sin(now * 0.003 + phase) * 0.18 : Math.sin(now * 0.001 + phase) * 0.045;
        parts.armL.rotation.x = gesture;
        parts.armR.rotation.x = -gesture;
      });
      questMarkers.forEach((g, id) => {
        const active = P.current.quest.has(id) && !P.current.done.has(id);
        g.visible = active;
        if (active) g.children[1].position.y = 1.9 + Math.sin(now * 0.003) * 0.12;
      });
      itemGroups.forEach((g, id) => {
        if (P.current.done.has(id)) { g.visible = false; return; }
        g.visible = true; g.rotation.y += dt * 0.8; g.position.y = 0.55 + Math.sin(now * 0.002 + hash(id)) * 0.08;
      });
      const desired = new THREE.Vector3(player.position.x, 0, player.position.z);
      camera.position.x += (desired.x - camera.position.x) * Math.min(1, dt * 4.5);
      camera.position.z += (desired.z + 13 - camera.position.z) * Math.min(1, dt * 4.5);
      camera.lookAt(camera.position.x, 0, camera.position.z - 13);
      drawMap(now);
      renderer.render(scene, camera);
    };
    raf = requestAnimationFrame(frame);

    return () => {
      cancelAnimationFrame(raf); ro.disconnect();
      renderer.domElement.removeEventListener('pointerdown', click);
      window.removeEventListener('keydown', keydown); window.removeEventListener('keyup', keyup);
      scene.traverse(o => {
        if (o instanceof THREE.Mesh) { o.geometry.dispose(); const m = o.material; if (Array.isArray(m)) m.forEach(x => x.dispose()); else m.dispose(); }
      });
      renderer.dispose(); renderer.domElement.remove();
    };
    // The world is rebuilt only when the chapter changes.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [props.chapter.num]);

  return (
    <div ref={hostRef} className="absolute inset-0 overflow-hidden" aria-label="محیط سه‌بعدی بازی">
      <div className="absolute inset-x-0 top-0 h-28 pointer-events-none" style={{ background: 'linear-gradient(180deg,rgba(13,17,20,.36),transparent)' }} />
      <canvas ref={mapRef} width={176} height={110} className="absolute bottom-4 left-4 w-36 md:w-44 rounded-md border border-[#d6b66e]/70 shadow-xl opacity-90 pointer-events-none" aria-label="نقشه کوچک" />
      <div className="absolute bottom-2 right-3 rounded bg-black/35 px-2 py-1 text-[10px] text-white/65 pointer-events-none hidden md:block">WASD / جهت‌نما · Shift دویدن · کلیک برای حرکت · E تعامل</div>
    </div>
  );
}
