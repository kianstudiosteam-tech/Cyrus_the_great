import { readFileSync, writeFileSync } from 'node:fs';

const path = 'android/app/src/main/AndroidManifest.xml';
const xml = readFileSync(path, 'utf8');
if (!xml.includes('android:name="androidx.core.app.CoreComponentFactory"') && !xml.includes('<application')) {
  throw new Error('Unexpected Android manifest; refusing to patch it.');
}
const patched = xml.replace(/<activity([^>]*android:name="\.MainActivity"[^>]*)>/, (match, attrs) => {
  const clean = attrs.replace(/\s+android:screenOrientation="[^"]*"/, '');
  return '<activity' + clean + ' android:screenOrientation="landscape">';
});
if (patched === xml && !/android:screenOrientation="landscape"/.test(xml)) {
  throw new Error('Could not locate MainActivity in Android manifest.');
}
writeFileSync(path, patched);
