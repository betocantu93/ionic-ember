import { module, test } from 'qunit';
import { setupTest } from 'ember-qunit';
import { settled } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import { EmberDelegate, toArgs } from '#src/overlays/delegate.ts';
import { sharedOwner } from '#src/overlays/shared-owner.ts';
import {
  Greeting,
  OwnerProbe,
  destroyedGreetings,
  seenOwners,
} from '../helpers/overlay-components.gts';

class State {
  @tracked name = 'mundo';
}

module('Unit | EmberDelegate', function (hooks) {
  setupTest(hooks);

  let container: HTMLDivElement;
  hooks.beforeEach(function () {
    container = document.createElement('div');
    document.body.append(container);
    destroyedGreetings.length = 0;
    seenOwners.length = 0;
  });
  hooks.afterEach(function () {
    container.remove();
  });

  test('attach returns host with css classes', async function (this: TestContext, assert) {
    const delegate = EmberDelegate(this.owner);
    const host = await delegate.attachViewToDom(
      container,
      Greeting,
      { name: 'mundo' },
      ['ion-page', 'extra'],
    );
    assert.strictEqual(
      host.parentElement,
      container,
      'host is appended to the container',
    );
    assert.strictEqual(host.tagName, 'DIV');
    assert.ok(
      host.classList.contains('ion-page') && host.classList.contains('extra'),
      'css classes on the host',
    );
    assert.strictEqual(
      host.querySelector('.greeting')?.textContent?.trim(),
      'Hola mundo',
      'component rendered',
    );
    await delegate.removeViewFromDom(container, host);
  });

  test('getter args stay reactive', async function (this: TestContext, assert) {
    const state = new State();
    const delegate = EmberDelegate(this.owner);
    const host = await delegate.attachViewToDom(container, Greeting, {
      get name() {
        return state.name;
      },
      suffix: '!',
    });
    assert.strictEqual(host.textContent?.trim(), 'Hola mundo!');
    state.name = 'pariente';
    await settled();
    assert.strictEqual(
      host.textContent?.trim(),
      'Hola pariente!',
      'getter arg re-rendered',
    );
    await delegate.removeViewFromDom(container, host);
  });

  test('thunk args are re-evaluated per arg', async function (this: TestContext, assert) {
    const state = new State();
    const delegate = EmberDelegate(this.owner);
    const host = await delegate.attachViewToDom(container, Greeting, () => ({
      name: state.name,
      suffix: '?',
    }));
    assert.strictEqual(host.textContent?.trim(), 'Hola mundo?');
    state.name = 'compa';
    await settled();
    assert.strictEqual(host.textContent?.trim(), 'Hola compa?');
    await delegate.removeViewFromDom(container, host);
  });

  test('remove destroys and detaches', async function (this: TestContext, assert) {
    const delegate = EmberDelegate(this.owner);
    const host = await delegate.attachViewToDom(container, Greeting, {
      name: 'mundo',
    });
    await delegate.removeViewFromDom(container, host);
    await settled();
    assert.false(host.isConnected, 'host detached');
    assert.strictEqual(
      host.textContent?.trim(),
      '',
      'render result destroyed (host cleared)',
    );
    assert.strictEqual(destroyedGreetings.length, 1, 'component destroyed');
  });

  test('renders with the given owner, or the shared owner', async function (this: TestContext, assert) {
    const withOwner = EmberDelegate(this.owner);
    const a = await withOwner.attachViewToDom(container, OwnerProbe, {});
    const withoutOwner = EmberDelegate();
    const b = await withoutOwner.attachViewToDom(container, OwnerProbe, {});
    assert.strictEqual(seenOwners[0], this.owner, 'caller owner');
    assert.strictEqual(
      seenOwners[1],
      sharedOwner(),
      'page-wide owner without one',
    );
    await withOwner.removeViewFromDom(container, a);
    await withoutOwner.removeViewFromDom(container, b);
  });

  test('a tag name or an element is attached the way core does', async function (this: TestContext, assert) {
    const delegate = EmberDelegate(this.owner);
    const byTag = await delegate.attachViewToDom(
      container,
      'section',
      { title: 'hola' },
      ['a'],
    );
    assert.strictEqual(byTag.tagName, 'SECTION');
    assert.strictEqual(byTag.title, 'hola', 'props assigned');
    assert.ok(byTag.classList.contains('a'));
    const el = document.createElement('article');
    const byElement = await delegate.attachViewToDom(container, el, {});
    assert.strictEqual(byElement, el);
    assert.strictEqual(el.parentElement, container);
    await delegate.removeViewFromDom(container, byTag);
    await delegate.removeViewFromDom(container, byElement);
    assert.strictEqual(container.children.length, 0, 'both removed');
  });

  test('toArgs keeps getters and skips non-enumerable keys', function (assert) {
    const state = new State();
    const source = {
      get name() {
        return state.name;
      },
    };
    Object.defineProperty(source, 'hidden', { value: 1, enumerable: false });
    const args = toArgs(source);
    assert.deepEqual(Object.keys(args), ['name']);
    state.name = 'otro';
    assert.strictEqual(args['name'], 'otro');
  });
});
