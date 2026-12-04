# Layout and content

<DemoFrame path="/components/layout" class="float" />

`IonGrid`, `IonRow`, `IonCol`, `IonText`, `IonAccordionGroup`, `IonAccordion`, `IonBreadcrumbs`, `IonBreadcrumb`,
`IonImg` and `IonIcon` wrap the matching `ion-*` web components. A plain string can be an HTML attribute; use the
dash-case name for multi-word properties (`size-md="4"`, not `sizeMd="4"`, which the browser lowercases and Ionic
ignores). Numbers, booleans, arrays and handlers are args: `@maxItems={{4}}`, `@multiple={{true}}`.

## IonGrid, IonRow, IonCol

A 12-column flexbox grid. `size` applies at every width; `size-sm`, `size-md`, `size-lg` and `size-xl` from the
matching breakpoint up (576, 768, 992, 1200 px). `offset` works the same way.

```gts
import { IonGrid, IonRow, IonCol } from 'ionic-ember';

<template>
  <IonGrid>
    <IonRow>
      <IonCol size="12" size-md="4">Full width on phones, a third from 768px</IonCol>
      <IonCol size="6" size-md="4">Half, then a third</IonCol>
      <IonCol size="6" size-md="4">Half, then a third</IonCol>
    </IonRow>
    <IonRow>
      <IonCol size="4" offset="4">Centered by its offset</IonCol>
    </IonRow>
    <IonRow class="ion-align-items-center">
      <IonCol>Columns without a size share the row</IonCol>
      <IonCol size="auto">As wide as its content</IonCol>
    </IonRow>
  </IonGrid>
</template>
```

`@fixed={{true}}` on `IonGrid` gives it a max width per breakpoint. Alignment comes from Ionic's CSS utilities
(`ion-justify-content-center`, `ion-align-items-end`, `ion-align-self-start` ...). `push` and `pull` still exist on
`IonCol`, but `offset` and `size="auto"` cover most layouts.

## IonText

Colors the text it wraps with a theme color:

```gts
<IonText color="danger"><p>Your card was declined.</p></IonText>
<p>Saved <IonText color="success">2 minutes ago</IonText></p>
```

## IonAccordionGroup, IonAccordion

Each accordion has a `slot="header"` (usually an `IonItem`, which gets the toggle icon) and a `slot="content"`. The
group's `@value` is the open accordion's `@value`, or an array of them with `@multiple={{true}}`; `@onUpdate` keeps
it in sync:

```gts
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { IonAccordionGroup, IonAccordion, IonItem, IonLabel } from 'ionic-ember';

export default class Faq extends Component {
  @tracked open: string[] = ['shipping'];

  setOpen = (value: string | string[] | null | undefined) =>
    (this.open = Array.isArray(value) ? value : value ? [value] : []);

  <template>
    <IonAccordionGroup @multiple={{true}} @value={{this.open}} @onUpdate={{this.setOpen}}>
      <IonAccordion @value="shipping">
        <IonItem slot="header"><IonLabel>Shipping</IonLabel></IonItem>
        <div class="ion-padding" slot="content">Orders ship within two days.</div>
      </IonAccordion>
      <IonAccordion @value="returns" @disabled={{true}}>
        <IonItem slot="header"><IonLabel>Returns</IonLabel></IonItem>
        <div class="ion-padding" slot="content">Not available yet.</div>
      </IonAccordion>
    </IonAccordionGroup>
  </template>
}
```

`@readonly` and `@disabled` work on the group (all accordions) or on one accordion. `expand="inset"` gives the inset
card look, `@animated={{false}}` turns the animation off.

`ionChange` bubbles, so an `IonInput` or `IonSelect` inside an accordion also reaches an `@onIonChange` on the group.
`@onUpdate` only listens to the group's own event; with `@onIonChange`, check `event.target === event.currentTarget`.

## IonBreadcrumbs, IonBreadcrumb

