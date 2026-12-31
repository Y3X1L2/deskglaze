// Use the same envelope, lifetime and key format as DeskGlaze's verifier.
import { readFileSync, existsSync, writeFileSync } from 'node:fs';
import { loadKey, pubHex, open, seal, next, body } from '../release/lib/seal.mjs';
import { sha, ver, cmp } from '../release/lib/util.mjs';
import assert from 'node:assert/strict';

const now = Math.floor(Date.now() / 1000);
const key = loadKey(process.env.APP_SIGNING_KEY.trim());
const keys = { 'fork-01': pubHex(key) };
assert(readFileSync('release.conf', 'utf8').split(/\r?\n/).includes('app_key=fork-01:' + keys['fork-01']));
const prev = existsSync('previous.json')
  ? open('app', keys, readFileSync('previous.json','utf8'), now).doc : null;
let content;
if (process.argv[2] === 'renew') {
  assert(prev);
  content = body(prev);
} else {
  const version = process.argv[2];
  assert(ver(version) && (!prev || cmp(version, prev.version) > 0), 'Only publish newer versions');
  const tag = 'v' + version;
  const assets = {};
  const release = JSON.parse(readFileSync('release-assets.json','utf8'));
  assert.equal(release.tag_name, tag);
  assert(!release.draft && !release.prerelease);
  for (const arch of ['x64','arm64']) {
    const name = 'DeskGlaze-' + tag + '-' + arch + '.zip';
    const data = readFileSync('zips/' + name);
    const sha256 = sha(data);
    const file = release.assets.find(x => x.name === name);
    assert(data.length > 0 && data.length <= 16*1024*1024);
    assert.equal(file.size, data.length);
    assert.equal(file.digest, 'sha256:' + sha256);
    assets[arch] = { name, size: data.length, sha256 };
  }
  const revoked = prev?.revoked ?? [];
  assert(!revoked.includes(version));
  content = {version, tag, notes: ['DeskGlaze ' + tag + ' · Y3X1L2 定制版', '保留面板透明度与顶栏渐变滑块。'], assets, revoked};
}
const doc = next('app', prev, content, now, (prev?.serial ?? 0)+1);
if (doc) {
  const signed = seal('app','fork-01',doc,key);
  assert.deepEqual(open('app',keys,signed,now).doc,doc);
  writeFileSync('app-v1.json', signed);
  console.log('Signed', doc.tag, 'serial', doc.serial);
} else console.log('No renewal needed');
