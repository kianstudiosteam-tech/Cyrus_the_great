import { useEffect, useState } from 'react';
import type { ReactNode } from 'react';
import { PageShell, fa } from './ui';
import { useStore } from '../store';
import type { Settings as S } from '../store';
import { sfx, speak, voiceAvailable, playMusic } from '../audio';
import InstagramLogo from './InstagramLogo';

const KEY_FA: Record<keyof S['keys'], string> = { up: 'حرکت به جلو', down: 'حرکت به عقب', left: 'حرکت به چپ', right: 'حرکت به راست', interact: 'تعامل / گفتگو', sprint: 'دویدن' };
const keyLabel = (c: string) => c.replace('Key', '').replace('Arrow', '↔ ').replace('ShiftLeft', 'Shift').replace('Space', 'Space');

function Card({ title, children }: { title: string; children: ReactNode }) {
  return (
    <section className="glass rounded-lg p-5">
      <h2 className="font-display text-2xl gold-text mb-3">{title}</h2>
      <div className="divider mb-4" />
      <div className="space-y-4">{children}</div>
    </section>
  );
}
function Row({ label, children, hint }: { label: string; children: ReactNode; hint?: string }) {
  return (
    <div className="grid grid-cols-[9rem_1fr] items-center gap-3">
      <div>
        <div className="text-sm">{label}</div>
        {hint && <div className="text-[.7rem] text-[#9d8d68]">{hint}</div>}
      </div>
      <div>{children}</div>
    </div>
  );
}
function Slider({ v, on }: { v: number; on: (n: number) => void }) {
  return (
    <div className="flex items-center gap-3">
      <input type="range" min={0} max={1} step={0.01} value={v} onChange={(e) => on(+e.target.value)} onMouseUp={() => sfx('click')} />
      <span className="w-10 text-sm tabular-nums text-left">{fa(Math.round(v * 100))}٪</span>
    </div>
  );
}
function Toggle({ v, on, label }: { v: boolean; on: (b: boolean) => void; label?: string }) {
  return (
    <button type="button" role="switch" aria-checked={v} onClick={() => { on(!v); sfx('click'); }} className="flex items-center gap-2">
      <span className={`relative inline-block h-6 w-11 rounded-full border transition ${v ? 'bg-[#a8742a] border-[#f4dc9c]' : 'bg-[#2a2438] border-[#6b5d3a]'}`}>
        <span className={`absolute top-0.5 h-4.5 w-4.5 rounded-full bg-[#fff1c4] transition-all ${v ? 'right-0.5' : 'right-[1.4rem]'}`} style={{ width: 18, height: 18 }} />
      </span>
      <span className="text-sm">{label ?? (v ? 'روشن' : 'خاموش')}</span>
    </button>
  );
}