```gts
<IonBreadcrumbs>
  <IonBreadcrumb @routerLink="/">Home</IonBreadcrumb>
  <IonBreadcrumb @routerLink="/files">Files</IonBreadcrumb>
  <IonBreadcrumb>report.pdf</IonBreadcrumb>
</IonBreadcrumbs>
```

Like `IonButton`, `IonBreadcrumb` navigates through the Ionic router with `@routerLink`, or `@route` + `@model`, or
goes to an `@href`. The last breadcrumb is the active one unless another has `@active={{true}}`.

### Collapsing

With more breadcrumbs than `@maxItems`, the middle ones collapse into an ellipsis (`@itemsBeforeCollapse` and
`@itemsAfterCollapse` say how many stay on each side, 1 by default). Clicking it fires `ionCollapsedClick`: set
`@maxItems` to `undefined` to show them all, or open a popover that lists them.

The ellipsis is a button rendered inside the first collapsed breadcrumb, so its click also reaches that breadcrumb:
with `@routerLink` (or `@route`) on it, clicking the ellipsis also navigates to that hidden breadcrumb's page. Until
that is fixed, give collapsible breadcrumbs a click handler instead of a link, and skip the ellipsis's clicks, as the
demo does:

```gts
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { on } from '@ember/modifier';
import { fn } from '@ember/helper';
import { IonBreadcrumbs, IonBreadcrumb } from 'ionic-ember';

const fromEllipsis = (event: Event) =>
  event
    .composedPath()
    .some((el) => el instanceof Element && el.classList.contains('breadcrumbs-collapsed-indicator'));

export default class Path extends Component {
  @tracked path = ['Home', 'Documents', 'Projects', 'site', 'docs', 'index.md'];
  @tracked maxItems: number | undefined = 4;

  expand = () => (this.maxItems = undefined);

  goTo = (index: number, event: Event) => {
    if (!fromEllipsis(event)) this.path = this.path.slice(0, index + 1);
  };

  <template>
    <IonBreadcrumbs
      @maxItems={{this.maxItems}}
      @itemsBeforeCollapse={{1}}
      @itemsAfterCollapse={{2}}
      @onIonCollapsedClick={{this.expand}}
    >
      {{#each this.path as |name index|}}
        <IonBreadcrumb {{on "click" (fn this.goTo index)}}>{{name}}</IonBreadcrumb>
      {{/each}}
    </IonBreadcrumbs>
  </template>
}
```

## IonImg

```gts
<IonImg @src={{this.photoUrl}} @alt="Team photo" @onIonImgDidLoad={{this.loaded}} />
```

It loads the image once it scrolls into view and fires `ionImgWillLoad`, `ionImgDidLoad` and `ionError`.
**Deprecated in Ionic 9** (it logs a warning when it renders) and removed in 10: a native
`<img src={{this.photoUrl}} alt="Team photo" loading="lazy" />` does the same.

## IonIcon

Import icons from `ionicons/icons` and pass them as `@icon`. `@ios` and `@md` pick an icon per mode:

```gts
import { IonIcon } from 'ionic-ember';
import { heart, logoApple, logoAndroid, star } from 'ionicons/icons';

<template>
  <IonIcon @icon={{heart}} aria-label="Favorite" />
  <IonIcon @ios={{logoApple}} @md={{logoAndroid}} aria-hidden="true" />
  <IonIcon @icon={{star}} @color="warning" @size="large" aria-hidden="true" />
  <IonIcon @icon={{star}} style="font-size: 64px" aria-hidden="true" />
</template>
```

- Each icon has a filled, `Outline` and `Sharp` variant: `heart`, `heartOutline`, `heartSharp`.
- `@size` is `small` or `large`; any other size is a `font-size`.
- Pass `color` and `size` as args: `IonIcon`'s element type is a plain `HTMLElement`, so Glint rejects them as
  attributes.
- `name="heart"` does nothing (it only warns): icons are not loaded by name.
- `@src` takes the URL of an SVG file of your own.
