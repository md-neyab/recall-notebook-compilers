// Makes what goes to the download host: node build/release.mjs OUT
// Every file is packed with Brotli and cut into parts of at most 8 MB. files.json tells the
// app the parts, sizes and SHA-256. A part has its hash in its name, so it never changes.
import { createHash } from 'node:crypto';
import { mkdirSync, readFileSync, writeFileSync, existsSync } from 'node:fs';
import { brotliCompressSync, constants } from 'node:zlib';
const out = process.argv[2], packs = new URL('../packs/', import.meta.url).pathname, PART = 8 << 20;
const SETS = {
  c: { languages: ['c', 'cpp'], files: ['c/llvm.wasm', 'c/system.box', 'c/cpp.box'] },
  go: { languages: ['go'], files: ['go/compile.wasm', 'go/link.wasm', 'go/std.box'] },
  java: { languages: ['java'], files: ['java/compiler.wasm', 'java/sdk.bin', 'java/runtime.bin'] },
};
const sha = (bytes) => createHash('sha256').update(bytes).digest('hex');
mkdirSync(out + '/parts', { recursive: true });
const sets = {};
for (const [name, set] of Object.entries(SETS)) {
  if (!set.files.every((file) => existsSync(packs + file))) { console.log('no', name); continue; }
  const files = set.files.map((path) => {
    const raw = readFileSync(packs + path), kept = `/tmp/br-${sha(raw).slice(0, 20)}`;
    if (!existsSync(kept)) writeFileSync(kept, brotliCompressSync(raw, { params: { [constants.BROTLI_PARAM_QUALITY]: Number(process.env.Q || 11), [constants.BROTLI_PARAM_LGWIN]: 24, [constants.BROTLI_PARAM_SIZE_HINT]: raw.length } }));
    const packed = readFileSync(kept), parts = [];
    for (let at = 0; at < packed.length; at += PART) {
      const body = packed.subarray(at, at + PART), hash = sha(body), url = `parts/${hash.slice(0, 24)}.bin`;
      writeFileSync(`${out}/${url}`, body);
      parts.push({ url, size: body.length, sha256: hash });
    }
    return { path, size: raw.length, sha256: sha(raw), parts };
  });
  const sum = (list, key) => list.reduce((total, item) => total + item[key], 0);
  sets[name] = { languages: set.languages, download: sum(files.flatMap((file) => file.parts), 'size'), disk: sum(files, 'size'), files };
  console.log(name, 'download', (sets[name].download / 1e6).toFixed(1), 'MB, on the phone', (sets[name].disk / 1e6).toFixed(1), 'MB,', files.flatMap((f) => f.parts).length, 'parts');
}
const version = sha(Buffer.from(JSON.stringify(sets))).slice(0, 12);
writeFileSync(out + '/files.json', JSON.stringify({ version, sets }, null, 1));
