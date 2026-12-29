import { useMemo, useState } from 'react';
import { Modal, fa } from './ui';
import { sfx } from '../audio';
import { useStore } from '../store';

type Lane = 'left' | 'center' | 'right';
type Plan = 'advance' | 'hold' | 'support';
const lanes: Lane[] = ['left', 'center', 'right'];
const plans: Plan[] = ['advance', 'hold', 'support'];
const laneFa: Record<Lane, string> = { left: 'چپ', center: 'میانه', right: 'راست' };
const planFa: Record<Plan, string> = { advance: 'پیشروی', hold: 'حفظ موضع', support: 'پشتیبانی' };

function opponent(round: number, previous: Plan | null): { lane: Lane; plan: Plan } {
  const pattern: { lane: Lane; plan: Plan }[] = [
    { lane: 'center', plan: 'advance' },
    { lane: 'left', plan: 'hold' },
    { lane: 'right', plan: 'support' },
    { lane: 'center', plan: 'hold' },
    { lane: 'left', plan: 'advance' },
  ];
  const base = pattern[round];
  if (previous === 'advance' && round % 2 === 1) return { lane: base.lane, plan: 'hold' };
  if (previous === 'hold' && round % 2 === 0) return { lane: base.lane, plan: 'support' };
  return base;
}

function resolve(plan: Plan, lane: Lane, foe: { plan: Plan; lane: Lane }) {
  let points = 1;
  if (lane === foe.lane) points += 0.25;
  if (plan === 'advance' && foe.plan === 'support') points += 0.55;
  if (plan === 'hold' && foe.plan === 'advance') points += 0.65;
  if (plan === 'support' && foe.plan === 'hold') points += 0.55;
  if (plan === foe.plan) points -= 0.35;
  return Math.max(0.25, Math.min(2, points));
}

export default function BattleEncounter({ onClose, scenarioId, scenarioTitle }: {
  onClose: () => void;
  scenarioId: string;
  scenarioTitle: string;
}) {
  const store = useStore();
  const already = !!store.game.flags['strat:' + scenarioId];
  const [round, setRound] = useState(0);
  const [score, setScore] = useState(0);
  const [morale, setMorale] = useState(3);
  const [choice, setChoice] = useState<{ plan: Plan; lane: Lane } | null>(null);
  const [report, setReport] = useState('');
  const [history, setHistory] = useState<string[]>([]);
  const [finished, setFinished] = useState(false);
  const [previous, setPrevious] = useState<Plan | null>(null);
  const foe = useMemo(() => opponent(round, previous), [round, previous]);
  const stars = score >= 7.4 && morale >= 3 ? 3 : score >= 5.7 ? 2 : 1;

  const submit = () => {
    if (!choice || finished) return;
    const points = resolve(choice.plan, choice.lane, foe);
    const nextScore = score + points;
    const nextMorale = Math.max(0, Math.min(5, morale + (points >= 1.4 ? 1 : points < 0.8 ? -1 : 0)));
    setScore(nextScore);
    setMorale(nextMorale);
    setPrevious(choice.plan);
    setHistory(items => [...items, `مرحله ${fa(round + 1)}: تصمیم شما «${planFa[choice.plan]}» در بخش ${laneFa[choice.lane]}؛ ${points >= 1.4 ? 'هماهنگی موفق' : points >= 0.9 ? 'نتیجه‌ی متعادل' : 'نیاز به بازنگری'}.`]);
    setReport(`پس از پایان این دور، امتیاز ${fa(points.toFixed(1))} ثبت شد. انسجام گروه ${fa(nextMorale)} از ۵ است.`);
    setChoice(null);
    if (round === 4) setFinished(true);
    else setRound(value => value + 1);
    sfx(points >= 1.4 ? 'success' : 'click');
  };

  const closeWithReward = () => {
    if (!already) store.strategyDone(scenarioId, stars, stars * 12);
    onClose();
  };

  return <Modal onClose={onClose} wide z={70}>
    <div className="p-5 space-y-4 max-h-[85vh] overflow-y-auto scroll">
      <div className="flex items-center justify-between gap-3 flex-wrap">
        <div><p className="text-xs text-[#e0b866]">سناریوی راهبردی · شبیه‌سازی انتزاعی</p><h2 className="font-display text-3xl gold-text">{scenarioTitle}</h2></div>
        <span className="text-sm text-[#d9ccaa]">دور {fa(Math.min(round + 1, 5))} از ۵</span>
      </div>
      <p className="text-sm leading-7 text-[#d9ccaa]">هدف این تمرین حفظ هماهنگی و مدیریت سه بخش میدان است. حریف به تصمیم‌های قبلی شما واکنش نشان می‌دهد؛ نتیجه‌ها نمادین‌اند و بازسازی یک نبرد تاریخی یا آموزش نظامی واقعی نیستند.</p>
      <div className="glass rounded-xl p-4 space-y-3">
        <div className="flex justify-between text-xs"><span>انسجام گروه</span><span>{fa(morale)} / ۵</span></div>
        <div className="h-2 rounded-full bg-black/50 overflow-hidden"><div className="h-full bg-emerald-400 transition-all" style={{ width: `${morale * 20}%` }} /></div>
        <div className="grid grid-cols-3 gap-2">
          {lanes.map((lane, index) => <div key={lane} className={`rounded-lg border p-3 text-center transition-all ${choice?.lane === lane ? 'border-[#e0b866] bg-[#e0b866]/15' : 'border-white/10 bg-black/20'}`}>
            <div className="text-2xl text-[#e0b866]">{index === 1 ? '⚑' : '◇'}</div><b>{laneFa[lane]}</b>
            <div className="text-[10px] text-[#bfae85] mt-1">بخش {fa(index + 1)}</div>
            <button className="btn btn-sm w-full mt-2" onClick={() => setChoice(current => ({ plan: current?.plan || 'hold', lane }))}>انتخاب</button>
          </div>)}
        </div>
        {!finished && <div className="grid sm:grid-cols-3 gap-2">{plans.map(plan => <button key={plan} className={`btn ${choice?.plan === plan ? 'btn-primary' : ''}`} onClick={() => setChoice(current => ({ lane: current?.lane || 'center', plan }))}>{planFa[plan]}</button>)}</div>}
        {!finished && <p className="text-xs text-[#bfae85]">تصمیم حریف تا ثبت فرمان پنهان می‌ماند.</p>}
      </div>
      {!finished ? <button disabled={!choice} className="btn btn-primary w-full" onClick={submit}>ثبت فرمان و پیشروی مرحله</button> : <>
        <div className="glass rounded-lg p-4 text-center">
          <div className="text-4xl text-[#e0b866]">{'★'.repeat(stars)}<span className="opacity-25">{'★'.repeat(3 - stars)}</span></div>
          <p className="mt-2">امتیاز نهایی: {fa(score.toFixed(1))} · انسجام: {fa(morale)} از ۵</p>
          <p className="text-sm text-[#d9ccaa] mt-1">{already ? 'پاداش این سناریو قبلاً ثبت شده است' : `پاداش تکمیل: ${fa(stars * 12)} نقره`}</p>
        </div>
        {history.map((item, index) => <p key={index} className="text-sm leading-7 border-b border-white/10 pb-2">{item}</p>)}
        <button className="btn btn-primary w-full" onClick={closeWithReward}>ثبت نتیجه و بازگشت</button>
      </>}
      {report && <p className="text-sm leading-7 text-emerald-200 bg-emerald-950/30 rounded p-3">{report}</p>}
    </div>
  </Modal>;
}
