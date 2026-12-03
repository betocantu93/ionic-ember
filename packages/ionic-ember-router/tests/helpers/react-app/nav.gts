/** React Router's `useNavigate()` for the ported pages: Ember router calls, no Ionic params staged. */
import Component from '@glimmer/component';
import { service } from '@ember/service';
import { on } from '@ember/modifier';
import type RouterService from '@ember/routing/router-service';
import { IonButton } from 'ionic-ember';
import type IonRouterService from '#src/services/ion-router.ts';

interface NavigateButtonSignature {
  Element: HTMLIonButtonElement;
  /** `@to`: a URL (`navigate(url)`), or `@delta` for `navigate(-n)`. `@replace`: `navigate(url, { replace: true })`. */
  Args: { to?: string; delta?: number; replace?: boolean };
  Blocks: { default: [] };
}

export class NavigateButton extends Component<NavigateButtonSignature> {
  @service('router') declare router: RouterService;
  @service('ion-router') declare ionRouter: IonRouterService;

  navigate = (): void => {
    const { to, delta, replace } = this.args;
    if (delta !== undefined) this.ionRouter.history.go(delta);
    else if (to !== undefined) {
      if (replace) void this.router.replaceWith(to);
      else void this.router.transitionTo(to);
    }
  };

  <template>
    <IonButton {{on "click" this.navigate}} ...attributes>{{yield}}</IonButton>
  </template>
}

interface PushButtonSignature {
  Element: HTMLIonButtonElement;
  /** `useIonRouter().push(@to, @direction, @action)`. */
  Args: {
    to: string;
    direction?: 'forward' | 'back' | 'root' | 'none';
    action?: 'push' | 'replace' | 'pop';
  };
  Blocks: { default: [] };
}

export class IonRouterPushButton extends Component<PushButtonSignature> {
  @service('ion-router') declare ionRouter: IonRouterService;

  push = (): void => {
    this.ionRouter.push(this.args.to, this.args.direction, this.args.action);
  };

  <template>
    <IonButton {{on "click" this.push}} ...attributes>{{yield}}</IonButton>
  </template>
}

interface LinkSignature {
  Element: HTMLAnchorElement;
  /** React Router's `<Link to>`: a plain anchor whose click goes through the router instead of loading the page. */
  Args: { to: string };
  Blocks: { default: [] };
}

export class Link extends Component<LinkSignature> {
  @service('router') declare router: RouterService;

  navigate = (event: MouseEvent): void => {
    event.preventDefault();
    void this.router.transitionTo(this.args.to);
  };

  <template>
    <a href={{@to}} {{on "click" this.navigate}} ...attributes>{{yield}}</a>
  </template>
}
