import {test} from 'node:test';import assert from 'node:assert/strict';import {inspectImage} from '../app/lib/image.ts';
test('rejects SVG, non-images and incomplete files',()=>{for(const s of ['<svg onload="evil"/>','not an image','GIF89a'])assert.throws(()=>inspectImage(new TextEncoder().encode(s)))});
test('reads PNG dimensions and rejects megapixel bombs',()=>{const b=new Uint8Array(40);b.set([137,80,78,71,13,10,26,10]);b.set([73,72,68,82],12);const v=new DataView(b.buffer);v.setUint32(8,13);v.setUint32(16,800);v.setUint32(20,600);assert.equal(inspectImage(b).width,800);v.setUint32(16,100000);assert.throws(()=>inspectImage(b))});
test('rejects oversized files',()=>assert.throws(()=>inspectImage(new Uint8Array(10485761))));
