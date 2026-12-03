import { module, test } from 'qunit';
import type { RenderingTestContext } from '@ember/test-helpers';
import { setupRenderingTest } from 'ember-qunit';
import { click, render, waitUntil } from '@ember/test-helpers';
import Component from '@glimmer/component';
import { on } from '@ember/modifier';
import IonPage from '#src/components/ion-page.gts';
import IonButton from '#src/components/routing/ion-button.gts';
import { IonContent } from '#src/components/generated/index.ts';
import { useIonToast } from '#src/overlays/use-ion-toast.ts';
import {
  findByText,
  overlays,
  realClick,
  setupOverlayCleanup,
  waitForOverlay,
} from '../../helpers/overlay.ts';

class ToastHookPage extends Component {
  toast = useIonToast(this);
  log: string[] = [];

  withOptions = () =>
    this.toast.present({
      buttons: [{ text: 'hide', handler: () => void this.toast.dismiss() }],
      message: 'toast from hook, click hide to dismiss',
      onDidDismiss: () => this.log.push('dismissed'),
      onWillDismiss: () => this.log.push('will dismiss'),
    });
  withParams = () => this.toast.present('Hello from a toast!', 250);
  callDismiss = () => {
    void this.toast.present('Hello from a toast!');
    setTimeout(() => void this.toast.dismiss(), 250);
  };

  <template>
    <IonPage>
      <IonContent>
        <IonButton @expand="block" {{on "click" this.withOptions}}>Show Toast
          with options</IonButton>
        <IonButton @expand="block" {{on "click" this.withParams}}>Show Toast
          Hook with params, closes in 250 ms</IonButton>
        <IonButton @expand="block" {{on "click" this.callDismiss}}>Show Toast
          Hook with params, call dismiss in 250 ms</IonButton>
      </IonContent>
    </IonPage>
  </template>
}

async function open(
  element: ParentNode,
  label: string,
): Promise<HTMLIonToastElement> {
  await click(findByText(element, label, 'ion-button'));
  await waitUntil(() => overlays('ion-toast').length > 0);
  const toast = overlays('ion-toast')[0]!;
  await waitForOverlay(toast, 'didPresent');
  return toast;
}

module('use-ion-toast', function (hooks) {
  setupRenderingTest(hooks);
  setupOverlayCleanup(hooks);

  test('display toast using options', async function (this: RenderingTestContext, assert) {
    await render(<template><ToastHookPage /></template>);
    const toast = await open(this.element, 'Show Toast with options');
    assert.ok(
      toast.shadowRoot!.textContent.includes(
        'toast from hook, click hide to dismiss',
      ),
    );
    realClick(findByText(toast.shadowRoot, 'hide', 'button'));
    await waitForOverlay(toast, 'didDismiss');
    await waitUntil(() => overlays('ion-toast').length === 0);
    assert.strictEqual(overlays('ion-toast').length, 0);
  });

  test('display toast using params', async function (this: RenderingTestContext, assert) {
    await render(<template><ToastHookPage /></template>);
    const toast = await open(
      this.element,
      'Show Toast Hook with params, closes in 250 ms',
    );
    assert.ok(toast.shadowRoot!.textContent.includes('Hello from a toast!'));
    await waitForOverlay(toast, 'didDismiss');
    await waitUntil(() => overlays('ion-toast').length === 0);
    assert.strictEqual(overlays('ion-toast').length, 0);
  });

  test('display toast and call dismiss to close it', async function (this: RenderingTestContext, assert) {
    await render(<template><ToastHookPage /></template>);
    const toast = await open(
      this.element,
      'Show Toast Hook with params, call dismiss in 250 ms',
    );
    assert.ok(toast.shadowRoot!.textContent.includes('Hello from a toast!'));
    await waitForOverlay(toast, 'didDismiss');
    await waitUntil(() => overlays('ion-toast').length === 0);
    assert.strictEqual(overlays('ion-toast').length, 0);
  });
});
