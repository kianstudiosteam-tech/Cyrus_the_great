import { useEffect, useRef, useState } from 'react';
import * as THREE from 'three';

interface Props {
  mode: 'menu' | 'ending';
  quality: 'low' | 'medium' | 'high';
  resScale: number;
  reduceMotion?: boolean;
  progress?: { current: number };
  className?: string;
}

// Artistic reconstruction of the Pasargadae tomb (six-step plinth + gabled chamber) with approximate proportions.
function buildTomb(shadow: boolean) {
  const g = new THREE.Group();
  const stone = new THREE.MeshStandardMaterial({ color: 0xd9cdb0, roughness: 0.92, metalness: 0 });
  const dark = new THREE.MeshStandardMaterial({ color: 0x1a1612, roughness: 1 });
  const heights = [1.65, 1.65, 1.45, 1.0, 1.0, 0.95];
  let y = 0;
  heights.forEach((h, i) => {
    const w = 13.35 - i * 1.15;
    const d = 12.3 - i * 1.05;
    const m = new THREE.Mesh(new THREE.BoxGeometry(w, h, d), stone);
    m.position.y = y + h / 2;
    m.castShadow = shadow;
    m.receiveShadow = shadow;
    g.add(m);
    y += h;
  });
  // chamber
  const cw = 5.2, cd = 4.4, ch = 3.0;
  const chamber = new THREE.Mesh(new THREE.BoxGeometry(cw, ch, cd), stone);
  chamber.position.y = y + ch / 2;
  chamber.castShadow = shadow;
  chamber.receiveShadow = shadow;
  g.add(chamber);
  // gabled roof (triangular prism, ridge along x)
  const shape = new THREE.Shape();
  const rw = cd / 2 + 0.35;
  shape.moveTo(-rw, 0);
  shape.lineTo(rw, 0);
  shape.lineTo(0, 1.75);
  shape.closePath();
  const roof = new THREE.Mesh(new THREE.ExtrudeGeometry(shape, { depth: cw + 0.7, bevelEnabled: false }), stone);
  roof.rotation.y = Math.PI / 2;
  roof.position.set(-(cw + 0.7) / 2, y + ch, 0);
  roof.castShadow = shadow;
  g.add(roof);
  // doorway (west side, facing +x for camera ease)
  const door = new THREE.Mesh(new THREE.BoxGeometry(0.2, 1.4, 0.85), dark);
  door.position.set(cw / 2 + 0.01, y + 0.7 + 0.01, 0.4);
  g.add(door);
  return { group: g, height: y + ch + 1.75 };
}

function buildColumns(shadow: boolean) {
  const g = new THREE.Group();
  const lite = new THREE.MeshStandardMaterial({ color: 0xcfc3a6, roughness: 0.9 });
  const dark = new THREE.MeshStandardMaterial({ color: 0x55504b, roughness: 0.95 });
  const plat = new THREE.Mesh(new THREE.BoxGeometry(34, 1, 22), lite);
  plat.position.y = 0.5;
  plat.receiveShadow = shadow;
  g.add(plat);
  for (let i = 0; i < 6; i++) {
    for (let j = 0; j < 2; j++) {
      const c = new THREE.Group();
      const base = new THREE.Mesh(new THREE.CylinderGeometry(1.25, 1.35, 0.8, 14), dark);
      base.position.y = 1.4;
      const shaft = new THREE.Mesh(new THREE.CylinderGeometry(0.85, 0.95, 12.5, 18), lite);
      shaft.position.y = 8;
      const cap = new THREE.Mesh(new THREE.BoxGeometry(2.4, 1.2, 2.4), dark);
      cap.position.y = 14.6;
      const cap2 = new THREE.Mesh(new THREE.BoxGeometry(3.4, 0.7, 1.2), lite);
      cap2.position.y = 15.5;
      [base, shaft, cap, cap2].forEach((m) => { m.castShadow = shadow; c.add(m); });
      c.position.set(-13.5 + i * 5.4, 0, -6 + j * 12);
      g.add(c);
    }
  }
  return g;
}

