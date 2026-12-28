import { PageShell } from './ui';
import { useStore } from '../store';

const ROLES = [
  'ایده و هدایت خلاقانه', 'پژوهش تاریخی', 'طراحی بازی', 'طراحی فصل‌ها و روایت', 'برنامه‌نویسی و توسعه‌ی فنی', 'طراحی جهان باز و مراحل',
  'طراحی شخصیت', 'مدل‌سازی و ساخت محیط', 'انیمیشن', 'رابط و تجربه‌ی کاربری', 'سامانه‌های هوش مصنوعی', 'کارگردانی سینماتیک',
  'آهنگسازی و طراحی صدا', 'آزمون و تضمین کیفیت',
];

export default function Credits() {
  const setScreen = useStore((s) => s.setScreen);
  return (
    <PageShell title="عوامل سازنده" sub="Kian Studios" onBack={() => setScreen('menu')}>
      <div className="max-w-3xl mx-auto text-center space-y-10 pb-10">
        <div className="ornament" />
        <div className="space-y-3 rise-in">
          <p className="text-[#bfae85]">بازی تاریخی</p>
          <h2 className="font-display text-6xl gold-text">کوروش بزرگ</h2>
          <p className="font-latin text-2xl tracking-[.35em] text-[#e0b866]">CYRUS THE GREAT</p>
        </div>
        <div className="glass rounded-lg py-8 px-4 space-y-3">
          <p className="text-[#bfae85]">سازنده و توسعه‌دهنده</p>
          <p className="font-display text-4xl md:text-5xl gold-text">محمد کیان ابروی</p>
          <p className="font-latin text-xl text-[#efe2c0]">Created &amp; Developed by: Mohammad Kian Abravi</p>
          <div className="divider my-3" />
          <p className="text-[#bfae85]">استودیوی رسمی</p>
          <p className="font-latin text-3xl tracking-widest text-[#e0b866]">Kian Studios</p>
        </div>
        <div className="glass rounded-lg p-6 text-right">
          <h3 className="font-display text-2xl gold-text mb-3 text-center">مسئولیت‌ها — همگی به نام محمد کیان ابروی</h3>
          <ul className="grid sm:grid-cols-2 gap-x-6 gap-y-2 text-sm">
            {ROLES.map((r) => (
              <li key={r} className="flex justify-between gap-2 border-b border-[rgba(224,184,102,.15)] pb-1">
                <span>{r}</span><span className="text-[#e0b866] whitespace-nowrap">محمد کیان ابروی</span>
              </li>
            ))}
          </ul>
          <p className="text-xs text-[#9d8d68] mt-4">هیچ همکار انسانی دیگری در این فهرست ذکر نشده است. نقش‌های بالا مسئولیت‌های توسعه‌اند، نه افراد جداگانه.</p>
        </div>
        <div className="glass rounded-lg p-6 text-right space-y-2 text-sm leading-7">
          <h3 className="font-display text-2xl gold-text mb-1 text-center">گزارش صادقانه‌ی وضعیت توسعه</h3>
          <p>✔ پیاده‌سازی و آزموده‌شده در این نسخه: منوی اصلی سه‌بعدی، تنظیمات، ذخیره/بارگذاری (۳ اسلات + خودکار)، ده فصل با متن و ماموریت، گشت‌وگذار دوبعدی در نقشه‌ی هر فصل، کوله‌پشتی، پایگاه منابع تاریخی، مدیریت سکونتگاه، تجارت، دیپلماسی، لشکر و سناریوهای راهبردی، موسیقی تولیدشده با کد و سینماتیک پایانی.</p>
          <p>⚠ محدودیت‌ها: «جهان باز» به‌صورت نقشه‌های دوبعدی جدا برای هر فصل است، نه یک جهان سه‌بعدی پیوسته. صداگذاری با سنتز گفتار مرورگر انجام می‌شود (نیازمند صدای فارسی نصب‌شده روی دستگاه)، نه بازیگر صدا. شخصیت‌های غیرتاریخی عمومی برای زندگی روزمره‌اند و در نمایش با برچسب «بازسازی نمایشی» مشخص شده‌اند.</p>
          <p>⚠ پیش‌نویس فصل‌ها: متن هر فصل برای بازبینی و تأیید محمد کیان ابروی ارائه شده است؛ تا زمان تأیید نهایی، هر متن «پیش‌نویس» محسوب می‌شود.</p>
          <p>این بازی هیچ گفتگوی ساختگی به شخصیت‌های تاریخی نسبت نمی‌دهد؛ گفته‌های نقل‌شده یا از متن بازمانده (مانند استوانه‌ی کوروش) آمده یا به‌روشنی به‌عنوان روایت مورخان باستان برچسب خورده است.</p>
        </div>
        <div className="ornament" />
        <p className="text-xs text-[#9d8d68]">© Kian Studios — Kianstudios.co</p>
      </div>
    </PageShell>
  );
}
