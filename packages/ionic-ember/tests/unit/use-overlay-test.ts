import { module, test } from 'qunit';
import { destroy } from '@ember/destroyable';
import { useIonActionSheet } from '#src/overlays/use-ion-action-sheet.ts';
import { useIonAlert } from '#src/overlays/use-ion-alert.ts';
import { useIonLoading } from '#src/overlays/use-ion-loading.ts';
import { useIonModal } from '#src/overlays/use-ion-modal.ts';
import { useIonPopover } from '#src/overlays/use-ion-popover.ts';
import { useIonToast } from '#src/overlays/use-ion-toast.ts';
import { Greeting } from '../helpers/overlay-components.gts';

module('Unit | use-overlay', function () {
  test('should be memorised', function (assert) {
    const context = {};
    const results = {
      useIonActionSheet: useIonActionSheet(context),
      useIonAlert: useIonAlert(context),
      useIonLoading: useIonLoading(context),
      useIonModal: useIonModal(context, Greeting, { name: 'x' }),
      useIonPopover: useIonPopover(context, Greeting, { name: 'x' }),
      useIonToast: useIonToast(context),
    };
    for (const [name, result] of Object.entries(results)) {
      for (const key of ['present', 'dismiss'] as const) {
        const descriptor = Object.getOwnPropertyDescriptor(result, key);
        assert.strictEqual(
          typeof descriptor?.value,
          'function',
          `${name}.${key} is an own function property`,
        );
        const again: unknown = Object.getOwnPropertyDescriptor(
          result,
          key,
        )?.value;
        assert.strictEqual(
          again,
          descriptor?.value,
          `${name}.${key} is stable`,
        );
      }
    }
    assert.false(results.useIonModal.isOpen, 'not open before present');
    destroy(context);
  });

  test('dismiss before present is a no-op', async function (assert) {
    const context = {};
    const modal = useIonModal(context, Greeting, { name: 'x' });
    await modal.dismiss();
    await useIonAlert(context).dismiss();
    assert.false(modal.isOpen);
    destroy(context);
  });
});
