import { useState } from 'react';
import { Modal, fa } from './ui';
import { useStore, stability, armyTotal, armyCap, popCap, activeProvinces } from '../store';
import { BUILDINGS, RES_FA, RES_ICON, RES_LIST, UNITS, PARTNERS, BASE_PRICE, KINGDOMS, DIPLO_ACTIONS, SCENARIOS, PROVINCES } from '../data/world';
import type { Res, Scenario } from '../data/world';
import { sfx } from '../audio';
import { CHAPTERS } from '../data/chapters';

export function ResBar() {
  const g = useStore((s) => s.game);
  return (
    <div className="flex flex-wrap items-center gap-x-4 gap-y-1 text-sm">
      {RES_LIST.map((r) => <span key={r} title={RES_FA[r]}>{RES_ICON[r]} {fa(g.res[r])}</span>)}
      <span title="جمعیت">👥 {fa(g.pop)}/{fa(popCap(g))}</span>
      <span title="ثبات">⚖️ {fa(stability(g))}</span>
      <span title="فصل">🗓 {fa(g.seasons)}</span>
    </div>
  );
}

function costStr(c: Partial<Record<Res, number>>) {
  return Object.entries(c).map(([k, v]) => `${RES_ICON[k as Res]}${fa(v as number)}`).join(' ');
}

export function StrategyModal({ sc, onClose }: { sc: Scenario; onClose: () => void }) {
  const g = useStore((s) => s.game);
  const done = useStore((s) => s.strategyDone);
  const [round, setRound] = useState(0);
  const [scores, setScores] = useState<number[]>([]);
  const [msg, setMsg] = useState<string | null>(null);
  const finished = round >= sc.rounds.length;
  const already = !!g.flags['strat:' + sc.id];
  const unitScore = (k: 'spear' | 'archer' | 'cav' | 'logi' | 'dip') => {
    if (k === 'logi') return Math.min(1, g.res.food / (sc.minArmy * 6));
    if (k === 'dip') return Math.min(1, stability(g) / 70);
    return Math.min(1, g.army[k] / (sc.minArmy * 0.35));
  };
  const avg = scores.length ? scores.reduce((a, b) => a + b, 0) / scores.length : 0;
  const stars = avg > 0.75 ? 3 : avg > 0.45 ? 2 : 1;
  return (
    <Modal onClose={onClose} z={70}>
      <div className="p-5 space-y-3 overflow-y-auto scroll">
        <h2 className="font-display text-3xl gold-text">{sc.title}</h2>
        <p className="text-sm leading-7 text-[#d9ccaa]">{sc.intro}</p>
        <p className="text-xs leading-6 text-orange-200 border border-orange-500/40 rounded p-2 bg-orange-900/20">{sc.note}</p>
        <div className="divider" />
        {!finished ? (
          <div className="space-y-3">
            <h3 className="text-lg text-[#f5e3b0]">{sc.rounds[round].prompt}</h3>
            {msg ? (
              <div className="space-y-3">
                <p className="text-sm bg-black/30 rounded p-3 leading-7">{msg}</p>
                <button className="btn btn-primary" onClick={() => { setMsg(null); setRound(round + 1); sfx('click'); }}>ادامه</button>
              </div>
            ) : (
              sc.rounds[round].options.map((o) => (
                <button key={o.label} className="btn w-full text-right" onClick={() => {
                  const s = unitScore(o.kind);
                  setScores([...scores, s]);
                  setMsg(`${o.result} (کارایی: ${s > 0.75 ? 'قوی' : s > 0.45 ? 'متوسط' : 'ضعیف'})`);
                  sfx('click');
                }}>{o.label}</button>
              ))
            )}
            <p className="text-xs text-[#9d8d68]">مرحله {fa(round + 1)} از {fa(sc.rounds.length)} — بدون صحنه‌ی خشونت؛ فقط تصمیم‌های برنامه‌ریزی.</p>
          </div>
        ) : (
          <div className="space-y-3 text-center">
            <p className="text-5xl text-[#f0c75e]">{'★'.repeat(stars)}<span className="opacity-30">{'★'.repeat(3 - stars)}</span></p>
            <p className="text-sm">کارایی راهبردی: {fa(stars)} از ۳ {already ? '(پاداش پیشتر دریافت شده)' : `· پاداش: ${fa(Math.round((sc.reward * stars) / 3))} نقره`}</p>
            <button className="btn btn-primary" onClick={() => { done(sc.id, stars, already ? 0 : Math.round((sc.reward * stars) / 3)); onClose(); }}>ثبت نتیجه</button>
          </div>
        )}
      </div>
    </Modal>
  );
}

