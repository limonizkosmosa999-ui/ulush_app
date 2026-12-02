const assert = require('node:assert/strict');
const fs = require('node:fs');
const test = require('node:test');
const vm = require('node:vm');

const source = fs.readFileSync('web/flutter_bootstrap.js', 'utf8')
  .replace('{{flutter_js}}', '')
  .replace('{{flutter_build_config}}', '');

async function start({ registration = null, controller = null, fail = false } = {}) {
  const result = { loads: [], reloads: 0, failures: 0 };
  await vm.runInNewContext(source, {
    URL,
    document: { baseURI: 'https://example.test/app/' },
    navigator: { serviceWorker: {
      controller,
      getRegistration: async () => registration,
    } },
    window: {
      location: { reload: () => result.reloads++ },
      ulushStartupFailed: () => result.failures++,
    },
    console: { error: () => {} },
    _flutter: { loader: { load: async (options) => {
      result.loads.push(options);
      if (fail) throw new Error('test failure');
    } } },
  });
  return result;
}

test('starts with the local engine and does not register a worker', async () => {
  const result = await start();
  assert.equal(result.loads.length, 1);
  assert.equal(result.loads[0].config.canvasKitBaseUrl, 'https://example.test/app/canvaskit/');
  assert.equal(result.loads[0].serviceWorkerSettings, undefined);
  assert.equal(result.reloads, 0);
});

test('removes a controlling old Flutter worker and reloads once', async () => {
  const worker = { scriptURL: 'https://example.test/app/flutter_service_worker.js?v=old' };
  let removed = 0;
  const result = await start({
    controller: worker,
    registration: { active: worker, unregister: async () => { removed++; return true; } },
  });
  assert.equal(removed, 1);
  assert.equal(result.reloads, 1);
  assert.equal(result.loads.length, 0);
});

test('preserves unrelated workers', async () => {
  const worker = { scriptURL: 'https://example.test/app/other-worker.js' };
  let removed = 0;
  const result = await start({
    controller: worker,
    registration: { active: worker, unregister: async () => { removed++; return true; } },
  });
  assert.equal(removed, 0);
  assert.equal(result.reloads, 0);
  assert.equal(result.loads.length, 1);
});

test('reports loader failures', async () => {
  const result = await start({ fail: true });
  assert.equal(result.failures, 1);
});
