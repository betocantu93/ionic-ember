import { module, test } from 'qunit';
import type { RenderingTestContext } from '@ember/test-helpers';
import { setupRenderingTest } from 'ember-qunit';
import { click, render, settled, typeIn, waitUntil } from '@ember/test-helpers';
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { hash } from '@ember/helper';
import { on } from '@ember/modifier';
import { defineCustomElement as defineModal } from '@ionic/core/components/ion-modal.js';
import IonNav from '#src/components/ion-nav.gts';
import IonPage from '#src/components/ion-page.gts';
import IonButton from '#src/components/routing/ion-button.gts';
import ionBind from '#src/modifiers/ion-bind.ts';
import {
  IonContent,
  IonHeader,
  IonTitle,
  IonToolbar,
} from '#src/components/generated/index.ts';

defineModal();

/**
 * React's NavModalComponent. `IonModal` (inline overlays) is built separately; until it is merged this uses the
 * `<ion-modal>` element with `ionBind`, and wraps the content in the delegate host itself so core does not move
 * Glimmer-rendered nodes.
 */
class ModalPage extends Component {
  @tracked isOpen = false;
  @tracked clickCount = 0;
  @tracked inputValue = '';

  open = () => (this.isOpen = true);
  close = () => (this.isOpen = false);
  increment = () => this.clickCount++;
  onInput = (event: Event) =>
    (this.inputValue = (event.target as HTMLInputElement).value);

  <template>
    <IonHeader>
      <IonToolbar>
        <IonTitle>Nav Modal Page</IonTitle>
      </IonToolbar>
    </IonHeader>
    <IonContent>
      <IonButton id="open-modal" {{on "click" this.open}}>Open Modal</IonButton>
      <div id="page-click-count">{{this.clickCount}}</div>
      <div id="page-input-value">{{this.inputValue}}</div>
      <div class="modal-anchor">
        <ion-modal
          {{ionBind (hash isOpen=this.isOpen onDidDismiss=this.close)}}
        >
          <div class="ion-delegate-host ion-page">
            <IonContent>
              <IonButton
                id="increment-button"
                {{on "click" this.increment}}
              >Increment</IonButton>
              <input
                id="text-input"
                type="text"
                value={{this.inputValue}}
                {{on "input" this.onInput}}
              />
              <IonButton
                id="close-modal"
                {{on "click" this.close}}
              >Close</IonButton>
            </IonContent>
          </div>
        </ion-modal>
      </div>
    </IonContent>
  </template>
}

/** Presented, the modal lives under `body`, outside the test root, so assertions take the element. */
function modal(): HTMLIonModalElement {
  return document.querySelector('ion-modal')!;
}

async function openModal(): Promise<void> {
  await waitUntil(() => document.querySelector('#open-modal'), {
    timeout: 5000,
  });
  await waitUntil(
    () => document.querySelector('ion-nav .ion-page-invisible') === null,
    { timeout: 5000 },
  );
  const presented = new Promise((resolve) =>
    modal().addEventListener('ionModalDidPresent', resolve, { once: true }),
  );
  await click('#open-modal');
  await presented;
  await settled();
}

async function closeModalIfOpen(): Promise<void> {
  const el = modal();
  if (!el || !el.classList.contains('show-modal')) return;
  await el.dismiss();
  await settled();
}

module('ion-nav-modal | IonNav with IonModal', function (hooks) {
  setupRenderingTest(hooks);

  hooks.beforeEach(async function () {
    await render(
      <template>
        <IonPage><IonNav @root={{ModalPage}} /></IonPage>
      </template>,
    );
  });

  hooks.afterEach(async function () {
    await closeModalIfOpen();
  });

  test('should fire click handlers inside a modal that lives in IonNav', async function (assert) {
    await openModal();
    assert.dom(modal()).isVisible();

    await click(document.querySelector('#increment-button')!);
    await click(document.querySelector('#increment-button')!);

    assert.dom('#page-click-count').hasText('2');
  });

  test('should fire input change handlers inside a modal that lives in IonNav', async function (assert) {
    await openModal();
    assert.dom(modal()).isVisible();

    await typeIn(document.querySelector('#text-input')!, 'hello');

    assert.dom('#page-input-value').hasText('hello');
  });

  test('should dismiss the modal via a click handler inside it', async function (this: RenderingTestContext, assert) {
    await openModal();
    assert.dom(modal()).isVisible();

    const dismissed = new Promise((resolve) =>
      modal().addEventListener('ionModalDidDismiss', resolve, { once: true }),
    );
    await click(document.querySelector('#close-modal')!);
    await dismissed;
    await settled();
    assert.dom(modal()).isNotVisible();
  });
});
