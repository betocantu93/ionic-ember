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
import IonActionSheet from '#src/components/overlays/ion-action-sheet.gts';
import {
  findByText,
  isVisible,
  realClick,
  setupOverlayCleanup,
  waitForOverlay,
} from '../../helpers/overlay.ts';

class ActionSheetPage extends Component {
  @tracked message = '';
  @tracked show = false;
  @tracked willPresentCount = 0;
  @tracked didDismissCount = 0;

  buttons = [
    { text: 'Ok', handler: () => void (this.message = 'Ok clicked') },
    { text: 'Cancel', handler: () => void (this.message = 'Cancel clicked') },
  ];
  willPresent = () => this.willPresentCount++;
  didDismiss = () => {
    this.didDismissCount++;
    this.show = false;
  };
  open = () => (this.show = true);
  openAndHide = () => {
    this.show = true;
    setTimeout(() => (this.show = false), 250);
  };

  <template>
    <IonPage>
      <IonContent>
        <IonActionSheet
          @isOpen={{this.show}}
          @buttons={{this.buttons}}
          @header="Action Sheet"
          @onWillPresent={{this.willPresent}}
          @onDidDismiss={{this.didDismiss}}
        />
        <IonButton @expand="block" {{on "click" this.open}}>Show ActionSheet</IonButton>
        <IonButton @expand="block" {{on "click" this.openAndHide}}>Show
          ActionSheet, hide after 250 mss</IonButton>
        <div id="message">{{this.message}}</div>
        <div id="will-present">onWillPresent count:
          {{this.willPresentCount}}</div>
        <div id="did-dismiss">onDidDismiss count: {{this.didDismissCount}}</div>
      </IonContent>
    </IonPage>
  </template>
}

module('ion-action-sheet', function (hooks) {
  setupRenderingTest(hooks);
  setupOverlayCleanup(hooks);

  test('display action sheet', async function (this: RenderingTestContext, assert) {
    await render(<template><ActionSheetPage /></template>);
    const el = document.querySelector('ion-action-sheet')!;
    const presented = waitForOverlay(el, 'didPresent');
    await click(findByText(this.element, 'Show ActionSheet', 'ion-button'));
    await presented;
    assert.dom(el).includesText('Action Sheet');
    assert.ok(findByText(el, 'Ok', 'button'));
    assert.ok(findByText(el, 'Cancel', 'button'));

    const dismissed = waitForOverlay(el, 'didDismiss');
    realClick(findByText(el, 'Ok', 'button'));
    await dismissed;
    await settled();
    assert.dom('#message').hasText('Ok clicked');
    assert.false(isVisible(el));
  });

  test('display action and call dismiss to close it', async function (this: RenderingTestContext, assert) {
    await render(<template><ActionSheetPage /></template>);
    assert.dom('#will-present').hasText('onWillPresent count: 0');
    assert.dom('#did-dismiss').hasText('onDidDismiss count: 0');

    const el = document.querySelector('ion-action-sheet')!;
    const presented = waitForOverlay(el, 'didPresent');
    await click(
      findByText(
        this.element,
        'Show ActionSheet, hide after 250 ms',
        'ion-button',
      ),
    );
    await presented;
    assert.dom(el).includesText('Action Sheet');
    await waitForOverlay(el, 'didDismiss');
    await settled();
    assert.false(isVisible(el));

    // Lifecycle callbacks run once each. (The Cypress spec reads "onDidDismiss count: 0" right after the sheet
    // hides, before React re-renders; once settled, didDismiss has run exactly once.)
    assert.dom('#will-present').hasText('onWillPresent count: 1');
    assert.dom('#did-dismiss').hasText('onDidDismiss count: 1');
  });
});
