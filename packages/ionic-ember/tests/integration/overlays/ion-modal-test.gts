import { module, test } from 'qunit';
import type { RenderingTestContext } from '@ember/test-helpers';
import { setupRenderingTest } from 'ember-qunit';
import { click, render, settled, waitUntil } from '@ember/test-helpers';
import Component from '@glimmer/component';
import Service, { service } from '@ember/service';
import { tracked } from '@glimmer/tracking';
import { on } from '@ember/modifier';
import IonPage from '#src/components/ion-page.gts';
import IonButton from '#src/components/routing/ion-button.gts';
import IonCard from '#src/components/routing/ion-card.gts';
import {
  IonContent,
  IonDatetime,
  IonDatetimeButton,
  IonHeader,
  IonTitle,
  IonToolbar,
} from '#src/components/generated/index.ts';
import IonModal from '#src/components/overlays/ion-modal.gts';
import {
  findByText,
  isVisible,
  overlays,
  realClick,
  setupOverlayCleanup,
  waitForOverlay,
} from '../../helpers/overlay.ts';

const Body = <template>
  <IonPage>
    <IonHeader>
      <IonToolbar>
        <IonTitle>My Modal</IonTitle>
      </IonToolbar>
    </IonHeader>
    <IonContent>
      Count in modal:
      {{@count}}
      <IonButton @expand="block" {{on "click" @onIncrement}}>Increment Count</IonButton>
      <IonButton @expand="block" {{on "click" @onDismiss}}>Close</IonButton>
    </IonContent>
  </IonPage>
</template> satisfies import('@ember/component/template-only').TOC<{
  Args: { count: number; onDismiss: () => void; onIncrement: () => void };
}>;

class ContextService extends Service {
  value = 'overriden value';
}

class ModalWithContext extends Component {
  @service('modal-context') declare ctx: ContextService;
  <template>
    <div class="ctx">{{this.ctx.value}}</div>
  </template>
}

class ModalPage extends Component {
  @tracked count = 0;
  @tracked show = false;
  @tracked showContext = false;

  increment = () => this.count++;
  open = () => (this.show = true);
  hide = () => (this.show = false);
  openAndHide = () => {
    this.show = true;
    setTimeout(() => (this.show = false), 250);
  };
  openContext = () => (this.showContext = true);
  hideContext = () => (this.showContext = false);

  <template>
    <IonPage>
      <IonContent @fullscreen={{true}}>
        <IonModal
          id="main-modal"
          @isOpen={{this.show}}
          class="my-class"
          @onDidDismiss={{this.hide}}
        >
          <Body
            @count={{this.count}}
            @onDismiss={{this.hide}}
            @onIncrement={{this.increment}}
          />
        </IonModal>
        <IonModal
          id="context-modal"
          @isOpen={{this.showContext}}
          @onDidDismiss={{this.hideContext}}
        >
          <ModalWithContext />
        </IonModal>

        <IonButton @expand="block" {{on "click" this.open}}>Show Modal</IonButton>
        <IonButton @expand="block" {{on "click" this.openAndHide}}>Show Modal,
          hide after 250 ms</IonButton>
        <IonButton @expand="block" {{on "click" this.openContext}}>Show Modal
          with Context</IonButton>
        <div id="count">Count: {{this.count}}</div>
      </IonContent>
    </IonPage>
  </template>
}

function modal(selector: string): HTMLIonModalElement {
  const el = document.querySelector<HTMLIonModalElement>(selector);
  if (!el) throw new Error(`no ${selector}`);
  return el;
}

