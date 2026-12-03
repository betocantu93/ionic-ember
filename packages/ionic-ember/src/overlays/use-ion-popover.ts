import type { PopoverOptions } from '@ionic/core/components';
import { popoverController } from './controllers.ts';
import { useOverlay } from './use-overlay.ts';
import type { ArgsOf, ArgsOrThunk, HookOverlayOptions } from './types.ts';

export interface UseIonPopoverResult {
  /** Presents the popover. Resolves once it is presented. Does nothing while one is open. */
  present(
    options?: Omit<PopoverOptions, 'component' | 'componentProps'> &
      HookOverlayOptions,
  ): Promise<void>;
  /** Dismisses the popover. */
  dismiss(data?: unknown, role?: string): Promise<void>;
  /** Whether the popover is open (tracked). */
  readonly isOpen: boolean;
}

/**
 * @ionic/react `useIonPopover`, Ember style: `useIonPopover(this, Menu, () => ({ item: this.item }))`.
 *
 * - `context`: a destroyable (component, service, ...). Its owner renders the contents (so they can inject your
 *   services); when it is destroyed, an open popover is dismissed.
 * - `component`: a strict-mode Glimmer component; `args`: its args, typed against its signature, as an object
 *   (getters stay reactive) or a thunk (re-evaluated per arg, keys must be stable).
 */
export function useIonPopover<C extends object>(
  context: object,
  ...rest: object extends ArgsOf<C>
    ? [component: C, args?: ArgsOrThunk<NoInfer<ArgsOf<C>>>]
    : [component: C, args: ArgsOrThunk<NoInfer<ArgsOf<C>>>]
): UseIonPopoverResult {
  const [component, args] = rest;
  const handle = useOverlay<PopoverOptions, HTMLIonPopoverElement>(
    context,
    'ionPopover',
    popoverController,
    component,
    args,
  );
  return {
    present: handle.present,
    dismiss: handle.dismiss,
    get isOpen() {
      return handle.isOpen;
    },
  };
}
