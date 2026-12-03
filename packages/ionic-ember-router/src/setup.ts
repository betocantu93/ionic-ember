import type Owner from '@ember/owner';
import IonRouterService, {
  type IonRouterSetupOptions,
} from './services/ion-router.ts';

/**
 * Registers `service:ion-router` and starts it: from then on the Ember router's transitions are Ionic navigations
 * and `IonButton @routerLink`, `IonBackButton`, `IonTabs` and `useIonRouter` use it. Call it from an instance
 * initializer; `<IonRouterOutlet>` also calls it, so without one only links rendered before the first outlet miss it.
 */
export function setupIonicRouter(
  owner: Owner,
  options?: IonRouterSetupOptions,
): IonRouterService {
  const o = owner as Owner & { hasRegistration?(name: string): boolean };
  if (
    !o.hasRegistration?.('service:ion-router') &&
    !owner.factoryFor('service:ion-router')
  ) {
    owner.register('service:ion-router', IonRouterService);
  }
  const service = owner.lookup('service:ion-router') as IonRouterService;
  service.configure(options);
  return service;
}
