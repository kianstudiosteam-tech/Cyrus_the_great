import { useMemo } from 'react';
import type { Loc, Tod } from '../data/types';

const PAL: Record<Tod, { top: string; bot: string; far: string; mid: string; ground: string; wall: string; shade: string; sun: [number, number, string]; stars: boolean }> = {
  dawn: { top: '#2a2a5c', bot: '#f6b07a', far: '#6b5a8a', mid: '#4a3d63', ground: '#2c2433', wall: '#c9a27a', shade: '#8a6a58', sun: [1180, 560, '#ffd9a0'], stars: false },
  day: { top: '#3f78b4', bot: '#d6e6ee', far: '#8da4bd', mid: '#6d7d8c', ground: '#6f6a45', wall: '#d9c79c', shade: '#a8936a', sun: [1250, 160, '#fff6d0'], stars: false },
  dusk: { top: '#1e1840', bot: '#f08a4a', far: '#5b3f6e', mid: '#3d2c52', ground: '#241a2a', wall: '#b98660', shade: '#6a4a46', sun: [380, 600, '#ffc27a'], stars: false },
  night: { top: '#03040d', bot: '#1a1f3c', far: '#161a33', mid: '#0f1226', ground: '#080a16', wall: '#5a607a', shade: '#2a2f48', sun: [1250, 150, '#dfe8ff'], stars: true },
};

function Stars() {
  const pts = useMemo(() => Array.from({ length: 90 }, (_, i) => ({ x: (i * 173) % 1600, y: (i * 97) % 420, r: 0.6 + ((i * 7) % 10) / 9 })), []);
  return <g fill="#fff">{pts.map((p, i) => <circle key={i} cx={p.x} cy={p.y} r={p.r} opacity={0.4 + (i % 5) / 8} />)}</g>;
}

