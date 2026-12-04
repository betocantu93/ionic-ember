# Components and binding

Every Ionic component is a Glimmer component named like in `@ionic/react`: `IonButton`, `IonInput`, `IonList`...
Import them from `ionic-ember`:

```gts
import { IonList, IonItem, IonInput, IonToggle } from 'ionic-ember';
```

Each one renders its `ion-*` web component and forwards what you pass, following one rule.

## The rule

| You write                                                   | It becomes                           | Use it for                                                               |
| ----------------------------------------------------------- | ------------------------------------ | ------------------------------------------------------------------------ |
| `@value={{this.name}}`                                      | a property: `el.value = ...`         | any value, typed: strings, booleans, numbers, arrays, objects, functions |
| `fill="outline"`, `class`, `id`, `slot`, `aria-*`, `data-*` | an HTML attribute                    | static strings, and anything that has to be an attribute                 |
| `@onIonChange={{this.changed}}`                             | `addEventListener('ionChange', ...)` | events: drop `on`, lower-case the first letter                           |
| `{{on "ionChange" this.changed}}`                           | the same, with Ember's modifier      | events, if you prefer modifiers                                          |

Only the args you pass are touched, so a component's own defaults (`animated`, `swipeGesture`...) stay as they are.
Booleans are properties, so `@disabled={{false}}` really means `false` (no `disabled="false"` attribute).

```gts
<IonButton fill="outline" color="danger" @disabled={{this.saving}} @onClick={{this.save}}>
  Save
</IonButton>
```

## Two-way binding: `@onUpdate`

Ember's convention is value down, event up. Form components take `@onUpdate`, called with the new value (and the
event):

```gts
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { IonInput, IonToggle } from 'ionic-ember';

export default class Profile extends Component {
  @tracked name = '';
  @tracked notify = true;

  setName = (value: string) => (this.name = value);
  setNotify = (value: boolean) => (this.notify = value);

  <template>
    <IonInput @label="Name" @value={{this.name}} @onUpdate={{this.setName}} />
    <IonToggle @checked={{this.notify}} @onUpdate={{this.setNotify}}>Notifications</IonToggle>
  </template>
}
```

| Components                                                                                                     | Property  | Updated on  |
| -------------------------------------------------------------------------------------------------------------- | --------- | ----------- |
| `IonCheckbox`, `IonToggle`                                                                                     | `checked` | `ionChange` |
| `IonDatetime`, `IonRadioGroup`, `IonRadio`, `IonSegment`, `IonSegmentButton`, `IonSelect`, `IonAccordionGroup` | `value`   | `ionChange` |
| `IonInput`, `IonInputOtp`, `IonSearchbar`, `IonTextarea`, `IonRange`                                           | `value`   | `ionInput`  |

`@onUpdate` only fires for the element's own event: an `ionChange` bubbling up from a child (a select inside an item,
a radio inside a group) does not reach the parent's `@onUpdate`.

## Classes

Ionic adds its own classes to each element (`md`, `ion-color-primary`, `hydrated`...). A dynamic
`class={{this.classes}}` is merged with them, never replaces them: classes you stop passing are removed, theirs stay.

## Calling methods on the element

There is no `ref`. Use a modifier to get the element; it is typed as `HTMLIon*Element`:

```gts
import { modifier } from 'ember-modifier';

export default class Feed extends Component {
  content?: HTMLIonContentElement;
  setContent = modifier((el: HTMLIonContentElement) => {
    this.content = el;
  });
  toTop = () => this.content?.scrollToTop(300);

  <template>
    <IonContent {{this.setContent}}>...</IonContent>
  </template>
}
```

## Icons

Import icons from `ionicons/icons` and pass them as `@icon`. As in `@ionic/react`, `@name` has no effect (and warns).
`@ios` and `@md` pick an icon per mode.

```gts
import { IonIcon } from 'ionic-ember';
import { heart, logoIonic } from 'ionicons/icons';

<template>
  <IonIcon @icon={{heart}} @color="danger" />
  <IonIcon @ios={{logoIonic}} @md={{heart}} />
</template>
```

## Glint

Every component exports its signature: args come from `@ionic/core`'s types, events are typed by name
(`@onIonChange?: (e: IonInputCustomEvent<InputChangeEventDetail>) => void`), and `Element` is the `HTMLIon*Element`.
`ionic-ember/template-registry` maps the names for loose-mode templates.

## Animations

Core's `createAnimation` is re-exported. React's `CreateAnimation` component is a modifier here, `ionAnimation`, with
the same options as named args:

```gts
<div {{ionAnimation duration=300 fromTo=(hash property="opacity" fromValue="0" toValue="1") play=this.play}}></div>
```

See the [component pages](../components/buttons) for every component, each with a live demo.
