import { module, test } from 'qunit';
import type { RenderingTestContext } from '@ember/test-helpers';
import { setupRenderingTest } from 'ember-qunit';
import { click, render, waitUntil } from '@ember/test-helpers';
import Component from '@glimmer/component';
import { on } from '@ember/modifier';
import IonPage from '#src/components/ion-page.gts';
import IonButton from '#src/components/routing/ion-button.gts';
import IonItem from '#src/components/routing/ion-item.gts';
import {
  IonContent,
  IonList,
  IonListHeader,
} from '#src/components/generated/index.ts';
import { useIonPopover } from '#src/overlays/use-ion-popover.ts';
import {
  findByText,
  overlays,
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

class PopoverHookPage extends Component {
  popover = useIonPopover(this, PopoverList, {
    onHide: () => void this.popover.dismiss(),
  });

  show = (e: MouseEvent) => this.popover.present({ event: e });
  showAndHide = (e: MouseEvent) => {
    void this.popover.present({ event: e });
    setTimeout(() => void this.popover.dismiss(), 250);
  };

  <template>
    <IonPage>
      <IonContent>
        <IonButton @expand="block" {{on "click" this.show}}>Show Popover with
          component param</IonButton>
        <IonButton @expand="block" {{on "click" this.showAndHide}}>Show Popover,
          hide after 250 ms</IonButton>
      </IonContent>
    </IonPage>
  </template>
}

async function openPopover(
  element: ParentNode,
  label: string,
): Promise<HTMLIonPopoverElement> {
  await click(findByText(element, label, 'ion-button'));
  await waitUntil(() => overlays('ion-popover').length > 0);
  const popover = overlays('ion-popover')[0]!;
  await waitForOverlay(popover, 'didPresent');
  return popover;
}

module('use-ion-popover', function (hooks) {
  setupRenderingTest(hooks);
  setupOverlayCleanup(hooks);

  test('display popover using component param', async function (this: RenderingTestContext, assert) {
    await render(<template><PopoverHookPage /></template>);
    const popover = await openPopover(
      this.element,
      'Show Popover with component param',
    );
    assert.dom('ion-list-header', popover).includesText('Ionic');

    const dismissed = waitForOverlay(popover, 'didDismiss');
    await click(findByText(popover, 'Close', 'ion-item'));
    await dismissed;
    await waitUntil(() => overlays('ion-popover').length === 0);
    assert.strictEqual(overlays('ion-popover').length, 0);
  });

  test('display popover and call dismiss to close it', async function (this: RenderingTestContext, assert) {
    await render(<template><PopoverHookPage /></template>);
    const popover = await openPopover(
      this.element,
      'Show Popover, hide after 250 ms',
    );
    assert.dom('ion-list-header', popover).includesText('Ionic');
    await waitForOverlay(popover, 'didDismiss');
    await waitUntil(() => overlays('ion-popover').length === 0);
    assert.strictEqual(overlays('ion-popover').length, 0);
  });
});
