import { module, test } from 'qunit';
import type { RenderingTestContext } from '@ember/test-helpers';
import { setupRenderingTest } from 'ember-qunit';
import { click, render, settled, waitUntil } from '@ember/test-helpers';
import Component from '@glimmer/component';
import Service, { service } from '@ember/service';
import { tracked } from '@glimmer/tracking';
import { on } from '@ember/modifier';
import { fn } from '@ember/helper';
import IonPage from '#src/components/ion-page.gts';
import IonButton from '#src/components/routing/ion-button.gts';
import {
  IonContent,
  IonHeader,
  IonTitle,
  IonToolbar,
} from '#src/components/generated/index.ts';
import { useIonModal } from '#src/overlays/use-ion-modal.ts';
import type { OverlayEventDetail } from '@ionic/core/components';
import {
  findByText,
  overlays,
  setupOverlayCleanup,
  waitForOverlay,
} from '../../helpers/overlay.ts';

interface BodySignature {
  Args: {
    type: string;
    count: number;
    onDismiss: (data?: unknown, role?: string) => void;
    onIncrement: () => void;
  };
}

class Body extends Component<BodySignature> {
  close = () => this.args.onDismiss({ test: true }, 'close');
  secondary = () => this.args.onDismiss();

  <template>
    <IonPage>
      <IonHeader>
        <IonToolbar>
          <IonTitle>My {{@type}} Modal</IonTitle>
        </IonToolbar>
      </IonHeader>
      <IonContent>
        Count in modal:
        {{@count}}
        <IonButton @expand="block" {{on "click" @onIncrement}}>Increment Count</IonButton>
        <IonButton @expand="block" {{on "click" this.close}}>Close</IonButton>
        <button
          id="show-secondary-modal"
          type="button"
          {{on "click" this.secondary}}
        >Show Secondary Modal</button>
      </IonContent>
    </IonPage>
  </template>
}

class ContextService extends Service {
  value = 'overriden value';
}

class ModalWithContext extends Component {
  @service('modal-context') declare ctx: ContextService;
  <template>
    <div class="ctx">{{this.ctx.value}}</div>
  </template>
}

const ModalSecondary = <template>
  <div class="ion-padding">
    <h1>Secondary Modal</h1>
    <p>This text should be visible</p>
  </div>
</template>;

class ModalHookPage extends Component {
  @tracked count = 0;
  @tracked dismissedRole: string | undefined;
  @tracked dismissedData: unknown;

  increment = () => this.count++;

  withComponent = useIonModal(this, Body, () => ({
    type: 'Component',
    count: this.count,
    onIncrement: this.increment,
    onDismiss: (data?: unknown, role?: string) =>
      void this.withComponent.dismiss(data, role),
  }));

  withElement = useIonModal(this, Body, () => ({
    type: 'Element',
    count: this.count,
    onIncrement: this.increment,
    onDismiss: () => void this.withElement.dismiss(),
  }));

  withContext = useIonModal(this, ModalWithContext);
  secondaryModal = useIonModal(this, ModalSecondary);
  rootModal = useIonModal(this, Body, () => ({
    type: 'Root',
    count: this.count,
    onIncrement: this.increment,
    onDismiss: () => {
      void this.rootModal.dismiss();
      void this.secondaryModal.present();
    },
  }));

  showWithComponent = () =>
    this.withComponent.present({
      cssClass: 'my-class',
      onDidDismiss: (ev: CustomEvent<OverlayEventDetail>) => {
        this.dismissedData = ev.detail.data;
        this.dismissedRole = ev.detail.role;
      },
    });
  showWithElement = () => this.withElement.present({ cssClass: 'my-class' });
  showAndHide = () => {
    void this.withElement.present({ cssClass: 'my-class' });
    setTimeout(() => void this.withElement.dismiss(), 250);
  };
  showWithContext = () => this.withContext.present({ cssClass: 'my-class' });
  showRoot = () => this.rootModal.present();

  get dataText() {
    return this.dismissedData ? JSON.stringify(this.dismissedData) : '';
  }

  <template>
    <IonPage>
      <IonContent @fullscreen={{true}}>
        <IonButton @expand="block" {{on "click" this.showWithComponent}}>Show
          Modal using component param</IonButton>
        <IonButton @expand="block" {{on "click" this.showWithElement}}>Show
          Modal using element param</IonButton>
        <IonButton @expand="block" {{on "click" this.showAndHide}}>Show Modal,
          hide after 250 ms</IonButton>
        <IonButton @expand="block" {{on "click" this.showWithContext}}>Show
          Modal with Context</IonButton>
        <IonButton
          @expand="block"
          id="show-root-modal"
          {{on "click" this.showRoot}}
        >Show Root Modal</IonButton>
        <div id="count">Count: {{this.count}}</div>
        <div id="role">Dismissed with role: {{this.dismissedRole}}</div>
        <div id="data">Data: {{this.dataText}}</div>
        <div id="is-open">{{if this.withComponent.isOpen "open" "closed"}}</div>
      </IonContent>
    </IonPage>
  </template>
}

