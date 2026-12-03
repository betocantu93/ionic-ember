import { module, test } from 'qunit';
import type { RenderingTestContext } from '@ember/test-helpers';
import { setupRenderingTest } from 'ember-qunit';
import { render, rerender, settled } from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import { getOwner } from '@ember/owner';
import IonPage from '#src/components/ion-page.gts';
import { IonContent } from '#src/components/generated/index.ts';
import { onIonViewWillEnter, onIonViewDidLeave } from '#src/lifecycle/modifiers.ts';
import { defaultNavContext, setNavContext } from '#src/nav/nav-context.ts';

class State {
  @tracked cls = 'a';
}

module('Integration | IonPage', function (hooks) {
  setupRenderingTest(hooks);

  test('without a router it is a plain div.ion-page', async function (this: RenderingTestContext, assert) {
    await render(<template><IonPage id="p">x</IonPage></template>);
    assert.dom('#p').hasClass('ion-page').doesNotHaveClass('ion-page-invisible');
    assert.strictEqual(this.element.querySelector('#p')!.tagName, 'DIV');
  });

  test('/dynamic-ionpage-classnames: user classes update and framework classes survive', async function (this: RenderingTestContext, assert) {
    const s = new State();
    await render(<template><IonPage id="p" @class={{s.cls}}>x</IonPage></template>);
    const el = this.element.querySelector('#p')!;
    el.classList.add('can-go-back');
    s.cls = 'b';
    await rerender();
    assert.dom(el).hasClass('b').doesNotHaveClass('a').hasClass('can-go-back').hasClass('ion-page');
  });

  test('inside a routed outlet it starts invisible and registers', async function (this: RenderingTestContext, assert) {
    const registered: HTMLElement[] = [];
    let unregistered = 0;
    setNavContext(getOwner(this)!, {
      ...defaultNavContext,
      hasIonicRouter: () => true,
      isInOutlet: () => true,
      registerIonPage: (el) => {
        registered.push(el);
        return { unregister: () => unregistered++ };
      },
    });
    class Toggle {
      @tracked show = true;
    }
    const t = new Toggle();
    await render(<template>{{#if t.show}}<IonPage id="p">x</IonPage>{{/if}}</template>);
    assert.dom('#p').hasClass('ion-page-invisible');
    assert.strictEqual(registered[0]?.id, 'p');
    t.show = false;
    await settled();
    assert.strictEqual(unregistered, 1);
  });

  test('lifecycle args and modifiers receive the page events', async function (this: RenderingTestContext, assert) {
    const log: string[] = [];
    const willEnter = () => log.push('arg:willEnter');
    const modWillEnter = () => log.push('mod:willEnter');
    const modDidLeave = () => log.push('mod:didLeave');
    await render(
      <template>
        <IonPage id="p" @onIonViewWillEnter={{willEnter}}>
          <IonContent {{onIonViewWillEnter modWillEnter}} {{onIonViewDidLeave modDidLeave}}>
            <div class="ion-page" id="nested"></div>
          </IonContent>
        </IonPage>
      </template>,
    );
    const page = this.element.querySelector('#p')!;
    page.dispatchEvent(new CustomEvent('ionViewWillEnter', { bubbles: true }));
    page.dispatchEvent(new CustomEvent('ionViewDidLeave', { bubbles: true }));
    this.element.querySelector('#nested')!.dispatchEvent(new CustomEvent('ionViewWillEnter', { bubbles: true }));
    assert.deepEqual([...log].sort(), ['arg:willEnter', 'mod:didLeave', 'mod:willEnter'], 'each fires once; events of nested pages are ignored');
  });
});
