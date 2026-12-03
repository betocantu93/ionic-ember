import { setOwner } from '@ember/owner';
import {
  associateDestroyableChild,
  destroy,
  isDestroyed,
  isDestroying,
  registerDestructor,
} from '@ember/destroyable';

type Factory = new (owner: IonicOwner) => object;

export interface IonicOwnerOptions {
  /** `{ session: SessionService }` registers `service:session`. A class is instantiated lazily, once. */
  services?: Record<string, object | Factory>;
}

export interface IonicOwner {
  lookup(fullName: string): unknown;
  register(
    fullName: string,
    value: object | Factory,
    options?: { instantiate?: boolean },
  ): void;
  factoryFor(
    fullName: string,
  ): { class: unknown; create(props?: object): unknown } | undefined;
  hasRegistration(fullName: string): boolean;
  destroy(): void;
  readonly isDestroyed: boolean;
}

interface Registration {
  value: object | Factory;
  instantiate: boolean;
}

/**
 * A minimal owner for rendering Glimmer components without an Ember application (`renderComponent` in a plain
 * page, an Astro island, a micro-frontend). It is enough for `@service` injections and for sharing services between a
 * mount and the overlays or nav pages opened from it. It is not an `ApplicationInstance`: no resolver, no
 * initializers, no router.
 */
class StandaloneOwner implements IonicOwner {
  private registrations = new Map<string, Registration>();
  private instances = new Map<string, unknown>();

  constructor(options: IonicOwnerOptions = {}) {
    for (const [name, value] of Object.entries(options.services ?? {})) {
      this.register(`service:${name}`, value);
    }
    registerDestructor(this, () => {
      this.instances.clear();
      this.registrations.clear();
    });
  }

  /** True as soon as `destroy()` was called (destructors themselves run when the run loop flushes). */
  get isDestroyed(): boolean {
    return isDestroying(this) || isDestroyed(this);
  }

  register(
    fullName: string,
    value: object | Factory,
    options: { instantiate?: boolean } = {},
  ): void {
    const instantiate = options.instantiate ?? typeof value === 'function';
    this.registrations.set(fullName, { value, instantiate });
    this.instances.delete(fullName);
  }

  hasRegistration(fullName: string): boolean {
    return this.registrations.has(fullName);
  }

  lookup(fullName: string): unknown {
    if (this.instances.has(fullName)) return this.instances.get(fullName);
    const registration = this.registrations.get(fullName);
    if (!registration) return undefined;
    let instance: unknown = registration.value;
    if (registration.instantiate) {
      instance = new (registration.value as Factory)(this);
      setOwner(instance as object, this as never);
      associateDestroyableChild(this, instance as object);
    }
    this.instances.set(fullName, instance);
    return instance;
  }

  factoryFor(fullName: string) {
    const registration = this.registrations.get(fullName);
    if (!registration || !registration.instantiate) return undefined;
    const Class = registration.value as Factory;
    return {
      class: Class,
      create: (props: object = {}) => {
        const instance = new Class(this);
        Object.assign(instance, props);
        setOwner(instance, this as never);
        associateDestroyableChild(this, instance);
        return instance;
      },
    };
  }

  destroy(): void {
    destroy(this);
  }
}

export function createIonicOwner(options?: IonicOwnerOptions): IonicOwner {
  return new StandaloneOwner(options);
}

let shared: IonicOwner | undefined;

/** One owner per page, created on first use, for overlays opened without any owner. */
export function sharedStandaloneOwner(): IonicOwner {
  if (!shared || shared.isDestroyed) shared = createIonicOwner();
  return shared;
}
