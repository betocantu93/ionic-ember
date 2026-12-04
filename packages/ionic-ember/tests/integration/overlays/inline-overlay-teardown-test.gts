import { module, test } from 'qunit';
import type { RenderingTestContext } from '@ember/test-helpers';
import { setupRenderingTest } from 'ember-qunit';
import { render, settled } from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import IonModal from '#src/components/overlays/ion-modal.gts';
import IonPopover from '#src/components/overlays/ion-popover.gts';
import {
  overlays,
  setupOverlayCleanup,
  waitForOverlay,
} from '../../helpers/overlay.ts';

class State {
  @tracked show = true;
  @tracked open = false;
  @tracked innerOpen = false;
}

/** What CoreDelegate does when an overlay presents: move the host somewhere else in the document. */
function teleport(el: Element): void {
  const dest = document.createElement('div');
  dest.className = 'teleport-destination';
  document.body.appendChild(dest);
  dest.appendChild(el);
}

function anchorOf(el: Element | null): boolean {
  return Boolean(
    el?.parentElement?.classList.contains('ion-ember-overlay-anchor'),
  );
}

function setupTeardownTest(hooks: NestedHooks): void {
  setupRenderingTest(hooks);
  setupOverlayCleanup(hooks);
  hooks.afterEach(function () {
    for (const el of Array.from(
      document.querySelectorAll('.teleport-destination'),
    ))
      el.remove();
  });
}

module(
  'inline-overlay-teardown | createInlineOverlayComponent: cachedOriginalParent',
  function (hooks) {
    setupTeardownTest(hooks);

    test('redirects cachedOriginalParent for a portaled overlay but not a nested one', async function (this: RenderingTestContext, assert) {
      // Adapted: nothing is portaled, so no redirect is needed. Core caches the anchor (at the template position) as
      // the original parent of both, and each returns under its anchor after a dismiss.
      const state = new State();
      await render(
        <template>
          <div class="ion-page" id="page">
            <IonModal
              id="outer"
              @keepContentsMounted={{true}}
              @isOpen={{state.open}}
            >
              <IonPopover id="inner" />
            </IonModal>
          </div>
        </template>,
      );
      const modal = document.querySelector('#outer') as HTMLIonModalElement & {
        cachedOriginalParent?: Element;
      };
      const popover = document.querySelector(
        '#inner',
      ) as HTMLIonPopoverElement & { cachedOriginalParent?: Element };
      await settled();
      assert.true(anchorOf(modal), 'modal starts in its anchor');
      assert.strictEqual(
        modal.cachedOriginalParent,
        modal.parentElement,
        'core caches the anchor',
      );
      assert.strictEqual(
        popover.cachedOriginalParent,
        undefined,
        'popover has no such cache',
      );
      assert.strictEqual(
        modal.parentElement!.closest('.ion-page')?.id,
        'page',
        'the anchor resolves the enclosing page',
      );

      const presented = waitForOverlay(modal, 'didPresent');
      state.open = true;
      await presented;
      assert.false(anchorOf(modal), 'relocated while open');
      const dismissed = waitForOverlay(modal, 'didDismiss');
      state.open = false;
      await dismissed;
      await settled();
      assert.true(anchorOf(modal), 'back under its anchor after dismiss');
    });
  },
);

