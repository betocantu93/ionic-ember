import { module, test } from 'qunit';
import type { RenderingTestContext } from '@ember/test-helpers';
import { setupRenderingTest } from 'ember-qunit';
import { click, render, settled, waitUntil } from '@ember/test-helpers';
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { on } from '@ember/modifier';
import IonPage from '#src/components/ion-page.gts';
import IonButton from '#src/components/routing/ion-button.gts';
import IonItem from '#src/components/routing/ion-item.gts';
import IonIcon from '#src/components/ion-icon.gts';
import {
  IonContent,
  IonHeader,
  IonList,
  IonListHeader,
  IonTitle,
  IonToolbar,
} from '#src/components/generated/index.ts';
import IonPopover from '#src/components/overlays/ion-popover.gts';
import { arrowForward } from 'ionicons/icons';
import {
  findByText,
  isVisible,
  setupOverlayCleanup,
  waitForOverlay,
} from '../../helpers/overlay.ts';

const PopoverList = <template>
  <IonList>
    <IonListHeader>Ionic</IonListHeader>
    <IonItem @button={{true}}>Learn Ionic</IonItem>
    <IonItem @button={{true}}>Documentation</IonItem>
    <IonItem @button={{true}}>Showcase</IonItem>
    <IonItem @button={{true}}>GitHub Repo</IonItem>
    <IonItem
      @lines="none"
      @detail={{false}}
      @button={{true}}
      {{on "click" @onHide}}
    >Close</IonItem>
  </IonList>
</template> satisfies import('@ember/component/template-only').TOC<{
  Args: { onHide: () => void };
}>;

class PopoverPage extends Component {
  @tracked showPopover = false;
  @tracked event: Event | undefined;
  @tracked renderItem = true;

  hide = () => {
    this.showPopover = false;
    this.event = undefined;
  };
  show = (e: MouseEvent) => {
    this.showPopover = true;
    this.event = e;
  };
  showAndHide = (e: MouseEvent) => {
    this.show(e);
    setTimeout(this.hide, 250);
  };
  removeItem = () => (this.renderItem = false);

