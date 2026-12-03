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
import { useIonActionSheet } from '#src/overlays/use-ion-action-sheet.ts';
import {
  findByText,
  overlays,
  realClick,
  setupOverlayCleanup,
  waitForOverlay,
} from '../../helpers/overlay.ts';

class ActionSheetHookPage extends Component {
  @tracked message = '';
  sheet = useIonActionSheet(this);

  get buttons() {
    return [
      { text: 'Ok', handler: () => void (this.message = 'Ok clicked') },
      { text: 'Cancel', handler: () => void (this.message = 'Cancel clicked') },
    ];
  }

  withOptions = () =>
    this.sheet.present({ buttons: this.buttons, header: 'Action Sheet' });
  withParams = () => this.sheet.present(this.buttons, 'Action Sheet');
  showAndHide = () => {
    void this.sheet.present(
      [{ text: 'Ok' }, { text: 'Cancel' }],
      'Action Sheet',
    );
    setTimeout(() => void this.sheet.dismiss(), 250);
  };

  <template>
    <IonPage>
      <IonContent>
        <IonButton @expand="block" {{on "click" this.withOptions}}>Show
          ActionSheet with options</IonButton>
        <IonButton @expand="block" {{on "click" this.withParams}}>Show
          ActionSheet with params</IonButton>
        <IonButton @expand="block" {{on "click" this.showAndHide}}>Show
          ActionSheet, hide after 250 mss</IonButton>
        <div id="message">{{this.message}}</div>
      </IonContent>
    </IonPage>
  </template>
}

async function open(
  element: ParentNode,
  label: string,
): Promise<HTMLIonActionSheetElement> {
  await click(findByText(element, label, 'ion-button'));
  await waitUntil(() => overlays('ion-action-sheet').length > 0);
  const sheet = overlays('ion-action-sheet')[0]!;
  await waitForOverlay(sheet, 'didPresent');
  return sheet;
}

module('use-ion-action-sheet', function (hooks) {
  setupRenderingTest(hooks);
  setupOverlayCleanup(hooks);

  for (const [title, label] of [
    ['display action sheet using options', 'Show ActionSheet with options'],
    ['display action sheet using params', 'Show ActionSheet with params'],
  ] as const) {
    test(title, async function (this: RenderingTestContext, assert) {
      await render(<template><ActionSheetHookPage /></template>);
      const sheet = await open(this.element, label);
      assert.dom(sheet).includesText('Action Sheet');
      assert.ok(findByText(sheet, 'Ok', 'button'));
      assert.ok(findByText(sheet, 'Cancel', 'button'));

      realClick(findByText(sheet, 'Ok', 'button'));
      await waitForOverlay(sheet, 'didDismiss');
      await waitUntil(() => overlays('ion-action-sheet').length === 0);
      assert.dom('#message').hasText('Ok clicked');
      assert.strictEqual(overlays('ion-action-sheet').length, 0);
    });
  }

  test('display action and call dismiss to close it', async function (this: RenderingTestContext, assert) {
    await render(<template><ActionSheetHookPage /></template>);
    const sheet = await open(
      this.element,
      'Show ActionSheet, hide after 250 mss',
    );
    assert.dom(sheet).includesText('Action Sheet');
    await waitForOverlay(sheet, 'didDismiss');
    await waitUntil(() => overlays('ion-action-sheet').length === 0);
    assert.strictEqual(overlays('ion-action-sheet').length, 0);
  });
});
