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
import IonLoading from '#src/components/overlays/ion-loading.gts';
import {
  findByText,
  isVisible,
  setupOverlayCleanup,
  waitForOverlay,
} from '../../helpers/overlay.ts';

class LoadingPage extends Component {
  @tracked show = false;
  open = () => (this.show = true);
  hide = () => (this.show = false);
  openAndHide = () => {
    this.show = true;
    setTimeout(this.hide, 250);
  };

  <template>
    <IonPage>
      <IonContent>
        <IonLoading
          @isOpen={{this.show}}
          @duration={{1000}}
          @message="Loading"
          @onDidDismiss={{this.hide}}
        />
        <IonButton @expand="block" {{on "click" this.open}}>Show Loading with
          options</IonButton>
        <IonButton @expand="block" {{on "click" this.openAndHide}}>Show Loading,
          hide after 250 ms</IonButton>
      </IonContent>
    </IonPage>
  </template>
}

module('ion-loading', function (hooks) {
  setupRenderingTest(hooks);
  setupOverlayCleanup(hooks);

  for (const [title, label] of [
    ['display loading', 'Show Loading'],
    [
      'display loading and call dismiss to close it',
      'Show Loading, hide after 250 ms',
    ],
  ] as const) {
    test(title, async function (this: RenderingTestContext, assert) {
      await render(<template><LoadingPage /></template>);
      const el = document.querySelector('ion-loading')!;
      const presented = waitForOverlay(el, 'didPresent');
      await click(findByText(this.element, label, 'ion-button'));
      await presented;
      assert.dom(el).includesText('Loading');
      await waitForOverlay(el, 'didDismiss');
      await settled();
      assert.false(isVisible(el));
    });
  }
});