module('ion-modal', function (hooks) {
  setupRenderingTest(hooks);
  setupOverlayCleanup(hooks);

  test('display modal', async function (this: RenderingTestContext, assert) {
    await render(<template><ModalPage /></template>);
    const el = modal('#main-modal');
    const presented = waitForOverlay(el, 'didPresent');
    await click(findByText(this.element, 'Show Modal', 'ion-button'));
    await presented;
    assert.dom('ion-title', el).includesText('My Modal');
    assert.notStrictEqual(
      el.parentElement?.className,
      'ion-ember-overlay-anchor',
      'relocated by core while open',
    );

    await click(findByText(el, 'Increment Count', 'ion-button'));
    await click(findByText(el, 'Increment Count', 'ion-button'));
    assert.dom(el).includesText('Count in modal: 2');

    const dismissed = waitForOverlay(el, 'didDismiss');
    await click(findByText(el, 'Close', 'ion-button'));
    await dismissed;
    await settled();
    assert.dom('#count').hasText('Count: 2');
    assert.false(isVisible(el), 'hidden after dismiss');
    assert
      .dom('ion-title', el)
      .doesNotExist('contents unmounted after dismiss');
  });

  test('display modal and call dismiss to close it', async function (this: RenderingTestContext, assert) {
    await render(<template><ModalPage /></template>);
    const el = modal('#main-modal');
    const presented = waitForOverlay(el, 'didPresent');
    await click(
      findByText(this.element, 'Show Modal, hide after 250 ms', 'ion-button'),
    );
    await presented;
    assert.dom('ion-title', el).includesText('My Modal');
    await waitForOverlay(el, 'didDismiss');
    await settled();
    assert.false(isVisible(el));
  });

  test('display modal with context', async function (this: RenderingTestContext, assert) {
    this.owner.register('service:modal-context', ContextService);
    await render(<template><ModalPage /></template>);
    const el = modal('#context-modal');
    const presented = waitForOverlay(el, 'didPresent');
    await click(
      findByText(this.element, 'Show Modal with Context', 'ion-button'),
    );
    await presented;
    assert
      .dom('div.ctx', el)
      .hasText('overriden value', "block content reaches the owner's services");
  });
});

class ConditionalSibling extends Component {
  @tracked items = ['Item 1'];
  @tracked isOpen = true;

  addItem = () =>
    (this.items = [...this.items, `Item ${this.items.length + 1}`]);
  closed = () => (this.isOpen = false);
  dismiss = () =>
    void document
      .querySelector<HTMLIonModalElement>('#sibling-modal')!
      .dismiss();

