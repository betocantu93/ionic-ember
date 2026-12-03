import { module, test } from 'qunit';
import type { RenderingTestContext } from '@ember/test-helpers';
import { setupRenderingTest } from 'ember-qunit';
import { click, render, waitUntil } from '@ember/test-helpers';
import Component from '@glimmer/component';
import { on } from '@ember/modifier';
import IonPage from '#src/components/ion-page.gts';
import IonButton from '#src/components/routing/ion-button.gts';
import { IonContent } from '#src/components/generated/index.ts';
import { useIonLoading } from '#src/overlays/use-ion-loading.ts';
import {
  findByText,
  overlays,
  setupOverlayCleanup,
  waitForOverlay,
} from '../../helpers/overlay.ts';

class LoadingHookPage extends Component {
  loading = useIonLoading(this);

  withOptions = () =>
    this.loading.present({ duration: 1000, message: 'Loading' });
  withParams = () => this.loading.present('Loading', 1000, 'dots');
  showAndHide = () => {
    void this.loading.present('Loading', 10000, 'dots');
    setTimeout(() => void this.loading.dismiss(), 250);
  };

  <template>
    <IonPage>
      <IonContent>
        <IonButton @expand="block" {{on "click" this.withOptions}}>Show Loading
          with options</IonButton>
        <IonButton @expand="block" {{on "click" this.withParams}}>Show Loading
          with params</IonButton>
        <IonButton @expand="block" {{on "click" this.showAndHide}}>Show Loading,
          hide after 250 ms</IonButton>
      </IonContent>
    </IonPage>
  </template>
}

module('use-ion-loading', function (hooks) {
  setupRenderingTest(hooks);
  setupOverlayCleanup(hooks);

  for (const [title, label] of [
    ['display loading using options', 'Show Loading with options'],
    ['display loading using params', 'Show Loading with params'],
    [
      'display loading and call dismiss to close it',
      'Show Loading, hide after 250 ms',
    ],
  ] as const) {
    test(title, async function (this: RenderingTestContext, assert) {
      await render(<template><LoadingHookPage /></template>);
      await click(findByText(this.element, label, 'ion-button'));
      await waitUntil(() => overlays('ion-loading').length > 0);
      const loading = overlays('ion-loading')[0]!;
      await waitForOverlay(loading, 'didPresent');
      assert.dom(loading).includesText('Loading');

      // Goes away on its own (duration) or through dismiss().
      await waitForOverlay(loading, 'didDismiss');
      await waitUntil(() => overlays('ion-loading').length === 0);
      assert.strictEqual(overlays('ion-loading').length, 0);
    });
  }
});
