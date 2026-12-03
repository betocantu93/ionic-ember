/**
 * Type test (checked by `pnpm lint:types`), port of @ionic/react `overlay-hook-types.spec.tsx`
 * "type checks component props at compile time": `useIonModal` / `useIonPopover` args are checked against the
 * component's signature. The QUnit test only makes the module part of the run.
 */
import { module, test } from 'qunit';
import Component from '@glimmer/component';
import type { TOC } from '@ember/component/template-only';
import { useIonModal } from '#src/overlays/use-ion-modal.ts';
import { useIonPopover } from '#src/overlays/use-ion-popover.ts';

class Required extends Component<{ Args: { title: string; count?: number } }> {
  get label(): string {
    return `${this.args.title} ${this.args.count ?? 0}`;
  }
  <template>{{this.label}}</template>
}

const Optional: TOC<{ Args: { title?: string } }> = <template>
  {{@title}}
</template>;
const NoArgs = <template>nothing</template>;

function typeChecks(context: object) {
  useIonModal(context, Required, { title: 'ok' });
  useIonModal(context, Required, () => ({ title: 'thunk', count: 1 }));
  // @ts-expect-error required arg missing
  useIonModal(context, Required, {});
  // @ts-expect-error wrong arg type
  useIonModal(context, Required, { title: 1 });
  // @ts-expect-error args required when the component has a required arg
  useIonModal(context, Required);

  useIonPopover(context, Optional);
  useIonPopover(context, Optional, { title: 'x' });
  // @ts-expect-error wrong arg type on a template-only component
  useIonPopover(context, Optional, { title: 2 });
  useIonModal(context, NoArgs);

  // Passing `dismiss` back in through the args (the reason for NoInfer in React) type checks.
  const modal = useIonModal(
    context,
    Component<{ Args: { onClose: () => void } }>,
    {
      onClose: () => void modal.dismiss(),
    },
  );
}

module('Types | overlay hooks', function () {
  test('type checks component props at compile time', function (assert) {
    assert.strictEqual(typeof typeChecks, 'function');
  });
});
