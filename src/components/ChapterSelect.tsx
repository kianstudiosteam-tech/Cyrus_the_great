import { useEffect } from 'react';
import { PageShell, fa } from './ui';
import { CHAPTERS } from '../data/chapters';
import { useStore, latestSave, readSave } from '../store';
import { sfx } from '../audio';

export function SaveSlots({ canSave, onLoaded }: { canSave: boolean; onLoaded?: () => void }) {
  const { save, load, game } = useStore();
  void game;
  const slots: (number | 'auto')[] = ['auto', 1, 2, 3];
  return (
    <div className="grid sm:grid-cols-2 gap-3">
      {slots.map((s) => {
        const d = readSave(s);
        return (
          <div key={String(s)} className="glass rounded-lg p-3 flex items-center justify-between gap-2">
            <div className="text-sm">
              <div className="text-[#f5e3b0]">{s === 'auto' ? 'ذخیره‌ی خودکار' : `اسلات ${fa(s)}`}</div>
              <div className="text-xs text-[#a89868]">{d ? `فصل ${fa(d.game.chapter)} · ${new Date(d.t).toLocaleString('fa-IR')}` : 'خالی'}</div>
            </div>
            <div className="flex gap-2">
              {s !== 'auto' && <button className="btn btn-sm" disabled={!canSave} onClick={() => { save(s); sfx('click'); }}>ذخیره</button>}
              <button className="btn btn-sm" disabled={!d} onClick={() => { if (load(s)) { sfx('success'); useStore.getState().toast('بارگذاری شد', 'ok'); onLoaded?.(); } }}>بارگذاری</button>
            </div>
          </div>
        );
      })}
    </div>
  );
}

export default function ChapterSelect() {
  const { game, hasStarted, settings, setScreen, startChapter, load } = useStore();
  useEffect(() => {
    if (!hasStarted) { const l = latestSave(); if (l !== null) load(l); }
  }, [hasStarted, load]);
  const unlockedTo = settings.unlockAll ? 10 : game.unlocked;
  return (
    <PageShell title="انتخاب فصل" sub="ده فصل از تولد تا مرگ کوروش؛ فصل‌ها به‌ترتیب باز می‌شوند" onBack={() => setScreen('menu')}>
      <div className="max-w-6xl mx-auto space-y-8">
        <div className="grid md:grid-cols-2 xl:grid-cols-3 gap-4">
          {CHAPTERS.map((c) => {
            const locked = c.num > unlockedTo;
            const done = game.completed.includes(c.num);
            return (
              <article key={c.num} className={`glass rounded-lg p-4 flex flex-col gap-2 ${locked ? 'opacity-55' : ''}`}>
                <div className="flex items-start justify-between">
                  <span className="font-latin text-3xl text-[#e0b866]">{['I','II','III','IV','V','VI','VII','VIII','IX','X'][c.num - 1]}</span>
                  <span className={`text-xs px-2 py-0.5 rounded border ${done ? 'border-emerald-500/60 text-emerald-300' : locked ? 'border-slate-500 text-slate-300' : 'border-amber-500/60 text-amber-200'}`}>
                    {done ? 'تکمیل‌شده' : locked ? '🔒 قفل' : c.num === game.chapter && hasStarted ? 'در حال بازی' : 'آماده'}
                  </span>
                </div>
                <h3 className="font-display text-2xl text-[#f5e3b0]">{c.fa}</h3>
                <p className="font-latin text-xs text-[#a89868] tracking-wider">{c.en}</p>
                <p className="text-xs text-[#bfae85]">{c.period}</p>
                <p className="text-sm leading-7 flex-1">{c.summary}</p>
                <button className="btn btn-primary mt-1" disabled={locked} onClick={() => { sfx('click'); startChapter(c.num); }}>{done ? 'بازی دوباره' : 'شروع فصل'}</button>
              </article>
            );
          })}
        </div>
        <section>
          <h2 className="font-display text-2xl gold-text mb-3">ذخیره و بارگذاری</h2>
          <SaveSlots canSave={hasStarted} />
        </section>
      </div>
    </PageShell>
  );
}
