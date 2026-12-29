import { create } from 'zustand';
import { CHAPTERS } from './data/chapters';
import type { Chapter, Cls, Mission, Obj } from './data/types';
import { BUILDINGS, PARTNERS, PROVINCES, BASE_PRICE, UNITS, KINGDOMS, DIPLO_ACTIONS, RES_FA } from './data/world';
import type { Res } from './data/world';
import { sfx } from './audio';

export type Screen = 'menu' | 'game' | 'chapters' | 'settings' | 'sources' | 'credits' | 'ending' | 'quit';

export interface Settings {
  quality: 'low' | 'medium' | 'high';
  resScale: number;
  master: number;
  music: number;
  sfx: number;
  voice: number;
  sfxOn: boolean;
  voiceOn: boolean;
  lang: 'fa';
  keys: Record<'up' | 'down' | 'left' | 'right' | 'interact' | 'sprint', string>;
  fontScale: number;
  contrast: boolean;
  reduceMotion: boolean;
  unlockAll: boolean;
  director: boolean;
}
export const DEFAULT_SETTINGS: Settings = {
  quality: 'medium', resScale: 1, master: 0.8, music: 0.6, sfx: 0.7, voice: 1, sfxOn: true, voiceOn: true, lang: 'fa',
  keys: { up: 'KeyW', down: 'KeyS', left: 'KeyA', right: 'KeyD', interact: 'KeyE', sprint: 'ShiftLeft' },
  fontScale: 1, contrast: false, reduceMotion: false, unlockAll: false, director: false,
};

export interface InvItem { id: string; ch: number; name: string; desc: string; cls: Cls }
export interface GameData {
  chapter: number;
  unlocked: number;
  completed: number[];
  flags: Record<string, boolean>;
  claimed: string[];
  inventory: InvItem[];
  res: Record<Res, number>;
  pop: number;
  buildings: Record<string, number>;
  tax: 0 | 1 | 2;
  army: Record<'spear' | 'archer' | 'cav', number>;
  relations: Record<string, number>;
  loyalty: Record<string, number>;
  trades: number;
  seasons: number;
  base: Record<number, { trades: number; seasons: number }>;
  introSeen: number[];
  log: string[];
}

export const newGameData = (): GameData => ({
  chapter: 1, unlocked: 1, completed: [], flags: {}, claimed: [], inventory: [],
  res: { food: 120, wood: 80, stone: 40, silver: 60 }, pop: 60, buildings: {}, tax: 1,
  army: { spear: 0, archer: 0, cav: 0 }, relations: {}, loyalty: {}, trades: 0, seasons: 0, base: {}, introSeen: [], log: [],
});

interface Toast { id: number; text: string; tone: 'ok' | 'info' | 'warn' }

interface Store {
  screen: Screen;
  prev: Screen;
  settings: Settings;
  game: GameData;
  hasStarted: boolean;
  toasts: Toast[];
  setScreen: (s: Screen) => void;
  setSettings: (p: Partial<Settings>) => void;
  resetSettings: () => void;
  toast: (text: string, tone?: Toast['tone']) => void;
  dismissToast: (id: number) => void;
  newGame: () => void;
  startChapter: (n: number) => void;
  flag: (k: string) => void;
  collect: (poi: string, ch: number, item: { name: string; desc: string; cls: Cls }) => void;
  build: (id: string) => void;
  recruit: (unit: 'spear' | 'archer' | 'cav', qty: number) => void;
  trade: (partner: string, res: 'food' | 'wood' | 'stone', dir: 'buy' | 'sell', qty: number) => void;
  diplo: (k: string, a: string) => string | null;
  endSeason: () => void;
  setTax: (t: 0 | 1 | 2) => void;
  provinceAction: (id: string, a: 'agent' | 'rites') => void;
  strategyDone: (id: string, stars: number, reward: number) => void;
  completeChapter: () => void;
  markIntro: (n: number) => void;
  save: (slot: number | 'auto') => void;
  load: (slot: number | 'auto') => boolean;
}

const SETTINGS_KEY = 'cyrus.kian.settings.v1';
function loadSettings(): Settings {
  try {
    const s = JSON.parse(localStorage.getItem(SETTINGS_KEY) || 'null');
    if (s) return { ...DEFAULT_SETTINGS, ...s, keys: { ...DEFAULT_SETTINGS.keys, ...(s.keys || {}) } };
  } catch { /* ignore */ }
  return DEFAULT_SETTINGS;
}