  <template>
    <IonContent>
      {{#each this.items as |item|}}<IonCard>Before {{item}}</IonCard>{{/each}}
      <IonModal
        id="sibling-modal"
        @isOpen={{this.isOpen}}
        @onWillDismiss={{this.addItem}}
        @onDidDismiss={{this.closed}}
      >
        <IonContent>
          Modal Content
          <IonButton {{on "click" this.dismiss}}>Close</IonButton>
        </IonContent>
      </IonModal>
      {{#each this.items as |item|}}<IonCard>After {{item}}</IonCard>{{/each}}
    </IonContent>
  </template>
}

class Conditional extends Component {
  @tracked showIonModal = false;
  @tracked isOpen = true;

  renderModal = () => {
    this.showIonModal = true;
    this.isOpen = true;
  };
  closed = () => {
    this.isOpen = false;
    this.showIonModal = false;
  };
  dismiss = () =>
    void document.querySelector<HTMLIonModalElement>('ion-modal')!.dismiss();

  <template>
    <IonContent>
      <IonButton id="renderModalBtn" {{on "click" this.renderModal}}>Render
        Modal</IonButton>
      {{#if this.showIonModal}}
        <IonModal @isOpen={{this.isOpen}} @onDidDismiss={{this.closed}}>
          <IonContent>
            Modal Content
            <IonButton
              id="dismissModalBtn"
              {{on "click" this.dismiss}}
            >Close</IonButton>
          </IonContent>
        </IonModal>
      {{/if}}
    </IonContent>
  </template>
}

class DatetimeButtonPage extends Component {
  @tracked showIonModal = false;
  @tracked isOpen = true;

  renderModal = () => {
    this.showIonModal = true;
    this.isOpen = true;
  };
  closed = () => {
    this.isOpen = false;
    this.showIonModal = false;
  };

  <template>
    <IonContent>
      <IonButton id="renderModalBtn" {{on "click" this.renderModal}}>Render
        Modal</IonButton>
      {{#if this.showIonModal}}
        <IonModal
          id="outerModal"
          @isOpen={{this.isOpen}}
          @onDidDismiss={{this.closed}}
        >
          <IonContent>
            Modal Content
            <IonDatetimeButton @datetime="startDate" />
            <IonModal id="datetimeModal" @keepContentsMounted={{true}}>
              <IonDatetime
                id="startDate"
                @preferWheel={{true}}
                @presentation="date"
                @name="startDate"
                @showDefaultButtons={{true}}
                @color="primary"
              />
            </IonModal>
          </IonContent>
        </IonModal>
      {{/if}}
    </IonContent>
  </template>
}

module('ion-modal | IonModal: conditional rendering', function (hooks) {
  setupRenderingTest(hooks);
  setupOverlayCleanup(hooks);

  test('should push a new IonCard when dismissed', async function (this: RenderingTestContext, assert) {
    await render(<template><ConditionalSibling /></template>);
    const el = modal('#sibling-modal');
    await waitForOverlay(el, 'didPresent');
    assert
      .dom('ion-card')
      .exists({ count: 2 }, 'a card before and after the modal');

    const dismissed = waitForOverlay(el, 'didDismiss');
    await click(findByText(el, 'Close', 'ion-button'));
    await dismissed;
    await settled();
    assert.dom('ion-card').exists({ count: 4 });
    assert.deepEqual(
      Array.from(this.element.querySelectorAll('ion-card')).map((c) =>
        c.textContent.trim(),
      ),
      ['Before Item 1', 'Before Item 2', 'After Item 1', 'After Item 2'],
      'siblings keep their order around the anchor',
    );
  });

  test('should be conditionally rendered', async function (this: RenderingTestContext, assert) {
    await render(<template><Conditional /></template>);
    assert.strictEqual(overlays('ion-modal').length, 0);
    await click('#renderModalBtn');
    await waitUntil(() => overlays('ion-modal').length === 1);
    const el = overlays('ion-modal')[0]!;
    await waitForOverlay(el, 'didPresent');
    assert.true(isVisible(el));

    const dismissed = waitForOverlay(el, 'didDismiss');
    await click(el.querySelector('#dismissModalBtn')!);
    await dismissed;
    await settled();
    assert.strictEqual(
      overlays('ion-modal').length,
      0,
      'unrendered after dismiss',
    );
    assert.dom('#renderModalBtn').exists();
  });

  test('should display an inline modal within a modal', async function (this: RenderingTestContext, assert) {
    await render(<template><DatetimeButtonPage /></template>);
    assert.strictEqual(overlays('ion-modal').length, 0);
    await click('#renderModalBtn');
    await waitUntil(() => document.querySelector('#outerModal'));
    const outer = modal('#outerModal');
    await waitForOverlay(outer, 'didPresent');
    assert.true(isVisible(outer));

    const inner = modal('#datetimeModal');
    const button = document.querySelector('ion-datetime-button')!;
    await waitUntil(() => button.shadowRoot?.querySelector('#date-button'));
    const presented = waitForOverlay(inner, 'didPresent');
    realClick(button.shadowRoot!.querySelector('#date-button'));
    await presented;
    assert.true(isVisible(inner), 'nested modal visible');
    assert.dom('ion-datetime', inner).exists();
    assert.notStrictEqual(
      getComputedStyle(inner.querySelector('ion-datetime')!).display,
      'none',
    );
  });
});

module('ion-modal | IonModal: multiple children', function (hooks) {
  setupRenderingTest(hooks);
  setupOverlayCleanup(hooks);

  test('should render a root .ion-page when passed multiple children', async function (this: RenderingTestContext, assert) {
    await render(
      <template>
        <IonContent>
          <IonButton id="show-modal">Show Modal</IonButton>
          <IonModal @trigger="show-modal">
            <div class="child-content">Content A</div>
            <div class="child-content">Content B</div>
          </IonModal>
        </IonContent>
      </template>,
    );
    const el = modal('ion-modal');
    const presented = waitForOverlay(el, 'didPresent');
    await click('#show-modal');
    await presented;
    assert.true(isVisible(el));
    assert.strictEqual(el.querySelectorAll('.ion-page').length, 1);
    assert.strictEqual(
      el.querySelectorAll('.ion-page .child-content').length,
      2,
    );
  });
});
