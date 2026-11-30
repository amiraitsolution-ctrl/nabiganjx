import { cp, mkdir, access } from 'node:fs/promises';
await mkdir('www', { recursive: true });
const entries = ['index.html', 'assets', 'pages', 'images', 'manifest.webmanifest', 'sw.js'];
for (const entry of entries) {
  try {
    await access(entry);
    await cp(entry, `www/${entry}`, { recursive: true, force: true });
  } catch {}
}
console.log('Nabiganj X web files copied to www/.');