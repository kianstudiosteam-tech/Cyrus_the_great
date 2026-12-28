export type Kind = 'doc' | 'rep' | 'recon' | 'narr';
export type Loc = 'persis' | 'ecbatana' | 'sardis' | 'babylon' | 'pasargadae' | 'steppe';
export type Mood = 'menu' | 'explore' | 'story' | 'tension' | 'ending';
export type Tod = 'dawn' | 'day' | 'dusk' | 'night';
export type Cls = 'documented' | 'reported' | 'disputed' | 'unknown';

export const KIND_FA: Record<Kind, string> = {
  doc: 'مستند (متن/سند بازمانده)',
  rep: 'روایت مورخان باستان',
  recon: 'بازسازی نمایشی (غیرتاریخی)',
  narr: 'روایت‌گر',
};
export const CLS_FA: Record<Cls, string> = {
  documented: 'مستند',
  reported: 'روایت مورخان باستان',
  disputed: 'محل اختلاف',
  unknown: 'ناشناخته',
};

export interface Line {
  who: string;
  text: string;
  kind: Kind;
  face?: string;
  anim?: string;
}
export interface Scene {
  id: string;
  title: string;
  loc: Loc;
  tod: Tod;
  music: Mood;
  dir: { camera: string; atmosphere: string; music: string; voice: string };
  lines: Line[];
}

export type Obj = { id: string; text: string } & (
  | { t: 'talk'; poi: string }
  | { t: 'visit'; poi: string }
  | { t: 'collect'; poi: string }
  | { t: 'build'; b: string; n: number }
  | { t: 'trade'; n: number }
  | { t: 'diplo'; k: string; a?: string }
  | { t: 'strategy'; s: string }
  | { t: 'seasons'; n: number }
  | { t: 'army'; n: number }
  | { t: 'stab'; n: number }
);

export interface Mission {
  id: string;
  title: string;
  desc: string;
  optional?: boolean;
  reward?: Partial<Record<'food' | 'wood' | 'stone' | 'silver', number>>;
  objectives: Obj[];
}

export interface NpcLine {
  text: string;
  kind: Kind;
}
export interface Poi {
  id: string;
  type: 'npc' | 'item' | 'place';
  name: string;
  role?: string;
  x: number; // 0..100
  y: number; // 0..100
  shape?: 'tomb' | 'columns' | 'gate' | 'walls' | 'ziggurat' | 'tent' | 'hall' | 'tower' | 'hut' | 'bridge';
  lines?: NpcLine[]; // npc variations (first = main conversation)
  item?: { name: string; desc: string; cls: Cls };
  info?: { text: string; cls: Cls };
}

export interface Chapter {
  num: number;
  fa: string;
  en: string;
  period: string;
  loc: Loc;
  mood: Mood;
  tod: Tod;
  summary: string;
  facts: { text: string; cls: Cls }[];
  intro: Scene;
  outro: Scene;
  pois: Poi[];
  missions: Mission[];
}