  <template>
    <IonPage>
      <IonContent>
        <IonPopover
          id="main-popover"
          @isOpen={{this.showPopover}}
          @event={{this.event}}
          @onDidDismiss={{this.hide}}
        >
          <PopoverList @onHide={{this.hide}} />
        </IonPopover>
        <IonButton @expand="block" {{on "click" this.show}}>Show Popover</IonButton>
        <IonButton @expand="block" {{on "click" this.showAndHide}}>Show Popover,
          hide after 250 ms</IonButton>
        {{#if this.renderItem}}
          <IonItem>
            <IonButton id="openPopover">Open</IonButton>
            <IonPopover
              id="popoverInItem"
              @trigger="openPopover"
              @dismissOnSelect={{true}}
            >
              <IonButton id="removeItem" {{on "click" this.removeItem}}>Remove
                Item</IonButton>
            </IonPopover>
          </IonItem>
        {{/if}}
      </IonContent>
    </IonPage>
  </template>
}

function popover(selector: string): HTMLIonPopoverElement {
  const el = document.querySelector<HTMLIonPopoverElement>(selector);
  if (!el) throw new Error(`no ${selector}`);
  return el;
}

module('ion-popover', function (hooks) {
  setupRenderingTest(hooks);
  setupOverlayCleanup(hooks);

  test('display popover', async function (this: RenderingTestContext, assert) {
    await render(<template><PopoverPage /></template>);
    const el = popover('#main-popover');
    const presented = waitForOverlay(el, 'didPresent');
    await click(findByText(this.element, 'Show Popover', 'ion-button'));
    await presented;
    assert.dom('ion-list-header', el).includesText('Ionic');

    const dismissed = waitForOverlay(el, 'didDismiss');
    await click(findByText(el, 'Close', 'ion-item'));
    await dismissed;
    await settled();
    assert.false(isVisible(el));
  });

  test('display popover and call dismiss to close it', async function (this: RenderingTestContext, assert) {
    await render(<template><PopoverPage /></template>);
    const el = popover('#main-popover');
    const presented = waitForOverlay(el, 'didPresent');
    await click(
      findByText(this.element, 'Show Popover, hide after 250 ms', 'ion-button'),
    );
    await presented;
    assert.dom('ion-list-header', el).includesText('Ionic');
    await waitForOverlay(el, 'didDismiss');
    await settled();
    assert.false(isVisible(el));
  });

  test('display popover and remove containing element', async function (this: RenderingTestContext, assert) {
    await render(<template><PopoverPage /></template>);
    const el = popover('#popoverInItem');
    const presented = waitForOverlay(el, 'didPresent');
    await click('#openPopover');
    await presented;
    await click(el.querySelector('#removeItem')!);
    await waitUntil(() => !document.querySelector('#popoverInItem'));
    assert.dom('#popoverInItem', document.body).doesNotExist();
  });
});

class NestedPopover extends Component {
  closeMenu = () =>
    void document
      .querySelector<HTMLIonPopoverElement>('#menu-popover')!
      .dismiss();
  closeSubmenu = () =>
    void document
      .querySelector<HTMLIonPopoverElement>('#submenu-popover')!
      .dismiss();

  <template>
    <IonPage>
      <IonHeader>
        <IonToolbar>
          <IonTitle>Nested Popover</IonTitle>
        </IonToolbar>
      </IonHeader>
      <IonContent class="ion-padding">
        <IonButton id="open">Show Popover</IonButton>
        <IonPopover id="menu-popover" @trigger="open">
          <IonList>
            <IonListHeader>Menu Items</IonListHeader>
            <IonItem>Item 1</IonItem>
            <IonItem>Item 2</IonItem>
            <IonItem>Item 3</IonItem>
            <IonItem @button={{true}} id="item-4">
              More
              <IonIcon @icon={{arrowForward}} slot="end" />
            </IonItem>
            <IonItem
              @button={{true}}
              id="close-menu-popover"
              {{on "click" this.closeMenu}}
            >Close</IonItem>
          </IonList>
          <IonPopover id="submenu-popover" @trigger="item-4" @side="right">
            <IonList>
              <IonListHeader>Submenu Items</IonListHeader>
              <IonItem>Item 1</IonItem>
              <IonItem>Item 2</IonItem>
              <IonItem>Item 3</IonItem>
              <IonItem
                id="close-submenu-popover"
                @button={{true}}
                {{on "click" this.closeSubmenu}}
              >Close</IonItem>
            </IonList>
          </IonPopover>
        </IonPopover>
      </IonContent>
    </IonPage>
  </template>
}

module('ion-popover | IonPopover: nested', function (hooks) {
  setupRenderingTest(hooks);
  setupOverlayCleanup(hooks);

  test('display nested popover', async function (this: RenderingTestContext, assert) {
    await render(<template><NestedPopover /></template>);
    const menu = popover('#menu-popover');
    const presented = waitForOverlay(menu, 'didPresent');
    await click('#open');
    await presented;
    assert.dom('ion-list-header', menu).includesText('Menu Items');

    await waitUntil(() => document.querySelector('#submenu-popover'));
    const submenu = popover('#submenu-popover');
    const subPresented = waitForOverlay(submenu, 'didPresent');
    await click(document.querySelector('#item-4')!);
    await subPresented;
    assert.dom('ion-list-header', submenu).includesText('Submenu Items');

    const dismissed = waitForOverlay(menu, 'didDismiss');
    await click(document.querySelector('#close-menu-popover')!);
    await dismissed;
    await settled();
    await waitUntil(() => !document.querySelector('#submenu-popover'));
    assert
      .dom('#submenu-popover', document.body)
      .doesNotExist('the nested popover is gone');
    assert
      .dom('#menu-popover', document.body)
      .exists('the parent stays in the DOM');
    assert.false(isVisible(menu), 'the parent is dismissed');
  });
});
