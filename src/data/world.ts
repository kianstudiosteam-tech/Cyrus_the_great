import type { Kind, Loc } from './types';

export type Res = 'food' | 'wood' | 'stone' | 'silver';
export const RES_FA: Record<Res, string> = { food: 'خوراک', wood: 'چوب', stone: 'سنگ', silver: 'نقره' };
export const RES_ICON: Record<Res, string> = { food: '🌾', wood: '🪵', stone: '🪨', silver: '🪙' };
export const RES_LIST: Res[] = ['food', 'wood', 'stone', 'silver'];

export interface Building {
  id: string;
  name: string;
  desc: string;
  cost: Partial<Record<Res, number>>;
  prod: Partial<Record<Res, number>>;
  minCh: number;
  stab?: number;
  cap?: number;
  army?: number;
}

export const BUILDINGS: Building[] = [
  { id: 'house', name: 'خانه‌های روستایی', desc: 'ظرفیت جمعیت +۲۰', cost: { wood: 15, stone: 5 }, prod: {}, minCh: 4, cap: 20 },
  { id: 'farm', name: 'مزرعه', desc: 'خوراک +۱۴ در هر فصل', cost: { wood: 12, silver: 5 }, prod: { food: 14 }, minCh: 4 },
  { id: 'canal', name: 'کانال آبیاری و باغ', desc: 'خوراک +۸، ثبات +۲ (آبراهه‌ها و باغ‌های پاسارگاد مستندند)', cost: { stone: 15, wood: 8 }, prod: { food: 8 }, minCh: 4, stab: 2 },
  { id: 'lumber', name: 'چوب‌بری', desc: 'چوب +۱۰ در هر فصل', cost: { silver: 8, food: 5 }, prod: { wood: 10 }, minCh: 4 },
  { id: 'quarry', name: 'سنگ‌کنی', desc: 'سنگ +۹ در هر فصل', cost: { wood: 10, silver: 6 }, prod: { stone: 9 }, minCh: 4 },
  { id: 'granary', name: 'انبار غله', desc: 'ثبات +۳ و کاهش تلفات خوراک', cost: { wood: 20, stone: 10 }, prod: {}, minCh: 4, stab: 3 },
  { id: 'market', name: 'بازار', desc: 'نقره +۸؛ نرخ‌های بهتر در تجارت', cost: { wood: 20, stone: 10 }, prod: { silver: 8 }, minCh: 4 },
  { id: 'road', name: 'راه کاروان‌رو', desc: 'نقره +۴، ثبات +۱، پیوند استان‌ها', cost: { stone: 20, wood: 10 }, prod: { silver: 4 }, minCh: 4, stab: 1 },
  { id: 'barracks', name: 'پادگان', desc: 'ظرفیت لشکر +۳۰', cost: { wood: 25, stone: 20, silver: 15 }, prod: {}, minCh: 5, army: 30 },
  { id: 'shrine', name: 'پرستشگاه', desc: 'ثبات +۴ (احترام به آیین‌های محلی)', cost: { stone: 30, silver: 20 }, prod: {}, minCh: 7, stab: 4 },
  { id: 'ledger', name: 'دفتر ثبت و شمارش', desc: 'نقره +۶، ثبات +۲ (مدل انتزاعی)', cost: { wood: 20, stone: 20, silver: 30 }, prod: { silver: 6 }, minCh: 8, stab: 2 },
];

export interface UnitDef {
  id: 'spear' | 'archer' | 'cav';
  name: string;
  cost: Partial<Record<Res, number>>;
  icon: string;
}
export const UNITS: UnitDef[] = [
  { id: 'spear', name: 'نیزه‌دار', cost: { food: 6, silver: 4 }, icon: '🛡️' },
  { id: 'archer', name: 'کماندار', cost: { food: 5, silver: 6, wood: 2 }, icon: '🏹' },
  { id: 'cav', name: 'سوار', cost: { food: 8, silver: 10 }, icon: '🐎' },
];

