import type { ReactNode } from 'react';
import { CLS_FA } from '../data/types';
import type { Cls, Kind } from '../data/types';
import { KIND_FA } from '../data/types';
import { sfx } from '../audio';

export const CLS_STYLE: Record<Cls, string> = {
  documented: 'bg-emerald-900/60 text-emerald-200 border-emerald-500/50',
  reported: 'bg-amber-900/60 text-amber-200 border-amber-500/50',
  disputed: 'bg-orange-900/60 text-orange-200 border-orange-500/60',
  unknown: 'bg-slate-700/60 text-slate-200 border-slate-400/50',
};
export const KIND_STYLE: Record<Kind, string> = {
  doc: 'bg-emerald-900/60 text-emerald-200 border-emerald-500/50',
  rep: 'bg-amber-900/60 text-amber-200 border-amber-500/50',
  recon: 'bg-fuchsia-900/50 text-fuchsia-200 border-fuchsia-400/50',
  narr: 'bg-slate-700/60 text-slate-200 border-slate-400/50',
};

export function ClsTag({ c }: { c: Cls }) {
  return <span className={`inline-block rounded border px-2 py-0.5 text-[.72rem] ${CLS_STYLE[c]}`}>{CLS_FA[c]}</span>;
}
export function KindTag({ k }: { k: Kind }) {
  return <span className={`inline-block rounded border px-2 py-0.5 text-[.72rem] ${KIND_STYLE[k]}`}>{KIND_FA[k]}</span>;
}

export function Modal({ children, onClose, wide, z = 50 }: { children: ReactNode; onClose?: () => void; wide?: boolean; z?: number }) {
  return (
    <div className="fixed inset-0 flex items-center justify-center p-3 fade-in" style={{ zIndex: z, background: 'rgba(4,3,10,.72)' }} onMouseDown={(e) => { if (e.target === e.currentTarget) onClose?.(); }}>
      <div className={`glass rounded-lg w-full ${wide ? 'max-w-5xl' : 'max-w-xl'} max-h-[92vh] overflow-hidden flex flex-col rise-in`}>{children}</div>
    </div>
  );
}

export function PageShell({ title, sub, onBack, children, footer }: { title: string; sub?: string; onBack: () => void; children: ReactNode; footer?: ReactNode }) {
  return (
    <div className="absolute inset-0 flex flex-col" style={{ background: 'radial-gradient(ellipse at 50% 0%, #2a1f45 0%, #0d0a18 55%, #07050d 100%)' }}>
      <div className="absolute inset-0 opacity-[.06] pointer-events-none" style={{ backgroundImage: 'repeating-linear-gradient(45deg,#e0b866 0 1px,transparent 1px 22px)' }} />
      <header className="relative flex items-center justify-between gap-4 px-5 md:px-10 py-4 border-b border-[rgba(224,184,102,.25)]">
        <div>
          <h1 className="font-display text-3xl md:text-4xl gold-text leading-tight">{title}</h1>
          {sub && <p className="text-sm text-[#bfae85] mt-1">{sub}</p>}
        </div>
        <button className="btn" onClick={() => { sfx('click'); onBack(); }}>← بازگشت</button>
      </header>
      <main className="relative flex-1 overflow-y-auto scroll px-5 md:px-10 py-6">{children}</main>
      {footer}
    </div>
  );
}

export const fa = (n: number | string) => String(n).replace(/\d/g, (d) => '۰۱۲۳۴۵۶۷۸۹'[+d]);
