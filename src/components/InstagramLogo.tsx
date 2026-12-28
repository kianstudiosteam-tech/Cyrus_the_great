import { useId } from 'react';

// Instagram glyph in the official multicolour gradient (rounded square, white camera glyph, flash dot).
export default function InstagramLogo({ size = 40 }: { size?: number }) {
  const id = useId().replace(/:/g, '');
  return (
    <svg width={size} height={size} viewBox="0 0 100 100" role="img" aria-label="Instagram" style={{ display: 'block', flex: 'none' }}>
      <defs>
        <radialGradient id={`ga${id}`} cx="30" cy="107" r="100" gradientUnits="userSpaceOnUse">
          <stop offset="0" stopColor="#FFDD55" />
          <stop offset="0.1" stopColor="#FFDD55" />
          <stop offset="0.5" stopColor="#FF543E" />
          <stop offset="1" stopColor="#C837AB" />
        </radialGradient>
        <radialGradient id={`gb${id}`} cx="-17" cy="7" r="45" gradientTransform="translate(0 0)" gradientUnits="userSpaceOnUse">
          <stop offset="0" stopColor="#3771C8" />
          <stop offset="0.128" stopColor="#3771C8" />
          <stop offset="1" stopColor="#6600FF" stopOpacity="0" />
        </radialGradient>
      </defs>
      <rect width="100" height="100" rx="26" fill={`url(#ga${id})`} />
      <rect width="100" height="100" rx="26" fill={`url(#gb${id})`} />
      <rect x="20" y="20" width="60" height="60" rx="18" fill="none" stroke="#fff" strokeWidth="6.4" />
      <circle cx="50" cy="50" r="14.2" fill="none" stroke="#fff" strokeWidth="6.4" />
      <circle cx="69.2" cy="30.8" r="4.2" fill="#fff" />
    </svg>
  );
}