export interface ProvinceDef {
  id: string;
  name: string;
  minCh: number;
  income: Partial<Record<Res, number>>;
  note: string;
}
export const PROVINCES: ProvinceDef[] = [
  { id: 'persis', name: 'پارس و انشان', minCh: 4, income: { silver: 4, food: 6 }, note: 'سرزمین نیاکانی؛ بنیان قدرت کوروش.' },
  { id: 'media', name: 'ماد', minCh: 5, income: { silver: 8, food: 4 }, note: 'پس از ۵۵۰ پ.م؛ هگمتانه (اگمتانو در گاهشمار نبونئید).' },
  { id: 'lydia', name: 'لیدی و ساردیس', minCh: 6, income: { silver: 14, wood: 4 }, note: 'پس از ۵۴۷/۵۴۶ پ.م؛ مرکز زرگری و ضرب سکه.' },
  { id: 'babylonia', name: 'بابل', minCh: 7, income: { silver: 16, food: 12 }, note: 'پس از ۵۳۹ پ.م؛ کشاورزی آبی و بازرگانی پررونق.' },
  { id: 'east', name: 'سرزمین‌های شرقی', minCh: 9, income: { silver: 6, wood: 6, stone: 6 }, note: 'جزئیات فتوحات شرقی در منابع اندک است.' },
];

export interface Partner {
  id: string;
  name: string;
  minCh: number;
  mod: Record<'food' | 'wood' | 'stone', number>;
}
export const PARTNERS: Partner[] = [
  { id: 'local', name: 'بازارهای پارس', minCh: 4, mod: { food: 1, wood: 1, stone: 1 } },
  { id: 'media', name: 'بازرگانان ماد', minCh: 5, mod: { food: 1.1, wood: 0.9, stone: 0.8 } },
  { id: 'lydia', name: 'بازرگانان لیدی', minCh: 6, mod: { food: 0.9, wood: 1.2, stone: 1 } },
  { id: 'babylon', name: 'بازرگانان بابلی', minCh: 7, mod: { food: 0.8, wood: 1.3, stone: 1.3 } },
];
export const BASE_PRICE: Record<'food' | 'wood' | 'stone', number> = { food: 2, wood: 3, stone: 4 };

export interface KingdomDef {
  id: string;
  name: string;
  minCh: number;
  desc: string;
  envoy: { text: string; kind: Kind };
}
export const KINGDOMS: KingdomDef[] = [
  {
    id: 'media', name: 'ماد', minCh: 5, desc: 'پادشاهی همسایه در شمال‌غرب',
    envoy: { text: 'گاهشمار نبونئید گزارش می‌کند که سپاه آستیاگ (ایشتومگو) علیه او شورید و او را به کوروش تحویل داد؛ سپس کوروش به هگمتانه رفت و گنجینه‌ها را به انشان برد. جزئیات سیاسی بیشتر ناشناخته است.', kind: 'doc' },
  },
  {
    id: 'lydia', name: 'لیدی', minCh: 6, desc: 'پادشاهی کرزوس، با پایتخت ساردیس',
    envoy: { text: 'به گزارش هرودوت، کرزوس پیش از جنگ از پیشگویی‌های دلفی و دیگر پیشگاه‌ها پرسید و با بابل، مصر و اسپارت متحد شد (تاریخ‌ها، کتاب ۱). این ائتلاف سند مستقل ندارد.', kind: 'rep' },
  },
  {
    id: 'ionia', name: 'شهرهای ایونی', minCh: 6, desc: 'شهرهای یونانی کرانه‌ی غربی آناتولی',
    envoy: { text: 'هرودوت می‌نویسد کوروش از ایونیایی‌ها خواست از کرزوس جدا شوند و آنان نپذیرفتند؛ پس از سقوط لیدی خواهان شرایط پیشین شدند (۱.۷۶ و ۱.۱۴۱). این روایت منبع باستانی است، نه سند معاصر.', kind: 'rep' },
  },
  {
    id: 'babylon', name: 'بابل', minCh: 7, desc: 'شاهنشاهی نو-بابلی به رهبری نبونئید',
    envoy: { text: 'استوانه‌ی کوروش و گاهشمار نبونئید از ورود نیروهای کوروش به بابل در ۵۳۹ پ.م خبر می‌دهند. استوانه از دید کوروش و متأثر از روایتی سیاسی نوشته شده و به‌تنهایی بی‌طرف نیست.', kind: 'doc' },
  },
  {
    id: 'massagetae', name: 'ماساگت‌ها', minCh: 9, desc: 'اتحادیه‌ی کوچ‌نشینان در شرق',
    envoy: { text: 'هرودوت گزارش می‌کند کوروش ابتدا پیشنهاد ازدواج به تومیریس فرستاد و رد شد. این گزارش را منبع دیگری تأیید نمی‌کند و ریشه‌ی رخدادها در پژوهش محل بحث است.', kind: 'rep' },
  },
];
export const DIPLO_ACTIONS = [
  { id: 'envoy', name: 'اعزام سفیر', cost: 8, rel: 5, desc: 'اطلاعات تاریخی؛ بهبود اندک روابط' },
  { id: 'gift', name: 'ارسال هدیه', cost: 20, rel: 12, desc: 'بهبود محسوس روابط' },
  { id: 'pact', name: 'پیمان بازرگانی', cost: 30, rel: 3, desc: 'نیازمند روابط ≥ ۲۵؛ درآمد نقره‌ی پیوسته' },
];

