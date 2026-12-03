import { module, test } from 'qunit';
import type { RenderingTestContext } from '@ember/test-helpers';
import { setupRenderingTest } from 'ember-qunit';
import { click, render, settled, waitUntil } from '@ember/test-helpers';
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { on } from '@ember/modifier';
import IonPage from '#src/components/ion-page.gts';
import IonButton from '#src/components/routing/ion-button.gts';
import {
  IonButtons,
  IonContent,
  IonHeader,
  IonInput,
  IonLabel,
  IonTitle,
  IonToolbar,
} from '#src/components/generated/index.ts';
import IonActionSheet from '#src/components/overlays/ion-action-sheet.gts';
import IonAlert from '#src/components/overlays/ion-alert.gts';
import IonLoading from '#src/components/overlays/ion-loading.gts';
import IonModal from '#src/components/overlays/ion-modal.gts';
import IonPopover from '#src/components/overlays/ion-popover.gts';
import IonToast from '#src/components/overlays/ion-toast.gts';
import {
  actionSheetController,
  alertController,
  loadingController,
  modalController,
  popoverController,
  toastController,
} from '#src/overlays/controllers.ts';
import {
  isVisible,
  overlays,
  realClick,
  setupOverlayCleanup,
  waitForOverlay,
} from '../../helpers/overlay.ts';

const dismissModal = () => void modalController.dismiss();
const dismissPopover = () => void popoverController.dismiss();

const ModalContent = <template>
  <IonPage>
    <IonHeader>
      <IonToolbar>
        <IonButtons slot="end">
          <IonButton
            id="dismiss"
            {{on "click" dismissModal}}
          >Dismiss</IonButton>
        </IonButtons>
        <IonTitle>Modal</IonTitle>
      </IonToolbar>
    </IonHeader>
    <IonContent class="ion-padding">
      <IonLabel id="title">{{@title}}</IonLabel>
      <IonInput aria-label={{@title}} />
    </IonContent>
  </IonPage>
</template> satisfies import('@ember/component/template-only').TOC<{
  Args: { title?: string };
}>;

const PopoverContent = <template>
  <IonContent class="ion-padding">
    <IonButton id="dismiss" {{on "click" dismissPopover}}>Dismiss</IonButton>
    <br />
    <div id="title">{{@title}}</div>
  </IonContent>
</template> satisfies import('@ember/component/template-only').TOC<{
  Args: { title?: string };
}>;

type OverlayType =
  'alert' | 'action-sheet' | 'loading' | 'modal' | 'popover' | 'toast';

class Settings {
  @tracked componentType: OverlayType = 'alert';
  @tracked presentationType: 'controller' | 'component' = 'controller';
}

const LIFECYCLE = [
  'willPresent',
  'didPresent',
  'willDismiss',
  'didDismiss',
] as const;
const LONG = [
  'ionModalWillPresent',
  'ionModalDidPresent',
  'ionModalWillDismiss',
  'ionModalDidDismiss',
] as const;

class OverlaysPage extends Component<{ Args: { settings: Settings } }> {
  @tracked isActionSheetOpen = false;
  @tracked isAlertOpen = false;
  @tracked isLoadingOpen = false;
  @tracked isToastOpen = false;
  @tracked isModalOpen = false;
  @tracked isPopoverOpen = false;
  @tracked popoverEvent: Event | undefined;
  @tracked counts: Record<string, number> = Object.fromEntries(
    [...LIFECYCLE, ...LONG].map((k) => [k, 0]),
  );

  overlayProps = { title: 'Custom Title' };
  alertButtons = [
    { text: 'Cancel', role: 'cancel', cssClass: 'secondary' },
    { text: 'Okay' },
  ];
  actionSheetButtons = [
    { text: 'Delete', role: 'destructive' },
    { text: 'Share' },
    { text: 'Cancel', role: 'cancel' },
  ];
  toastButtons = [{ text: 'Close', role: 'close' }];

