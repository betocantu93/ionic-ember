import { module, test } from 'qunit';
import type { RenderingTestContext } from '@ember/test-helpers';
import { setupRenderingTest } from 'ember-qunit';
import { click, render, waitUntil } from '@ember/test-helpers';
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { on } from '@ember/modifier';
import IonPage from '#src/components/ion-page.gts';
import IonButton from '#src/components/routing/ion-button.gts';
import { IonContent } from '#src/components/generated/index.ts';
import { useIonAlert } from '#src/overlays/use-ion-alert.ts';
import {
  findByText,
  overlays,
  realClick,
  setupOverlayCleanup,
  waitForOverlay,
} from '../../helpers/overlay.ts';

class AlertHookPage extends Component {
  @tracked message = '';
  alert = useIonAlert(this);

  withOptions = () =>
    this.alert.present({
      cssClass: 'my-css',
      header: 'Alert',
      message: 'alert from hook',
      buttons: [
        'Cancel',
        { text: 'Ok', handler: () => void (this.message = 'Ok clicked') },
      ],
    });
  withParams = () =>
    this.alert.present('Hello!', [
      { text: 'Ok', handler: () => void (this.message = 'Ok clicked') },
    ]);
  showAndHide = () => {
    void this.alert.present('Hello!', [
      { text: 'Ok', handler: () => void (this.message = 'Ok clicked') },
    ]);
    setTimeout(() => void this.alert.dismiss(), 250);
  };

  <template>
    <IonPage>
      <IonContent @fullscreen={{true}}>
        <IonButton @expand="block" {{on "click" this.withOptions}}>Show Alert
          with options</IonButton>
        <IonButton @expand="block" {{on "click" this.withParams}}>Show Alert
          with params</IonButton>
        <IonButton @expand="block" {{on "click" this.showAndHide}}>Show Alert,
          hide after 250 ms</IonButton>
        <div id="message">{{this.message}}</div>
      </IonContent>
    </IonPage>
  </template>
}

async function open(
  element: ParentNode,
  label: string,
): Promise<HTMLIonAlertElement> {
  await click(findByText(element, label, 'ion-button'));
  await waitUntil(() => overlays('ion-alert').length > 0);
  const alert = overlays('ion-alert')[0]!;
  await waitForOverlay(alert, 'didPresent');
  return alert;
}

module('use-ion-alert', function (hooks) {
  setupRenderingTest(hooks);
  setupOverlayCleanup(hooks);

  test('display alert using options', async function (this: RenderingTestContext, assert) {
    await render(<template><AlertHookPage /></template>);
    const alert = await open(this.element, 'Show Alert with options');
    assert.dom(alert).includesText('Alert');
    assert.ok(findByText(alert, 'Ok', 'button'));
    assert.ok(findByText(alert, 'Cancel', 'button'));

    realClick(findByText(alert, 'Ok', 'button'));
    await waitForOverlay(alert, 'didDismiss');
    await waitUntil(() => overlays('ion-alert').length === 0);
    assert.dom('#message').hasText('Ok clicked');
    assert.strictEqual(overlays('ion-alert').length, 0);
  });

  test('display alert using params', async function (this: RenderingTestContext, assert) {
    await render(<template><AlertHookPage /></template>);
    const alert = await open(this.element, 'Show Alert with params');
    assert.dom(alert).includesText('Hello!');
    assert.ok(findByText(alert, 'Ok', 'button'));
    realClick(findByText(alert, 'Ok', 'button'));
    await waitForOverlay(alert, 'didDismiss');
    await waitUntil(() => overlays('ion-alert').length === 0);
    assert.dom('#message').hasText('Ok clicked');
    assert.strictEqual(overlays('ion-alert').length, 0);
  });

  test('display alert and call dismiss to close it', async function (this: RenderingTestContext, assert) {
    await render(<template><AlertHookPage /></template>);
    const alert = await open(this.element, 'Show Alert, hide after 250 ms');
    assert.dom(alert).includesText('Hello!');
    await waitForOverlay(alert, 'didDismiss');
    await waitUntil(() => overlays('ion-alert').length === 0);
    assert.strictEqual(overlays('ion-alert').length, 0);
  });
});
