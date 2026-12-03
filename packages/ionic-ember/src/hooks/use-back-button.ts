import { registerDestructor } from '@ember/destroyable';
import type { BackButtonEvent } from '@ionic/core/components';

export type BackButtonHandler = (
  processNextHandler: () => void,
) => Promise<unknown> | void | null;

export interface UseBackButtonResult {
  unregister(): void;
}

/**
 * @ionic/vue's `useBackButton(priority, handler)`: registers `handler` for the hardware back button (Android,
 * `hardwareBackButton: true`) at `priority`. Unregisters when `context` is destroyed, or through `unregister()`.
 *
 *   constructor(owner, args) { super(owner, args); useBackButton(this, 10, (next) => { ...; next(); }); }
 */
export function useBackButton(
  context: object,
  priority: number,
  handler: BackButtonHandler,
): UseBackButtonResult {
  const callback = (ev: Event) =>
    (ev as BackButtonEvent).detail.register(
      priority,
      (processNextHandler: () => void) => {
        const result = handler(processNextHandler);
        return result === null ? undefined : result;
      },
    );
  const unregister = () =>
    document.removeEventListener('ionBackButton', callback);

  document.addEventListener('ionBackButton', callback);
  registerDestructor(context, unregister);

  return { unregister };
}
