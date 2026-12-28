import type { Kind, Line, NpcLine } from './types';

export const N = (text: string, face?: string, anim?: string): Line => ({ who: 'narr', text, kind: 'narr', face, anim });
export const L = (who: string, kind: Kind, text: string, face?: string, anim?: string): Line => ({ who, kind, text, face, anim });
export const P = (text: string): NpcLine => ({ text, kind: 'recon' });
