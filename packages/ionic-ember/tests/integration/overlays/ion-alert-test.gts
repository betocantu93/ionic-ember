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
import IonAlert from '#src/components/overlays/ion-alert.gts';
import {
  findByText,
  isVisible,
  realClick,
  setupOverlayCleanup,
  waitForOverlay,
} from '../../helpers/overlay.ts';

class AlertPage extends Component {
  @tracked message = '';
  @tracked show = false;

  buttons = [
    'Cancel',
    { text: 'Ok', handler: () => void (this.message = 'Ok clicked') },
  ];
  open = () => (this.show = true);
  hide = () => (this.show = false);
  openAndHide = () => {
    this.show = true;
    setTimeout(this.hide, 250);
  };

  <template>
    <IonPage>
      <IonContent @fullscreen={{true}}>
        <IonAlert
          @isOpen={{this.show}}
          @cssClass="my-css"
          @header="Alert"
          @message="alert from hook"
          @buttons={{this.buttons}}
          @onDidDismiss={{this.hide}}
        />
        <IonButton @expand="block" {{on "click" this.open}}>Show Alert</IonButton>
        <IonButton @expand="block" {{on "click" this.openAndHide}}>Show Alert,
          hide after 250 ms</IonButton>
        <div id="message">{{this.message}}</div>
      </IonContent>
    </IonPage>
  </template>
}

module('ion-alert', function (hooks) {
  setupRenderingTest(hooks);
  setupOverlayCleanup(hooks);

  test('display alert', async function (this: RenderingTestContext, assert) {
    await render(<template><AlertPage /></template>);
    const el = document.querySelector('ion-alert')!;
    const presented = waitForOverlay(el, 'didPresent');
    await click(findByText(this.element, 'Show Alert', 'ion-button'));
    await presented;
    assert.dom(el).includesText('Alert');
    assert.ok(findByText(el, 'Ok', 'button'));
    assert.ok(findByText(el, 'Cancel', 'button'));

    const dismissed = waitForOverlay(el, 'didDismiss');
    realClick(findByText(el, 'Ok', 'button'));
    await dismissed;
    await settled();
    assert.dom('#message').hasText('Ok clicked');
    assert.false(isVisible(el));
  });

  test('display alert and call dismiss to close it', async function (this: RenderingTestContext, assert) {
    await render(<template><AlertPage /></template>);
    const el = document.querySelector('ion-alert')!;
    const presented = waitForOverlay(el, 'didPresent');
    await click(
      findByText(this.element, 'Show Alert, hide after 250 ms', 'ion-button'),
    );
    await presented;
    assert.dom(el).includesText('Alert');
    await waitForOverlay(el, 'didDismiss');
    await settled();
    assert.false(isVisible(el));
  });
});
