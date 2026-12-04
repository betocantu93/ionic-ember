# Overlays

<DemoFrame path="/overlays" class="float" />

`IonModal`, `IonPopover`, `IonAlert`, `IonActionSheet`, `IonToast` and `IonLoading` work two ways, as in
`@ionic/react`:

- **Inline**: the component sits in your template and you open it with `@isOpen` or `@trigger`. Modal and popover
  contents are its block: ordinary template code, with access to `this`.
- **From code**: `useIonModal(this, ...)`, `useIonAlert(this)`... or the controllers (`modalController.create(...)`),
  when the overlay belongs to an action rather than to the page, or its contents are a component of their own.

Every overlay closes with a `role` (`'cancel'`, `'backdrop'`, `'gesture'`, a button's role, one of yours) and
optional `data`. The demo's footer shows what the last one returned.

## Inline: `@isOpen` and `@onDidDismiss`

`@isOpen` is a one-way arg. The overlay can also close itself (a tap on the backdrop, a button, a swipe, a timeout),
so put your state back in `@onDidDismiss`, which gets `{ data, role }` in `event.detail`:

```gts
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { on } from '@ember/modifier';
import { IonAlert, IonButton } from 'ionic-ember';
import type { AlertButton, OverlayEventDetail } from '@ionic/core/components';

export default class DeletePhoto extends Component {
  @tracked open = false;

  buttons: AlertButton[] = [
    { text: 'Cancel', role: 'cancel' },
    { text: 'Delete', role: 'destructive', handler: () => this.delete() },
  ];

  show = () => (this.open = true);

  closed = (event: CustomEvent<OverlayEventDetail>) => {
    this.open = false;
    console.log(event.detail.role); // 'cancel', 'destructive' or 'backdrop'
  };

  delete() {
    // A handler runs before the alert closes; returning false keeps it open.
  }

  <template>
    <IonButton {{on "click" this.show}}>Delete</IonButton>
    <IonAlert
      @isOpen={{this.open}}
      @header="Delete this photo?"
      @buttons={{this.buttons}}
      @onDidDismiss={{this.closed}}
    />
  </template>
}
```

Every property of the element is an arg (`@header`, `@inputs`, `@breakpoints`, `@presentingElement`...). The
lifecycle args are `@onWillPresent`, `@onDidPresent`, `@onWillDismiss` and `@onDidDismiss`; the long forms
(`@onIonModalDidDismiss`...) and the element's other events (`@onIonBreakpointDidChange`) work too.

An alert with `@inputs` returns their values in `data.values`; an action sheet returns the `data` of the button that
was tapped.

## `@trigger`

Give the id of an element, and the overlay opens when it is clicked, with no state of yours:

```gts
<IonButton id="open-sort">Sort</IonButton>
<IonPopover @trigger="open-sort" @dismissOnSelect={{true}}>
  <IonContent>
    <IonList>
      <IonItem @button={{true}} {{on "click" (fn this.sortBy "date")}}>Date</IonItem>
      <IonItem @button={{true}} {{on "click" (fn this.sortBy "name")}}>Name</IonItem>
    </IonList>
  </IonContent>
</IonPopover>
```

The element has to be in the DOM when the overlay renders. A popover also takes `@triggerAction` (`"click"`,
`"hover"` or `"context-menu"`).

## Modal contents and closing with data

The block of an `IonModal` is the modal's page: it is wrapped in a `div.ion-delegate-host.ion-page`, so `IonHeader`
and `IonContent` go directly inside. (An `IonPage` there is fine too; it does not join the routed outlet.) The block
is rendered only while the modal is open, and destroyed when it closes.

To close with a result, call `dismiss(data, role)` on the element. A button inside the modal can find it:

```gts
export default class NewContact extends Component<{ Args: { onCreate: (contact: { name: string }) => void } }> {
  @tracked open = false;
  @tracked name = '';

  save = (event: Event) => {
    const modal = (event.target as HTMLElement).closest('ion-modal');
    void modal?.dismiss({ name: this.name }, 'confirm');
  };

  closed = (event: CustomEvent<OverlayEventDetail>) => {
    this.open = false;
    if (event.detail.role === 'confirm') this.args.onCreate(event.detail.data);
  };

  setName = (value: unknown) => (this.name = String(value ?? ''));

  <template>
    <IonModal @isOpen={{this.open}} @onDidDismiss={{this.closed}}>
      <IonHeader>
        <IonToolbar>
          <IonTitle>New contact</IonTitle>
          <IonButtons slot="end"><IonButton @strong={{true}} {{on "click" this.save}}>Save</IonButton></IonButtons>
        </IonToolbar>
      </IonHeader>
      <IonContent class="ion-padding">
        <IonInput @label="Name" @value={{this.name}} @onUpdate={{this.setName}} />
      </IonContent>
    </IonModal>
  </template>
}
```

Since the block is your template, it can also write to your state directly and set `open` to `false`; the role is
then `undefined`.

### Sheet and card modals

```gts
const BREAKPOINTS = [0, 0.25, 0.5, 0.75, 1];

<template>
  <IonModal
    @trigger="open-sheet"
    @breakpoints={{BREAKPOINTS}}
    @initialBreakpoint={{0.5}}
    @handle={{true}}
    @onIonBreakpointDidChange={{this.breakpointChanged}}
  >
    <IonContent>...</IonContent>
  </IonModal>
</template>
```

A card modal (iOS) scales the page behind it back: pass that page as `@presentingElement`. Glimmer has no refs; the
simplest way is to find the page when opening, from the element that was clicked:

```ts
openCard = (event: Event) => {
  this.presentingElement = (event.currentTarget as HTMLElement).closest<HTMLElement>('.ion-page') ?? undefined;
  this.cardOpen = true;
};
```

```gts
<IonModal @isOpen={{this.cardOpen}} @presentingElement={{this.presentingElement}} @onDidDismiss={{this.cardClosed}}>
```

A modifier on `IonPage` works too (it passes `...attributes` to its `div.ion-page`), for instance with
`ember-modifier`; set tracked state from it after the render, not during it. Swiping a card down closes it with role
`'gesture'`. In Material mode it is a regular modal.

### `@canDismiss`

`@canDismiss` takes a boolean, or an async function `(data, role) => Promise<boolean>` that is asked before every
close: a button, the backdrop, a swipe. To ask the person:

```ts
import { actionSheetController } from 'ionic-ember';

canDismiss = async (_data?: unknown, role?: string): Promise<boolean> => {
  if (role === 'save' || !this.hasChanges) return true;
  const sheet = await actionSheetController.create({
    header: 'Discard your changes?',
    buttons: [
      { text: 'Discard changes', role: 'destructive' },
      { text: 'Keep editing', role: 'cancel' },
    ],
  });
  await sheet.present();
  const { role: answer } = await sheet.onDidDismiss();
  return answer === 'destructive';
};
```

Two details come from `@ionic/core` (React behaves the same):

- When `@onDidDismiss` sets `@isOpen` back to `false`, core calls `dismiss()` once more, and so `canDismiss` (with no
  role). It has to answer `true` by then: clear the "unsaved changes" state in `@onDidDismiss` before you set the
  state to closed.
- Wait for the action sheet's `onDidDismiss()`, not `onWillDismiss()`: if the modal closes while the action sheet is
  still animating out, core leaves the `backdrop-no-scroll` class on `body`.

## `@keepContentsMounted`

The block renders only while the overlay is open, unless you pass `@keepContentsMounted={{true}}`: then it is
rendered from the start and kept, closed or open, with its state. `IonDatetimeButton` needs it, since the datetime it
points to has to exist before the modal opens:

```gts
<IonDatetimeButton @datetime="when" />
<IonModal @keepContentsMounted={{true}}>
  <IonDatetime
    id="when"
    @presentation="date"
    @value={{this.when}}
    @onUpdate={{this.setWhen}}
    @showDefaultButtons={{true}}
  />
</IonModal>
```

## Popovers at a position

Without a trigger, a popover is placed next to the target of `@event`. With `@reference="event"` it opens at the
pointer instead:

```gts
<div {{on "click" this.openAt}}>Tap anywhere</div>
<IonPopover @isOpen={{this.open}} @event={{this.event}} @reference="event" @onDidDismiss={{this.closed}}>
  <IonContent class="ion-padding">...</IonContent>
</IonPopover>
```

```ts
openAt = (event: MouseEvent) => {
  this.event = event;
  this.open = true;
};
```

## From code: `useIonModal` and `useIonPopover`

```ts
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { useIonModal } from 'ionic-ember';
import type { UseIonModalResult } from 'ionic-ember';
import TripDetails from './trip-details.gts';

export default class TripPage extends Component {
  @tracked trip = { from: 'CDMX', to: 'Oaxaca', seats: ['3A', '7C'] };

  modal: UseIonModalResult = useIonModal(this, TripDetails, () => ({
    trip: this.trip,
    onClose: (data?: unknown, role?: string) => this.modal.dismiss(data, role),
  }));

  open = () =>
    this.modal.present({
      onDidDismiss: (event) => console.log(event.detail.role, event.detail.data),
    });
}
```

- The first argument is a destroyable context, usually the component (`this`). Its owner renders the contents, and
  destroying it closes an open overlay (without running your callbacks).
- The second is a Glimmer component, class or template-only. Its args are type-checked against its signature.
- The third is its args: a plain object, whose getters stay reactive, or a function that returns one, as above, read
  again per arg when what it reads changes (its keys have to stay the same).
- The result is an object, `{ present, dismiss, isOpen }`. `present(options)` takes the modal's or popover's options
  plus `onDidDismiss`, `onWillDismiss`, `onDidPresent` and `onWillPresent`; while the overlay is open it does nothing.
  `isOpen` is tracked.

`useIonPopover` is the same; pass the click event to place it: `this.popover.present({ event })`.

### Contents can inject services

Modal and popover contents are rendered with your app's owner, so they are ordinary components and `@service` works:

```gts
// trip-details.gts
import Component from '@glimmer/component';
import { service } from '@ember/service';
import { on } from '@ember/modifier';
import { fn } from '@ember/helper';
import type { IonRouterService } from 'ionic-ember-router';
import { IonHeader, IonToolbar, IonTitle, IonContent, IonList, IonItem } from 'ionic-ember';

interface Signature {
  Args: {
    trip: { from: string; to: string; seats: string[] };
    onClose: (data?: unknown, role?: string) => Promise<void>;
  };
}

export default class TripDetails extends Component<Signature> {
  @service('ion-router') declare ionRouter: IonRouterService;

  choose = (seat: string) => void this.args.onClose({ seat }, 'confirm');

  showBookings = async () => {
    await this.args.onClose(undefined, 'navigate');
    this.ionRouter.push('/bookings');
  };

  <template>
    <IonHeader><IonToolbar><IonTitle>{{@trip.from}} → {{@trip.to}}</IonTitle></IonToolbar></IonHeader>
    <IonContent>
      <IonList>
        {{#each @trip.seats as |seat|}}
          <IonItem @button={{true}} {{on "click" (fn this.choose seat)}}>Seat {{seat}}</IonItem>
        {{/each}}
        <IonItem @button={{true}} {{on "click" this.showBookings}}>My bookings</IonItem>
      </IonList>
    </IonContent>
  </template>
}
```

A modal is not part of the page stack: navigating, from code or through the URL, leaves it open over the next page.
Close it first, as `showBookings` does. In tabs, a page stays mounted when you switch to another tab, and so does an
inline modal that is open in it.

## From code: alerts, action sheets, toasts, loading

```ts
import { useIonAlert, useIonActionSheet, useIonToast, useIonLoading } from 'ionic-ember';

export default class Library extends Component {
  alert = useIonAlert(this);
  actionSheet = useIonActionSheet(this);
  toast = useIonToast(this);
  loading = useIonLoading(this);

  askFrequency = () =>
    this.alert.present({
      header: 'Notifications',
      inputs: [
        { type: 'radio', label: 'Every day', value: 'daily' },
        { type: 'radio', label: 'Every week', value: 'weekly' },
      ],
      buttons: [
        { text: 'Cancel', role: 'cancel' },
        { text: 'Save', role: 'confirm' },
      ],
      onDidDismiss: (event) => {
        if (event.detail.role === 'confirm') this.save(event.detail.data.values);
      },
    });

  saved = () => this.toast.present({ message: 'Saved', duration: 1500, position: 'bottom' });

  upload = async () => {
    await this.loading.present({ message: 'Uploading…' });
    try {
      await this.uploadFiles();
    } finally {
      await this.loading.dismiss();
    }
  };
}
```

They keep React's short forms: `alert.present(message, buttons?)`, `toast.present(message, duration?)`,
`actionSheet.present(buttons, header?)`, `loading.present(message?, duration?, spinner?)`. The short forms take no
callbacks: use button handlers, or the options form for `onDidDismiss`. `dismiss()` closes the open one.

## Controllers

`modalController`, `popoverController`, `alertController`, `actionSheetController`, `loadingController` and
`toastController` are exported, as in `@ionic/vue`. `create()` returns the element: present it, then wait for its
result.

```ts
import { getOwner } from '@ember/owner';
import { modalController, EmberDelegate } from 'ionic-ember';
import ColorPicker from './color-picker.gts';

pickColor = async () => {
  const modal = await modalController.create({
    component: ColorPicker,
    componentProps: { colors: ['primary', 'danger'], current: this.color },
    delegate: EmberDelegate(getOwner(this)),
  });
  await modal.present();
  const { data, role } = await modal.onDidDismiss();
  if (role === 'select') this.color = data as string;
};
```

`component` is a Glimmer component and `componentProps` its args (a plain object; getters stay reactive). Without
`delegate`, the contents render with a page-wide owner that does not have your app's services: pass
`EmberDelegate(getOwner(this))` when they inject any. The contents can close the modal with
`modalController.dismiss(data, role)`, which closes the top one.

## Pickers

Ionic 9 removed the picker overlay (`useIonPicker`, `pickerController`). Put an inline `IonPicker` in an `IonModal`
instead (see [Date and pickers](../components/datetime)).

## Differences from `@ionic/react`

- The `useIon*` functions take a context first, `useIonModal(this, Component, args)`, and return an object, not a
  tuple. `present()` returns a promise in all six (React's modal and popover `present` return nothing).
- React's other `useIonModal` form, which takes a rendered element, has no equivalent: Glimmer has no element values.
  Pass a component and its args.
- Contents are Glimmer components rendered with the context's owner (React renders them in a portal, with its
  context). They inject services; they don't see the local variables of the template that opened them, so pass what
  they need as args.
- The controllers are exported (React exports none, Vue does). Through a controller, modal and popover contents need
  `delegate: EmberDelegate(getOwner(this))` to get your app's services.
- An `IonPage` inside an inline modal does not join the routed outlet. React needs a context for this; here the DOM
  decides.

Everything else is in [Differences from React and Vue](./differences) and
[docs/PARITY.md](https://github.com/betocantu93/ionic-ember/blob/main/docs/PARITY.md).
