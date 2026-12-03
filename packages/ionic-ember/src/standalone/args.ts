/**
 * `renderComponent` reads args as own enumerable properties of a plain object; reactive args must be getters. This
 * normalizes what callers pass:
 *
 * - a plain object: its property descriptors are copied, so getters stay getters (and stay reactive);
 * - a function (thunk): called once to learn the keys; each key becomes a getter that calls the thunk again;
 * - a class instance: its own and prototype accessors (e.g. `@tracked` fields) become getters on the instance.
 */
export function toArgs(
  input: Record<string, unknown> | (() => Record<string, unknown>) | undefined,
): Record<string, unknown> {
  if (!input) return {};
  if (typeof input === 'function') {
    const thunk = input;
    const out: Record<string, unknown> = {};
    for (const key of Object.keys(thunk())) {
      Object.defineProperty(out, key, {
        enumerable: true,
        get: () => thunk()[key],
      });
    }
    return out;
  }
  const proto = Object.getPrototypeOf(input) as object | null;
  if (proto === Object.prototype || proto === null) {
    return Object.defineProperties(
      {},
      Object.getOwnPropertyDescriptors(input),
    ) as Record<string, unknown>;
  }
  // Class instance: expose own fields and prototype getters as getters bound to the instance.
  const out: Record<string, unknown> = {};
  const keys = new Set<string>(Object.keys(input));
  for (
    let p: object | null = proto;
    p && p !== Object.prototype;
    p = Object.getPrototypeOf(p) as object | null
  ) {
    for (const [key, desc] of Object.entries(
      Object.getOwnPropertyDescriptors(p),
    )) {
      if (key !== 'constructor' && desc.get) keys.add(key);
    }
  }
  for (const key of keys) {
    Object.defineProperty(out, key, {
      enumerable: true,
      get: () => (input as Record<string, unknown>)[key],
    });
  }
  return out;
}
