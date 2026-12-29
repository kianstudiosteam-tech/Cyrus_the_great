import { useEffect, useMemo, useRef, useState } from 'react';
import Backdrop from './Backdrop';
import { KindTag } from './ui';
import type { Scene } from '../data/types';
import { SPEAKERS } from '../data/world';
import { speak, stopSpeak, playMusic, sfx } from '../audio';
import { useStore } from '../store';

export default function Cinematic({ scene, onDone, endLabel = 'ادامه' }: { scene: Scene; onDone: () => void; endLabel?: string }) {
  const settings = useStore((s) => s.settings);
  const [i, setI] = useState(0);
  const [shown, setShown] = useState(0);
  const [auto, setAuto] = useState(false);
  const [dir, setDir] = useState(settings.director);
  const motes = useMemo(() => Array.from({ length: 18 }, (_, n) => ({ left: (n * 53) % 100, duration: 12 + (n % 7) * 2, delay: -((n * 3) % 16), opacity: 0.18 + (n % 4) * 0.08 })), []);
  const line = scene.lines[i];
  const sp = SPEAKERS[line.who] || SPEAKERS.narr;
  const done = shown >= line.text.length;
  const timer = useRef<number | undefined>(undefined);

  useEffect(() => { playMusic(scene.music); }, [scene]);

  useEffect(() => {
    setShown(0);
    if (settings.voiceOn) speak(line.text, line.who);
    return () => stopSpeak();
  }, [i, line, settings.voiceOn]);

  useEffect(() => {
    if (done) return;
    const t = window.setTimeout(() => setShown((s) => Math.min(line.text.length, s + 2)), 22);
    return () => clearTimeout(t);
  }, [shown, done, line]);

  const next = () => {
    if (!done) { setShown(line.text.length); return; }
    sfx('page');
    if (i + 1 >= scene.lines.length) { stopSpeak(); onDone(); } else setI(i + 1);
  };
  useEffect(() => {
    if (!auto || !done) return;
    timer.current = window.setTimeout(next, 1800 + line.text.length * 45);
    return () => clearTimeout(timer.current);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [auto, done, i]);

  useEffect(() => {
    const h = (e: KeyboardEvent) => {
      if (e.code === 'Space' || e.code === 'Enter') { e.preventDefault(); next(); }
      if (e.code === 'Escape') { stopSpeak(); onDone(); }
    };
    window.addEventListener('keydown', h);
    return () => window.removeEventListener('keydown', h);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [i, done]);

  return (
    <div className="absolute inset-0 z-40 bg-black overflow-hidden select-none" onClick={next}>
      <Backdrop loc={scene.loc} tod={scene.tod} />
      <div className="absolute inset-0 pointer-events-none" style={{ background: 'radial-gradient(ellipse at 50% 40%, transparent 40%, rgba(0,0,0,.65) 100%)' }} />
      {!settings.reduceMotion && <div className="absolute inset-0 pointer-events-none overflow-hidden">{motes.map((m, n) => <span key={n} className="mote" style={{ left: `${m.left}%`, animationDuration: `${m.duration}s`, animationDelay: `${m.delay}s`, opacity: m.opacity }} />)}</div>}
      <div className="absolute inset-x-0 top-0 h-[9vh] bg-black" />
      <div className="absolute inset-x-0 bottom-0 h-[9vh] bg-black" />
      <div className="absolute top-[11vh] right-6 left-6 flex justify-between items-start pointer-events-none">
        <div className="fade-in">
          <p className="text-xs text-[#e0b866] tracking-wider">سینماتیک</p>
          <h2 className="font-display text-3xl text-[#fff1c4]">{scene.title}</h2>
        </div>
        <p className="text-xs text-[#bfae85]">{i + 1} / {scene.lines.length}</p>
      </div>

      <div className="absolute inset-x-0 bottom-[10vh] px-4 md:px-[10vw]" onClick={(e) => e.stopPropagation()}>
        {dir && (
          <div className="glass rounded-lg p-3 mb-3 text-xs leading-6 text-[#d9ccaa] grid md:grid-cols-2 gap-x-6 fade-in">
            <p><b className="text-[#e0b866]">دوربین: </b>{scene.dir.camera}</p>
            <p><b className="text-[#e0b866]">فضا: </b>{scene.dir.atmosphere}</p>
            <p><b className="text-[#e0b866]">موسیقی: </b>{scene.dir.music}</p>
            <p><b className="text-[#e0b866]">صداگذاری: </b>{scene.dir.voice}</p>
            {(line.face || line.anim) && <p className="md:col-span-2"><b className="text-[#e0b866]">این جمله — </b>حالت چهره: {line.face || '—'} · انیمیشن: {line.anim || '—'}</p>}
          </div>
        )}
        <div key={`${scene.id}-line-${i}`} className="glass rounded-xl p-5 md:p-6 cursor-pointer rise-in" onClick={next}>
          <div className="flex items-center justify-between gap-2 mb-2 flex-wrap">
            <span className="font-display text-xl" style={{ color: sp.color }}>{sp.name}</span>
            <KindTag k={line.kind} />
          </div>
          <p className="text-lg md:text-xl leading-9 min-h-[6.5rem]" style={{ color: '#fff7e0' }}>{line.text.slice(0, shown)}<span className="opacity-0">{line.text.slice(shown)}</span></p>
          <div className="flex items-center justify-between mt-3 text-xs text-[#bfae85]">
            <span>{done ? (i + 1 >= scene.lines.length ? 'کلیک یا Space — ' + endLabel : 'کلیک یا Space — جمله‌ی بعد') : '…'}</span>
            <div className="flex gap-2" onClick={(e) => e.stopPropagation()}>
              <button className={`btn btn-sm ${auto ? 'btn-primary' : ''}`} onClick={() => setAuto(!auto)}>خودکار</button>
              <button className={`btn btn-sm ${dir ? 'btn-primary' : ''}`} onClick={() => setDir(!dir)}>کارگردانی</button>
              <button className="btn btn-sm" onClick={() => speak(line.text, line.who)}>🔊</button>
              <button className="btn btn-sm" onClick={() => { stopSpeak(); onDone(); }}>رد کردن ⏭</button>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