export interface ScenarioRound {
  prompt: string;
  options: { label: string; kind: 'spear' | 'archer' | 'cav' | 'logi' | 'dip'; result: string }[];
}
export interface Scenario {
  id: string;
  title: string;
  minArmy: number;
  intro: string;
  note: string;
  rounds: ScenarioRound[];
  reward: number;
}
export const SCENARIOS: Scenario[] = [
  {
    id: 'media', title: 'ماد: فروپاشی از درون', minArmy: 12, reward: 40,
    intro: 'منابع، جزئیات نبرد را گزارش نمی‌کنند. گاهشمار نبونئید فقط می‌گوید سپاه آستیاگ شورید. این صحنه یک تمرین برنامه‌ریزی است، نه بازسازی نبرد.',
    note: 'پایان تاریخی ثابت است: آستیاگ به کوروش تحویل شد و کوروش به هگمتانه رفت. تصمیم‌های شما فقط هزینه و کارایی را عوض می‌کند.',
    rounds: [
      { prompt: 'مرحله‌ی ۱ — آماده‌سازی مسیر پیشروی', options: [
        { label: 'ذخیره‌ی آذوقه و بارگیری', kind: 'logi', result: 'مسیر پشتیبانی استوار شد.' },
        { label: 'اعزام سواران برای شناسایی', kind: 'cav', result: 'گزارش‌های راه و آب فراهم شد.' },
        { label: 'تماس سیاسی با گروه‌های ناراضی', kind: 'dip', result: 'هرودوت از چنین پیوندهایی (هارپاگ) سخن می‌گوید.' } ] },
      { prompt: 'مرحله‌ی ۲ — آرایش نیروها', options: [
        { label: 'آرایش نیزه‌داران', kind: 'spear', result: 'خط دفاعی منظم شد.' },
        { label: 'پوشش کمانداران', kind: 'archer', result: 'برد و پوشش افزایش یافت.' },
        { label: 'اعلام آمادگی برای گفتگو', kind: 'dip', result: 'تنش کاهش یافت.' } ] },
      { prompt: 'مرحله‌ی ۳ — پس از تسلیم', options: [
        { label: 'نگهداری از گنجینه‌ها و راه‌ها', kind: 'logi', result: 'گنجینه‌ها به انشان منتقل شد (گاهشمار).' },
        { label: 'برقراری نظم با نیزه‌داران', kind: 'spear', result: 'شهر آرام ماند.' },
        { label: 'حفظ مقام‌های محلی', kind: 'dip', result: 'ادامه‌ی همکاری بزرگان ماد.' } ] },
    ],
  },
  {
    id: 'lydia', title: 'لیدی: از پتریا تا ساردیس', minArmy: 20, reward: 60,
    intro: 'هرودوت نبردهای پتریا و تیمبرا و محاصره‌ی ساردیس را شرح می‌دهد. شواهد باستان‌شناختی لایه‌ی ویرانی حدود ۵۴۶ پ.م را در ساردیس نشان می‌دهد.',
    note: 'جزئیات (مانند شتران در تیمبرا و بالا رفتن از صخره) از هرودوت است و ممکن است سنتی یا اغراق‌آمیز باشد.',
    rounds: [
      { prompt: 'مرحله‌ی ۱ — پتریا', options: [
        { label: 'آرایش پیاده‌نظام', kind: 'spear', result: 'هرودوت نبرد را بی‌نتیجه می‌خواند.' },
        { label: 'کمان‌داران در بال‌ها', kind: 'archer', result: 'تلفات متقابل کاهش یافت.' },
        { label: 'حفظ راه‌های تدارک', kind: 'logi', result: 'زمستان‌گذرانی سپاه تضمین شد.' } ] },
      { prompt: 'مرحله‌ی ۲ — تیمبرا', options: [
        { label: 'شتران باربر در پیش‌آهنگ (روایت هرودوت)', kind: 'logi', result: 'به گفته‌ی هرودوت، اسبان لیدیایی رمیدند.' },
        { label: 'سواره‌نظام مستقل', kind: 'cav', result: 'سواران در برابر سواران.' },
        { label: 'کمان‌داران', kind: 'archer', result: 'پوشش از فاصله.' } ] },
      { prompt: 'مرحله‌ی ۳ — دور شهر ساردیس', options: [
        { label: 'محاصره‌ی منظم', kind: 'spear', result: 'به روایت هرودوت چهارده روز.' },
        { label: 'شناسایی راه‌های صخره‌ای', kind: 'cav', result: 'بخشی از روایت سنتی.' },
        { label: 'پیشنهاد سازش به بزرگان شهر', kind: 'dip', result: 'ادامه‌ی تجارت و زرگری.' } ] },
    ],
  },
  {
    id: 'babylon', title: 'بابل: از اوپیس تا شهر', minArmy: 28, reward: 90,
    intro: 'گاهشمار نبونئید: نبرد در اوپیس، تصرف سیپار، ورود سپاه اوگبارو (گوبریاس) به بابل بدون نبرد در ۱۶ تشریتو (۱۲ اکتبر ۵۳۹ پ.م) و ورود خود کوروش در ۳ ارخ‌سمنو.',
    note: 'ورود بی‌درگیری به بابل مستند است؛ دلایل دقیق آن (دیپلماسی، فرسودگی، اختلاف‌های دینی) محل بحث است.',
    rounds: [
      { prompt: 'مرحله‌ی ۱ — پیشروی به‌سوی بین‌النهرین', options: [
        { label: 'تدارک آب و آذوقه', kind: 'logi', result: 'پیشروی بی‌وقفه ممکن شد.' },
        { label: 'سواران پیش‌قراول', kind: 'cav', result: 'مسیرها شناسایی شد.' },
        { label: 'پیام‌رسانی به شهرها', kind: 'dip', result: 'برخی شهرها بی‌مقاومت پذیرفتند.' } ] },
      { prompt: 'مرحله‌ی ۲ — اوپیس', options: [
        { label: 'آرایش نیزه‌داران', kind: 'spear', result: 'گاهشمار: نبردی در اوپیس رخ داد.' },
        { label: 'کمان‌داران', kind: 'archer', result: 'پوشش میدان.' },
        { label: 'سواره‌نظام', kind: 'cav', result: 'گردش و تعقیب.' } ] },
      { prompt: 'مرحله‌ی ۳ — ورود به شهر', options: [
        { label: 'نظم‌دهی و جلوگیری از غارت', kind: 'spear', result: 'استوانه از ورود صلح‌آمیز سخن می‌گوید.' },
        { label: 'احترام به پرستشگاه‌ها', kind: 'dip', result: 'آیین‌ها ادامه یافت.' },
        { label: 'حفظ انبارها', kind: 'logi', result: 'ذخایر شهر محفوظ ماند.' } ] },
    ],
  },
  {
    id: 'araxes', title: 'شرق: عبور از رود', minArmy: 40, reward: 120,
    intro: 'هرودوت لشکرکشی به سرزمین ماساگت‌ها را در آن‌سوی رود آراکس (ارس) روایت می‌کند. شناسایی دقیق آن رود (سیردریا، آمودریا یا دیگری) محل اختلاف است.',
    note: 'منابع درباره‌ی نتیجه و مرگ کوروش متفاوت‌اند؛ این بازی هیچ سناریوی نبرد پایانی را «واقعیت» نمی‌داند.',
    rounds: [
      { prompt: 'مرحله‌ی ۱ — رسیدن به رود', options: [
        { label: 'ذخیره‌ی خوراک و بارگیری', kind: 'logi', result: 'سپاه با آذوقه به کرانه رسید.' },
        { label: 'سواران پیش‌قراول', kind: 'cav', result: 'گذرگاه‌ها شناسایی شد.' },
        { label: 'فرستادن پیام به ماساگت‌ها', kind: 'dip', result: 'هرودوت از پیام‌های رد و بدل شده می‌گوید.' } ] },
      { prompt: 'مرحله‌ی ۲ — گذر از آب', options: [
        { label: 'پل‌سازی با کار نیزه‌داران', kind: 'spear', result: 'به گفته‌ی هرودوت پل‌هایی ساخته شد.' },
        { label: 'پوشش کمانداران', kind: 'archer', result: 'گذر ایمن‌تر شد.' },
        { label: 'ایجاد پایگاه تدارکاتی', kind: 'logi', result: 'مسیر بازگشت حفظ شد.' } ] },
      { prompt: 'مرحله‌ی ۳ — سرزمین دشت', options: [
        { label: 'حفظ آرایش منسجم', kind: 'spear', result: 'یکپارچگی سپاه.' },
        { label: 'سواره‌نظام سبک', kind: 'cav', result: 'همپای کوچ‌نشینان.' },
        { label: 'ادامه‌ی گفتگو', kind: 'dip', result: 'نتیجه در منابع روشن نیست.' } ] },
    ],
  },
];

