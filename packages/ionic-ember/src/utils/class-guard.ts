/**
 * Stencil adds host classes (`md`, `hydrated`, `button-solid`, ...) with `classList`. Glimmer updates a dynamic
 * `class={{...}}` with `setAttribute('class', value)`, which would wipe them. The guard intercepts writes of the
 * `class` attribute on one element and merges them, with the algorithm of `getClassName` in @ionic/react's
 * `attachProps.ts`: classes the caller owned before and dropped are removed, classes the caller adds are added,
 * every other class stays.
 */

const GUARDED = new WeakMap<Element, ClassGuard>();

export class ClassGuard {
  /** Classes owned by the caller through the `class` attribute. */
  attributeClasses = new Set<string>();
  /** Classes owned by the caller through `@class`. */
  argClasses = new Set<string>();

  private el: Element;

  constructor(el: Element) {
    this.el = el;
  }

  applyAttribute(value: string | null): void {
    this.attributeClasses = this.merge(this.attributeClasses, value);
  }

  applyArg(value: string | null | undefined): void {
    this.argClasses = this.merge(this.argClasses, value ?? null);
  }

  private merge(previous: Set<string>, value: string | null): Set<string> {
    const next = new Set((value ?? '').split(/\s+/).filter(Boolean));
    const list = this.el.classList;
    for (const cls of previous) {
      if (!next.has(cls) && !this.ownedElsewhere(cls, previous))
        list.remove(cls);
    }
    for (const cls of next) list.add(cls);
    return next;
  }

  private ownedElsewhere(cls: string, self: Set<string>): boolean {
    const other =
      self === this.attributeClasses ? this.argClasses : this.attributeClasses;
    return other.has(cls);
  }
}

export function installClassGuard(el: Element): ClassGuard {
  let guard = GUARDED.get(el);
  if (guard) return guard;
  guard = new ClassGuard(el);
  GUARDED.set(el, guard);
  // What is in the attribute right now came from the template (static `class="..."` or the first dynamic value).
  const initial = el.getAttribute('class');
  const stencilOwned = new Set(['hydrated']);
  guard.attributeClasses = new Set(
    (initial ?? '').split(/\s+/).filter((c) => c && !stencilOwned.has(c)),
  );

  const nativeSet = el.setAttribute;
  const nativeRemove = el.removeAttribute;
  const g = guard;
  Object.defineProperty(el, 'setAttribute', {
    configurable: true,
    value(this: Element, name: string, value: string) {
      if (name.toLowerCase() === 'class') {
        g.applyAttribute(String(value));
        return;
      }
      nativeSet.call(this, name, value);
    },
  });
  Object.defineProperty(el, 'removeAttribute', {
    configurable: true,
    value(this: Element, name: string) {
      if (name.toLowerCase() === 'class') {
        g.applyAttribute(null);
        return;
      }
      nativeRemove.call(this, name);
    },
  });
  return guard;
}

export function getClassGuard(el: Element): ClassGuard | undefined {
  return GUARDED.get(el);
}
