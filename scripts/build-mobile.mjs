import { cp, mkdir, rm } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const projectRoot = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const webDir = path.join(projectRoot, 'www');
const excluded = new Set([
  '.git',
  '.github',
  'node_modules',
  'www',
  'android',
  'ios',
  'scripts',
  'package.json',
  'package-lock.json',
  'capacitor.config.json',
  'MOBILE_APP_SETUP.md',
]);

await rm(webDir, { recursive: true, force: true });
await mkdir(webDir, { recursive: true });
await cp(projectRoot, webDir, {
  recursive: true,
  filter(source) {
    const relative = path.relative(projectRoot, source);
    if (!relative) return true;
    const firstSegment = relative.split(path.sep)[0];
    return !excluded.has(firstSegment) && !relative.endsWith('.DS_Store');
  },
});
console.log('Nabiganj X web assets copied to www/ for Capacitor.');
