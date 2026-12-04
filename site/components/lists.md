# Lists

<DemoFrame path="/components/lists" class="float" />

`IonList`, `IonListHeader`, `IonItem`, `IonLabel`, `IonNote`, `IonItemDivider`, `IonItemGroup`, `IonItemSliding`,
`IonItemOptions`, `IonItemOption`, `IonReorderGroup`, `IonReorder`, `IonAvatar` and `IonThumbnail` wrap the matching
`ion-*` elements. Render rows from your data with `{{#each}}`; Ionic styles them, Glimmer keeps them in sync.

## IonList and IonListHeader

```gts
<IonList @inset={{true}}>
  <IonListHeader>
    <IonLabel>Inbox</IonLabel>
    <IonButton @onClick={{this.markAllRead}}>Mark all read</IonButton>
  </IonListHeader>
  …
</IonList>
```

`@inset={{true}}` draws a card-like list with margins (iOS settings style, best on a grouped background). `lines`
(`full`, `inset`, `none`) sets the separators of every item; an item's own `lines` wins. To close any open sliding
item, call `closeSlidingItems()` on the element.

## IonItem, IonLabel and IonNote

```gts
<IonItem @button={{true}} @detail={{true}} @onClick={{this.openWifi}}>
  <IonIcon slot="start" @icon={{wifi}} @color="primary" aria-hidden="true" />
  <IonLabel>Wi-Fi</IonLabel>
  <IonNote slot="end">Home</IonNote>
</IonItem>

<IonItem @routerLink="/settings/privacy" @detail={{true}}>
  <IonLabel>Privacy</IonLabel>
</IonItem>

<IonItem>
  <IonAvatar slot="start"><img alt="" src={{@message.avatar}} /></IonAvatar>
  <IonLabel>
    <h2>{{@message.from}}</h2>
    <h3>{{@message.subject}}</h3>
    <p>{{@message.preview}}</p>
  </IonLabel>
  <IonNote slot="end">{{@message.time}}</IonNote>
</IonItem>
```

- `@button={{true}}` makes the item focusable and tappable (ripple, hover); `@detail` adds the chevron (shown by
  default on iOS for button and link items).
- Like `IonButton`, an item navigates through the Ionic router with `@routerLink` or `@route` (+ `@model`,
  `@query`), and links out with `@href`. See [Navigation](../guide/navigation).
- Slots: `start`, `end`, and the default one. Form controls (`IonInput`, `IonToggle`, `IonCheckbox`...) go straight
  in the item; the whole item activates them.
- `IonLabel` styles `h2`, `h3` and `p` as title, subtitle and secondary text. `IonNote` is muted text, usually in the
  `end` slot.

## IonItemGroup and IonItemDivider

```gts
<IonList>
  {{#each this.groups as |group|}}
    <IonItemGroup>
      <IonItemDivider @sticky={{true}}><IonLabel>{{group.letter}}</IonLabel></IonItemDivider>
      {{#each group.names as |name|}}
        <IonItem><IonLabel>{{name}}</IonLabel></IonItem>
      {{/each}}
    </IonItemGroup>
  {{/each}}
</IonList>
```

`@sticky={{true}}` keeps the divider at the top of the content while its group scrolls.

## IonItemSliding

Swipe an item to reveal `IonItemOptions`: `side="end"` (swipe left, the default) or `side="start"` (swipe right).

```gts
{{#each this.messages key="id" as |message|}}
  <IonItemSliding>
    <IonItemOptions side="start">
      <IonItemOption @onClick={{fn this.toggleUnread message}}>Unread</IonItemOption>
    </IonItemOptions>

    <IonItem><IonLabel>{{message.subject}}</IonLabel></IonItem>

    <IonItemOptions side="end" @onIonSwipe={{fn this.delete message}}>
      <IonItemOption color="medium" @onClick={{fn this.archive message}}>Archive</IonItemOption>
      <IonItemOption color="danger" @expandable={{true}} @onClick={{fn this.delete message}}>Delete</IonItemOption>
    </IonItemOptions>
  </IonItemSliding>
{{/each}}
```

```ts
delete = (message: Message) => (this.messages = this.messages.filter((m) => m !== message));

toggleUnread = (message: Message, event: Event) => {
  void (event.currentTarget as HTMLElement).closest('ion-item-sliding')?.close();
  this.messages = this.messages.map((m) => (m === message ? { ...m, unread: !m.unread } : m));
};
```

- Removing the record from the tracked array removes the row; nothing else to clean up.
- `@expandable={{true}}` on the last option lets a full swipe expand it, and `IonItemOptions` fires `ionSwipe`
  (`@onIonSwipe`): handle it like a tap on that option.
- Tapping an option does not close the item. Call `close()` on the `ion-item-sliding` element when the row stays.
- Icons in an option go in `slot="top"`, `"start"`, `"end"`, `"bottom"` or `"icon-only"`.

## IonReorderGroup and IonReorder

```gts
<IonList>
  <IonReorderGroup @disabled={{false}} @onIonReorderEnd={{this.reorder}}>
    {{#each this.tasks as |task|}}
      <IonItem>
        <IonLabel>{{task}}</IonLabel>
        <IonReorder slot="end" />
      </IonItem>
    {{/each}}
  </IonReorderGroup>
</IonList>
```

```ts
import type { ReorderEndEventDetail } from 'ionic-ember';

reorder = (event: CustomEvent<ReorderEndEventDetail>) => {
  this.tasks = event.detail.complete([...this.tasks]) as string[];
};
```

- The group is **disabled by default**: pass `@disabled={{false}}` (bind it to an Edit/Done toggle).
- Call `event.detail.complete(array)` and assign the result. Given an array, core returns a reordered copy and leaves
  the DOM alone, so `{{#each}}` re-renders the rows in the new order. Called with `true` or no argument, core moves
  the element itself; with `false`, the row springs back.
- `ionReorderEnd` fires at the end of every drag, even when the item lands where it started (`from === to`). The
  older `ionItemReorder` (`@onIonItemReorder`) still works but is deprecated in Ionic 9. `@onIonReorderStart` and
  `@onIonReorderMove` report the gesture.
- Wrap the whole item in `IonReorder` (instead of a handle in `slot="end"`) to drag from anywhere on it.

## IonAvatar and IonThumbnail

```gts
<IonAvatar slot="start"><img alt="" src={{@user.photo}} /></IonAvatar>
<IonThumbnail slot="start"><img alt="" src={{@album.cover}} /></IonThumbnail>
```

Both crop an image to a fixed size: a circle for the avatar, a square for the thumbnail. Resize with the CSS
variables `--size` (thumbnail) and `--border-radius`.
