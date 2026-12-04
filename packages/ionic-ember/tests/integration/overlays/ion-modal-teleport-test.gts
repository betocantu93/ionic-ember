import { module, test } from 'qunit';
import type { RenderingTestContext } from '@ember/test-helpers';
import { setupRenderingTest } from 'ember-qunit';
import { click, render, settled, waitUntil } from '@ember/test-helpers';
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { on } from '@ember/modifier';
import { modifier } from 'ember-modifier';
import IonPage from '#src/components/ion-page.gts';
import IonButton from '#src/components/routing/ion-button.gts';
import {
  IonButtons,
  IonContent,
  IonHeader,
  IonTitle,
  IonToolbar,
} from '#src/components/generated/index.ts';
import IonModal from '#src/components/overlays/ion-modal.gts';
import {
  isVisible,
  overlays,
  setupOverlayCleanup,
  waitForOverlay,
} from '../../helpers/overlay.ts';
import { clickAtCenter } from '../../helpers/hit-test.ts';

/** The page container the modal is moved into (an inline style is not allowed in templates). */
const tall = modifier((element: HTMLElement) => {
  element.style.minHeight = '40vh';
});

const BREAKPOINTS = [0.2, 0.5, 0.7];

class ModalTeleport extends Component {
  @tracked isOpen = false;
  @tracked count = 0;

  open = () => (this.isOpen = true);
  close = () => (this.isOpen = false);
  increment = () => this.count++;
  moveIntoPage = (event: CustomEvent) => {
    document
      .getElementById('example')
      ?.appendChild(event.target as HTMLElement);
  };

  <template>
    <IonPage>
      <IonContent class="ion-padding">
        <div id="example" {{tall}}></div>
        <IonButton
          id="teleport-background-action"
          {{on "click" this.increment}}
        >Background Action</IonButton>
        <div>Background action count:
          <span
            id="teleport-background-action-count"
          >{{this.count}}</span></div>
        <IonButton id="open-teleport-modal" {{on "click" this.open}}>Open
          Teleported Modal</IonButton>

        {{#if this.isOpen}}
          <IonModal
            @isOpen={{true}}
            @onDidDismiss={{this.close}}
            @onWillPresent={{this.moveIntoPage}}
            @breakpoints={{BREAKPOINTS}}
            @initialBreakpoint={{0.5}}
            @showBackdrop={{false}}
          >
            <IonHeader>
              <IonToolbar>
                <IonTitle>Modal</IonTitle>
                <IonButtons slot="end">
                  <IonButton
                    id="close-teleport-modal"
                    {{on "click" this.close}}
                  >Close</IonButton>
                </IonButtons>
              </IonToolbar>
            </IonHeader>
            <IonContent class="ion-padding">
              <p>Lorem ipsum dolor sit amet consectetur adipisicing elit.</p>
            </IonContent>
          </IonModal>
        {{/if}}
      </IonContent>
    </IonPage>
  </template>
}

async function open(): Promise<HTMLIonModalElement> {
  await click('#open-teleport-modal');
  await waitUntil(() => overlays('ion-modal').length === 1);
  const modal = overlays('ion-modal')[0]!;
  await waitForOverlay(modal, 'didPresent');
  return modal;
}

module('ion-modal-teleport', function (hooks) {
  setupRenderingTest(hooks);
  setupOverlayCleanup(hooks);

  test('should render and remain interactive when appended into a page container', async function (this: RenderingTestContext, assert) {
    await render(<template><ModalTeleport /></template>);
    const modal = await open();
    assert.true(isVisible(modal));
    assert.strictEqual(
      modal.parentElement?.id,
      'example',
      'moved into the page container by @onWillPresent',
    );

    await click(modal.querySelector('#close-teleport-modal')!);
    assert.strictEqual(
      overlays('ion-modal').length,
      0,
      'removed from the page container on teardown',
    );
  });

  test('should allow background interaction when showBackdrop=false', async function (this: RenderingTestContext, assert) {
    await render(<template><ModalTeleport /></template>);
    const modal = await open();
    assert.true(isVisible(modal));

    const hit = clickAtCenter(
      this.element.querySelector('#teleport-background-action')!,
    );
    await settled();
    assert.true(hit, 'the background button is reachable');
    assert.dom('#teleport-background-action-count').hasText('1');

    await click(modal.querySelector('#close-teleport-modal')!);
    assert.strictEqual(overlays('ion-modal').length, 0);
  });
});
