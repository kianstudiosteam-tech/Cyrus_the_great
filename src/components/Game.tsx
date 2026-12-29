import { useEffect, useMemo, useRef, useState } from 'react';
import WorldCanvas from './WorldCanvas';
import BattleEncounter from './BattleEncounter';
import Cinematic from './Cinematic';
import ManagePanel, { ResBar } from './ManagePanel';
import { SaveSlots } from './ChapterSelect';
import { EventList } from './Sources';
import { Modal, ClsTag, KindTag, CLS_STYLE, fa } from './ui';
import { CHAPTERS } from '../data/chapters';
import { LOC_FA } from '../data/world';
import { useStore, objDone, missionDone, chapterReady } from '../store';
import type { Cls, Kind, Poi } from '../data/types';
import { playMusic, setAmbience, sfx, speak, stopSpeak } from '../audio';

interface Dlg { title: string; role?: string; text: string; kind?: Kind; cls?: Cls; extra?: string; idx?: number; total?: number; poi?: Poi }
type Panel = null | 'manage' | 'journal' | 'inv' | 'pause';

export default function Game() {
  const store = useStore();
  const { game, settings } = store;
  const ch = CHAPTERS[game.chapter - 1];
  const [scene, setScene] = useState<null | 'intro' | 'outro'>(() => (game.introSeen.includes(game.chapter) ? null : 'intro'));
  const [panel, setPanel] = useState<Panel>(null);
  const [dlg, setDlg] = useState<Dlg | null>(null);
  const [near, setNear] = useState<Poi | null>(null);
  const [finish, setFinish] = useState(false);
  const [battleOpen, setBattleOpen] = useState(false);
  const [invTab, setInvTab] = useState<'bag' | 'codex'>('bag');
  const [journalOpen, setJournalOpen] = useState(true);
  const [stick, setStick] = useState({ x: 0, y: 0 });
  const stickRef = useRef<HTMLDivElement>(null);
  const dpad = useRef({ x: 0, y: 0, sprint: false });
  const talkCount = useRef<Record<string, number>>({});
  const nearRef = useRef<Poi | null>(null);
  nearRef.current = near;
  const touch = typeof window !== 'undefined' && window.matchMedia?.('(pointer: coarse)').matches;

  // reset local UI when chapter changes
  useEffect(() => {
    setScene(useStore.getState().game.introSeen.includes(game.chapter) ? null : 'intro');
    setPanel(null); setDlg(null); setFinish(false);
  }, [game.chapter]);

  useEffect(() => {
    if (!scene) { playMusic(ch.mood === 'ending' ? 'story' : ch.mood); setAmbience(ch.loc); }
    return () => { setAmbience(null); };
  }, [scene, ch]);

  const ready = chapterReady(game);
  const completed = game.completed.includes(game.chapter);

  // active quest / done sets
  const { quest, done } = useMemo(() => {
    const q = new Set<string>();
    const d = new Set<string>();
    ch.pois.forEach((p) => {
      if (game.flags['col:' + p.id] || game.flags['visit:' + p.id] || game.flags['talk:' + p.id]) d.add(p.id);
    });
    ch.missions.forEach((m) => { if (!missionDone(m, game)) m.objectives.forEach((o) => { if ('poi' in o && !objDone(o, game)) q.add(o.poi); }); });
    return { quest: q, done: d };
  }, [ch, game]);

  // keyboard shortcuts
  useEffect(() => {
    const h = (e: KeyboardEvent) => {
      if (scene || dlg) { if (dlg && (e.code === 'Escape' || e.code === 'Space')) closeDlg(); return; }
      if (e.code === 'KeyM') setPanel((p) => (p === 'manage' ? null : 'manage'));
      if (e.code === 'KeyJ') setPanel((p) => (p === 'journal' ? null : 'journal'));
      if (e.code === 'KeyI') setPanel((p) => (p === 'inv' ? null : 'inv'));
      if (e.code === 'Escape') setPanel((p) => (p ? null : 'pause'));
    };
    window.addEventListener('keydown', h);
    return () => window.removeEventListener('keydown', h);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [scene, dlg]);

  const closeDlg = () => { stopSpeak(); setDlg(null); };

  const interact = (p: Poi) => {
    if (dlg || panel || scene) return;
    act(p);
  };
  const act = (p: Poi) => {
    sfx('click');
    if (p.type === 'npc' && p.lines) {
      const n = talkCount.current[p.id] || 0;
      const l = p.lines[n % p.lines.length];
      talkCount.current[p.id] = n + 1;
      store.flag('talk:' + p.id);
      setDlg({ title: p.name, role: p.role, text: l.text, kind: l.kind, idx: (n % p.lines.length) + 1, total: p.lines.length, poi: p });
      if (settings.voiceOn) speak(l.text, 'npc');
    } else if (p.type === 'item' && p.item) {
      const first = !game.flags['col:' + p.id];
      store.collect(p.id, game.chapter, p.item);
      setDlg({ title: p.item.name, text: p.item.desc, cls: p.item.cls, extra: first ? 'به کوله‌پشتی افزوده شد.' : 'پیشتر در کوله‌پشتی است.' });
    } else if (p.type === 'place' && p.info) {
      store.flag('visit:' + p.id);
      setDlg({ title: p.name, text: p.info.text, cls: p.info.cls });
      if (settings.voiceOn) speak(p.info.text, 'narr');
    }
  };

  const goNext = () => {
    setFinish(false);
    if (game.chapter < 10) store.startChapter(game.chapter + 1);
  };

  if (scene) {
    const sc = scene === 'intro' ? ch.intro : ch.outro;
    return (
      <Cinematic scene={sc} endLabel={scene === 'intro' ? 'آغاز فصل' : 'پایان فصل'} onDone={() => {
        if (scene === 'intro') { store.markIntro(game.chapter); setScene(null); }
        else { store.completeChapter(); setScene(null); setFinish(true); }
      }} />
    );
  }

  const active = ch.missions.filter((m) => !missionDone(m, game));
  const scenario = ({
    4: { id: 'media', title: 'سناریوی ماد' },
    6: { id: 'lydia', title: 'سناریوی لیدی' },
    7: { id: 'babylon', title: 'سناریوی بابل' },
    9: { id: 'araxes', title: 'سناریوی شرق' },
  } as Record<number, { id: string; title: string }>)[ch.num] || { id: `practice-ch-${ch.num}`, title: 'میدان تمرین فرماندهی' };
  return (
    <div className="absolute inset-0 bg-black overflow-hidden select-none">
      <WorldCanvas chapter={ch} settings={settings} paused={!!panel || !!dlg || battleOpen} quest={quest} done={done} onNear={setNear} onInteract={interact} dpad={dpad} cyrus={ch.num >= 4} />

      {/* top bar */}
      <div className="absolute top-0 inset-x-0 p-3 flex items-start justify-between gap-3 pointer-events-none">
        <div className="glass rounded-lg px-4 py-2 pointer-events-auto">
          <div className="text-[.7rem] text-[#e0b866]">فصل {fa(ch.num)} · {LOC_FA[ch.loc]}</div>
          <div className="font-display text-xl text-[#fff1c4] leading-tight">{ch.fa}</div>
          {ch.num >= 4 && <div className="mt-1"><ResBar /></div>}
        </div>
        <div className="flex gap-2 flex-wrap justify-end pointer-events-auto">
          <button className="btn btn-sm glass" onClick={() => setPanel('manage')} title="M">🏛 مدیریت</button>
          {ch.num >= 4 && <button className="btn btn-sm glass" onClick={() => setBattleOpen(true)}>⚔ {scenario.title}</button>}
          <button className="btn btn-sm glass" onClick={() => setPanel('journal')} title="J">📜 مأموریت‌ها</button>
          <button className="btn btn-sm glass" onClick={() => { setInvTab('bag'); setPanel('inv'); }} title="I">🎒 کوله‌پشتی</button>
          <button className="btn btn-sm glass" onClick={() => setPanel('pause')} title="Esc">⏸ مکث</button>
        </div>
      </div>

      {/* mission tracker */}
      <div className={`absolute ${ch.num >= 4 ? "top-[8.6rem]" : "top-[5.6rem]"} right-3 w-72 max-w-[70vw] pointer-events-auto`}>
        <button className="glass rounded-t-lg w-full flex justify-between items-center px-3 py-1.5 text-sm text-[#e0b866]" onClick={() => setJournalOpen(!journalOpen)}>
          <span>🎯 هدف‌ها</span><span>{journalOpen ? '▲' : '▼'}</span>
        </button>
        {journalOpen && (
          <div className="glass rounded-b-lg p-3 space-y-3 max-h-[42vh] overflow-y-auto scroll">
            {active.length === 0 && <p className="text-sm text-emerald-300">همه‌ی مأموریت‌ها تکمیل شد ✓</p>}
            {active.map((m) => (
              <div key={m.id}>
                <div className="text-sm text-[#f5e3b0]">{m.title} {m.optional && <span className="text-[.65rem] text-[#bfae85]">(اختیاری)</span>}</div>
                <ul className="text-xs mt-1 space-y-0.5">
                  {m.objectives.map((o) => <li key={o.id} className={objDone(o, game) ? 'text-emerald-300 line-through' : 'text-[#d9ccaa]'}>{objDone(o, game) ? '☑' : '☐'} {o.text}</li>)}
                </ul>
              </div>
            ))}
          </div>
        )}
      </div>

      {/* chapter complete banner */}
      {ready && !completed && ch.num < 10 && (
        <div className="absolute top-3 left-1/2 -translate-x-1/2 glass rounded-lg px-4 py-2 flex items-center gap-3 pointer-events-auto fade-in">
          <span className="text-sm text-emerald-300">✓ مأموریت‌های اصلی تکمیل شد</span>
          <button className="btn btn-primary btn-sm" onClick={() => { sfx('success'); setScene('outro'); }}>پایان فصل</button>
        </div>
      )}
      {ready && ch.num === 10 && (
        <div className="absolute top-3 left-1/2 -translate-x-1/2 glass rounded-lg px-4 py-2 flex items-center gap-3 pointer-events-auto fade-in">
          <span className="text-sm text-emerald-300">آماده‌ی پایان سفر</span>
          <button className="btn btn-primary btn-sm" onClick={() => { stopSpeak(); store.setScreen('ending'); }}>🎬 سینمای پایانی</button>
        </div>
      )}
      {ready && completed && ch.num < 10 && (
        <button className="absolute top-3 left-1/2 -translate-x-1/2 btn btn-primary btn-sm" onClick={() => setFinish(true)}>فصل بعد ←</button>
      )}

      {/* interact prompt */}
      {near && !dlg && !panel && (
        <div className="absolute bottom-6 left-1/2 -translate-x-1/2 glass rounded-full px-5 py-2 flex items-center gap-3 fade-in pointer-events-auto cursor-pointer" onClick={() => interact(near)}>
          <kbd className="font-latin bg-[#e0b866] text-black rounded px-2 py-0.5 text-sm">{settings.keys.interact.replace('Key', '')}</kbd>
          <span>{near.type === 'npc' ? `گفتگو با ${near.name}` : near.type === 'item' ? `برداشتن: ${near.name}` : `بازدید: ${near.name}`}</span>
        </div>
      )}
      {!near && !dlg && !panel && (
        <p className="absolute bottom-3 right-3 text-[.7rem] text-[#e8d9a8]/70 pointer-events-none hidden md:block">{settings.keys.up.replace('Key', '')}{settings.keys.left.replace('Key', '')}{settings.keys.down.replace('Key', '')}{settings.keys.right.replace('Key', '')} / جهت‌نماها: حرکت · Shift: دویدن · کلیک: رفتن · M J I Esc</p>
      )}

      {touch && (
        <div className="absolute bottom-5 right-4 z-20 flex flex-col items-center gap-2 pointer-events-auto select-none" style={{ touchAction: 'none' }}>
          <button
            className={`glass rounded-full px-4 py-2 text-xs font-bold border ${dpad.current.sprint ? 'border-[#f0c66f] bg-[#d9ad4e]/30' : 'border-white/20'}`}
            onPointerDown={(e) => { e.preventDefault(); dpad.current.sprint = true; }}
            onPointerUp={() => { dpad.current.sprint = false; }}
            onPointerCancel={() => { dpad.current.sprint = false; }}
            onLostPointerCapture={() => { dpad.current.sprint = false; }}
          >» دویدن</button>
          <div
            ref={stickRef}
            className="relative w-[132px] h-[132px] rounded-full border-2 border-[#ead39a]/65 bg-[#171421]/45 shadow-[0_8px_24px_rgba(0,0,0,.4)] backdrop-blur-sm"
            onContextMenu={(e) => e.preventDefault()}
            onPointerDown={(e) => {
              e.preventDefault();
              e.currentTarget.setPointerCapture(e.pointerId);
              const rect = e.currentTarget.getBoundingClientRect();
              const dx = e.clientX - (rect.left + rect.width / 2);
              const dy = e.clientY - (rect.top + rect.height / 2);
              const max = rect.width * 0.34;
              const length = Math.hypot(dx, dy) || 1;
              const scale = Math.min(1, max / length);
              const x = dx * scale, y = dy * scale;
              setStick({ x, y });
              dpad.current.x = Math.abs(dx / max) < 0.12 ? 0 : Math.max(-1, Math.min(1, dx / max));
              dpad.current.y = Math.abs(dy / max) < 0.12 ? 0 : Math.max(-1, Math.min(1, dy / max));
            }}
            onPointerMove={(e) => {
              if (!e.currentTarget.hasPointerCapture(e.pointerId)) return;
              e.preventDefault();
              const rect = e.currentTarget.getBoundingClientRect();
              const dx = e.clientX - (rect.left + rect.width / 2);
              const dy = e.clientY - (rect.top + rect.height / 2);
              const max = rect.width * 0.34;
              const length = Math.hypot(dx, dy) || 1;
              const scale = Math.min(1, max / length);
              const x = dx * scale, y = dy * scale;
              setStick({ x, y });
              const nx = dx / max, ny = dy / max;
              dpad.current.x = Math.abs(nx) < 0.12 ? 0 : Math.max(-1, Math.min(1, nx));
              dpad.current.y = Math.abs(ny) < 0.12 ? 0 : Math.max(-1, Math.min(1, ny));
            }}
            onPointerUp={(e) => {
              if (e.currentTarget.hasPointerCapture(e.pointerId)) e.currentTarget.releasePointerCapture(e.pointerId);
              setStick({ x: 0, y: 0 }); dpad.current.x = 0; dpad.current.y = 0;
            }}
            onPointerCancel={() => {
              setStick({ x: 0, y: 0 }); dpad.current.x = 0; dpad.current.y = 0;
            }}
            onLostPointerCapture={() => {
              setStick({ x: 0, y: 0 }); dpad.current.x = 0; dpad.current.y = 0;
            }}
            aria-label="دسته آنالوگ حرکت"
          >
            <div className="absolute inset-[15px] rounded-full border border-white/10" />
            <div className="absolute left-1/2 top-1/2 w-[54px] h-[54px] -ml-[27px] -mt-[27px] rounded-full border-2 border-[#f2d18a] bg-gradient-to-br from-[#4d4030] to-[#171421] shadow-lg transition-transform duration-75"
              style={{ transform: `translate(${stick.x}px, ${stick.y}px)` }} />
          </div>
        </div>
      )}

      {/* dialog */}
      {dlg && (
        <div className="absolute inset-x-0 bottom-0 p-3 md:p-6 z-30 flex justify-center fade-in">
          <div className="glass rounded-xl p-5 w-full max-w-3xl space-y-2">
            <div className="flex items-center justify-between gap-2 flex-wrap">
              <div><span className="font-display text-2xl text-[#fff1c4]">{dlg.title}</span> {dlg.role && <span className="text-xs text-[#bfae85]">· {dlg.role}</span>}</div>
              <div className="flex gap-2">{dlg.kind && <KindTag k={dlg.kind} />}{dlg.cls && <ClsTag c={dlg.cls} />}</div>
            </div>
            <p className="text-lg leading-9 text-[#fff7e0]">{dlg.text}</p>
            {dlg.kind === 'recon' && <p className="text-[.72rem] text-fuchsia-200/80">این شخصیت عمومی است و گفتگو صرفاً برای فضاسازی روزمره آمده؛ هیچ ادعای تاریخی ندارد.</p>}
            {dlg.cls && <p className={`text-[.72rem] inline-block border rounded px-2 ${CLS_STYLE[dlg.cls]}`}>{dlg.extra || ''}</p>}
            <div className="flex justify-between items-center pt-1">
              <span className="text-xs text-[#9d8d68]">{dlg.total ? `گفتار ${fa(dlg.idx!)} از ${fa(dlg.total)}` : ''}</span>
              <div className="flex gap-2">
                {dlg.poi && <button className="btn btn-sm" onClick={() => act(dlg.poi!)}>↻ گفتار دیگر</button>}
                <button className="btn btn-primary btn-sm" onClick={closeDlg}>بستن</button>
              </div>
            </div>
          </div>
        </div>
      )}

      {battleOpen && <BattleEncounter scenarioId={scenario.id} scenarioTitle={scenario.title} onClose={() => setBattleOpen(false)} />}

      {/* panels */}
      {panel === 'manage' && <ManagePanel onClose={() => setPanel(null)} />}
      {panel === 'journal' && (
        <Modal onClose={() => setPanel(null)} wide>
          <div className="flex items-center justify-between px-5 py-3 border-b border-[rgba(224,184,102,.3)]"><h2 className="font-display text-3xl gold-text">مأموریت‌ها و بازبینی تاریخی</h2><button className="btn btn-sm" onClick={() => setPanel(null)}>✕</button></div>
          <div className="p-5 overflow-y-auto scroll grid md:grid-cols-2 gap-5">
            <div className="space-y-3">
              {ch.missions.map((m) => {
                const d = missionDone(m, game);
                return (
                  <div key={m.id} className={`glass rounded-lg p-3 ${d ? 'border-emerald-500/50' : ''}`}>
                    <div className="flex justify-between"><b className="text-[#f5e3b0]">{m.title}</b><span className="text-xs">{m.optional ? 'اختیاری' : 'اصلی'} {d ? '✓' : ''}</span></div>
                    <p className="text-xs text-[#bfae85] my-1">{m.desc}</p>
                    <ul className="text-xs space-y-0.5">{m.objectives.map((o) => <li key={o.id} className={objDone(o, game) ? 'text-emerald-300' : ''}>{objDone(o, game) ? '☑' : '☐'} {o.text}</li>)}</ul>
                  </div>
                );
              })}
            </div>
            <div className="space-y-3">
              <h3 className="font-display text-2xl gold-text">بازبینی تاریخی این فصل</h3>
              <p className="text-sm leading-7">{ch.summary}</p>
              <ul className="space-y-2 text-sm">{ch.facts.map((f, i) => <li key={i} className="flex gap-2 items-start"><ClsTag c={f.cls} /><span className="leading-7">{f.text}</span></li>)}</ul>
              <button className="btn btn-sm" onClick={() => { setPanel(null); setScene('intro'); }}>▶ بازپخش سینماتیک آغاز فصل</button>
            </div>
          </div>
        </Modal>
      )}
      {panel === 'inv' && (
        <Modal onClose={() => setPanel(null)} wide>
          <div className="flex items-center justify-between px-5 py-3 border-b border-[rgba(224,184,102,.3)]">
            <div className="flex gap-2"><button className={`btn btn-sm ${invTab === 'bag' ? 'btn-primary' : ''}`} onClick={() => setInvTab('bag')}>🎒 کوله‌پشتی ({fa(game.inventory.length)})</button><button className={`btn btn-sm ${invTab === 'codex' ? 'btn-primary' : ''}`} onClick={() => setInvTab('codex')}>📚 دانشنامه‌ی تاریخی</button></div>
            <button className="btn btn-sm" onClick={() => setPanel(null)}>✕</button>
          </div>
          <div className="p-5 overflow-y-auto scroll">
            {invTab === 'bag' ? (
              game.inventory.length === 0 ? <p className="text-[#bfae85]">هنوز چیزی پیدا نکرده‌اید. نشانه‌های درخشان را در نقشه بیابید.</p> : (
                <div className="grid md:grid-cols-2 gap-3">
                  {game.inventory.map((it) => (
                    <div key={it.id} className="glass rounded-lg p-3 space-y-1"><div className="flex justify-between gap-2"><b className="text-[#f5e3b0]">{it.name}</b><ClsTag c={it.cls} /></div><p className="text-sm leading-7 text-[#d9ccaa]">{it.desc}</p><p className="text-xs text-[#9d8d68]">فصل {fa(it.ch)}</p></div>
                  ))}
                </div>
              )
            ) : <EventList />}
          </div>
        </Modal>
      )}
      {panel === 'pause' && (
        <Modal onClose={() => setPanel(null)}>
          <div className="p-6 space-y-4">
            <h2 className="font-display text-3xl gold-text text-center">مکث</h2>
            <div className="grid gap-2">
              <button className="btn btn-primary" onClick={() => setPanel(null)}>ادامه</button>
              <button className="btn" onClick={() => { store.save('auto'); store.toast('ذخیره‌ی خودکار انجام شد', 'ok'); }}>ذخیره‌ی سریع</button>
              <button className="btn" onClick={() => store.setScreen('settings')}>تنظیمات</button>
              <button className="btn" onClick={() => store.setScreen('sources')}>تاریخ و منابع</button>
              <button className="btn" onClick={() => { store.save('auto'); store.setScreen('menu'); }}>بازگشت به منوی اصلی</button>
            </div>
            <div className="divider" />
            <SaveSlots canSave onLoaded={() => setPanel(null)} />
          </div>
        </Modal>
      )}
      {finish && (
        <Modal>
          <div className="p-6 text-center space-y-4">
            <h2 className="font-display text-3xl gold-text">فصل {fa(ch.num)} به پایان رسید</h2>
            <p className="text-sm text-[#d9ccaa] leading-7">«{ch.fa}» تکمیل شد و پیشرفت شما ذخیره شد.</p>
            <div className="grid gap-2"><button className="btn btn-primary" onClick={goNext}>فصل {fa(ch.num + 1)}: {CHAPTERS[ch.num]?.fa}</button><button className="btn" onClick={() => setFinish(false)}>ادامه‌ی گشت‌وگذار در این فصل</button><button className="btn" onClick={() => store.setScreen('menu')}>منوی اصلی</button></div>
          </div>
        </Modal>
      )}
    </div>
  );
}

function DBtn({ l, on }: { l: string; on: (down: boolean) => void }) {
  return (
    <button className="glass rounded-lg h-11 text-lg" onPointerDown={() => on(true)} onPointerUp={() => on(false)} onPointerLeave={() => on(false)} onPointerCancel={() => on(false)}>{l}</button>
  );
}