export default function ManagePanel({ onClose }: { onClose: () => void }) {
  const s = useStore();
  const g = s.game;
  const ch = CHAPTERS[g.chapter - 1];
  const [tab, setTab] = useState<'settle' | 'trade' | 'diplo' | 'army' | 'prov'>('settle');
  const [partner, setPartner] = useState('local');
  const [dipMsg, setDipMsg] = useState<{ k: string; text: string } | null>(null);
  const [strat, setStrat] = useState<Scenario | null>(null);
  const locked = g.chapter < 4;
  const tabs: [typeof tab, string][] = [['settle', 'سکونتگاه'], ['trade', 'تجارت'], ['diplo', 'دیپلماسی'], ['army', 'لشکر و راهبرد'], ['prov', 'استان‌ها']];
  const partners = PARTNERS.filter((p) => p.minCh <= g.chapter);
  const curPartner = partners.find((p) => p.id === partner) || partners[0];
  const hasMarket = (g.buildings.market || 0) > 0;
  const scenarioIds = ch.missions.flatMap((m) => m.objectives).filter((o) => o.t === 'strategy').map((o) => (o as { s: string }).s);
  const scs = SCENARIOS.filter((x) => scenarioIds.includes(x.id));

  return (
    <Modal onClose={onClose} wide>
      <div className="flex items-center justify-between gap-3 px-5 py-3 border-b border-[rgba(224,184,102,.3)]">
        <h2 className="font-display text-3xl gold-text">مدیریت قلمرو</h2>
        <button className="btn btn-sm" onClick={onClose}>✕ بستن</button>
      </div>
      {locked ? (
        <div className="p-8 text-center space-y-3">
          <p className="text-lg">مدیریت قلمرو از فصل ۴ («پادشاه انشان») باز می‌شود.</p>
          <p className="text-sm text-[#bfae85]">در سه فصل نخست، بازی بر پایه‌ی گشت‌وگذار و بررسی منابع است؛ چون از رخدادهای مدیریتی آن دوره سندی در دست نیست.</p>
        </div>
      ) : (
        <>
          <div className="px-5 py-2 border-b border-[rgba(224,184,102,.15)] flex items-center justify-between flex-wrap gap-2">
            <ResBar />
            <button className="btn btn-primary btn-sm" onClick={() => s.endSeason()}>⏭ پایان فصل</button>
          </div>
          <div className="flex gap-2 px-5 pt-3 flex-wrap">{tabs.map(([k, l]) => <button key={k} className={`btn btn-sm ${tab === k ? 'btn-primary' : ''}`} onClick={() => { sfx('click'); setTab(k); }}>{l}</button>)}</div>
          <div className="p-5 overflow-y-auto scroll flex-1 min-h-[50vh]">
            {tab === 'settle' && (
              <div className="space-y-4">
                <div className="grid sm:grid-cols-3 gap-3 text-sm">
                  <div className="glass rounded p-3">جمعیت: <b>{fa(g.pop)}</b> / {fa(popCap(g))}</div>
                  <div className="glass rounded p-3">ثبات: <b>{fa(stability(g))}</b> / ۱۰۰</div>
                  <div className="glass rounded p-3 flex items-center gap-2">مالیات:
                    <select value={g.tax} onChange={(e) => s.setTax(+e.target.value as 0 | 1 | 2)}><option value={0}>سبک (ثبات +)</option><option value={1}>عادی</option><option value={2}>سنگین (ثبات −)</option></select>
                  </div>
                </div>
                <div className="grid md:grid-cols-2 gap-3">
                  {BUILDINGS.filter((b) => b.minCh <= g.chapter).map((b) => (
                    <div key={b.id} className="glass rounded-lg p-3 flex items-center justify-between gap-3">
                      <div>
                        <div className="text-[#f5e3b0]">{b.name} <span className="text-xs text-[#e0b866]">×{fa(g.buildings[b.id] || 0)}</span></div>
                        <div className="text-xs text-[#bfae85]">{b.desc}</div>
                        <div className="text-xs mt-1">{costStr(b.cost)}</div>
                      </div>
                      <button className="btn btn-sm" onClick={() => s.build(b.id)}>ساخت</button>
                    </div>
                  ))}
                </div>
                {g.log.length > 0 && <div className="text-xs text-[#bfae85] space-y-1"><b className="text-[#e0b866]">گزارش فصل‌ها:</b>{g.log.map((l, i) => <div key={i}>• {l}</div>)}</div>}
                <p className="text-[.72rem] text-[#9d8d68]">یادآوری: این سامانه یک مدل انتزاعی گیم‌پلی است؛ ساختار مالی و اداری واقعی دوره‌ی کوروش مستند نیست.</p>
              </div>
            )}
            {tab === 'trade' && (
              <div className="space-y-4">
                <div className="flex items-center gap-3 text-sm">شریک تجاری:
                  <select value={curPartner.id} onChange={(e) => setPartner(e.target.value)}>{partners.map((p) => <option key={p.id} value={p.id}>{p.name}</option>)}</select>
                  <span className="text-xs text-[#bfae85]">{hasMarket ? 'بازار دارید: نرخ بهتر' : 'بدون بازار نرخ‌ها بدتر است'}</span>
                </div>
                <div className="grid md:grid-cols-3 gap-3">
                  {(['food', 'wood', 'stone'] as const).map((r) => {
                    const unit = BASE_PRICE[r] * curPartner.mod[r];
                    const buy = Math.ceil(unit * (hasMarket ? 1.3 : 1.7) * 10), sell = Math.floor(unit * (hasMarket ? 0.8 : 0.55) * 10);
                    return (
                      <div key={r} className="glass rounded-lg p-3 space-y-2 text-center">
                        <div className="text-lg">{RES_ICON[r]} {RES_FA[r]} <span className="text-xs text-[#bfae85]">({fa(g.res[r])})</span></div>
                        <button className="btn btn-sm w-full" onClick={() => s.trade(curPartner.id, r, 'buy', 10)}>خرید ۱۰ — {fa(buy)} 🪙</button>
                        <button className="btn btn-sm w-full" onClick={() => s.trade(curPartner.id, r, 'sell', 10)}>فروش ۱۰ — {fa(sell)} 🪙</button>
                      </div>
                    );
                  })}
                </div>
                <p className="text-xs text-[#bfae85]">تعداد معامله‌ها: {fa(g.trades)}</p>
              </div>
            )}
            {tab === 'diplo' && (
              <div className="space-y-3">
                {KINGDOMS.filter((k) => k.minCh <= g.chapter).length === 0 && <p>هنوز نمایندگی دیپلماتیکی باز نشده است (از فصل ۵).</p>}
                {KINGDOMS.filter((k) => k.minCh <= g.chapter).map((k) => {
                  const rel = g.relations[k.id] ?? 10;
                  return (
                    <div key={k.id} className="glass rounded-lg p-4 space-y-2">
                      <div className="flex items-center justify-between flex-wrap gap-2">
                        <div><span className="font-display text-xl text-[#f5e3b0]">{k.name}</span> <span className="text-xs text-[#bfae85]">{k.desc}</span></div>
                        <div className="text-xs w-40"><div className="h-2 rounded bg-black/40 overflow-hidden"><div className="h-full bg-gradient-to-l from-[#e0b866] to-[#a8742a]" style={{ width: `${rel}%` }} /></div>روابط: {fa(rel)}{g.flags[`diplo:${k.id}:pact`] ? ' · پیمان ✓' : ''}</div>
                      </div>
                      <div className="flex gap-2 flex-wrap">
                        {DIPLO_ACTIONS.map((a) => (
                          <button key={a.id} className="btn btn-sm" title={a.desc} onClick={() => { const t = s.diplo(k.id, a.id); if (t) setDipMsg({ k: k.id, text: t }); }}>{a.name} ({fa(a.cost)}🪙)</button>
                        ))}
                      </div>
                      {dipMsg?.k === k.id && <p className="text-sm bg-black/30 rounded p-3 leading-7">{dipMsg.text}</p>}
                    </div>
                  );
                })}
              </div>
            )}
            {tab === 'army' && (
              <div className="space-y-4">
                <div className="text-sm">لشکر: <b>{fa(armyTotal(g))}</b> / {fa(armyCap(g))} {armyCap(g) <= 10 && <span className="text-[#e0b866]">— برای ظرفیت بیشتر پادگان بسازید</span>}</div>
                <div className="grid md:grid-cols-3 gap-3">
                  {UNITS.map((u) => (
                    <div key={u.id} className="glass rounded-lg p-3 text-center space-y-2">
                      <div className="text-3xl">{u.icon}</div>
                      <div className="text-[#f5e3b0]">{u.name} <b>×{fa(g.army[u.id])}</b></div>
                      <div className="text-xs">{costStr(u.cost)}</div>
                      <div className="flex gap-2 justify-center"><button className="btn btn-sm" onClick={() => s.recruit(u.id, 1)}>+۱</button><button className="btn btn-sm" onClick={() => s.recruit(u.id, 5)}>+۵</button></div>
                    </div>
                  ))}
                </div>
                <div className="divider" />
                <h3 className="font-display text-2xl gold-text">سناریوهای راهبردی این فصل</h3>
                {scs.length === 0 && <p className="text-sm text-[#bfae85]">در این فصل سناریوی راهبردی نیست.</p>}
                {scs.map((x) => (
                  <div key={x.id} className="glass rounded-lg p-3 flex items-center justify-between gap-3">
                    <div><div className="text-[#f5e3b0]">{x.title} {g.flags['strat:' + x.id] && <span className="text-emerald-300 text-xs">✓ تکمیل</span>}</div><div className="text-xs text-[#bfae85]">حداقل لشکر: {fa(x.minArmy)}</div></div>
                    <button className="btn btn-primary btn-sm" disabled={armyTotal(g) < x.minArmy} onClick={() => setStrat(x)}>{armyTotal(g) < x.minArmy ? `لشکر کافی نیست` : 'آغاز'}</button>
                  </div>
                ))}
              </div>
            )}
            {tab === 'prov' && (
              <div className="space-y-3">
                {activeProvinces(g).map((p) => {
                  const loy = g.loyalty[p.id] ?? 50;
                  return (
                    <div key={p.id} className="glass rounded-lg p-4 space-y-2">
                      <div className="flex justify-between flex-wrap gap-2"><span className="font-display text-xl text-[#f5e3b0]">{p.name}</span>
                        <span className="text-xs">درآمد پایه: {costStr(p.income)} · وفاداری: {fa(loy)}</span></div>
                      <p className="text-xs text-[#bfae85]">{p.note}</p>
                      <div className="h-2 rounded bg-black/40 overflow-hidden"><div className="h-full bg-gradient-to-l from-[#7fd08a] to-[#3f8a4a]" style={{ width: `${loy}%` }} /></div>
                      <div className="flex gap-2 flex-wrap">
                        <button className="btn btn-sm" onClick={() => s.provinceAction(p.id, 'agent')}>گسیل کارگزار (۱۵🪙)</button>
                        <button className="btn btn-sm" onClick={() => s.provinceAction(p.id, 'rites')}>احترام به آیین‌های محلی (۱۰🪙 ۱۰🌾)</button>
                      </div>
                    </div>
                  );
                })}
                <p className="text-[.72rem] text-[#9d8d68]">وفاداری هر فصل کمی کاهش می‌یابد؛ درآمد استان با وفاداری آن متناسب است. {PROVINCES.length} ناحیه به‌تدریج باز می‌شوند.</p>
              </div>
            )}
          </div>
        </>
      )}
      {strat && <StrategyModal sc={strat} onClose={() => setStrat(null)} />}
    </Modal>
  );
}
