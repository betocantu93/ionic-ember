import { registerDestructor } from '@ember/destroyable';
import { tracked } from '@glimmer/tracking';

export interface UseKeyboardResult {
  /** Tracked. */
  readonly isOpen: boolean;
  /** Tracked; `0` while closed. */
  readonly keyboardHeight: number;
  unregister(): void;
}

class KeyboardState implements UseKeyboardResult {
  @tracked isOpen = false;
  @tracked keyboardHeight = 0;
  unregister = (): void => undefined;
}

/**
 * @ionic/vue's `useKeyboard()`: follows `ionKeyboardDidShow` / `ionKeyboardDidHide` on `window`. `isOpen` and
 * `keyboardHeight` are tracked properties instead of refs. Stops listening when `context` is destroyed, or through
 * `unregister()`.
 */
export function useKeyboard(context: object): UseKeyboardResult {
  const state = new KeyboardState();

  const showCallback = (ev: Event) => {
    state.isOpen = true;
    state.keyboardHeight = (
      ev as CustomEvent<{ keyboardHeight: number }>
    ).detail.keyboardHeight;
  };
  const hideCallback = () => {
    state.isOpen = false;
    state.keyboardHeight = 0;
  };

  state.unregister = () => {
    if (typeof window !== 'undefined') {
      window.removeEventListener('ionKeyboardDidShow', showCallback);
      window.removeEventListener('ionKeyboardDidHide', hideCallback);
    }
  };

  if (typeof window !== 'undefined') {
    window.addEventListener('ionKeyboardDidShow', showCallback);
    window.addEventListener('ionKeyboardDidHide', hideCallback);
  }
  registerDestructor(context, state.unregister);

  return state;
}
