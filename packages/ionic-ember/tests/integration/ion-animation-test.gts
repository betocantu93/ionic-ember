import { module, test } from 'qunit';
import type { RenderingTestContext } from '@ember/test-helpers';
import { setupRenderingTest } from 'ember-qunit';
import { render, settled, waitUntil } from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import { hash } from '@ember/helper';
import type { Animation } from '@ionic/core/components';
import ionAnimation from '#src/modifiers/ion-animation.ts';

class State {
  @tracked play = false;
  @tracked duration = 20;
  @tracked show = true;
}

module('Integration | ionAnimation (CreateAnimation)', function (hooks) {
  setupRenderingTest(hooks);

  test('configures an animation on the element and plays it when play turns true', async function (this: RenderingTestContext, assert) {
    const s = new State();
    let animation: Animation | undefined;
    const register = (a: Animation) => (animation = a);
    let finished = 0;
    const onFinish = { callback: () => finished++ };
    await render(
      <template>
        {{#if s.show}}
          <div
            id="box"
            {{ionAnimation
              id="fade"
              duration=s.duration
              easing="linear"
              fromTo=(hash property="opacity" fromValue="0" toValue="1")
              onFinish=onFinish
              play=s.play
              register=register
            }}
          ></div>
        {{/if}}
      </template>,
    );
    assert.ok(animation, 'register receives the animation');
    assert.strictEqual(animation!.id, 'fade');
    assert.strictEqual(
      animation!.elements[0],
      this.element.querySelector('#box'),
    );
    assert.strictEqual(animation!.getDuration(), 20);
    assert.strictEqual(animation!.getEasing(), 'linear');
    assert.deepEqual(
      animation!.getKeyframes().map((k) => [k.offset, k['opacity'] as unknown]),
      [
        [0, '0'],
        [1, '1'],
      ],
    );
    assert.strictEqual(finished, 0, 'not played before play is true');

    s.duration = 10;
    await settled();
    assert.strictEqual(
      animation!.getDuration(),
      10,
      'changed args are applied',
    );

    s.play = true;
    await settled();
    await waitUntil(() => finished > 0, { timeout: 5000 });
    assert.strictEqual(finished, 1, 'played once');

    const destroySpy = animation!.destroy.bind(animation);
    let destroyed = 0;
    animation!.destroy = (...args: Parameters<Animation['destroy']>) => {
      destroyed++;
      return destroySpy(...args);
    };
    s.show = false;
    await settled();
    assert.strictEqual(
      destroyed,
      1,
      'the animation is destroyed with the element',
    );
  });
});
