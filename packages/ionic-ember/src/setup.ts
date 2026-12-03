import type { IonicConfig, Platforms } from '@ionic/core/components';
import {
  getPlatforms as coreGetPlatforms,
  initialize,
  isPlatform as coreIsPlatform,
} from '@ionic/core/components';

/**
 * Same as `setupIonicReact`: marks the document as using the custom-elements build (no hydration step, so nothing
 * is hidden while waiting for it) and initializes Ionic's global config.
 */
export function setupIonicEmber(config: IonicConfig = {}): void {
  if (typeof document !== 'undefined') {
    document.documentElement.classList.add('ion-ce');
  }
  initialize({ ...config });
}

interface IonicGlobal {
  config?: { get(key: string, fallback?: unknown): unknown };
}

/** `window.Ionic.config`, or `null` before `setupIonicEmber`. */
export function getConfig(): IonicGlobal['config'] | null {
  if (typeof window === 'undefined') return null;
  const ionic = (window as unknown as { Ionic?: IonicGlobal }).Ionic;
  return ionic?.config ?? null;
}

export function isPlatform(platform: Platforms): boolean {
  return coreIsPlatform(window, platform);
}

export function getPlatforms(): string[] {
  return coreGetPlatforms(window);
}
