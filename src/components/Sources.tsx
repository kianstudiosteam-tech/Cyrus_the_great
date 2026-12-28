import { useMemo, useState } from 'react';
import { PageShell, ClsTag, fa } from './ui';
import { EVENTS, SOURCES } from '../data/sources';
import { CHAPTERS } from '../data/chapters';
import { CLS_FA } from '../data/types';
import type { Cls } from '../data/types';
import { useStore } from '../store';
import { sfx } from '../audio';

export function EventList({ compact }: { compact?: boolean }) {
  const [q, setQ] = useState('');
  const [ch, setCh] = useState(0);
  const [cls, setCls] = useState<'all' | Cls>('all');
  const [open, setOpen] = useState<string | null>('e1');
  const list = useMemo(
    () => EVENTS.filter((e) => (ch === 0 || e.ch === ch) && (cls === 'all' || e.cls === cls) && (!q || (e.name + e.text + e.refs.join(' ')).includes(q))),
    [q, ch, cls],
  );
  return (
    <div>
      <div className="flex flex-wrap gap-2 mb-4">
        <input value={q} onChange={(e) => setQ(e.target.value)} placeholder="جست‌وجو…" className="bg-[#14101f] border border-[rgba(224,184,102,.4)] rounded px-3 py-1.5 text-sm flex-1 min-w-40 text-[#efe2c0]" />
        <select value={ch} onChange={(e) => setCh(+e.target.value)}>
          <option value={0}>همه‌ی فصل‌ها</option>
          {CHAPTERS.map((c) => <option key={c.num} value={c.num}>فصل {fa(c.num)} — {c.fa}</option>)}
        </select>
        <select value={cls} onChange={(e) => setCls(e.target.value as 'all' | Cls)}>
          <option value="all">همه‌ی طبقه‌بندی‌ها</option>
          {(Object.keys(CLS_FA) as Cls[]).map((c) => <option key={c} value={c}>{CLS_FA[c]}</option>)}
        </select>
      </div>
      <div className="space-y-3">
        {list.length === 0 && <p className="text-[#bfae85]">موردی یافت نشد.</p>}
        {list.map((e) => (
          <article key={e.id} className="glass rounded-lg overflow-hidden">
            <button className="w-full flex items-center justify-between gap-3 px-4 py-3 text-right" onClick={() => { sfx('page'); setOpen(open === e.id ? null : e.id); }} aria-expanded={open === e.id}>
              <div>
                <h3 className="font-display text-xl text-[#f5e3b0]">{e.name}</h3>
                <p className="text-xs text-[#a89868]">فصل {fa(e.ch)} · {e.date}</p>
              </div>
              <div className="flex items-center gap-3"><ClsTag c={e.cls} /><span className="text-[#e0b866]">{open === e.id ? '▲' : '▼'}</span></div>
            </button>
            {open === e.id && (
              <div className={`px-4 pb-4 space-y-3 text-sm leading-7 ${compact ? '' : ''}`}>
                <div className="divider" />
                <p>{e.text}</p>
                <div><b className="text-[#e0b866]">منابع: </b><ul className="list-disc pr-5 text-[#d9ccaa]">{e.refs.map((r) => <li key={r}>{r}</li>)}</ul></div>
                <p><b className="text-orange-300">تفسیرهای مورد اختلاف: </b>{e.disputed}</p>
                <p><b className="text-slate-300">ناشناخته: </b>{e.unknown}</p>
              </div>
            )}
          </article>
        ))}
      </div>
    </div>
  );
}

export default function Sources() {
  const setScreen = useStore((s) => s.setScreen);
  const prev = useStore((s) => s.prev);
  const [tab, setTab] = useState<'events' | 'sources' | 'review'>('events');
  const tabs: [typeof tab, string][] = [['events', 'رویدادهای تاریخی'], ['sources', 'فهرست منابع'], ['review', 'بازبینی تاریخی فصل‌ها']];
  return (
    <PageShell title="تاریخ و منابع" sub="هر رویداد با تاریخ، منابع، طبقه‌بندی شواهد، اختلاف‌نظرها و ناشناخته‌ها" onBack={() => setScreen(prev === 'game' ? 'game' : 'menu')}>
      <div className="max-w-4xl mx-auto">
        <div className="flex gap-2 mb-5 flex-wrap">
          {tabs.map(([k, l]) => <button key={k} className={`btn ${tab === k ? 'btn-primary' : ''}`} onClick={() => { sfx('click'); setTab(k); }}>{l}</button>)}
        </div>
        <div className="glass rounded-lg p-4 mb-5 text-sm leading-7">
          <b className="text-[#e0b866]">راهنمای طبقه‌بندی: </b>
          <span className="mx-1"><ClsTag c="documented" /></span> سند یا شواهد هم‌عصر ·
          <span className="mx-1"><ClsTag c="reported" /></span> گزارش مورخان بعدی ·
          <span className="mx-1"><ClsTag c="disputed" /></span> میان پژوهشگران بحث دارد ·
          <span className="mx-1"><ClsTag c="unknown" /></span> هیچ منبعی نمی‌گوید.
        </div>
        {tab === 'events' && <EventList />}
        {tab === 'sources' && (
          <div className="grid md:grid-cols-2 gap-5">
            <section className="glass rounded-lg p-5"><h3 className="font-display text-2xl gold-text mb-2">منابع باستانی</h3><ul className="list-disc pr-5 space-y-2 text-sm leading-7">{SOURCES.ancient.map((s) => <li key={s}>{s}</li>)}</ul></section>
            <section className="glass rounded-lg p-5" dir="ltr"><h3 className="font-display text-2xl gold-text mb-2 text-right" dir="rtl">پژوهش‌های نوین</h3><ul className="list-disc pl-5 space-y-2 text-sm leading-7">{SOURCES.modern.map((s) => <li key={s}>{s}</li>)}</ul></section>
          </div>
        )}
        {tab === 'review' && (
          <div className="space-y-4">
            {CHAPTERS.map((c) => (
              <section key={c.num} className="glass rounded-lg p-4">
                <h3 className="font-display text-xl text-[#f5e3b0] mb-2">فصل {fa(c.num)} — {c.fa} <span className="text-xs text-[#a89868]">({c.period})</span></h3>
                <ul className="space-y-2 text-sm">{c.facts.map((f, i) => <li key={i} className="flex gap-3 items-start"><ClsTag c={f.cls} /><span className="leading-7">{f.text}</span></li>)}</ul>
              </section>
            ))}
          </div>
        )}
      </div>
    </PageShell>
  );
}
