import { modifier } from 'ember-modifier';

/** May return a destructor, run when the modifier is torn down (React's `LifeCycleCallback`). */
type Callback = (event: Event) => unknown;

/**
 * Lifecycle of the page an element is in. Put the modifier on any element inside an `<IonPage>` (or on the page
 * itself); it listens on the closest `.ion-page`. Equivalent of @ionic/react's `useIonViewWillEnter` & co, which
 * also bind to the enclosing page.
 *
 *   <IonContent {{onIonViewWillEnter this.refresh}}>
 */
function pageLifecycle(eventName: string) {
  return modifier<{ Element: Element; Args: { Positional: [Callback] } }>(
    (el, [callback]) => {
      const page = el.closest('.ion-page') ?? el;
      const destructors: (() => void)[] = [];
      const listener = (event: Event) => {
        // Nested pages (an IonNav inside a page) dispatch their own events; only react to our page's.
        if (event.target !== page) return;
        const destructor = callback(event);
        if (typeof destructor === 'function')
          destructors.push(destructor as () => void);
      };
      page.addEventListener(eventName, listener);
      return () => {
        page.removeEventListener(eventName, listener);
        for (const destructor of destructors.splice(0)) destructor();
      };
    },
  );
}

export const onIonViewWillEnter = pageLifecycle('ionViewWillEnter');
export const onIonViewDidEnter = pageLifecycle('ionViewDidEnter');
export const onIonViewWillLeave = pageLifecycle('ionViewWillLeave');
export const onIonViewDidLeave = pageLifecycle('ionViewDidLeave');