export const saveKey = (slot: number | 'auto') => `cyrus.kian.save.${slot}`;
export function readSave(slot: number | 'auto'): { t: number; game: GameData } | null {
  try {
    return JSON.parse(localStorage.getItem(saveKey(slot)) || 'null');
  } catch { return null; }
}
export function latestSave(): number | 'auto' | null {
  let best: number | 'auto' | null = null;
  let bt = 0;
  (['auto', 1, 2, 3] as (number | 'auto')[]).forEach((s) => {
    const d = readSave(s);
    if (d && d.t > bt) { bt = d.t; best = s; }
  });
  return best;
}

// ------- derived helpers -------
export const chapterOf = (g: GameData): Chapter => CHAPTERS[g.chapter - 1];
export const buildCount = (g: GameData, id: string) => g.buildings[id] || 0;
export function stability(g: GameData): number {
  let s = 40;
  BUILDINGS.forEach((b) => { if (b.stab) s += b.stab * (g.buildings[b.id] || 0); });
  s += [8, 0, -10][g.tax];
  s += g.res.food > 30 ? 5 : -10;
  const lv = Object.values(g.loyalty);
  if (lv.length) s += (lv.reduce((a, b) => a + b, 0) / lv.length - 50) / 5;
  return Math.max(0, Math.min(100, Math.round(s)));
}
export const armyTotal = (g: GameData) => g.army.spear + g.army.archer + g.army.cav;
export const armyCap = (g: GameData) => 10 + 30 * (g.buildings.barracks || 0);
export const popCap = (g: GameData) => 80 + 20 * (g.buildings.house || 0) + 15 * activeProvinces(g).length;
export const activeProvinces = (g: GameData) => PROVINCES.filter((p) => p.minCh <= g.unlocked || p.minCh <= g.chapter);

export function objDone(o: Obj, g: GameData): boolean {
  const base = g.base[g.chapter] || { trades: 0, seasons: 0 };
  switch (o.t) {
    case 'talk': return !!g.flags['talk:' + o.poi];
    case 'visit': return !!g.flags['visit:' + o.poi];
    case 'collect': return !!g.flags['col:' + o.poi];
    case 'build': return (g.buildings[o.b] || 0) >= o.n;
    case 'trade': return g.trades - base.trades >= o.n;
    case 'diplo': return !!g.flags[`diplo:${o.k}:${o.a || 'envoy'}`];
    case 'strategy': return !!g.flags['strat:' + o.s];
    case 'seasons': return g.seasons - base.seasons >= o.n;
    case 'army': return armyTotal(g) >= o.n;
    case 'stab': return stability(g) >= o.n;
  }
}
export const missionDone = (m: Mission, g: GameData) => m.objectives.every((o) => objDone(o, g));
export const chapterReady = (g: GameData) => chapterOf(g).missions.filter((m) => !m.optional).every((m) => missionDone(m, g));

