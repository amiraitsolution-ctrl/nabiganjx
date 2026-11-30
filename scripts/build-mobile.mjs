import { cp, mkdir, readdir, rm } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const projectRoot = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const webDir = path.join(projectRoot, 'www');
const excluded = new Set([
  '.git',
  '.github',
  '.gitignore',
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

for (const entry of await readdir(projectRoot)) {
  if (excluded.has(entry) || entry === '.DS_Store') continue;
  await cp(
    path.join(projectRoot, entry),
    path.join(webDir, entry),
    { recursive: true }
  );
}

console.log('Nabiganj X web assets copied to www/ for Capacitor.');
