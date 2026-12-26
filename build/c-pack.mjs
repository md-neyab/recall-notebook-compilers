// The C and C++ pack: node build/c-pack.mjs ROOT (the folder with usr/) LLVM (llvm.wasm)
// The box "system" is for both, "cpp" holds the C++ headers, libraries and all.pch.
import { readdirSync, readFileSync, writeFileSync, copyFileSync } from 'node:fs';
import { box } from './box.mjs'; import { open } from '../tests/browser.mjs';
const [root, llvm] = process.argv.slice(2), packs = new URL('../packs/c/', import.meta.url).pathname;
const all = (folder) => readdirSync(`${root}/${folder}`, { withFileTypes: true }).flatMap((e) => (e.isDirectory() ? all(`${folder}/${e.name}`) : [`${folder}/${e.name}`]));
const files = all('usr').filter((f) => !/\.(cppm|modulemap)$/.test(f)), cpp = (f) => /c\+\+|libunwind/.test(f);
if (llvm) copyFileSync(llvm, packs + 'llvm.wasm');
writeFileSync(packs + 'system.box', box(files.filter((f) => !cpp(f)).map((f) => [f, `${root}/${f}`])));
const system = files.filter(cpp).map((f) => [f, `${root}/${f}`]);
// First without all.pch: the compiler of the pack makes it itself, so the two always fit.
writeFileSync(packs + 'cpp.box', box(system));
const { page, close } = await open();
const pch = await page.evaluate(() => new Promise((done) => {
  const w = new Worker('runtime/compiler.js');
  w.onmessage = async ({ data }) => {
    if (data.loaded) return w.postMessage({ type: 'pch', id: 2, language: 'cpp' });
    if (!data.wasm) return done({ broken: data.broken });
    const bytes = new Uint8Array(data.wasm); let text = '';
    for (let i = 0; i < bytes.length; i += 32768) text += String.fromCharCode(...bytes.subarray(i, i + 32768));
    done({ ms: data.ms, mb: data.mb, body: btoa(text) });
  };
  w.postMessage({ type: 'load', id: 1, language: 'cpp', base: new URL('packs/', location.href).href });
}));
await close();
if (!pch.body) throw new Error(pch.broken);
console.log('all.pch', pch.ms, 'ms', pch.mb, 'MB of memory');
writeFileSync(packs + 'cpp.box', box([...system, ['usr/lib/all.pch', Buffer.from(pch.body, 'base64')]]));
