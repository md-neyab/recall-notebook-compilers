// box(list of [name in the box, file or bytes]) -> bytes. See openBox in runtime/compiler.js.
import { readFileSync } from 'node:fs';
export function box(items) {
  const files = items.map(([name, body]) => [name, typeof body === 'string' ? readFileSync(body) : body]);
  const list = Buffer.from(JSON.stringify(files.map(([name, body]) => [name, body.length])));
  const head = Buffer.alloc(4);
  head.writeUInt32LE(list.length);
  return Buffer.concat([head, list, ...files.map(([, body]) => body)]);
}