let tid = 1;
export const useStore = create<Store>((set, get) => {
  const checkMissions = () => {
    const { game } = get();
    const ch = chapterOf(game);
    const res = { ...game.res };
    const claimed = [...game.claimed];
    const news: string[] = [];
    ch.missions.forEach((m) => {
      const key = `c${ch.num}${m.id}`;
      if (!claimed.includes(key) && missionDone(m, game)) {
        claimed.push(key);
        Object.entries(m.reward || {}).forEach(([k, v]) => { res[k as Res] += v as number; });
        news.push(`مأموریت «${m.title}» تکمیل شد`);
      }
    });
    if (news.length) {
      set({ game: { ...game, res, claimed } });
      news.forEach((n) => get().toast(n + ' ✓', 'ok'));
      sfx('success');
      get().save('auto');
    }
  };
  // Every committed game-state mutation also refreshes the autosave. Storage failures
  // (private browsing / quota) must never interrupt the current session.
  const upd = (p: Partial<GameData>) => {
    const game = { ...get().game, ...p };
    set({ game });
    try { localStorage.setItem(saveKey('auto'), JSON.stringify({ t: Date.now(), game })); } catch { /* storage unavailable */ }
  };

  return {
    screen: 'menu',
    prev: 'menu',
    settings: loadSettings(),
    game: newGameData(),
    hasStarted: false,
    toasts: [],
    setScreen: (screen) => set({ prev: get().screen, screen }),
    setSettings: (p) => {
      const s = { ...get().settings, ...p };
      localStorage.setItem(SETTINGS_KEY, JSON.stringify(s));
      set({ settings: s });
    },
    resetSettings: () => {
      localStorage.setItem(SETTINGS_KEY, JSON.stringify(DEFAULT_SETTINGS));
      set({ settings: DEFAULT_SETTINGS });
    },
    toast: (text, tone = 'info') => {
      const id = tid++;
      set({ toasts: [...get().toasts, { id, text, tone }] });
      setTimeout(() => get().dismissToast(id), 4200);
    },
    dismissToast: (id) => set({ toasts: get().toasts.filter((t) => t.id !== id) }),
    newGame: () => {
      set({ game: newGameData(), hasStarted: true });
      get().startChapter(1);
    },
    startChapter: (n) => {
      const g = get().game;
      const base = { ...g.base };
      if (!base[n]) base[n] = { trades: g.trades, seasons: g.seasons };
      const res = { ...g.res };
      let pop = g.pop;
      if (n >= 4 && !g.base[n]) {
        const floor: Record<Res, number> = { food: 100, wood: 80, stone: 60, silver: 100 };
        (Object.keys(floor) as Res[]).forEach((k) => { res[k] = Math.max(res[k], floor[k]); });
        pop = Math.max(pop, 60);
      }
      const loyalty = { ...g.loyalty };
      PROVINCES.forEach((p) => { if (p.minCh <= Math.max(n, g.unlocked) && loyalty[p.id] === undefined) loyalty[p.id] = 50; });
      const rel = { ...g.relations };
      KINGDOMS.forEach((k) => { if (rel[k.id] === undefined) rel[k.id] = 10; });
      set({ game: { ...g, chapter: n, base, res, pop, loyalty, relations: rel }, hasStarted: true, screen: 'game' });
      get().save('auto');
    },
    flag: (k) => {
      const g = get().game;
      if (g.flags[k]) return;
      upd({ flags: { ...g.flags, [k]: true } });
      checkMissions();
    },
    collect: (poi, ch, item) => {
      const g = get().game;
      if (g.flags['col:' + poi]) return;
      upd({ flags: { ...g.flags, ['col:' + poi]: true }, inventory: [...g.inventory, { id: poi, ch, ...item }] });
      sfx('pickup');
      get().toast(`به کوله‌پشتی افزوده شد: ${item.name}`, 'info');
      checkMissions();
    },
    build: (id) => {
      const g = get().game;
      const b = BUILDINGS.find((x) => x.id === id);
      if (!b || b.minCh > g.chapter) { get().toast('این سازه در این فصل در دسترس نیست', 'warn'); return; }
      const res = { ...g.res };
      for (const [k, v] of Object.entries(b.cost)) if (res[k as Res] < (v as number)) { sfx('error'); get().toast('منابع کافی نیست', 'warn'); return; }
      for (const [k, v] of Object.entries(b.cost)) res[k as Res] -= v as number;
      upd({ res, buildings: { ...g.buildings, [id]: (g.buildings[id] || 0) + 1 } });
      sfx('build');
      get().toast(`ساخته شد: ${b.name}`, 'ok');
      checkMissions();
    },
    recruit: (unit, qty) => {
      const g = get().game;
      const u = UNITS.find((x) => x.id === unit);
      if (!u || !Number.isInteger(qty) || qty < 1) { get().toast('تعداد نیرو معتبر نیست', 'warn'); return; }
      if (armyTotal(g) + qty > armyCap(g)) { sfx('error'); get().toast('ظرفیت لشکر پر است؛ پادگان بسازید', 'warn'); return; }
      const res = { ...g.res };
      for (const [k, v] of Object.entries(u.cost)) if (res[k as Res] < (v as number) * qty) { sfx('error'); get().toast('منابع کافی نیست', 'warn'); return; }
      for (const [k, v] of Object.entries(u.cost)) res[k as Res] -= (v as number) * qty;
      upd({ res, army: { ...g.army, [unit]: g.army[unit] + qty } });
      sfx('click');
      checkMissions();
    },
    trade: (partner, r, dir, qty) => {
      const g = get().game;
      const p = PARTNERS.find((x) => x.id === partner);
      if (!p || p.minCh > g.chapter || !Number.isInteger(qty) || qty < 1 || qty > 1000) { get().toast('معامله‌ی درخواستی معتبر نیست', 'warn'); return; }
      const hasMarket = (g.buildings.market || 0) > 0;
      const unit = BASE_PRICE[r] * p.mod[r];
      const res = { ...g.res };
      if (dir === 'buy') {
        const cost = Math.ceil(unit * (hasMarket ? 1.3 : 1.7) * qty);
        if (res.silver < cost) { sfx('error'); get().toast('نقره کافی نیست', 'warn'); return; }
        res.silver -= cost; res[r] += qty;
      } else {
        if (res[r] < qty) { sfx('error'); get().toast('کالای کافی نیست', 'warn'); return; }
        res[r] -= qty; res.silver += Math.floor(unit * (hasMarket ? 0.8 : 0.55) * qty);
      }
      upd({ res, trades: g.trades + 1 });
      sfx('coin');
      checkMissions();
    },
    diplo: (k, a) => {
      const g = get().game;
      const act = DIPLO_ACTIONS.find((x) => x.id === a);
      const kd = KINGDOMS.find((x) => x.id === k);
      if (!act || !kd || kd.minCh > g.chapter) { get().toast('اقدام دیپلماتیک در دسترس نیست', 'warn'); return null; }
      const rel = g.relations[k] ?? 10;
      if (g.res.silver < act.cost) { sfx('error'); get().toast('نقره کافی نیست', 'warn'); return null; }
      if (a === 'pact' && rel < 25) { sfx('error'); get().toast('روابط کافی نیست (≥ ۲۵)', 'warn'); return null; }
      if (a === 'pact' && g.flags[`diplo:${k}:pact`]) { get().toast('پیمان پیشتر بسته شده', 'info'); return null; }
      upd({
        res: { ...g.res, silver: g.res.silver - act.cost },
        relations: { ...g.relations, [k]: Math.min(100, rel + act.rel) },
        flags: { ...g.flags, [`diplo:${k}:${a}`]: true },
      });
      sfx('page');
      checkMissions();
      return a === 'envoy' ? kd.envoy.text : a === 'pact' ? 'پیمان بازرگانی بسته شد؛ هر فصل ۵ نقره‌ی اضافه می‌رسد.' : 'هدیه پذیرفته شد و روابط بهتر شد.';
    },
    setTax: (t) => { upd({ tax: t }); checkMissions(); },
    provinceAction: (id, a) => {
      const g = get().game;
      const province = PROVINCES.find((p) => p.id === id);
      if (!province || province.minCh > g.chapter || (a !== 'agent' && a !== 'rites')) { get().toast('استان یا اقدام معتبر نیست', 'warn'); return; }
      const cost: Partial<Record<Res, number>> = a === 'agent' ? { silver: 15 } : { silver: 10, food: 10 };
      const res = { ...g.res };
      for (const [k, v] of Object.entries(cost)) if (res[k as Res] < (v as number)) { sfx('error'); get().toast('منابع کافی نیست', 'warn'); return; }
      for (const [k, v] of Object.entries(cost)) res[k as Res] -= v as number;
      upd({ res, loyalty: { ...g.loyalty, [id]: Math.min(100, (g.loyalty[id] ?? 50) + (a === 'agent' ? 10 : 8)) } });
      sfx('click');
      checkMissions();
    },
    endSeason: () => {
      const g = get().game;
      const res = { ...g.res };
      const log: string[] = [];
      BUILDINGS.forEach((b) => {
        const n = g.buildings[b.id] || 0;
        Object.entries(b.prod).forEach(([k, v]) => { res[k as Res] += (v as number) * n; });
      });
      let provIncome = 0;
      activeProvinces(g).forEach((p) => {
        const mult = 0.5 + (g.loyalty[p.id] ?? 50) / 100;
        Object.entries(p.income).forEach(([k, v]) => { res[k as Res] += Math.round((v as number) * mult); });
        provIncome += (p.income.silver || 0) * mult;
      });
      const pacts = Object.keys(g.flags).filter((f) => /^diplo:.+:pact$/.test(f)).length;
      res.silver += pacts * 5;
      const army = armyTotal(g);
      res.silver += Math.round(g.pop * [0.04, 0.08, 0.12][g.tax]);
      res.silver -= Math.round(army * 0.2);
      res.food -= Math.round(g.pop * 0.4 + army * 0.4);
      const spoil = Math.max(0, 0.05 - 0.015 * (g.buildings.granary || 0));
      res.food = Math.round(res.food * (1 - spoil));
      let pop = g.pop;
      if (res.food < 0) { res.food = 0; pop = Math.max(20, pop - 3); log.push('قحطی: جمعیت کاهش یافت'); }
      else if (pop < popCap(g)) { pop = Math.min(popCap(g), pop + 4); log.push('جمعیت رشد کرد'); }
      if (res.silver < 0) { res.silver = 0; log.push('خزانه تهی شد'); }
      const loyalty: Record<string, number> = {};
      Object.entries(g.loyalty).forEach(([k, v]) => { loyalty[k] = Math.max(0, v - 2); });
      upd({ res, pop, loyalty, seasons: g.seasons + 1, log: [`فصل ${g.seasons + 1}: ` + (log.join('؛ ') || 'آرام'), ...g.log].slice(0, 8) });
      sfx('page');
      get().toast(`فصل ${g.seasons + 1} گذشت — نقره: ${res.silver} · خوراک: ${res.food}`, 'info');
      checkMissions();
    },
    strategyDone: (id, stars, reward) => {
      const g = get().game;
      if (g.flags['strat:' + id]) { get().toast('نتیجه‌ی این سناریو پیشتر ثبت شده است', 'info'); return; }
      const safeStars = Math.max(1, Math.min(3, Math.floor(stars) || 1));
      const safeReward = Math.max(0, Math.min(10000, Math.floor(reward) || 0));
      upd({ flags: { ...g.flags, ['strat:' + id]: true }, res: { ...g.res, silver: g.res.silver + safeReward } });
      get().toast(`سناریو کامل شد — ${safeStars} از ۳ ستاره · +${safeReward} ${RES_FA.silver}`, 'ok');
      checkMissions();
    },
    completeChapter: () => {
      const g = get().game;
      const n = g.chapter;
      const completed = g.completed.includes(n) ? g.completed : [...g.completed, n];
      upd({ completed, unlocked: Math.max(g.unlocked, Math.min(10, n + 1)) });
      get().save('auto');
    },
    markIntro: (n) => {
      const g = get().game;
      if (!g.introSeen.includes(n)) upd({ introSeen: [...g.introSeen, n] });
    },
    save: (slot) => {
      localStorage.setItem(saveKey(slot), JSON.stringify({ t: Date.now(), game: get().game }));
      if (slot !== 'auto') get().toast(`ذخیره شد (اسلات ${slot})`, 'ok');
    },
    load: (slot) => {
      const d = readSave(slot);
      if (!d) return false;
      if (!d || !d.game || typeof d.game !== 'object') return false;
      const fresh = newGameData();
      const saved = d.game as Partial<GameData>;
      const game: GameData = {
        ...fresh, ...saved,
        chapter: Math.max(1, Math.min(10, Math.floor(Number(saved.chapter) || 1))),
        unlocked: Math.max(1, Math.min(10, Math.floor(Number(saved.unlocked) || 1))),
        completed: Array.isArray(saved.completed) ? saved.completed.filter((n) => Number.isInteger(n) && n >= 1 && n <= 10) : [],
        flags: saved.flags && typeof saved.flags === 'object' ? saved.flags : {},
        claimed: Array.isArray(saved.claimed) ? saved.claimed : [],
        inventory: Array.isArray(saved.inventory) ? saved.inventory : [],
        res: { ...fresh.res, ...(saved.res || {}) },
        army: { ...fresh.army, ...(saved.army || {}) },
        buildings: saved.buildings && typeof saved.buildings === 'object' ? saved.buildings : {},
        relations: saved.relations && typeof saved.relations === 'object' ? saved.relations : {},
        loyalty: saved.loyalty && typeof saved.loyalty === 'object' ? saved.loyalty : {},
        base: saved.base && typeof saved.base === 'object' ? saved.base : {},
        introSeen: Array.isArray(saved.introSeen) ? saved.introSeen : [],
        log: Array.isArray(saved.log) ? saved.log : [],
      };
      set({ game, hasStarted: true });
      get().save('auto');
      return true;
    },
  };
});

export { RES_FA };

if (typeof window !== 'undefined') (window as unknown as { __cyrus: typeof useStore }).__cyrus = useStore;
