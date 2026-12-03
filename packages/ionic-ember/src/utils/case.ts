/** `labelPlacement` → `label-placement` (same rule as @ionic/react `camelToDashCase`). */
export function camelToDashCase(str: string): string {
  return str.replace(/([A-Z])/g, (m: string) => `-${m[0]!.toLowerCase()}`);
}

/** `onIonChange` → `ionChange`; `onDidDismiss` → `didDismiss`. Returns `null` when the key is not an event arg. */
export function eventNameForArg(key: string): string | null {
  if (key.length < 3 || !key.startsWith('on')) return null;
  const third = key[2]!;
  if (third !== third.toUpperCase() || third === third.toLowerCase())
    return null;
  const rest = key.substring(2);
  return rest[0]!.toLowerCase() + rest.substring(1);
}
