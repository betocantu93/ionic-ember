import Component from '@glimmer/component';
import { modifier } from 'ember-modifier';
import { getNavContext } from '../nav/nav-context.ts';
import { installClassGuard } from '../utils/class-guard.ts';

type LifecycleHandler = (event: CustomEvent) => void;

export interface IonPageSignature {
  Element: HTMLDivElement;
  Args: {
    onIonViewWillEnter?: LifecycleHandler;
    onIonViewDidEnter?: LifecycleHandler;
    onIonViewWillLeave?: LifecycleHandler;
    onIonViewDidLeave?: LifecycleHandler;
    class?: string;
  };
  Blocks: { default: [] };
}

const EVENTS = [
  'ionViewWillEnter',
  'ionViewDidEnter',
  'ionViewWillLeave',
  'ionViewDidLeave',
] as const;
const ARG = {
  ionViewWillEnter: 'onIonViewWillEnter',
  ionViewDidEnter: 'onIonViewDidEnter',
  ionViewWillLeave: 'onIonViewWillLeave',
  ionViewDidLeave: 'onIonViewDidLeave',
} as const;

/**
 * `<div class="ion-page">`. Inside a routed `IonRouterOutlet` it registers with the outlet and starts invisible
 * until the outlet's transition shows it (@ionic/react `PageManager`). Lifecycle callbacks: the `@onIonView*` args,
 * `{{on "ionViewWillEnter" ...}}` on the page, or the `onIonView*` modifiers anywhere inside it.
 */
export default class IonPage extends Component<IonPageSignature> {
  setup = modifier((el: HTMLDivElement, [cls]: [string | undefined]) => {
    // Classes the framework adds (can-go-back, ion-page-invisible, ion-page-hidden) must survive class updates.
    const guard = installClassGuard(el);
    guard.applyArg(cls);
  });

  register = modifier((el: HTMLDivElement) => {
    const nav = getNavContext(this);
    if (
      nav.isInOutlet(el) &&
      !el.classList.contains('ion-page-invisible') &&
      !el.classList.contains('ion-page-hidden')
    ) {
      el.classList.add('ion-page-invisible');
    }
    const listeners = EVENTS.map((name) => {
      const listener = (event: Event) => {
        if (event.target !== el) return;
        const handler = this.args[ARG[name]];
        handler?.(event as CustomEvent);
      };
      el.addEventListener(name, listener);
      return [name, listener] as const;
    });
    const registration = nav.registerIonPage(el);
    return () => {
      registration?.unregister();
      for (const [name, listener] of listeners) {
        // Like React, keep ionViewDidLeave: the outlet's own handler may still need to run for this page.
        if (name !== 'ionViewDidLeave') el.removeEventListener(name, listener);
      }
    };
  });

  <template>
    <div
      class="ion-page"
      {{this.register}}
      {{this.setup @class}}
      ...attributes
    >{{yield}}</div>
  </template>
}