async function openModal(
  element: ParentNode,
  label: string,
): Promise<HTMLIonModalElement> {
  await click(findByText(element, label, 'ion-button'));
  await waitUntil(() => overlays('ion-modal').length > 0);
  const modal = overlays('ion-modal')[0]!;
  await waitForOverlay(modal, 'didPresent');
  return modal;
}

module('use-ion-modal', function (hooks) {
  setupRenderingTest(hooks);
  setupOverlayCleanup(hooks);

  test('display modal using component param', async function (this: RenderingTestContext, assert) {
    await render(<template><ModalHookPage /></template>);
    const modal = await openModal(
      this.element,
      'Show Modal using component param',
    );
    assert.dom('ion-title', modal).includesText('My Component Modal');
    assert.dom('#is-open').hasText('open', 'isOpen is tracked');

    await click(findByText(modal, 'Increment Count', 'ion-button'));
    await click(findByText(modal, 'Increment Count', 'ion-button'));
    assert.dom(modal).includesText('Count in modal: 2');

    const dismissed = waitForOverlay(modal, 'didDismiss');
    await click(findByText(modal, 'Close', 'ion-button'));
    await dismissed;
    await waitUntil(() => overlays('ion-modal').length === 0);
    assert.strictEqual(overlays('ion-modal').length, 0, 'modal removed');
    assert.dom('#count').hasText('Count: 2');
    assert.dom('#is-open').hasText('closed');
  });

  test('display modal and call dismiss to close it', async function (this: RenderingTestContext, assert) {
    await render(<template><ModalHookPage /></template>);
    const modal = await openModal(
      this.element,
      'Show Modal, hide after 250 ms',
    );
    assert.dom('ion-title', modal).includesText('My Element Modal');
    await waitForOverlay(modal, 'didDismiss');
    await waitUntil(() => overlays('ion-modal').length === 0);
    assert.strictEqual(overlays('ion-modal').length, 0);
  });

  test('display modal and dismiss with data and role', async function (this: RenderingTestContext, assert) {
    await render(<template><ModalHookPage /></template>);
    const modal = await openModal(
      this.element,
      'Show Modal using component param',
    );
    const dismissed = waitForOverlay(modal, 'didDismiss');
    await click(findByText(modal, 'Close', 'ion-button'));
    await dismissed;
    await settled();
    assert.strictEqual(overlays('ion-modal').length, 0);
    assert.dom('#role').hasText('Dismissed with role: close');
    assert.dom('#data').hasText('Data: {"test":true}');
  });

  test('display modal with context', async function (this: RenderingTestContext, assert) {
    this.owner.register('service:modal-context', ContextService);
    await render(<template><ModalHookPage /></template>);
    const modal = await openModal(this.element, 'Show Modal with Context');
    assert
      .dom('.ctx', modal)
      .hasText(
        'overriden value',
        "contents inject a service from the caller's owner",
      );
  });

  test('should render nested modal when modals are added and removed at the same time', async function (this: RenderingTestContext, assert) {
    await render(<template><ModalHookPage /></template>);
    await click('#show-root-modal');
    await waitUntil(() => overlays('ion-modal').length === 1);
    await waitForOverlay(overlays('ion-modal')[0]!, 'didPresent');
    assert.strictEqual(overlays('ion-modal').length, 1);

    await click(
      overlays('ion-modal')[0]!.querySelector('#show-secondary-modal')!,
    );
    await waitUntil(
      () =>
        overlays('ion-modal').length === 1 &&
        overlays('ion-modal')[0]!.textContent.includes(
          'This text should be visible',
        ),
    );
    assert.strictEqual(overlays('ion-modal').length, 1);
    assert
      .dom(overlays('ion-modal')[0])
      .includesText('This text should be visible');
  });

  test('destroying the context dismisses an open modal', async function (this: RenderingTestContext, assert) {
    class Toggle {
      @tracked show = true;
    }
    const toggle = new Toggle();
    const hide = () => (toggle.show = false);
    await render(
      <template>
        {{#if toggle.show}}<ModalHookPage />{{/if}}
        <button id="hide" type="button" {{on "click" (fn hide)}}>hide</button>
      </template>,
    );
    const modal = await openModal(
      this.element,
      'Show Modal using component param',
    );
    const dismissed = waitForOverlay(modal, 'didDismiss');
    await click('#hide');
    await dismissed;
    await waitUntil(() => overlays('ion-modal').length === 0);
    assert.strictEqual(
      overlays('ion-modal').length,
      0,
      'modal dismissed and removed',
    );
    assert.dom('#role').doesNotExist();
  });
});
