import { module, test } from 'qunit';
import { settled } from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import Component from '@glimmer/component';
import { service } from '@ember/service';
import { mountIonic, createIonicOwner, toArgs } from '#src/standalone/index.ts';
import IonButton from '#src/components/routing/ion-button.gts';
import { IonLabel } from '#src/components/generated/index.ts';

class Session {
  @tracked user = 'ana';
}

class Greeting extends Component<{ Args: { title: string } }> {
  @service declare session: Session;
  <template>
    <IonLabel class="title">{{@title}}</IonLabel>
    <IonButton class="user">{{this.session.user}}</IonButton>
  </template>
}

class State {
  @tracked title = 'Hola';
}

module('Integration | standalone | mountIonic', function (hooks) {
  let host: HTMLElement;
  hooks.beforeEach(() => {
    host = document.createElement('div');
    document.body.append(host);
  });
  hooks.afterEach(() => host.remove());

  test('renders Ionic components with services from a minimal owner, no Ember app', async function (assert) {
    const owner = createIonicOwner({ services: { session: Session } });
    const state = new State();
    const app = mountIonic(Greeting, { into: host, owner, args: { get title() { return state.title; } } });
    await settled();
    assert.dom('.title', host).hasText('Hola');
    assert.dom('ion-button.user', host).hasText('ana');
    state.title = 'Qué onda';
    (owner.lookup('service:session') as Session).user = 'beto';
    await settled();
    assert.dom('.title', host).hasText('Qué onda', 'getter args are reactive');
    assert.dom('ion-button.user', host).hasText('beto', 'services are reactive');
    app.destroy();
    await settled();
    assert.strictEqual(host.innerHTML.trim(), '', 'destroy empties the host');
    assert.false(owner.isDestroyed, 'a caller-owned owner survives');
    owner.destroy();
  });

  test('two mounts share one owner (and its services)', async function (assert) {
    const owner = createIonicOwner({ services: { session: Session } });
    const other = document.createElement('div');
    document.body.append(other);
    const a = mountIonic(Greeting, { into: host, owner, args: { title: 'a' } });
    const b = mountIonic(Greeting, { into: other, owner, args: { title: 'b' } });
    (owner.lookup('service:session') as Session).user = 'shared';
    await settled();
    assert.dom('ion-button.user', host).hasText('shared');
    assert.dom('ion-button.user', other).hasText('shared');
    a.destroy();
    b.destroy();
    other.remove();
    owner.destroy();
  });

  test('a mount without an owner creates and destroys its own', async function (assert) {
    const app = mountIonic(IonLabel, { into: host, args: {} });
    await settled();
    assert.dom('ion-label', host).exists();
    app.destroy();
    assert.true((app.owner as { isDestroyed: boolean }).isDestroyed);
  });

  test('toArgs: thunks and class instances become reactive getters', async function (assert) {
    const state = new State();
    const fromThunk = toArgs(() => ({ title: state.title }));
    const fromInstance = toArgs(state as unknown as Record<string, unknown>);
    assert.strictEqual(fromThunk['title'], 'Hola');
    assert.strictEqual(fromInstance['title'], 'Hola');
    state.title = 'Adiós';
    assert.strictEqual(fromThunk['title'], 'Adiós');
    assert.strictEqual(fromInstance['title'], 'Adiós');
    const app = mountIonic(Greeting, {
      into: host,
      owner: createIonicOwner({ services: { session: Session } }),
      args: state as unknown as Record<string, unknown>,
    });
    await settled();
    assert.dom('.title', host).hasText('Adiós', 'a class instance works through toArgs');
    app.destroy();
  });
});
