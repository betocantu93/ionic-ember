import Modifier from 'ember-modifier';
import { registerDestructor } from '@ember/destroyable';
import type Owner from '@ember/owner';
import type { ArgsFor } from 'ember-modifier';
import { camelToDashCase, eventNameForArg } from '../utils/case.ts';
import { installClassGuard } from '../utils/class-guard.ts';

export interface ModelBinding {
  prop: 'value' | 'checked';
  event: 'ionChange' | 'ionInput';
}

export interface IonBindOptions {
  /** Arg names the wrapper handles itself. */
  skip?: readonly string[];
  /** `@onUpdate` two-way binding (Vue's `componentModels`). */
  model?: ModelBinding;
}

interface IonBindSignature {
  Element: HTMLElement;
  Args: {
    Positional: [args: object];
    Named: IonBindOptions;
  };
}

type Handler = (event: Event) => unknown;

const NOOP = () => {};

/** Keys never forwarded to the element. */
const RESERVED = new Set(['onUpdate', 'class']);

/**
 * Applies a wrapper's `@args` to the custom element it renders:
 *
 * - `@camelCase` → element **property** (only for args that were passed, so defaults are never erased).
 * - `@onIonChange` → listener for `ionChange` (one stable listener, the handler is swapped).
 * - `@class` → merged with Stencil's host classes.
 * - `@onUpdate` (when `model` is given) → called with `event.detail[prop]` for events whose target is the element.
 *
 * Port of `attachProps` / `syncEvent` from @ionic/react's `react-component-lib`.
 */
export default class IonBind extends Modifier<IonBindSignature> {
  private el?: HTMLElement;
  private written = new Map<string, unknown>();
  private listeners = new Map<
    string,
    { current: Handler; listener: EventListener }
  >();
  private modelListener?: { event: string; listener: EventListener };
  private latestArgs: Record<string, unknown> = {};

  constructor(owner: Owner, args: ArgsFor<IonBindSignature>) {
    super(owner, args);
    registerDestructor(this, () => this.teardown());
  }

  modify(el: HTMLElement, [args]: [object], named: IonBindOptions): void {
    this.el = el;
    const guard = installClassGuard(el);
    const source = args as Record<string, unknown>;
    const skip = named.skip;
    const seenEvents = new Set<string>();
    const current: Record<string, unknown> = {};

    for (const key of Object.keys(source)) {
      if (skip?.includes(key)) continue;
      const value = source[key];
      current[key] = value;
      if (key === 'class') {
        guard.applyArg(value as string | undefined);
        continue;
      }
      if (RESERVED.has(key)) continue;
      const eventName = eventNameForArg(key);
      if (eventName) {
        seenEvents.add(eventName);
        this.syncEvent(
          el,
          eventName,
          typeof value === 'function' ? (value as Handler) : NOOP,
        );
        continue;
      }
      this.syncProp(el, key, value);
    }

    // Handlers that were passed before and are gone now become no-ops (properties stay, as in React).
    for (const [name, entry] of this.listeners) {
      if (!seenEvents.has(name)) entry.current = NOOP;
    }

    this.latestArgs = current;
    if (named.model && !this.modelListener) this.installModel(el, named.model);
  }

  private syncProp(el: HTMLElement, key: string, value: unknown): void {
    if (this.written.has(key) && Object.is(this.written.get(key), value))
      return;
    this.written.set(key, value);
    (el as unknown as Record<string, unknown>)[key] = value;
    if (
      (value === undefined || value === null) &&
      key in HTMLElement.prototype
    ) {
      el.removeAttribute(key);
      el.removeAttribute(camelToDashCase(key));
    }
  }

  private syncEvent(el: HTMLElement, name: string, handler: Handler): void {
    const existing = this.listeners.get(name);
    if (existing) {
      existing.current = handler;
      return;
    }
    const entry = {
      current: handler,
      listener: ((event: Event) => entry.current(event)) as EventListener,
    };
    this.listeners.set(name, entry);
    el.addEventListener(name, entry.listener);
  }

  private installModel(el: HTMLElement, model: ModelBinding): void {
    const listener = ((event: CustomEvent<Record<string, unknown>>) => {
      if (event.target !== el) return;
      const onUpdate = this.latestArgs['onUpdate'];
      if (typeof onUpdate === 'function') {
        (onUpdate as (value: unknown, e: Event) => void)(
          event.detail?.[model.prop],
          event,
        );
      }
    }) as EventListener;
    this.modelListener = { event: model.event, listener };
    el.addEventListener(model.event, listener);
  }

  private teardown(): void {
    const el = this.el;
    if (!el) return;
    for (const [name, entry] of this.listeners)
      el.removeEventListener(name, entry.listener);
    this.listeners.clear();
    if (this.modelListener)
      el.removeEventListener(
        this.modelListener.event,
        this.modelListener.listener,
      );
    this.modelListener = undefined;
  }
}

export { IonBind as ionBind };
