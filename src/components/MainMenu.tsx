import { useEffect, useMemo, useState } from 'react';
import TombScene from './TombScene';
import { useStore, latestSave } from '../store';
import { initAudio, playMusic, sfx, setAmbience } from '../audio';
import { Modal } from './ui';

export default function MainMenu() {
  const { settings, setScreen, newGame, load, hasStarted } = useStore();
  const [started, setStarted] = useState(() => hasStarted);
  const [confirm, setConfirm] = useState<null | 'new' | 'quit'>(null);
  const last = latestSave();

  useEffect(() => {
    if (started) { initAudio(); playMusic('menu'); setAmbience('pasargadae'); }
  }, [started]);

  const motes = useMemo(() => Array.from({ length: 26 }, (_, i) => ({ left: (i * 37) % 100, dur: 9 + ((i * 7) % 11), delay: -((i * 5) % 14), op: 0.4 + (i % 4) * 0.15 })), []);

  const items: { fa: string; on: () => void; disabled?: boolean }[] = [
    { fa: 'شروع بازی', on: () => (last !== null || hasStarted ? setConfirm('new') : (newGame())) },
    { fa: 'ادامه بازی', disabled: last === null && !hasStarted, on: () => {
      if (hasStarted && useStore.getState().game) { useStore.getState().startChapter(useStore.getState().game.chapter); return; }
      if (last !== null && load(last)) useStore.getState().startChapter(useStore.getState().game.chapter);
    } },
    { fa: 'انتخاب فصل', on: () => setScreen('chapters') },
    { fa: 'تنظیمات', on: () => setScreen('settings') },
    { fa: 'تاریخ و منابع', on: () => setScreen('sources') },
    { fa: 'عوامل سازنده', on: () => setScreen('credits') },
    { fa: 'خروج', on: () => setConfirm('quit') },
  ];

  return (
    <div className="absolute inset-0 overflow-hidden bg-black">
      <TombScene mode="menu" quality={settings.quality} resScale={settings.resScale} reduceMotion={settings.reduceMotion} className="absolute inset-0" />
      <div className="absolute inset-0 pointer-events-none" style={{ background: 'linear-gradient(270deg, rgba(6,4,14,.88) 0%, rgba(6,4,14,.55) 28%, rgba(6,4,14,0) 55%), radial-gradient(ellipse at 50% 50%, transparent 55%, rgba(0,0,0,.6) 100%)' }} />
      <div className="absolute inset-x-0 top-0 h-[6vh] bg-black pointer-events-none" />
      <div className="absolute inset-x-0 bottom-0 h-[6vh] bg-black pointer-events-none" />
      {!settings.reduceMotion && <div className="absolute inset-0 pointer-events-none overflow-hidden">{motes.map((m, i) => <span key={i} className="mote" style={{ left: `${m.left}%`, animationDuration: `${m.dur}s`, animationDelay: `${m.delay}s`, opacity: m.op }} />)}</div>}

      {/* title & menu */}
      <div className="absolute inset-y-0 right-0 w-full md:w-[34rem] flex flex-col justify-center px-8 md:px-14 py-[8vh]">
        <div className="rise-in text-center md:text-right mb-8">
          <p className="font-latin text-xs md:text-sm tracking-[.5em] text-[#e0b866]/80">KIAN STUDIOS PRESENTS</p>
          <h1 className="font-display text-7xl md:text-8xl gold-text leading-[1.15] mt-2" style={{ filter: 'drop-shadow(0 4px 24px rgba(255,170,70,.35))' }}>کوروش بزرگ</h1>
          <p className="font-latin text-lg md:text-xl tracking-[.4em] text-[#efe2c0] mt-1">CYRUS THE GREAT</p>
          <div className="ornament mt-4" />
        </div>
        <nav className="rise-in" style={{ animationDelay: '.25s' }} aria-label="منوی اصلی">
          {items.map((it, i) => (
            <button key={it.fa} className="menu-btn" disabled={it.disabled} onMouseEnter={() => sfx('hover')} onClick={() => { sfx('click'); it.on(); }}>
              <span>{it.fa}</span><span className="num">{String(i + 1).padStart(2, '0')}</span>
            </button>
          ))}
        </nav>
        <p className="mt-6 text-xs text-[#bfae85] leading-6 text-center md:text-right">
          سازنده و توسعه‌دهنده: <b className="text-[#f0d9a0]">محمد کیان ابروی</b><br />
          <span className="font-latin">Kian Studios · Kianstudios.co</span>
        </p>
      </div>
      <p className="absolute bottom-[7vh] left-6 text-[.7rem] text-[#e8d9a8]/70 max-w-xs leading-5 hidden md:block">
        تصویر: بازسازی هنری آرامگاه پاسارگاد و ستون‌های الهام‌گرفته از کاخ‌های آن؛ ابعاد و جزئیات تقریبی‌اند.
      </p>

      {!started && (
        <button className="absolute inset-0 z-40 flex flex-col items-center justify-center bg-black/80 fade-in" onClick={() => { initAudio(); setStarted(true); sfx('click'); }}>
          <span className="font-display text-6xl gold-text">کوروش بزرگ</span>
          <span className="font-latin tracking-[.5em] text-[#e0b866] mt-3 text-sm">KIAN STUDIOS</span>
          <span className="mt-10 text-[#efe2c0] animate-[pulseGlow_2s_infinite]">برای ورود کلیک کنید (فعال‌سازی صدا)</span>
        </button>
      )}

      {confirm === 'new' && (
        <Modal onClose={() => setConfirm(null)}>
          <div className="p-6 space-y-4 text-center">
            <h2 className="font-display text-3xl gold-text">شروع بازی تازه؟</h2>
            <p className="text-sm text-[#d9ccaa] leading-7">ذخیره‌ی خودکار قبلی با پیشرفت تازه جایگزین خواهد شد. اسلات‌های دستی دست‌نخورده می‌مانند.</p>
            <div className="flex gap-3 justify-center"><button className="btn btn-primary" onClick={() => { setConfirm(null); newGame(); }}>شروع</button><button className="btn" onClick={() => setConfirm(null)}>انصراف</button></div>
          </div>
        </Modal>
      )}
      {confirm === 'quit' && (
        <Modal onClose={() => setConfirm(null)}>
          <div className="p-6 space-y-4 text-center">
            <h2 className="font-display text-3xl gold-text">خروج از بازی</h2>
            <p className="text-sm text-[#d9ccaa] leading-7">آیا مطمئنید؟ پیشرفت شما از پیش ذخیره شده است.</p>
            <div className="flex gap-3 justify-center">
              <button className="btn btn-primary" onClick={() => { setConfirm(null); setScreen('quit'); playMusic(null); window.close(); }}>خروج</button>
              <button className="btn" onClick={() => setConfirm(null)}>انصراف</button>
            </div>
          </div>
        </Modal>
      )}
    </div>
  );
}
