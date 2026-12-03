import { getOwner } from '@ember/owner';
import {
  isDestroyed,
  isDestroying,
  registerDestructor,
} from '@ember/destroyable';
import { tracked } from '@glimmer/tracking';
import type {
  FrameworkDelegate,
  OverlayEventDetail,
} from '@ionic/core/components';
import { EmberDelegate, toArgs } from './delegate.ts';
import { sharedOwner } from './shared-owner.ts';
import type { HookOverlayOptions } from './types.ts';

export interface OverlayElement extends HTMLElement {
  present(): Promise<void>;
  dismiss(data?: unknown, role?: string): Promise<boolean>;
}

interface Controller<Opts, El> {
  create(options: Opts): Promise<El>;
}

type OverlayEvent = CustomEvent<OverlayEventDetail>;

const NAMES = [
  'DidDismiss',
  'DidPresent',
  'WillDismiss',
  'WillPresent',
] as const;

function isGone(context: object): boolean {
  return isDestroying(context) || isDestroyed(context);
}

/**
 * State of one overlay opened by a `use*` function. `present` / `dismiss` are stable own properties (the
 * "memorised" behavior of the React hooks).
 */
class OverlayHandle<Opts extends object, El extends OverlayElement> {
  @tracked isOpen = false;
  overlay: El | undefined;
  private creating = false;
  private detach: (() => void) | undefined;
  private readonly context: object;
  private readonly displayName: string;
  private readonly controller: Controller<Opts, El>;
  private readonly buildOptions: (rest: object) => Opts;

  constructor(
    context: object,
    displayName: string,
    controller: Controller<Opts, El>,
    buildOptions: (rest: object) => Opts,
  ) {
    this.context = context;
    this.displayName = displayName;
    this.controller = controller;
    this.buildOptions = buildOptions;
    registerDestructor(context, () => this.teardown());
  }

  present = async (
    options: Partial<Opts> & HookOverlayOptions = {},
  ): Promise<void> => {
    // One overlay at a time, also while the previous `create` is still pending.
    if (this.overlay || this.creating) return;
    const {
      onDidDismiss,
      onWillDismiss,
      onDidPresent,
      onWillPresent,
      ...rest
    } = options;
    this.creating = true;
    let overlay: El;
    try {
      overlay = await this.controller.create(this.buildOptions(rest));
    } finally {
      this.creating = false;
    }
    if (isGone(this.context)) {
      overlay.remove();
      return;
    }
    this.overlay = overlay;

    const callbacks: Record<
      (typeof NAMES)[number],
      ((e: OverlayEvent) => void) | undefined
    > = {
      DidDismiss: (event) => {
        onDidDismiss?.(event);
        this.detach?.();
        this.detach = undefined;
        if (this.overlay === overlay) this.overlay = undefined;
        this.isOpen = false;
      },
      DidPresent: onDidPresent,
      WillDismiss: onWillDismiss,
      WillPresent: onWillPresent,
    };
    const listeners = NAMES.map((name) => {
      const eventName = `${this.displayName}${name}`;
      const listener = (event: Event) =>
        callbacks[name]?.(event as OverlayEvent);
      overlay.addEventListener(eventName, listener);
      return [eventName, listener] as const;
    });
    this.detach = () => {
      for (const [eventName, listener] of listeners)
        overlay.removeEventListener(eventName, listener);
    };

    this.isOpen = true;
    await overlay.present();
  };

  dismiss = async (data?: unknown, role?: string): Promise<void> => {
    const overlay = this.overlay;
    if (overlay) await overlay.dismiss(data, role);
    if (this.overlay === overlay) this.overlay = undefined;
  };

  private teardown(): void {
    const overlay = this.overlay;
    this.overlay = undefined;
    if (!overlay) return;
    // The context is gone: its callbacks must not run. Dismissing removes a controller overlay and, through the
    // delegate, destroys what was rendered into it.
    this.detach?.();
    this.detach = undefined;
    overlay
      .dismiss(undefined, 'context-destroyed')
      .catch(() => overlay.remove());
  }
}

/** The owner overlay contents render with: the context's, else the page-wide one. */
export function ownerFor(context: object): object {
  return (getOwner(context) as object | undefined) ?? sharedOwner();
}

/**
 * Shared implementation of `useIonModal` / `useIonPopover` (@ionic/react `useOverlay`): creates the overlay through
 * its controller with `EmberDelegate(owner)` rendering `component` with `args`.
 */
export function useOverlay<Opts extends object, El extends OverlayElement>(
  context: object,
  displayName: string,
  controller: Controller<Opts, El>,
  component: object,
  args: unknown,
): OverlayHandle<Opts, El> {
  return new OverlayHandle<Opts, El>(
    context,
    displayName,
    controller,
    (rest) => {
      const delegate: FrameworkDelegate = EmberDelegate(ownerFor(context));
      return {
        ...rest,
        component,
        componentProps: toArgs(args),
        delegate,
      } as unknown as Opts;
    },
  );
}

/** Shared implementation of the controller-only hooks (@ionic/react `useController`). */
export function useController<Opts extends object, El extends OverlayElement>(
  context: object,
  displayName: string,
  controller: Controller<Opts, El>,
): OverlayHandle<Opts, El> {
  return new OverlayHandle<Opts, El>(
    context,
    displayName,
    controller,
    (rest) => rest as Opts,
  );
}

export type { OverlayHandle };
