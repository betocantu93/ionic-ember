import { module, test } from 'qunit';
import type { RenderingTestContext } from '@ember/test-helpers';
import { setupRenderingTest } from 'ember-qunit';
import { click, render, settled } from '@ember/test-helpers';
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { on } from '@ember/modifier';
import IonPage from '#src/components/ion-page.gts';
import IonButton from '#src/components/routing/ion-button.gts';
import { IonContent } from '#src/components/generated/index.ts';
import IonToast from '#src/components/overlays/ion-toast.gts';
import {
  findByText,
  isVisible,
  realClick,
  setupOverlayCleanup,
  waitForOverlay,
} from '../../helpers/overlay.ts';

class ToastPage extends Component {
  @tracked show = false;
  buttons = [{ text: 'hide', handler: () => void (this.show = false) }];
  open = () => (this.show = true);
  hide = () => (this.show = false);
  openAndHide = () => {
    this.show = true;
    setTimeout(this.hide, 250);
  };

  <template>
    <IonPage>
      <IonContent>
        <IonToast
          @isOpen={{this.show}}
          @buttons={{this.buttons}}
          @message="Hello from a toast!"
          @onDidDismiss={{this.hide}}
        />
        <IonButton @expand="block" {{on "click" this.open}}>Show Toast</IonButton>
        <IonButton @expand="block" {{on "click" this.openAndHide}}>Show Toast,
          call dismiss in 250 ms</IonButton>
      </IonContent>
    </IonPage>
  </template>
}

module('ion-toast', function (hooks) {
  setupRenderingTest(hooks);
  setupOverlayCleanup(hooks);

  test('display toast', async function (this: RenderingTestContext, assert) {
    await render(<template><ToastPage /></template>);
    const el = document.querySelector('ion-toast')!;
    const presented = waitForOverlay(el, 'didPresent');
    await click(findByText(this.element, 'Show Toast', 'ion-button'));
    await presented;
    assert.ok(el.shadowRoot!.textContent.includes('Hello from a toast!'));
    const dismissed = waitForOverlay(el, 'didDismiss');
    realClick(findByText(el.shadowRoot, 'hide', 'button'));
    await dismissed;
    await settled();
    assert.false(isVisible(el));
  });

  test('display toast and call dismiss to close it', async function (this: RenderingTestContext, assert) {
    await render(<template><ToastPage /></template>);
    const el = document.querySelector('ion-toast')!;
    const presented = waitForOverlay(el, 'didPresent');
    await click(
      findByText(
        this.element,
        'Show Toast, call dismiss in 250 ms',
        'ion-button',
      ),
    );
    await presented;
    assert.ok(el.shadowRoot!.textContent.includes('Hello from a toast!'));
    await waitForOverlay(el, 'didDismiss');
    await settled();
    assert.false(isVisible(el));
  });
});
