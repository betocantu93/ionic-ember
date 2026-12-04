# Cards, chips and badges

<DemoFrame path="/components/cards" class="float" />

`IonCard`, `IonCardHeader`, `IonCardTitle`, `IonCardSubtitle`, `IonCardContent`, `IonChip`, `IonBadge`, `IonAvatar`
and `IonThumbnail` wrap the matching `ion-*` elements. None of them has a value to bind: they are layout, plus click
handling on cards and chips.

## IonCard

```gts
import {
  IonCard,
  IonCardHeader,
  IonCardTitle,
  IonCardSubtitle,
  IonCardContent,
  IonButton,
} from 'ionic-ember';

<template>
  <IonCard>
    <img alt="Cerro de la Silla at sunrise" src={{@trail.photo}} />
    <IonCardHeader>
      <IonCardTitle>{{@trail.name}}</IonCardTitle>
      <IonCardSubtitle>{{@trail.region}}</IonCardSubtitle>
    </IonCardHeader>
    <IonCardContent>{{@trail.summary}}</IonCardContent>
    <IonButton fill="clear" @onClick={{@onSave}}>Save</IonButton>
  </IonCard>
</template>
```

- Write the title before the subtitle. iOS shows the subtitle above the title (its header is `column-reverse`);
  Material shows them in source order.
- Core does not size images: give a cover image `width: 100%` and `display: block`. The card clips it to its
  rounded corners.
- A list inside a card: `<IonList lines="none">` after the header.

### Clickable cards

```gts
<IonCard @button={{true}} @onClick={{this.open}}>…</IonCard>
<IonCard @routerLink="/trails/huasteca">…</IonCard>
<IonCard @route="trail" @model={{@trail.id}}>…</IonCard>
<IonCard @href="https://example.com" @target="_blank">…</IonCard>
```

`@button` adds the ripple, hover and focus styles of a button; a card with `@routerLink`, `@route` or `@href` is a
link and navigates like [`IonButton`](./buttons#ionbutton). `@disabled={{true}}` disables either.

## IonChip

```gts
<IonChip>Default</IonChip>
<IonChip @outline={{true}}>Outline</IonChip>
<IonChip color="primary"><IonIcon @icon={{pin}} />With icon</IonChip>
<IonChip>
  <IonAvatar><img alt="" src={{@user.photo}} /></IonAvatar>
  <IonLabel>{{@user.name}}</IonLabel>
</IonChip>
<IonChip @disabled={{true}}>Disabled</IonChip>
```

A chip has no events of its own: listen for clicks with `{{on "click"}}`. Toggleable filters and removable tags are
your state:

```gts
{{#each this.filters as |name|}}
  <IonChip
    color={{if (this.isSelected name) "primary"}}
    @outline={{if (this.isSelected name) false true}}
    {{on "click" (fn this.toggleFilter name)}}
  >
    <IonLabel>{{name}}</IonLabel>
  </IonChip>
{{/each}}

{{#each this.tags as |tag|}}
  <IonChip>
    <IonLabel>{{tag}}</IonLabel>
    <IonIcon @icon={{closeCircle}} role="button" aria-label="Remove {{tag}}" {{on "click" (fn this.removeTag tag)}} />
  </IonChip>
{{/each}}
```

## IonBadge

```gts
<IonBadge color="danger">99+</IonBadge>

<IonItem>
  <IonIcon slot="start" @icon={{mail}} aria-hidden="true" />
  <IonLabel>Inbox</IonLabel>
  {{#if this.unread}}<IonBadge slot="end">{{this.unread}}</IonBadge>{{/if}}
</IonItem>

<IonTabButton @tab="chats" @href="/chats">
  <IonIcon @icon={{chatbubbles}} />
  <IonLabel>Chats</IonLabel>
  <IonBadge color="danger">12</IonBadge>
</IonTabButton>
```

Inside an `IonTabButton`, core positions the badge on the icon. Anywhere else (a custom tab-like button, an avatar),
position it yourself, for example `position: absolute` on the badge inside a `position: relative` parent, as the
demo does. Hide a zero count with `{{#if}}` rather than rendering an empty badge.

## IonAvatar and IonThumbnail

```gts
<IonAvatar><img alt="" src={{@user.photo}} /></IonAvatar>
<IonThumbnail><img alt="" src={{@album.cover}} /></IonThumbnail>
<IonThumbnail style="--size: 96px; --border-radius: 12px"><img alt="" src={{@album.cover}} /></IonThumbnail>
```

An avatar crops its image to a circle (48px on iOS, 64px on Material), a thumbnail to a square (`--size`, 48px by
default). Inside a chip, an avatar shrinks to the chip's height. See [Lists](./lists#ionavatar-and-ionthumbnail) for
both in items.
