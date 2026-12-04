import type { LogLevel } from '@ionic/core/components';
import { getConfig } from '../setup.ts';

/**
 * Spelled out instead of imported as a value, as in @ionic/react's `utils/debug.ts`. The template type still breaks
 * the build on a rename.
 */
const DEBUG: `${LogLevel.DEBUG}` = 'DEBUG';

/** Whether the app opted into debug logging with `logLevel: 'DEBUG'` (any casing: query parameters are raw strings). */
function isDebugEnabled(): boolean {
  const logLevel = getConfig()?.get('logLevel');
  return typeof logLevel === 'string' && logLevel.toUpperCase() === DEBUG;
}

export type DebugLogger = (event: string, getData?: () => unknown) => void;

/**
 * Logger namespaced to a package, e.g. `ionic-ember-router`. The payload is a function, so nothing it collects runs
 * while logging is off. Port of `createDebugLogger` from @ionic/react.
 */
export function createDebugLogger(namespace: string): DebugLogger {
  return (event, getData) => {
    if (!isDebugEnabled()) return;

    const prefix = `[Ionic Debug]: [${namespace}] - ${event}`;
    const data = getData?.();

    if (data === undefined) {
      console.log(prefix);
      return;
    }

    let serialized: string;
    try {
      serialized = JSON.stringify(data);
    } catch {
      // A circular reference in the payload must not break navigation.
      serialized = '[unserializable payload]';
    }

    console.log(prefix, serialized);
  };
}