  bump = (name: string) => () =>
    (this.counts = { ...this.counts, [name]: this.counts[name]! + 1 });
  onModalWillPresent = this.bump('willPresent');
  onModalDidPresent = () => {
    this.bump('didPresent')();
    this.isModalOpen = true;
  };
  onModalWillDismiss = this.bump('willDismiss');
  onModalDidDismiss = () => {
    this.bump('didDismiss')();
    this.isModalOpen = false;
  };
  onIonModalWillPresent = this.bump('ionModalWillPresent');
  onIonModalDidPresent = this.bump('ionModalDidPresent');
  onIonModalWillDismiss = this.bump('ionModalWillDismiss');
  onIonModalDidDismiss = this.bump('ionModalDidDismiss');

  closeActionSheet = () => (this.isActionSheetOpen = false);
  closeAlert = () => (this.isAlertOpen = false);
  closeLoading = () => (this.isLoadingOpen = false);
  closeToast = () => (this.isToastOpen = false);
  closePopover = () => {
    this.isPopoverOpen = false;
    this.popoverEvent = undefined;
  };

  async openModal() {
    const modal = await modalController.create({
      cssClass: 'ion-modal-controller',
      component: ModalContent,
      componentProps: this.overlayProps,
    });
    for (const name of [...LIFECYCLE, ...LONG])
      modal.addEventListener(name, this.bump(name));
    await modal.present();
  }

  present = (ev: MouseEvent) => {
    const controller = this.args.settings.presentationType === 'controller';
    switch (this.args.settings.componentType) {
      case 'alert':
        if (controller)
          void alertController
            .create({
              cssClass: 'ion-alert-controller',
              buttons: this.alertButtons,
              header: 'Alert!',
            })
            .then((o) => o.present());
        else this.isAlertOpen = true;
        break;
      case 'action-sheet':
        if (controller)
          void actionSheetController
            .create({
              cssClass: 'ion-action-sheet-controller',
              buttons: this.actionSheetButtons,
            })
            .then((o) => o.present());
        else this.isActionSheetOpen = true;
        break;
      case 'loading':
        if (controller)
          void loadingController
            .create({
              cssClass: 'ion-loading-controller',
              message: 'Loading',
              duration: 2000,
              backdropDismiss: true,
            })
            .then((o) => o.present());
        else this.isLoadingOpen = true;
        break;
      case 'toast':
        if (controller)
          void toastController
            .create({
              cssClass: 'ion-toast-controller',
              header: 'Toast!',
              buttons: this.toastButtons,
            })
            .then((o) => o.present());
        else this.isToastOpen = true;
        break;
      case 'modal':
        if (controller) void this.openModal();
        else this.isModalOpen = true;
        break;
      case 'popover':
        if (controller)
          void popoverController
            .create({
              cssClass: 'ion-popover-controller',
              component: PopoverContent,
              event: ev,
              componentProps: this.overlayProps,
            })
            .then((o) => o.present());
        else {
          this.popoverEvent = ev;
          this.isPopoverOpen = true;
        }
        break;
    }
  };

  changeLoadingProps = () => {
    this.isLoadingOpen = true;
    setTimeout(() => {
      this.isLoadingOpen = false;
      setTimeout(() => (this.isLoadingOpen = true), 10);
    }, 10);
  };

  <template>
    <IonPage data-pageid="overlays">
      <IonContent @fullscreen={{true}}>
        <IonButton id="present-overlay" {{on "click" this.present}}>Present
          Overlay</IonButton>
        <IonButton
          id="change-loading-props"
          {{on "click" this.changeLoadingProps}}
        >Quickly Change Loading Props</IonButton>