export default function Backdrop({ loc, tod }: { loc: Loc; tod: Tod }) {
  const c = PAL[tod];
  const gid = `sky-${loc}-${tod}`;
  return (
    <svg className="absolute inset-0 w-full h-full kenburns" viewBox="0 0 1600 900" preserveAspectRatio="xMidYMid slice" aria-hidden>
      <defs>
        <linearGradient id={gid} x1="0" y1="0" x2="0" y2="1">
          <stop offset="0" stopColor={c.top} /><stop offset="1" stopColor={c.bot} />
        </linearGradient>
        <radialGradient id={`sun-${gid}`}><stop offset="0" stopColor={c.sun[2]} stopOpacity="1" /><stop offset="1" stopColor={c.sun[2]} stopOpacity="0" /></radialGradient>
      </defs>
      <rect width="1600" height="900" fill={`url(#${gid})`} />
      {c.stars && <Stars />}
      <circle cx={c.sun[0]} cy={c.sun[1]} r="230" fill={`url(#sun-${gid})`} opacity=".75" />
      <circle cx={c.sun[0]} cy={c.sun[1]} r={tod === 'night' ? 26 : 44} fill={c.sun[2]} />
      {/* far mountains */}
      <path d="M0 560 L120 470 L240 540 L380 420 L520 530 L650 450 L800 540 L960 430 L1120 540 L1280 440 L1440 530 L1600 460 L1600 900 L0 900Z" fill={c.far} opacity=".8" />
      <path d="M0 640 L180 560 L320 620 L500 540 L700 630 L880 560 L1060 640 L1240 560 L1420 630 L1600 570 L1600 900 L0 900Z" fill={c.mid} />
      {/* location */}
      {loc === 'persis' && (
        <g>
          <rect x="180" y="560" width="300" height="90" fill={c.shade} /><rect x="200" y="520" width="260" height="50" fill={c.wall} />
          <rect x="230" y="480" width="60" height="45" fill={c.wall} /><rect x="370" y="490" width="70" height="35" fill={c.wall} />
          {[900, 980, 1060, 1300, 1400].map((x, i) => <path key={i} d={`M${x} 700 L${x - 18} 700 Q${x} 560 ${x + 18} 700Z`} fill={c.shade} />)}
        </g>
      )}
      {loc === 'ecbatana' && (
        <g>
          {['#f2efe6', '#2b2b2b', '#8a2f5c', '#2b4fa0', '#d9792c', '#c8cdd2', '#d9b24a'].map((col, i) => (
            <rect key={i} x={460 + i * 38} y={430 + (6 - i) * 28 - (6 - i) * 0} width={680 - i * 76} height={34} fill={col} opacity={tod === 'night' ? 0.35 : 0.92} stroke="#00000055" />
          ))}
          <rect x="740" y="330" width="120" height="100" fill="#d9b24a" opacity={tod === 'night' ? 0.4 : 0.95} />
          <path d="M730 330 L800 280 L870 330Z" fill={c.shade} />
        </g>
      )}
      {loc === 'sardis' && (
        <g>
          <path d="M500 700 L560 430 L700 400 L840 440 L900 700Z" fill={c.shade} />
          <path d="M520 700 L580 450 L690 430 L800 460 L880 700Z" fill={c.wall} opacity=".7" />
          {[610, 650, 690, 730, 770].map((x) => <rect key={x} x={x} y="395" width="12" height="55" fill={c.wall} />)}
          <rect x="600" y="385" width="190" height="14" fill={c.wall} />
          <path d="M0 760 Q400 720 800 780 T1600 760 L1600 900 L0 900Z" fill="#3a6f8a" opacity=".6" />
        </g>
      )}
      {loc === 'babylon' && (
        <g>
          <rect x="360" y="440" width="260" height="300" fill="#1e4a96" /><rect x="360" y="440" width="260" height="22" fill="#e0b866" />
          <rect x="740" y="440" width="260" height="300" fill="#1e4a96" /><rect x="740" y="440" width="260" height="22" fill="#e0b866" />
          <rect x="620" y="520" width="120" height="220" fill="#0a0a16" /><path d="M620 520 Q680 440 740 520Z" fill="#0a0a16" />
          {[0, 1, 2, 3, 4].map((i) => <rect key={i} x={1130 + i * 18} y={520 - i * 60} width={300 - i * 36} height={60 + 0} fill={i % 2 ? c.wall : c.shade} />)}
          <path d="M0 790 Q400 760 800 800 T1600 790 L1600 900 L0 900Z" fill="#2f6c8a" opacity=".65" />
          {[120, 200, 1500].map((x) => <g key={x}><rect x={x} y="640" width="8" height="100" fill="#2a2418" /><path d={`M${x + 4} 640 l-50 -30 M${x + 4} 640 l50 -30 M${x + 4} 640 l-40 10 M${x + 4} 640 l40 10`} stroke="#2f5a2a" strokeWidth="8" /></g>)}
        </g>
      )}
      {loc === 'pasargadae' && (
        <g>
          {[0, 1, 2, 3, 4, 5].map((i) => <rect key={i} x={620 + i * 22} y={640 - i * 38} width={360 - i * 44} height={38} fill={i % 2 ? c.wall : '#d9cdb0'} opacity={tod === 'night' ? 0.5 : 1} stroke="#00000033" />)}
          <rect x={720} y={402 - 40} width={160} height={78} fill="#d9cdb0" opacity={tod === 'night' ? 0.5 : 1} />
          <path d="M705 362 L800 310 L895 362Z" fill="#d9cdb0" opacity={tod === 'night' ? 0.5 : 1} />
          <rect x="780" y="335" width="38" height="48" fill="#120e0a" />
          {[180, 240, 300].map((x) => <g key={x}><rect x={x} y="470" width="22" height="200" fill={c.wall} /><rect x={x - 10} y="458" width="42" height="16" fill={c.shade} /></g>)}
        </g>
      )}
      {loc === 'steppe' && (
        <g>
          {[300, 520, 1180, 1380].map((x, i) => <path key={i} d={`M${x - 70} 720 L${x} ${600 - (i % 2) * 20} L${x + 70} 720Z`} fill={c.shade} stroke={c.wall} strokeWidth="3" />)}
          <path d="M0 800 Q300 770 700 810 T1600 790 L1600 900 L0 900Z" fill="#3a5f78" opacity=".65" />
        </g>
      )}
      <rect y="720" width="1600" height="180" fill={c.ground} opacity=".92" />
      <rect width="1600" height="900" fill={tod === 'night' ? '#000a22' : 'transparent'} opacity=".15" />
    </svg>
  );
}
