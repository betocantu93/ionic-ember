import type { ModalOptions } from '@ionic/core/components';
import { modalController } from './controllers.ts';
import { useOverlay } from './use-overlay.ts';
import type { ArgsOf, ArgsOrThunk, HookOverlayOptions } from './types.ts';

export interface UseIonModalResult {
  /** Presents the modal. Resolves once it is presented. Does nothing while one is open. */
  present(
    options?: Omit<ModalOptions, 'component' | 'componentProps'> &
      HookOverlayOptions,
  ): Promise<void>;
  /** Dismisses the modal. */
  dismiss(data?: unknown, role?: string): Promise<void>;
  /** Whether the modal is open (tracked). */
  readonly isOpen: boolean;
}

/**
 * @ionic/react `useIonModal`, Ember style: `useIonModal(this, Details, () => ({ item: this.item }))`.
 *
 * - `context`: a destroyable (component, service, ...). Its owner renders the contents (so they can inject your
 *   services); when it is destroyed, an open modal is dismissed.
 * - `component`: a strict-mode Glimmer component; `args`: its args, typed against its signature, as an object
 *   (getters stay reactive) or a thunk (re-evaluated per arg, keys must be stable).
 */
export function useIonModal<C extends object>(
  context: object,
  ...rest: object extends ArgsOf<C>
    ? [component: C, args?: ArgsOrThunk<NoInfer<ArgsOf<C>>>]
    : [component: C, args: ArgsOrThunk<NoInfer<ArgsOf<C>>>]
): UseIonModalResult {
  const [component, args] = rest;
  const handle = useOverlay<ModalOptions, HTMLIonModalElement>(
    context,
    'ionModal',
    modalController,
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
