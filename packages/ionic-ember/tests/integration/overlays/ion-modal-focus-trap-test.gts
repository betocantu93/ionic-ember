import { module, test } from 'qunit';
import type { RenderingTestContext } from '@ember/test-helpers';
import { setupRenderingTest } from 'ember-qunit';
import { click, render, settled, waitUntil } from '@ember/test-helpers';
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { on } from '@ember/modifier';
import IonPage from '#src/components/ion-page.gts';
import IonButton from '#src/components/routing/ion-button.gts';
import { IonContent } from '#src/components/generated/index.ts';
import IonModal from '#src/components/overlays/ion-modal.gts';
import { setupOverlayCleanup, waitForOverlay } from '../../helpers/overlay.ts';
import { clickAtCenter } from '../../helpers/hit-test.ts';

const BREAKPOINTS = [0, 0.25, 0.5, 0.75, 1];

class ModalFocusTrap extends Component {
  @tracked showNonTrapped = false;
  @tracked showTrapped = false;
  @tracked count = 0;

  openNonTrapped = () => (this.showNonTrapped = true);
  closeNonTrapped = () => (this.showNonTrapped = false);
  openTrapped = () => (this.showTrapped = true);
  closeTrapped = () => (this.showTrapped = false);
  increment = () => this.count++;

  <template>
    <IonPage>
      <IonContent class="ion-padding">
        <IonButton
          id="open-non-trapped-modal"
          {{on "click" this.openNonTrapped}}
        >Open Non-Trapped Sheet Modal</IonButton>
        <IonButton
          id="open-trapped-modal"
          @color="primary"
          {{on "click" this.openTrapped}}
        >Open Focus-Trapped Sheet Modal</IonButton>
        <IonButton
          id="background-action"
          {{on "click" this.increment}}
        >Background Action</IonButton>
        <div>Background action count:
          <span id="background-action-count">{{this.count}}</span></div>

        <IonModal
          id="non-trapped"
          @isOpen={{this.showNonTrapped}}
          @onDidDismiss={{this.closeNonTrapped}}
          @breakpoints={{BREAKPOINTS}}
          @initialBreakpoint={{0.25}}
          @backdropDismiss={{false}}
          @focusTrap={{false}}
          @handleBehavior="cycle"
        >
          <IonContent class="ion-padding">
            <p>Non-trapped modal content</p>
            <IonButton {{on "click" this.closeNonTrapped}}>Close</IonButton>
          </IonContent>
        </IonModal>

        <IonModal
          id="trapped"
          @isOpen={{this.showTrapped}}
          @onDidDismiss={{this.closeTrapped}}
          @breakpoints={{BREAKPOINTS}}
          @initialBreakpoint={{0.5}}
          @backdropDismiss={{false}}
          @focusTrap={{true}}
          @handleBehavior="cycle"
        >
          <IonContent class="ion-padding">
            <p>Focus-trapped modal content</p>
            <IonButton {{on "click" this.closeTrapped}}>Close</IonButton>
          </IonContent>
        </IonModal>
      </IonContent>
    </IonPage>
  </template>
}

module('ion-modal-focus-trap', function (hooks) {
  setupRenderingTest(hooks);
  setupOverlayCleanup(hooks);

  test('should allow interacting with background when focusTrap=false', async function (this: RenderingTestContext, assert) {
    await render(<template><ModalFocusTrap /></template>);
    const modal = document.querySelector<HTMLIonModalElement>('#non-trapped')!;
    const presented = waitForOverlay(modal, 'didPresent');
    await click('#open-non-trapped-modal');
    await presented;
    await waitUntil(() => modal.classList.contains('show-modal'));
    assert.dom(modal).hasClass('show-modal');

    const hit = clickAtCenter(
      this.element.querySelector('#background-action')!,
    );
    await settled();
    assert.true(
      hit,
      'the background button is the topmost element under the pointer',
    );
    assert.dom('#background-action-count').hasText('1');
  });

  test('should prevent interacting with background when focusTrap=true', async function (this: RenderingTestContext, assert) {
    await render(<template><ModalFocusTrap /></template>);
    const modal = document.querySelector<HTMLIonModalElement>('#trapped')!;
    const presented = waitForOverlay(modal, 'didPresent');
    await click('#open-trapped-modal');
    await presented;
    await waitUntil(() => modal.classList.contains('show-modal'));
    assert.dom(modal).hasClass('show-modal');

    const backdrop = modal.shadowRoot!.querySelector('ion-backdrop')!;
    assert.ok(backdrop, 'backdrop exists');
    assert.strictEqual(
      getComputedStyle(backdrop).pointerEvents,
      'auto',
      'backdrop captures pointer events',
    );
    assert.dom('#background-action-count').hasText('0');

    const hit = clickAtCenter(
      this.element.querySelector('#background-action')!,
    );
    await settled();
    assert.false(hit, 'the modal covers the background button');
    assert.dom('#background-action-count').hasText('0');
  });
});
