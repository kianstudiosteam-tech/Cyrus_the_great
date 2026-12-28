import { useEffect } from 'react';
import { useStore } from './store';
import { setVolumes } from './audio';
import MainMenu from './components/MainMenu';
import Settings from './components/Settings';
import Credits from './components/Credits';
import Sources from './components/Sources';
import ChapterSelect from './components/ChapterSelect';
import Game from './components/Game';
import Ending from './components/Ending';

function Toasts() {
  const { toasts, dismissToast } = useStore();
  return (
    <div className="fixed top-16 left-3 z-[100] space-y-2 pointer-events-none">
      {toasts.map((t) => (
        <div key={t.id} onClick={() => dismissToast(t.id)} className={`glass rounded-lg px-4 py-2 text-sm rise-in pointer-events-auto cursor-pointer ${t.tone === 'ok' ? 'border-emerald-400/60' : t.tone === 'warn' ? 'border-orange-400/70' : ''}`}>
          {t.text}
        </div>
      ))}
    </div>
  );
}

export default function App() {
  const { screen, settings, setScreen } = useStore();

  useEffect(() => {
    setVolumes({ master: settings.master, music: settings.music, sfx: settings.sfx, voice: settings.voice, sfxOn: settings.sfxOn, voiceOn: settings.voiceOn });
    document.documentElement.style.setProperty('--fs', String(settings.fontScale));
    document.body.classList.toggle('contrast', settings.contrast);
    document.body.classList.toggle('reduce-motion', settings.reduceMotion);
  }, [settings]);

  return (
    <div className="fixed inset-0" dir="rtl">
      {screen === 'menu' && <MainMenu />}
      {screen === 'settings' && <Settings />}
      {screen === 'credits' && <Credits />}
      {screen === 'sources' && <Sources />}
      {screen === 'chapters' && <ChapterSelect />}
      {screen === 'game' && <Game />}
      {screen === 'ending' && <Ending />}
      {screen === 'quit' && (
        <div className="absolute inset-0 flex flex-col items-center justify-center gap-6 text-center bg-black px-6">
          <h1 className="font-display text-6xl gold-text">کوروش بزرگ</h1>
          <p className="text-[#d9ccaa] leading-8">سپاس از بازی شما.<br />مرورگرها اجازه‌ی بستن خودکار زبانه را نمی‌دهند؛ می‌توانید زبانه را ببندید یا به منو بازگردید.</p>
          <p className="font-latin text-sm tracking-[.3em] text-[#e0b866]">KIAN STUDIOS · Kianstudios.co</p>
          <button className="btn btn-primary" onClick={() => setScreen('menu')}>بازگشت به منو</button>
        </div>
      )}
      <Toasts />
    </div>
  );
}
