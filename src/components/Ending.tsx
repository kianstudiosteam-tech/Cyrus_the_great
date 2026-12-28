import { useEffect, useRef, useState } from 'react';
import TombScene from './TombScene';
import Cinematic from './Cinematic';
import { CH10 } from '../data/chaptersD';
import { useStore } from '../store';
import { playMusic, setAmbience, stopSpeak } from '../audio';

const DURATION = 66; // seconds of tomb orbit
const CAPTIONS: [number, number, string][] = [
  [3, 11, 'پاسارگاد · دشت مرغاب · فارس'],
  [13, 22, 'آرامگاهی که سنت باستانی به کوروش نسبت می‌دهد'],
  [24, 34, 'کوروش دوم، شاه انشان و شاه بابل — درگذشته حدود ۵۳۰ پ.م'],
  [36, 47, 'آریان می‌نویسد اسکندر این آرامگاه را دید و دستور بازسازی‌اش را داد'],
  [49, 59, 'بازسازی هنری · ابعاد و جزئیات تقریبی‌اند'],
];

export default function Ending() {
  const { settings, setScreen, completeChapter } = useStore();
  const [stage, setStage] = useState<'narr' | 'tomb' | 'title'>('narr');
  const progress = useRef({ current: 0 });
  const [t, setT] = useState(0);
  const [tt, setTt] = useState(0); // title stage time

  useEffect(() => {
    if (stage !== 'tomb') return;
    playMusic('ending');
    setAmbience('pasargadae');
    const t0 = performance.now();
    let raf = 0;
    const loop = () => {
      const s = (performance.now() - t0) / 1000;
      progress.current.current = Math.min(1, s / DURATION);
      setT(s);
      if (s >= DURATION) { setStage('title'); return; }
      raf = requestAnimationFrame(loop);
    };
    raf = requestAnimationFrame(loop);
    return () => { cancelAnimationFrame(raf); };
  }, [stage]);

  useEffect(() => {
    if (stage !== 'title') return;
    completeChapter();
    const t0 = performance.now();
    const id = window.setInterval(() => setTt((performance.now() - t0) / 1000), 100);
    return () => clearInterval(id);
  }, [stage, completeChapter]);

  useEffect(() => () => { stopSpeak(); }, []);

  if (stage === 'narr') {
    return <Cinematic scene={CH10.outro} endLabel="آرامگاه" onDone={() => setStage('tomb')} />;
  }

  const fadeIn = Math.max(0, 1 - t / 4); // black → scene
  const fadeOut = Math.max(0, Math.min(1, (t - (DURATION - 9)) / 8)); // scene → black
  const cap = CAPTIONS.find(([a, b]) => t >= a && t <= b);
  const capOp = cap ? Math.min(1, (t - cap[0]) / 1.5, (cap[1] - t) / 1.5) : 0;

  return (
    <div className="absolute inset-0 bg-black overflow-hidden">
      {stage === 'tomb' && (
        <>
          <TombScene mode="ending" quality={settings.quality} resScale={settings.resScale} reduceMotion={settings.reduceMotion} progress={progress.current} className="absolute inset-0" />
          <div className="absolute inset-x-0 top-0 h-[10vh] bg-black" />
          <div className="absolute inset-x-0 bottom-0 h-[10vh] bg-black" />
          <div className="absolute inset-x-0 bottom-[14vh] text-center px-6" style={{ opacity: capOp * (1 - fadeOut), transition: 'opacity .2s' }}>
            <p className="font-display text-2xl md:text-4xl text-[#fff1c4]" style={{ textShadow: '0 2px 18px rgba(0,0,0,.9)' }}>{cap?.[2]}</p>
          </div>
          <div className="absolute inset-0 bg-black pointer-events-none" style={{ opacity: Math.max(fadeIn, fadeOut) }} />
          <button className="absolute top-[11vh] left-4 btn btn-sm z-10" onClick={() => setStage('title')}>رد کردن ⏭</button>
        </>
      )}
      {stage === 'title' && (
        <div className="absolute inset-0 flex flex-col items-center justify-center text-center gap-8 px-6">
          <h1 className="font-display gold-text text-7xl md:text-9xl" style={{ opacity: Math.min(1, tt / 3), transition: 'opacity .5s', filter: 'drop-shadow(0 0 30px rgba(255,180,80,.35))' }}>کوروش بزرگ</h1>
          <p className="font-display text-4xl md:text-5xl text-[#efe2c0]" style={{ opacity: Math.max(0, Math.min(1, (tt - 5) / 3)) }}>پایان</p>
          <div className="space-y-1" style={{ opacity: Math.max(0, Math.min(1, (tt - 10) / 3)) }}>
            <p className="text-lg text-[#e0b866]">سازنده و توسعه‌دهنده: محمد کیان ابروی</p>
            <p className="font-latin text-base text-[#efe2c0]">Created &amp; Developed by Mohammad Kian Abravi</p>
            <p className="font-latin text-xl tracking-[.3em] text-[#e0b866] mt-3">Kian Studios</p>
          </div>
          <div style={{ opacity: Math.max(0, Math.min(1, (tt - 14) / 2)) }}>
            <button className="btn btn-primary" disabled={tt < 14} onClick={() => { playMusic('menu'); setScreen('menu'); }}>بازگشت به منوی اصلی</button>
          </div>
        </div>
      )}
    </div>
  );
}
