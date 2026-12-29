import { useMemo, useState } from 'react';
import { Modal, fa } from './ui';
import { sfx } from '../audio';
import { useStore } from '../store';

type Lane = 'left' | 'center' | 'right';
type Plan = 'advance' | 'hold' | 'outflank';
const laneFa: Record<Lane,string> = { left:'چپ', center:'میانه', right:'راست' };
const planFa: Record<Plan,string> = { advance:'پیشروی هماهنگ', hold:'آرایش دفاعی', outflank:'مانور کناری' };
const lanes: Lane[] = ['left','center','right'];
const plans: Plan[] = ['advance','hold','outflank'];

function resolve(plan: Plan, lane: Lane, enemyPlan: Plan, enemyLane: Lane) {
  let score = 1;
  if (lane === enemyLane) score -= 0.35;
  if (plan === 'hold' && enemyPlan === 'advance') score += 0.55;
  if (plan === 'outflank' && enemyPlan === 'hold') score += 0.6;
  if (plan === 'advance' && enemyPlan === 'outflank') score += 0.35;
  if (plan === enemyPlan) score -= 0.1;
  return Math.max(0, Math.min(2, score));
}

export default function BattleEncounter({ onClose }: { onClose: () => void }) {
  const store = useStore();
  const already = !!store.game.flags['strat:field-encounter'];
  const [round, setRound] = useState(0);
  const [score, setScore] = useState(0);
  const [choice, setChoice] = useState<{plan:Plan;lane:Lane}|null>(null);
  const [report, setReport] = useState('');
  const [history, setHistory] = useState<string[]>([]);
  const [finished, setFinished] = useState(false);
  const enemy = useMemo(() => ([
    { plan:'advance' as Plan, lane:'center' as Lane },
    { plan:'hold' as Plan, lane:'left' as Lane },
    { plan:'outflank' as Plan, lane:'right' as Lane },
  ]), []);
  const submit = () => {
    if (!choice || finished) return;
    const foe = enemy[round];
    const points = resolve(choice.plan, choice.lane, foe.plan, foe.lane);
    const next = score + points;
    setScore(next);
    setHistory(h => [...h, `مرحله ${fa(round+1)}: آرایش شما «${planFa[choice.plan]}» در جناح ${laneFa[choice.lane]}؛ نتیجه ${points >= 1.4 ? 'برتری روشن' : points >= 0.9 ? 'تعادل نسبی' : 'نیازمند بازنگری'}.`]);
    setReport(`فرماندهی حریف آرایش «${planFa[foe.plan]}» را در جناح ${laneFa[foe.lane]} برگزید. نتیجه‌ی این مرحله: ${points >= 1.4 ? 'برتری روشن' : points >= 0.9 ? 'تعادل نسبی' : 'نیازمند بازنگری'}.`);
    setChoice(null);
    if (round === 2) setFinished(true);
    else setRound(r => r + 1);
    sfx(points >= 1.2 ? 'success' : 'click');
  };
  const stars = score >= 4.2 ? 3 : score >= 3.1 ? 2 : 1;
  const closeWithReward = () => {
    if (!already) store.strategyDone('field-encounter', stars, stars * 8);
    onClose();
  };
  return <Modal onClose={onClose} wide z={70}>
    <div className="p-5 space-y-4 max-h-[85vh] overflow-y-auto scroll">
      <div className="flex items-center justify-between gap-3"><div><p className="text-xs text-[#e0b866]">میدان تمرین فرماندهی · نبرد انتزاعی</p><h2 className="font-display text-3xl gold-text">آزمون آرایش و تصمیم</h2></div><span className="text-sm text-[#d9ccaa]">مرحله {fa(Math.min(round+1,3))} از ۳</span></div>
      <p className="text-sm leading-7 text-[#d9ccaa]">این میدان یک شبیه‌سازی آموزشی و غیرتاریخی است؛ هیچ نبرد یا جزئیات تاریخی خاصی را بازسازی نمی‌کند. با توجه به آرایش حریف، تصمیم مناسب را انتخاب کنید.</p>
      {!finished ? <>
        <div className="grid grid-cols-3 gap-2">
          {lanes.map(l => <div key={l} className={`rounded-lg border p-3 text-center ${choice?.lane===l?'border-[#e0b866] bg-[#e0b866]/15':'border-white/10 bg-black/20'}`}><div className="text-[#e0b866] text-lg">◇</div><b>{laneFa[l]}</b><button className="btn btn-sm w-full mt-2" onClick={()=>setChoice(c=>({...c,lane:l,plan:c?.plan||'hold'}))}>انتخاب جناح</button></div>)}
        </div>
        <div className="grid sm:grid-cols-3 gap-2">{plans.map(p=><button key={p} className={`btn ${choice?.plan===p?'btn-primary':''}`} onClick={()=>setChoice(c=>({...c,plan:p,lane:c?.lane||'center'}))}>{planFa[p]}</button>)}</div>
        <p className="text-xs text-[#bfae85]">فرماندهی حریف در این دور هنوز برای شما آشکار نیست. هر انتخاب یک تصمیم تاکتیکی انتزاعی است.</p>
        <button disabled={!choice?.lane || !choice?.plan} className="btn btn-primary w-full" onClick={submit}>ثبت فرمان</button>
      </> : <>
        <div className="glass rounded-lg p-4 text-center"><div className="text-4xl text-[#e0b866]">{'★'.repeat(stars)}<span className="opacity-25">{'★'.repeat(3-stars)}</span></div><p className="mt-2">امتیاز فرماندهی: {fa(score.toFixed(1))} از ۶</p><p className="text-sm text-[#d9ccaa] mt-1">{already?'پاداش این تمرین قبلاً دریافت شده است':`پاداش تکمیل: ${fa(stars*8)} نقره`}</p></div>
        {history.map((h,i)=><p key={i} className="text-sm leading-7 border-b border-white/10 pb-2">{h}</p>)}
        <button className="btn btn-primary w-full" onClick={closeWithReward}>ثبت نتیجه و بازگشت</button>
      </>}
      {report && <p className="text-sm leading-7 text-emerald-200 bg-emerald-950/30 rounded p-3">{report}</p>}
    </div>
  </Modal>;
}
