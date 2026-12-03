import { module, test } from 'qunit';
import type { RenderingTestContext } from '@ember/test-helpers';
import { setupRenderingTest } from 'ember-qunit';
import { click, render, settled, waitUntil } from '@ember/test-helpers';
import { hash } from '@ember/helper';
import type { TOC } from '@ember/component/template-only';
import { modifier } from 'ember-modifier';
import { getOwner } from '@ember/owner';
import type { AnimationBuilder } from '@ionic/core/components';
import IonBackButton from '#src/components/ion-back-button.gts';
import IonNav from '#src/components/ion-nav.gts';
import IonRouterOutlet from '#src/components/ion-router-outlet.gts';
import { defaultNavContext, setNavContext } from '#src/nav/nav-context.ts';

function routerContext(owner: object, calls: unknown[][]): void {
  setNavContext(owner, {
    ...defaultNavContext,
    hasIonicRouter: () => true,
    goBack: (...args: unknown[]) => calls.push(args),
  });
}

const BackPage: TOC<{ Args: { name: string } }> = <template>
  <IonBackButton id="back-{{@name}}" /><p id="page-{{@name}}">{{@name}}</p>
</template>;

module('Integration | IonBackButton', function (hooks) {
  setupRenderingTest(hooks);

  test('with an Ionic router it calls goBack(defaultHref, routerAnimation) and stops the click', async function (this: RenderingTestContext, assert) {
    const calls: unknown[][] = [];
    routerContext(getOwner(this)!, calls);
    const animation: AnimationBuilder = () => undefined as never;
    let bubbled = 0;
    const parentClick = modifier((el: HTMLElement) => {
      const listener = () => bubbled++;
      el.addEventListener('click', listener);
      return () => el.removeEventListener('click', listener);
    });
    await render(
      <template>
        <div {{parentClick}}>
          <IonBackButton @defaultHref="/home" @routerAnimation={{animation}} />
        </div>
      </template>,
    );
    await click('ion-back-button');
    assert.deepEqual(calls, [['/home', animation]]);
    assert.strictEqual(bubbled, 0, 'stopPropagation, as in React');
  });

  test('inside ion-nav it leaves the router alone and core pops the nav', async function (this: RenderingTestContext, assert) {
    const calls: unknown[][] = [];
    routerContext(getOwner(this)!, calls);
    let nav: HTMLIonNavElement | undefined;
    const setNav = modifier((el: HTMLIonNavElement) => {
      nav = el;
    });
    await render(
      <template>
        <IonNav @root={{BackPage}} @rootParams={{hash name="one"}} {{setNav}} />
      </template>,
    );
    await waitUntil(() => document.querySelector('#page-one'), {
      timeout: 5000,
    });
    await nav!.push(BackPage, { name: 'two' });
    await waitUntil(() => document.querySelector('#page-two'), {
      timeout: 5000,
    });
    await settled();

    await click('#back-two');
    await waitUntil(() => !document.querySelector('#page-two'), {
      timeout: 5000,
    });
    assert.deepEqual(calls, [], 'goBack is not called');
    assert.dom('#page-one').exists();
  });

  test('without a router and without defaultHref it does nothing', async function (this: RenderingTestContext, assert) {
    const url = window.location.href;
    await render(<template><IonBackButton /></template>);
    await click('ion-back-button');
    assert.strictEqual(window.location.href, url);
  });
});

module('Integration | IonRouterOutlet (plain)', function (hooks) {
  setupRenderingTest(hooks);

  test('renders ion-router-outlet with args as properties and ignores @ionPage', async function (this: RenderingTestContext, assert) {
    await render(
      <template>
        <IonRouterOutlet
          @swipeGesture={{false}}
          @ionPage={{true}}
          id="outlet"
        ><p>child</p></IonRouterOutlet>
      </template>,
    );
    const el = this.element.querySelector(
      'ion-router-outlet',
    ) as HTMLIonRouterOutletElement & { ionPage?: unknown };
    assert.dom(el).hasAttribute('id', 'outlet');
    assert.false(el.swipeGesture);
    assert.strictEqual(el.ionPage, undefined);
    assert.dom('ion-router-outlet p').hasText('child');
  });
});