module(
  'inline-overlay-teardown | createInlineOverlayComponent: unmount cleanup',
  function (hooks) {
    setupTeardownTest(hooks);

    test('removes a relocated overlay on unmount even when it never opened', async function (this: RenderingTestContext, assert) {
      const state = new State();
      await render(<template>{{#if state.show}}<IonModal />{{/if}}</template>);
      const modal = document.querySelector('ion-modal')!;
      teleport(modal);
      state.show = false;
      await settled();
      assert.strictEqual(document.querySelector('ion-modal'), null);
    });

    test('removes a normally-portaled overlay on unmount (no relocation)', async function (this: RenderingTestContext, assert) {
      const state = new State();
      await render(<template>{{#if state.show}}<IonModal />{{/if}}</template>);
      assert.ok(document.querySelector('ion-modal'));
      state.show = false;
      await settled();
      assert.strictEqual(document.querySelector('ion-modal'), null);
    });

    test('removes an open, relocated overlay on unmount', async function (this: RenderingTestContext, assert) {
      const state = new State();
      let dismissCalls = 0;
      const onDidDismiss = () => dismissCalls++;
      await render(
        <template>
          {{#if state.show}}<IonModal
              @isOpen={{true}}
              @onDidDismiss={{onDidDismiss}}
            >open</IonModal>{{/if}}
        </template>,
      );
      const modal = document.querySelector('ion-modal')!;
      await waitForOverlay(modal, 'didPresent');
      assert.false(anchorOf(modal), 'core relocated it');
      state.show = false;
      await settled();
      await new Promise((resolve) => setTimeout(resolve, 50));
      assert.strictEqual(document.querySelector('ion-modal'), null, 'removed');
      assert.strictEqual(
        dismissCalls,
        0,
        "the destroyed wrapper's callbacks do not run",
      );
      assert.false(
        document.body.classList.contains('backdrop-no-scroll'),
        'root lock released',
      );
    });

    test('removes a relocated nested overlay on unmount even when it never opened', async function (this: RenderingTestContext, assert) {
      const state = new State();
      await render(
        <template>
          {{#if state.show}}<IonModal @keepContentsMounted={{true}}><IonPopover
              /></IonModal>{{/if}}
        </template>,
      );
      const popover = document.querySelector('ion-popover')!;
      assert.ok(popover);
      teleport(popover);
      state.show = false;
      await settled();
      assert.strictEqual(document.querySelector('ion-popover'), null);
    });

    test('removes an open, relocated nested overlay on unmount', async function (this: RenderingTestContext, assert) {
      const state = new State();
      await render(
        <template>
          {{#if state.show}}
            <IonModal @keepContentsMounted={{true}}><IonPopover
                @isOpen={{state.innerOpen}}
              >inner</IonPopover></IonModal>
          {{/if}}
        </template>,
      );
      const popover = document.querySelector('ion-popover')!;
      const presented = waitForOverlay(popover, 'didPresent');
      state.innerOpen = true;
      await presented;
      assert.false(anchorOf(popover), 'core relocated the nested popover');
      state.show = false;
      await settled();
      assert.strictEqual(document.querySelector('ion-popover'), null);
      assert.strictEqual(overlays('ion-modal').length, 0);
    });
  },
);

module(
  'inline-overlay-teardown | createInlineOverlayComponent: hidden subtree',
  function (hooks) {
    setupTeardownTest(hooks);

    test('redirects cachedOriginalParent once across repeated hide/reveal cycles', async function (this: RenderingTestContext, assert) {
      // Adapted: repeated present/dismiss cycles always return the overlay under the same anchor.
      const state = new State();
      await render(
        <template>
          <IonModal @isOpen={{state.open}}>content</IonModal>
        </template>,
      );
      const modal = document.querySelector('ion-modal')!;
      const anchor = modal.parentElement;
      for (let i = 0; i < 2; i++) {
        const presented = waitForOverlay(modal, 'didPresent');
        state.open = true;
        await presented;
        const dismissed = waitForOverlay(modal, 'didDismiss');
        state.open = false;
        await dismissed;
        await settled();
        assert.strictEqual(
          modal.parentElement,
          anchor,
          `cycle ${i + 1}: back under the anchor`,
        );
      }
    });

    test('leaves the cachedOriginalParent redirect to the reveal when the host is ready while hidden', async function (this: RenderingTestContext, assert) {
      // Adapted: an overlay that has never been presented already has its anchor as original parent.
      await render(
        <template>
          <IonModal @keepContentsMounted={{true}}>content</IonModal>
        </template>,
      );
      const modal = document.querySelector(
        'ion-modal',
      ) as HTMLIonModalElement & {
        cachedOriginalParent?: Element;
      };
      await settled();
      assert.true(anchorOf(modal));
      assert.strictEqual(modal.cachedOriginalParent, modal.parentElement);
    });

    test('leaves a wrapper that is already a direct child in place', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <IonModal><span class="modal-content">content</span></IonModal>
        </template>,
      );
      const modal = document.querySelector('ion-modal')!;
      modal.dispatchEvent(new CustomEvent('willPresent'));
      await settled();
      const wrapper = modal.querySelector<HTMLElement>('.ion-delegate-host')!;
      assert.ok(wrapper, 'contents rendered on willPresent');
      // Core renders its own nodes after the wrapper; re-appending a wrapper in place would reorder it past them.
      const coreNode = document.createElement('div');
      modal.appendChild(coreNode);
      modal.dispatchEvent(new CustomEvent('didDismiss'));
      assert.strictEqual(wrapper.nextElementSibling, coreNode);
      await settled();
      assert
        .dom('.ion-delegate-host', modal)
        .doesNotExist('contents unmounted');
    });

    test('moves a wrapper that is not a direct child back before unmounting it', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <IonModal><span class="modal-content">content</span></IonModal>
        </template>,
      );
      const modal = document.querySelector('ion-modal')!;
      modal.dispatchEvent(new CustomEvent('willPresent'));
      await settled();
      const wrapper = modal.querySelector<HTMLElement>('.ion-delegate-host')!;
      const slotLike = document.createElement('div');
      modal.appendChild(slotLike);
      slotLike.appendChild(wrapper);
      modal.dispatchEvent(new CustomEvent('didDismiss'));
      assert.strictEqual(
        wrapper.parentElement,
        modal,
        're-appended to the overlay element',
      );
      await settled();
      assert
        .dom('.modal-content', modal)
        .doesNotExist('Glimmer removed it without errors');
    });
  },
);