export const SPEAKERS: Record<string, { name: string; color: string; pitch: number; rate: number }> = {
  narr: { name: 'راوی', color: '#e8d9a8', pitch: 0.8, rate: 0.85 },
  hdt: { name: 'هرودوت (تاریخ‌ها)', color: '#e2a35f', pitch: 1, rate: 0.9 },
  ctes: { name: 'کتزیاس (به نقل دیگران)', color: '#c78fd0', pitch: 1.1, rate: 0.9 },
  xen: { name: 'گزنفون (کوروش‌نامه)', color: '#8fc4d6', pitch: 0.9, rate: 0.9 },
  cyl: { name: 'استوانه‌ی کوروش (به زبان شاه)', color: '#f0c75e', pitch: 0.6, rate: 0.8 },
  chron: { name: 'گاهشمار نبونئید', color: '#9ec88a', pitch: 0.7, rate: 0.85 },
  arrian: { name: 'آریان (به نقل از ارِستوبولوس)', color: '#d68f8f', pitch: 1.05, rate: 0.9 },
  npc: { name: 'شخصیت عمومی (غیرتاریخی)', color: '#cfd6e6', pitch: 1.2, rate: 1 },
};

export const LOC_FA: Record<Loc, string> = {
  persis: 'پارس و انشان',
  ecbatana: 'هگمتانه (اکباتان)',
  sardis: 'ساردیس',
  babylon: 'بابل',
  pasargadae: 'پاسارگاد',
  steppe: 'دشت‌های شرقی',
};
