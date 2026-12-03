import { module, test } from 'qunit';
import { getOwner } from '@ember/owner';
import { settled } from '@ember/test-helpers';
import { isDestroyed, registerDestructor } from '@ember/destroyable';
import { createIonicOwner } from '#src/standalone/owner.ts';

class Session {
  user = 'ana';
  ownerArg: unknown;
  constructor(ownerArg: unknown) {
    this.ownerArg = ownerArg;
  }
}

module('Unit | standalone owner', function () {
  test('register/lookup: classes are lazy singletons with an owner', function (assert) {
    const owner = createIonicOwner({ services: { session: Session } });
    assert.true(owner.hasRegistration('service:session'));
    const a = owner.lookup('service:session') as Session;
    const b = owner.lookup('service:session');
    assert.strictEqual(a, b, 'singleton');
    assert.strictEqual(getOwner(a), owner as never, 'owner is set');
    assert.strictEqual(a.ownerArg, owner, 'constructor receives the owner');
    owner.destroy();
  });

  test('an instance is registered as is', function (assert) {
    const value = { hello: 'world' };
    const owner = createIonicOwner({ services: { config: value } });
    assert.strictEqual(owner.lookup('service:config'), value);
    assert.strictEqual(owner.lookup('service:missing'), undefined);
    owner.destroy();
  });

  test('destroy destroys instantiated services', async function (assert) {
    let destroyed = 0;
    class Svc {
      constructor() {
        registerDestructor(this, () => destroyed++);
      }
    }
    const owner = createIonicOwner({ services: { svc: Svc } });
    const svc = owner.lookup('service:svc') as object;
    owner.destroy();
    await settled();
    assert.true(isDestroyed(svc));
    assert.strictEqual(destroyed, 1);
    assert.true(owner.isDestroyed);
  });

  test('factoryFor creates fresh instances', function (assert) {
    const owner = createIonicOwner();
    owner.register('model:thing', Session);
    const f = owner.factoryFor('model:thing')!;
    const x = f.create({ user: 'luis' }) as Session;
    assert.strictEqual(x.user, 'luis');
    assert.notStrictEqual(f.create(), x);
    owner.destroy();
  });
});
