import { module, test } from 'qunit';
// From the package entry: `createDebugLogger` is public API, as in @ionic/react.
import { createDebugLogger, type DebugLogger } from '#src/index.ts';

type IonicWindow = { Ionic?: unknown };

/** Core swaps `Ionic.config` for a `Config` instance in `initialize()`, so a `get` stub is enough here. */
function setLogLevel(logLevel?: string): void {
  (window as unknown as IonicWindow).Ionic = {
    config: {
      get: (key: string) => (key === 'logLevel' ? logLevel : undefined),
    },
  };
}

interface Context {
  debug: DebugLogger;
  logs: unknown[][];
}

function setupDebug(hooks: NestedHooks): void {
  let originalLog: typeof console.log;
  let originalIonic: unknown;

  hooks.beforeEach(function (this: Context) {
    // The test app initialized Ionic; put its global back after each test.
    originalIonic = (window as unknown as IonicWindow).Ionic;
    originalLog = console.log;
    this.logs = [];
    console.log = (...args: unknown[]) => {
      this.logs.push(args);
    };
    delete (window as unknown as IonicWindow).Ionic;
    this.debug = createDebugLogger('react-router');
  });

  hooks.afterEach(function () {
    console.log = originalLog;
    (window as unknown as IonicWindow).Ionic = originalIonic;
  });
}

module('debug | debug logging', function (hooks) {
  setupDebug(hooks);

  module('gating', function () {
    test('should stay silent before Ionic has initialized', function (this: Context, assert) {
      this.debug('SomeEvent');

      assert.strictEqual(this.logs.length, 0);
    });

    test('should stay silent at the default log level', function (this: Context, assert) {
      setLogLevel(undefined);

      this.debug('SomeEvent');

      assert.strictEqual(this.logs.length, 0);
    });

    test('should stay silent at log levels below DEBUG', function (this: Context, assert) {
      ['OFF', 'ERROR', 'WARN'].forEach((logLevel) => {
        setLogLevel(logLevel);

        this.debug('SomeEvent');

        assert.strictEqual(this.logs.length, 0, logLevel);
      });
    });

    test('should log at the DEBUG log level', function (this: Context, assert) {
      setLogLevel('DEBUG');

      this.debug('SomeEvent');

      assert.true(this.logs.length > 0);
    });

    test('should accept a log level in any casing, since query parameters are raw strings', function (this: Context, assert) {
      setLogLevel('debug');

      this.debug('SomeEvent');

      assert.true(this.logs.length > 0);
    });

    test('should track the log level changing after the logger is created', function (this: Context, assert) {
      setLogLevel('WARN');
      this.debug('SomeEvent');
      assert.strictEqual(this.logs.length, 0);

      setLogLevel('DEBUG');
      this.debug('SomeEvent');
      assert.true(this.logs.length > 0);
    });
  });

  module('output', function () {
    test('should not build a payload while disabled', function (this: Context, assert) {
      let calls = 0;
      const getData = () => {
        calls++;
        return { some: 'data' };
      };

      this.debug('SomeEvent', getData);

      assert.strictEqual(calls, 0);
    });

    test('should log a namespaced event with its serialized payload', function (this: Context, assert) {
      setLogLevel('DEBUG');

      this.debug('SomeEvent', () => ({ some: 'data' }));

      assert.deepEqual(this.logs, [
        ['[Ionic Debug]: [react-router] - SomeEvent', '{"some":"data"}'],
      ]);
    });

    test('should log events that carry no payload', function (this: Context, assert) {
      setLogLevel('DEBUG');

      this.debug('SomeEvent');

      assert.deepEqual(this.logs, [
        ['[Ionic Debug]: [react-router] - SomeEvent'],
      ]);
    });

    test('should keep logging when a payload cannot be serialized', function (this: Context, assert) {
      setLogLevel('DEBUG');
      const circular: Record<string, unknown> = {};
      circular['self'] = circular;

      this.debug('SomeEvent', () => circular);

      assert.deepEqual(this.logs, [
        [
          '[Ionic Debug]: [react-router] - SomeEvent',
          '[unserializable payload]',
        ],
      ]);
    });
  });
});