        <div class="ion-padding">
          {{#each-in this.counts as |name count|}}
            <div id={{name}}>{{count}}</div>
          {{/each-in}}
        </div>

        <IonActionSheet
          @isOpen={{this.isActionSheetOpen}}
          @buttons={{this.actionSheetButtons}}
          @onDidDismiss={{this.closeActionSheet}}
        />
        <IonAlert
          @isOpen={{this.isAlertOpen}}
          @header="Alert!"
          @buttons={{this.alertButtons}}
          @onDidDismiss={{this.closeAlert}}
        />
        <IonLoading
          @isOpen={{this.isLoadingOpen}}
          @duration={{2000}}
          @message="Loading"
          @backdropDismiss={{true}}
          @onDidDismiss={{this.closeLoading}}
        />
        <IonModal
          @isOpen={{this.isModalOpen}}
          @onWillPresent={{this.onModalWillPresent}}
          @onDidPresent={{this.onModalDidPresent}}
          @onWillDismiss={{this.onModalWillDismiss}}
          @onDidDismiss={{this.onModalDidDismiss}}
          @onIonModalWillPresent={{this.onIonModalWillPresent}}
          @onIonModalDidPresent={{this.onIonModalDidPresent}}
          @onIonModalWillDismiss={{this.onIonModalWillDismiss}}
          @onIonModalDidDismiss={{this.onIonModalDidDismiss}}
        >
          <ModalContent @title={{this.overlayProps.title}} />
        </IonModal>
        <IonPopover
          @cssClass="popover-inline"
          @isOpen={{this.isPopoverOpen}}
          @event={{this.popoverEvent}}
          @onDidDismiss={{this.closePopover}}
        >
          <PopoverContent @title={{this.overlayProps.title}} />
        </IonPopover>
        <IonToast
          @isOpen={{this.isToastOpen}}
          @duration={{2000}}
          @message="Toast"
          @buttons={{this.toastButtons}}
          @onDidDismiss={{this.closeToast}}
        />
      </IonContent>
    </IonPage>
  </template>
}

const SHADOW = new Set(['ion-modal', 'ion-popover']);

async function presentOverlay(
  settings: Settings,
  type: OverlayType,
  presentation: 'controller' | 'component',
) {
  settings.componentType = type;
  settings.presentationType = presentation;
  await settled();
  await click('#present-overlay');
}

/** The overlay element presented by the controller (by css class) or the inline one. */
async function presented(
  tag: string,
  presentation: 'controller' | 'component',
): Promise<HTMLElement> {
  const selector =
    presentation === 'controller' ? `${tag}.${tag}-controller` : tag;
  await waitUntil(() => document.querySelector(selector));
  const el = document.querySelector<HTMLElement>(selector)!;
  await waitForOverlay(el, 'didPresent');
  return el;
}

function clickBackdrop(el: HTMLElement, tag: string): void {
  const root = SHADOW.has(tag) ? el.shadowRoot! : el;
  realClick(root.querySelector('ion-backdrop'));
}

function lifecycleText(element: ParentNode, ids: readonly string[]): string[] {
  return ids.map((id) =>
    element.querySelector(`[data-pageid=overlays] #${id}`)!.textContent.trim(),
  );
}

module('controllers', function (hooks) {
  setupRenderingTest(hooks);
  setupOverlayCleanup(hooks);

  let settings: Settings;
  hooks.beforeEach(async function () {
    const current = new Settings();
    settings = current;
    await render(<template><OverlaysPage @settings={{current}} /></template>);
  });

  for (const type of [
    'alert',
    'action-sheet',
    'loading',
    'modal',
    'popover',
  ] as const) {
    const tag = `ion-${type}`;
    test(`should open and close ${tag} via controller`, async function (assert) {
      await presentOverlay(settings, type, 'controller');
      const el = await presented(tag, 'controller');
      assert.true(isVisible(el));
      const dismissed = waitForOverlay(el, 'didDismiss');
      clickBackdrop(el, tag);
      await dismissed;
      await waitUntil(
        () => !document.querySelector(`${tag}.${tag}-controller`),
      );
      assert.dom(`${tag}.${tag}-controller`, document.body).doesNotExist();
    });
  }

  test('should open and close ion-toast via controller', async function (assert) {
    await presentOverlay(settings, 'toast', 'controller');
    const el = await presented('ion-toast', 'controller');
    const dismissed = waitForOverlay(el, 'didDismiss');
    realClick(el.shadowRoot!.querySelector('button'));
    await dismissed;
    await waitUntil(
      () => !document.querySelector('ion-toast.ion-toast-controller'),
    );
    assert.dom('ion-toast.ion-toast-controller', document.body).doesNotExist();
  });

  for (const type of [
    'alert',
    'action-sheet',
    'loading',
    'modal',
    'popover',
  ] as const) {
    const tag = `ion-${type}`;
    test(`should open and close ${tag} via component`, async function (assert) {
      await presentOverlay(settings, type, 'component');
      const el = await presented(tag, 'component');
      assert.true(isVisible(el));
      const dismissed = waitForOverlay(el, 'didDismiss');
      clickBackdrop(el, tag);
      await dismissed;
      await settled();
      assert.false(isVisible(el), 'inline overlays stay in the DOM, hidden');
    });
  }

  test('should open and close ion-toast via component', async function (assert) {
    await presentOverlay(settings, 'toast', 'component');
    const el = await presented('ion-toast', 'component');
    const dismissed = waitForOverlay(el, 'didDismiss');
    realClick(el.shadowRoot!.querySelector('button'));
    await dismissed;
    await settled();
    assert.false(isVisible(el));
  });

  test('should pass props to modal via controller', async function (assert) {
    await presentOverlay(settings, 'modal', 'controller');
    const el = await presented('ion-modal', 'controller');
    assert.dom('ion-content #title', el).hasText('Custom Title');
  });

  test('should pass props to modal via component', async function (assert) {
    await presentOverlay(settings, 'modal', 'component');
    const el = await presented('ion-modal', 'component');
    assert.dom('ion-content #title', el).hasText('Custom Title');
  });

  test('should pass props to popover via controller', async function (assert) {
    await presentOverlay(settings, 'popover', 'controller');
    const el = await presented('ion-popover', 'controller');
    assert.dom('ion-content #title', el).hasText('Custom Title');
  });

  test('should pass props to popover via component', async function (assert) {
    await presentOverlay(settings, 'popover', 'component');
    await waitUntil(() => document.querySelector('ion-popover.popover-inline'));
    const el = await presented('ion-popover.popover-inline', 'component');
    assert.dom('ion-content #title', el).hasText('Custom Title');
  });

  test('should only open one instance at a time when props change quickly on component', async function (assert) {
    await click('#change-loading-props');
    await new Promise((resolve) => setTimeout(resolve, 100));
    await settled();
    assert.strictEqual(overlays('ion-loading').length, 1);
  });

  for (const [title, presentation, ids] of [
    ['should fire lifecycle events on overlays', 'component', LIFECYCLE],
    ['should fire long-form lifecycle events on overlays', 'component', LONG],
    [
      'should fire lifecycle events on controller overlays',
      'controller',
      LIFECYCLE,
    ],
    [
      'should fire long-form lifecycle events on controller overlays',
      'controller',
      LONG,
    ],
  ] as const) {
    test(title, async function (this: RenderingTestContext, assert) {
      for (let round = 1; round <= 2; round++) {
        await presentOverlay(settings, 'modal', presentation);
        const el = await presented('ion-modal', presentation);
        await settled();
        assert.deepEqual(lifecycleText(this.element, ids), [
          `${round}`,
          `${round}`,
          `${round - 1}`,
          `${round - 1}`,
        ]);
        const dismissed = waitForOverlay(el, 'didDismiss');
        await click(el.querySelector('#dismiss')!);
        await dismissed;
        await settled();
        assert.deepEqual(lifecycleText(this.element, ids), [
          `${round}`,
          `${round}`,
          `${round}`,
          `${round}`,
        ]);
        if (presentation === 'controller')
          await waitUntil(() => overlays('ion-modal').length === 1);
      }
    });
  }

  for (const presentation of ['component', 'controller'] as const) {
    test(`should unmount modal via ${presentation}`, async function (assert) {
      await presentOverlay(settings, 'modal', presentation);
      let el = await presented('ion-modal', presentation);
      let input = el.querySelector('ion-input')!;
      assert.strictEqual(input.value ?? '', '');
      input.value = '1';

      const dismissed = waitForOverlay(el, 'didDismiss');
      await click(el.querySelector('#dismiss')!);
      await dismissed;
      await settled();
      if (presentation === 'controller')
        await waitUntil(
          () => !document.querySelector('ion-modal.ion-modal-controller'),
        );

      await presentOverlay(settings, 'modal', presentation);
      el = await presented('ion-modal', presentation);
      input = el.querySelector('ion-input')!;
      assert.strictEqual(input.value ?? '', '', 'contents were re-created');
    });
  }
});