export default function TombScene({ mode, quality, resScale, reduceMotion, progress, className }: Props) {
  const ref = useRef<HTMLDivElement>(null);
  const [failed, setFailed] = useState(false);

  useEffect(() => {
    const el = ref.current;
    if (!el) return;

    // Mobile browsers and entry-level GPUs can expose WebGL but fail during
    // renderer setup. Keep the game UI available with the CSS backdrop there.
    if (window.matchMedia('(pointer: coarse)').matches || !window.WebGLRenderingContext) {
      setFailed(true);
      return;
    }

    let renderer: THREE.WebGLRenderer;
    try {
      renderer = new THREE.WebGLRenderer({ antialias: quality !== 'low', powerPreference: 'high-performance' });
    } catch {
      setFailed(true);
      return;
    }
    const shadow = quality !== 'low';
    const pr = Math.min(window.devicePixelRatio || 1, quality === 'high' ? 2 : quality === 'medium' ? 1.5 : 1) * resScale;
    renderer.setPixelRatio(pr);
    renderer.shadowMap.enabled = shadow;
    renderer.shadowMap.type = THREE.PCFSoftShadowMap;
    renderer.toneMapping = THREE.ACESFilmicToneMapping;
    renderer.toneMappingExposure = 1.05;
    el.appendChild(renderer.domElement);
    renderer.domElement.style.width = '100%';
    renderer.domElement.style.height = '100%';
    renderer.domElement.style.display = 'block';

    const scene = new THREE.Scene();
    const fog = new THREE.Fog(0xe39a62, 110, 1050);
    scene.fog = fog;
    const camera = new THREE.PerspectiveCamera(48, 1, 0.5, 2500);

    // sky dome
    const sunDir = new THREE.Vector3(0.38, 0.13, -1).normalize();
    const skyMat = new THREE.ShaderMaterial({
      side: THREE.BackSide, depthWrite: false, fog: false,
      uniforms: { uSun: { value: sunDir.clone() }, uNight: { value: 0 }, uTime: { value: 0 } },
      vertexShader: 'varying vec3 vDir; void main(){ vDir = normalize(position); gl_Position = projectionMatrix*modelViewMatrix*vec4(position,1.0); }',
      fragmentShader: `
        uniform vec3 uSun; uniform float uNight; uniform float uTime; varying vec3 vDir;
        float hash(vec3 p){ p=fract(p*0.3183099+.1); p*=17.0; return fract(p.x*p.y*p.z*(p.x+p.y+p.z)); }
        void main(){
          vec3 d = normalize(vDir); float h = max(d.y,0.0);
          vec3 horizon = vec3(0.98,0.60,0.30); vec3 mid = vec3(0.60,0.32,0.46); vec3 top = vec3(0.10,0.10,0.30);
          vec3 col = mix(horizon, mid, smoothstep(0.0,0.2,h));
          col = mix(col, top, smoothstep(0.14,0.7,h));
          float s = max(dot(d, normalize(uSun)),0.0);
          col += vec3(1.0,0.66,0.33)*pow(s,7.0)*0.6 + vec3(1.0,0.82,0.5)*pow(s,100.0)*1.1 + vec3(1.0,0.95,0.8)*smoothstep(0.9992,0.9997,s)*2.2*(1.0-uNight);
          vec3 night = mix(vec3(0.07,0.08,0.17), vec3(0.008,0.012,0.045), smoothstep(0.0,0.55,h));
          float st = step(0.9968, hash(floor(d*230.0)));
          night += vec3(st)*smoothstep(0.06,0.3,h)*(0.55+0.45*sin(uTime*2.0+hash(floor(d*230.0))*40.0));
          col = mix(col, night, uNight);
          gl_FragColor = vec4(col,1.0);
        }`,
    });
    const sky = new THREE.Mesh(new THREE.SphereGeometry(1200, 32, 16), skyMat);
    sky.renderOrder = -10;
    scene.add(sky);

    // ground
    const seg = quality === 'low' ? 60 : 110;
    const gg = new THREE.PlaneGeometry(1100, 1100, seg, seg);
    gg.rotateX(-Math.PI / 2);
    const pos = gg.attributes.position as THREE.BufferAttribute;
    const colors = new Float32Array(pos.count * 3);
    const c1 = new THREE.Color(0x8a7a52), c2 = new THREE.Color(0x6f7040), c3 = new THREE.Color(0xb59a66);
    for (let i = 0; i < pos.count; i++) {
      const x = pos.getX(i), z = pos.getZ(i);
      const dist = Math.hypot(x, z);
      const n = Math.sin(x * 0.011) * Math.cos(z * 0.013) + 0.5 * Math.sin(x * 0.037 + z * 0.021) + 0.25 * Math.sin(z * 0.09 - x * 0.05);
      const hgt = n * 7 * THREE.MathUtils.smoothstep(dist, 70, 260);
      pos.setY(i, hgt - 0.02);
      const t = THREE.MathUtils.clamp(0.5 + n * 0.3, 0, 1);
      const col = c1.clone().lerp(c2, t).lerp(c3, THREE.MathUtils.smoothstep(dist, 20, 120) * 0.3 * (1 - t));
      colors.set([col.r, col.g, col.b], i * 3);
    }
    gg.setAttribute('color', new THREE.BufferAttribute(colors, 3));
    gg.computeVertexNormals();
    const ground = new THREE.Mesh(gg, new THREE.MeshStandardMaterial({ vertexColors: true, roughness: 1 }));
    ground.receiveShadow = shadow;
    scene.add(ground);

    // mountains ring
    const mMat = new THREE.MeshStandardMaterial({ color: 0x4a4260, roughness: 1, flatShading: true });
    let sd = 11;
    const rr = () => ((sd = (sd * 16807) % 2147483647) - 1) / 2147483646;
    for (let i = 0; i < 26; i++) {
      const a = (i / 26) * Math.PI * 2 + rr() * 0.2;
      const r = 430 + rr() * 90;
      const h = 70 + rr() * 140;
      const m = new THREE.Mesh(new THREE.ConeGeometry(70 + rr() * 80, h, 6 + Math.floor(rr() * 3)), mMat);
      m.position.set(Math.cos(a) * r, h / 2 - 8, Math.sin(a) * r);
      m.rotation.y = rr() * 3;
      scene.add(m);
    }

    // tomb
    const tomb = buildTomb(shadow);
    scene.add(tomb.group);
    if (mode === 'menu') {
      const cols = buildColumns(shadow);
      cols.position.set(-36, 0, -18);
      cols.rotation.y = 0.12;
      scene.add(cols);
    }
    // grove (simple stylised trees)
    const tMat = new THREE.MeshStandardMaterial({ color: 0x2f3a22, roughness: 1 });
    const trunkMat = new THREE.MeshStandardMaterial({ color: 0x3b2c1c, roughness: 1 });
    for (let i = 0; i < (quality === 'low' ? 18 : 40); i++) {
      const a = rr() * Math.PI * 2;
      const r = 26 + rr() * 90;
      const x = Math.cos(a) * r, z = Math.sin(a) * r;
      if (mode === 'menu' && x < -8 && x > -64 && z > -34 && z < 4) continue;
      const tr = new THREE.Group();
      const h = 5 + rr() * 5;
      const trunk = new THREE.Mesh(new THREE.CylinderGeometry(0.18, 0.28, h * 0.4, 6), trunkMat);
      trunk.position.y = h * 0.2;
      const crown = new THREE.Mesh(new THREE.ConeGeometry(1.2 + rr() * 0.6, h, 7), tMat);
      crown.position.y = h * 0.4 + h / 2;
      crown.castShadow = shadow;
      tr.add(trunk, crown);
      tr.position.set(x, 0, z);
      scene.add(tr);
    }

    // lights
    const hemi = new THREE.HemisphereLight(0x8a78b8, 0x3a2a1c, 0.75);
    scene.add(hemi);
    const sun = new THREE.DirectionalLight(0xffa860, 2.6);
    sun.position.copy(sunDir).multiplyScalar(160);
    sun.castShadow = shadow;
    if (shadow) {
      sun.shadow.mapSize.set(quality === 'high' ? 2048 : 1024, quality === 'high' ? 2048 : 1024);
      const sc = sun.shadow.camera;
      sc.left = -60; sc.right = 60; sc.top = 60; sc.bottom = -60; sc.near = 10; sc.far = 400;
      sun.shadow.bias = -0.0004;
    }
    scene.add(sun);
    const fill = new THREE.DirectionalLight(0xffc9a0, 0.75);
    fill.position.set(30, 25, 90);
    scene.add(fill);
    const moon = new THREE.DirectionalLight(0x7f90ff, 0);
    moon.position.set(-60, 90, 70);
    scene.add(moon);

    // dust / embers
    const count = quality === 'low' ? 120 : quality === 'medium' ? 380 : 800;
    const pg = new THREE.BufferGeometry();
    const pp = new Float32Array(count * 3);
    const pv = new Float32Array(count * 2);
    for (let i = 0; i < count; i++) {
      pp[i * 3] = (rr() - 0.5) * 160;
      pp[i * 3 + 1] = rr() * 40;
      pp[i * 3 + 2] = (rr() - 0.5) * 160;
      pv[i * 2] = 0.4 + rr();
      pv[i * 2 + 1] = rr() * 6;
    }
    pg.setAttribute('position', new THREE.BufferAttribute(pp, 3));
    const pm = new THREE.PointsMaterial({ color: 0xffd9a0, size: 0.35, transparent: true, opacity: 0.7, depthWrite: false, blending: THREE.AdditiveBlending });
    const points = new THREE.Points(pg, pm);
    scene.add(points);

    const resize = () => {
      const w = el.clientWidth || 1, h = el.clientHeight || 1;
      renderer.setSize(w, h, false);
      camera.aspect = w / h;
      camera.updateProjectionMatrix();
    };
    resize();
    const ro = new ResizeObserver(resize);
    ro.observe(el);

    const nightCol = new THREE.Color(0x0b0d1d);
    const dayFog = new THREE.Color(0xe39a62);
    const clock = new THREE.Clock();
    let raf = 0;
    const look = new THREE.Vector3();
    const loop = () => {
      raf = requestAnimationFrame(loop);
      const t = clock.getElapsedTime();
      const k = reduceMotion ? 0.15 : 1;
      let night = 0;
      if (mode === 'menu') {
        const a = Math.sin(t * 0.045 * k) * 0.22;
        const r = 43 - 4 * Math.sin(t * 0.03 * k);
        camera.position.set(Math.sin(a) * r + 6, 5.5 + Math.sin(t * 0.06 * k) * 0.8, Math.cos(a) * r);
        look.set(11, 7.5, 0);
        camera.lookAt(look);
      } else {
        const p = THREE.MathUtils.clamp(progress?.current ?? 0, 0, 1);
        const a = 0.55 + p * 2.3;
        const r = 56 - 24 * p;
        camera.position.set(Math.sin(a) * r, 3.2 + 9 * p * (1 - p * 0.4), Math.cos(a) * r);
        look.set(0, 5.5, 0);
        camera.lookAt(look);
        night = THREE.MathUtils.smoothstep(p, 0.3, 0.95);
        sunDir.set(0.38, 0.13 - night * 0.38, -1).normalize();
        skyMat.uniforms.uSun.value.copy(sunDir);
        sun.position.copy(sunDir).multiplyScalar(160);
        sun.intensity = 2.6 * (1 - night);
        hemi.intensity = 0.75 - night * 0.45;
        fill.intensity = 0.75 * (1 - night);
        moon.intensity = night * 1.1;
        pm.opacity = 0.7 * (1 - night * 0.7);
      }
      skyMat.uniforms.uNight.value = night;
      skyMat.uniforms.uTime.value = t;
      fog.color.copy(dayFog).lerp(nightCol, night);
      sky.position.copy(camera.position);
      // particles drift
      const arr = pg.attributes.position as THREE.BufferAttribute;
      for (let i = 0; i < count; i++) {
        let x = arr.getX(i) + pv[i * 2] * 0.02 * k;
        let y = arr.getY(i) + Math.sin(t * 0.5 + pv[i * 2 + 1]) * 0.01 + 0.004;
        const z = arr.getZ(i);
        if (x > 80) x = -80;
        if (y > 40) y = 0;
        arr.setXYZ(i, x, y, z);
      }
      arr.needsUpdate = true;
      renderer.render(scene, camera);
    };
    loop();

    return () => {
      cancelAnimationFrame(raf);
      ro.disconnect();
      scene.traverse((o) => {
        const m = o as THREE.Mesh;
        if (m.geometry) m.geometry.dispose();
        const mat = m.material as THREE.Material | THREE.Material[] | undefined;
        if (Array.isArray(mat)) mat.forEach((x) => x.dispose());
        else if (mat) mat.dispose();
      });
      renderer.dispose();
      if (renderer.domElement.parentNode === el) el.removeChild(renderer.domElement);
    };
  }, [mode, quality, resScale, reduceMotion, progress]);

  if (failed) {
    return (
      <div className={className} style={{ background: 'linear-gradient(180deg,#1b1740 0%,#8b4a6b 55%,#f0a050 100%)' }} />
    );
  }
  return <div ref={ref} className={className} />;
}
