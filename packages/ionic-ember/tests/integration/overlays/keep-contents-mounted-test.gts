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
import IonModal from '#src/components/overlays/ion-modal.gts';
import IonPopover from '#src/components/overlays/ion-popover.gts';
import {
  isVisible,
  setupOverlayCleanup,
  waitForOverlay,
} from '../../helpers/overlay.ts';

class KeepContentsMounted extends Component {
  @tracked showModal = false;
  @tracked showPopover = false;

  openModal = () => (this.showModal = true);
  closeModal = () => (this.showModal = false);
  openPopover = () => (this.showPopover = true);
  closePopover = () => (this.showPopover = false);

  <template>
    <IonPage>
      <IonContent @fullscreen={{true}}>
        <IonButton id="open-modal" {{on "click" this.openModal}}>Open Modal</IonButton>
        <IonButton id="open-popover" {{on "click" this.openPopover}}>Open
          Popover</IonButton>

        <IonModal
          @keepContentsMounted={{true}}
          id="default-modal"
          @isOpen={{this.showModal}}
          @onDidDismiss={{this.closeModal}}
        >
          <IonContent>
            <IonButton {{on "click" this.closeModal}}>Dismiss</IonButton>
            Modal Content
          </IonContent>
        </IonModal>

        <IonPopover
          @keepContentsMounted={{true}}
          @isOpen={{this.showPopover}}
          @onDidDismiss={{this.closePopover}}
        >
          <IonContent>
            <IonButton {{on "click" this.closePopover}}>Dismiss</IonButton>
            Popover Content
          </IonContent>
        </IonPopover>
      </IonContent>
    </IonPage>
  </template>
}

class Basic extends Component {
  @tracked show = false;
  <template>
    <IonModal @isOpen={{this.show}}><IonContent>Modal</IonContent></IonModal>
    <IonPopover @isOpen={{this.show}}><IonContent
      >Popover</IonContent></IonPopover>
  </template>
}

for (const tag of ['ion-modal', 'ion-popover'] as const) {
  const name = tag === 'ion-modal' ? 'modal' : 'popover';
  const opener = tag === 'ion-modal' ? '#open-modal' : '#open-popover';

  module(`keep-contents-mounted | ${name}`, function (hooks) {
    setupRenderingTest(hooks);
    setupOverlayCleanup(hooks);

    test('should not mount component if false', async function (this: RenderingTestContext, assert) {
      await render(<template><Basic /></template>);
      assert.dom(`${tag} ion-content`).doesNotExist();
    });

    test('should mount component if true', async function (this: RenderingTestContext, assert) {
      await render(<template><KeepContentsMounted /></template>);
      assert.dom(`${tag} ion-content`).exists();
    });

    test('should keep component mounted after dismissing if true', async function (this: RenderingTestContext, assert) {
      await render(<template><KeepContentsMounted /></template>);
      const el = this.element.querySelector(tag)!;
      const presented = waitForOverlay(el, 'didPresent');
      await click(opener);
      await presented;
      assert.dom('ion-content', el).exists();

      const dismissed = waitForOverlay(el, 'didDismiss');
      await click(el.querySelector('ion-button')!);
      await dismissed;
      await settled();
      assert.false(isVisible(el));
      assert.dom(el).hasClass('overlay-hidden');
      assert.dom('ion-content', el).exists('contents stay mounted');
    });

    if (tag === 'ion-modal') {
      test('should display contents consistently on re-open', async function (this: RenderingTestContext, assert) {
        await render(<template><KeepContentsMounted /></template>);
        const el = this.element.querySelector(tag)!;
        let presented = waitForOverlay(el, 'didPresent');
        await click(opener);
        await presented;
        assert.dom('ion-content', el).exists();

        const dismissed = waitForOverlay(el, 'didDismiss');
        await click(el.querySelector('ion-button')!);
        await dismissed;
        await settled();
        assert.dom(el).hasClass('overlay-hidden');

        presented = waitForOverlay(el, 'didPresent');
        await click(opener);
        await presented;
        const button = el.querySelector('ion-button')!;
        assert.true(isVisible(el), 'modal shown again');
        assert.ok(
          button.getBoundingClientRect().height > 0,
          'its button is laid out (visible)',
        );
        assert.strictEqual(
          el.querySelectorAll('.ion-delegate-host').length,
          1,
          'one content wrapper',
        );
      });
    }
  });
}