export default function Settings() {
  const { settings: s, setSettings, resetSettings, setScreen, prev } = useStore();
  const [rebind, setRebind] = useState<keyof S['keys'] | null>(null);
  const [vmsg, setVmsg] = useState('');

  useEffect(() => {
    if (!rebind) return;
    const h = (e: KeyboardEvent) => {
      e.preventDefault();
      if (e.code === 'Escape') { setRebind(null); return; }
      setSettings({ keys: { ...s.keys, [rebind]: e.code } });
      setRebind(null);
      sfx('click');
    };
    window.addEventListener('keydown', h);
    return () => window.removeEventListener('keydown', h);
  }, [rebind, s.keys, setSettings]);

  const back = () => setScreen(prev === 'game' ? 'game' : 'menu');

  return (
    <PageShell title="تنظیمات" sub="گرافیک، صدا، زبان، کنترل‌ها و دسترس‌پذیری" onBack={back}
      footer={
        <footer className="relative border-t border-[rgba(224,184,102,.25)] bg-black/40 py-4 flex items-center justify-center gap-3" dir="ltr">
          <InstagramLogo size={34} />
          <span className="font-latin text-[#e8dcc0] text-lg tracking-wide" style={{ fontFamily: 'Vazirmatn, sans-serif' }}>Kianstudios.co</span>
        </footer>
      }>
      <div className="grid gap-5 md:grid-cols-2 max-w-6xl mx-auto">
        <Card title="گرافیک">
          <Row label="کیفیت گرافیک" hint="سایه، ذرات و جزئیات زمین">
            <select value={s.quality} onChange={(e) => setSettings({ quality: e.target.value as S['quality'] })}>
              <option value="low">کم</option><option value="medium">متوسط</option><option value="high">بالا</option>
            </select>
          </Row>
          <Row label="وضوح تصویر" hint="مقیاس رندر صحنه‌ها">
            <select value={s.resScale} onChange={(e) => setSettings({ resScale: +e.target.value })}>
              <option value={0.5}>۵۰٪ (سریع‌تر)</option><option value={0.75}>۷۵٪</option><option value={1}>۱۰۰٪ (بومی)</option><option value={1.5}>۱۵۰٪ (فوق‌نمونه‌برداری)</option>
            </select>
          </Row>
          <Row label="تمام‌صفحه">
            <button className="btn btn-sm" onClick={() => { if (document.fullscreenElement) document.exitFullscreen(); else document.documentElement.requestFullscreen?.(); }}>تغییر حالت تمام‌صفحه</button>
          </Row>
          <p className="text-[.72rem] text-[#9d8d68]">تغییر کیفیت و وضوح هنگام بازگشت به صحنه‌ی سه‌بعدی اعمال می‌شود.</p>
        </Card>

        <Card title="صدا">
          <Row label="صدای کلی"><Slider v={s.master} on={(n) => setSettings({ master: n })} /></Row>
          <Row label="موسیقی"><Slider v={s.music} on={(n) => setSettings({ music: n })} /></Row>
          <Row label="افکت‌های صوتی"><Slider v={s.sfx} on={(n) => setSettings({ sfx: n })} /></Row>
          <Row label="افکت‌ها"><Toggle v={s.sfxOn} on={(b) => setSettings({ sfxOn: b })} /></Row>
          <Row label="صدای گفتار" hint="سنتز گفتار مرورگر"><Slider v={s.voice} on={(n) => setSettings({ voice: n })} /></Row>
          <Row label="گفتار"><Toggle v={s.voiceOn} on={(b) => setSettings({ voiceOn: b })} /></Row>
          <div className="flex flex-wrap gap-2 items-center">
            <button className="btn btn-sm" onClick={() => { sfx('pickup'); }}>آزمایش افکت</button>
            <button className="btn btn-sm" onClick={() => { playMusic('menu'); }}>آزمایش موسیقی</button>
            <button className="btn btn-sm" onClick={() => setVmsg(speak('این یک نمونه‌ی آزمایشی از گفتار فارسی است.', 'narr') ? 'در حال پخش…' : voiceAvailable() ? 'گفتار خاموش است.' : 'صدای فارسی روی این دستگاه نصب نیست؛ متن زیرنویس نمایش داده می‌شود.')}>آزمایش گفتار</button>
          </div>
          {vmsg && <p className="text-[.78rem] text-[#e0b866]">{vmsg}</p>}
        </Card>

        <Card title="زبان">
          <Row label="زبان بازی">
            <select value={s.lang} onChange={() => setSettings({ lang: 'fa' })}>
              <option value="fa">فارسی (اصلی)</option>
              <option value="en" disabled>English — هنوز پیاده‌سازی نشده</option>
            </select>
          </Row>
          <p className="text-[.78rem] text-[#bfae85]">همه‌ی متن‌ها، روایت‌ها و رابط به فارسی و راست‌به‌چپ هستند. زبان دوم هنوز اضافه نشده است.</p>
        </Card>

        <Card title="کنترل‌ها">
          {(Object.keys(KEY_FA) as (keyof S['keys'])[]).map((k) => (
            <Row key={k} label={KEY_FA[k]}>
              <button className="btn btn-sm font-latin min-w-24" onClick={() => setRebind(k)}>{rebind === k ? '… کلید را فشار دهید' : keyLabel(s.keys[k])}</button>
            </Row>
          ))}
          <p className="text-[.78rem] text-[#bfae85]">کلیدهای جهت‌نما همیشه فعال‌اند. کلیک روی نقشه نیز شخصیت را به آن نقطه می‌برد. برای بازنشانی، «بازنشانی تنظیمات» را بزنید.</p>
        </Card>

        <Card title="دسترس‌پذیری">
          <Row label="اندازه‌ی نوشته">
            <div className="flex items-center gap-3">
              <input type="range" min={0.85} max={1.5} step={0.05} value={s.fontScale} onChange={(e) => setSettings({ fontScale: +e.target.value })} />
              <span className="w-10 text-sm text-left">{fa(Math.round(s.fontScale * 100))}٪</span>
            </div>
          </Row>
          <Row label="کنتراست بالا"><Toggle v={s.contrast} on={(b) => setSettings({ contrast: b })} /></Row>
          <Row label="کاهش حرکت" hint="دوربین و ذرات کندتر"><Toggle v={s.reduceMotion} on={(b) => setSettings({ reduceMotion: b })} /></Row>
          <Row label="یادداشت‌های کارگردانی" hint="نمایش دوربین/موسیقی/صدا در سینماتیک‌ها"><Toggle v={s.director} on={(b) => setSettings({ director: b })} /></Row>
          <Row label="باز بودن همه‌ی فصل‌ها" hint="برای آزمایش و مرور"><Toggle v={s.unlockAll} on={(b) => setSettings({ unlockAll: b })} /></Row>
          <p className="text-[.78rem] text-[#bfae85]">زیرنویس همیشه روشن است و برچسب نوع هر جمله (مستند، روایت، بازسازی) نمایش داده می‌شود.</p>
        </Card>

        <Card title="داده‌ها">
          <button className="btn" onClick={() => { resetSettings(); sfx('click'); }}>بازنشانی تنظیمات</button>
          <button className="btn" onClick={() => {
            if (confirm('همه‌ی ذخیره‌ها پاک شوند؟')) {
              ['auto', '1', '2', '3'].forEach((k) => localStorage.removeItem(`cyrus.kian.save.${k}`));
              useStore.getState().toast('ذخیره‌ها پاک شد', 'info');
            }
          }}>پاک کردن همه‌ی ذخیره‌ها</button>
        </Card>
      </div>
      <div className="h-6" />
    </PageShell>
  );
}
