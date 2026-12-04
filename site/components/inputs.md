# Text inputs

<DemoFrame path="/components/inputs" class="float" />

`IonInput`, `IonInputPasswordToggle`, `IonTextarea`, `IonInputOtp` and `IonSearchbar` wrap `ion-input`,
`ion-input-password-toggle`, `ion-textarea`, `ion-input-otp` and `ion-searchbar`. All four text components take
`@value` and `@onUpdate` for two-way binding: `@onUpdate` is called with `event.detail.value` on every `ionInput`
event, so the value follows each keystroke. Use `@onIonChange` instead when you only want committed changes (blur,
Enter).

The value in the event can be `string | number | null | undefined` (core's type), so normalize it in the setter.

## IonInput

```gts
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { IonList, IonItem, IonInput } from 'ionic-ember';

export default class Profile extends Component {
  @tracked name = '';

  setName = (value: string | number | null | undefined) =>
    (this.name = String(value ?? ''));

  <template>
    <IonList>
      <IonItem>
        <IonInput
          label="Name"
          placeholder="Ada Lovelace"
          @value={{this.name}}
          @onUpdate={{this.setName}}
        />
      </IonItem>
      <IonItem>
        <IonInput label="City" @labelPlacement="floating" />
      </IonItem>
    </IonList>
    <p>Hello, {{this.name}}</p>
  </template>
}
```

- **Labels**: `label` (or `@label`) and `@labelPlacement`: `start` (default), `end`, `fixed`, `stacked`,
  `floating`. For a label with markup, put an element with `slot="label"` inside the input. As an HTML attribute the
  placement is `label-placement="floating"`; a camelCase name only works as an arg.
- **Fill and shape**: `fill="outline"` or `fill="solid"`, and `shape="round"` with `fill="outline"`. Material only: iOS
  ignores them. Inputs with a fill go outside `IonItem`.
- **Slots**: `slot="start"` and `slot="end"` inside the input, for icons or buttons.
- **Types**: `type="email"`, `"number"`, `"password"`, `"tel"`, `"date"`... A number input still reports a string.
  Numbers are args: `@min={{1}}`, `@max={{10}}`, `@maxlength={{20}}`.
- **Clear**: `@clearInput={{true}}` shows a clear button; `@clearOnEdit` clears when editing starts.
- `@debounce={{300}}` delays `ionInput` (and so `@onUpdate`).

### Helper text, error text and counter

```gts
<IonInput
  type="email"
  label="Email"
  @helperText="We never share it"
  @errorText="Enter a valid email"
  class={{if this.showError "ion-touched ion-invalid"}}
  @value={{this.email}}
  @onUpdate={{this.setEmail}}
  @onIonBlur={{this.touch}}
/>
<IonInput label="Username" @counter={{true}} @maxlength={{20}} />
```

Core shows `@errorText` instead of `@helperText` only while the element has both `ion-touched` and `ion-invalid`.
Ionic does not validate for you: set the classes from your own state (or a form library). A dynamic `class` is merged
with the classes Ionic adds (`hydrated`, `has-focus`, ...), so it does not wipe them. `@counter` needs `@maxlength`;
`@counterFormatter` takes a function `(length, max) => string`.

To call methods such as `setFocus()`, get the element with a modifier:

```gts
import { modifier } from 'ember-modifier';

const focus = modifier((el: HTMLIonInputElement) => {
  void el.setFocus();
});

<template><IonInput label="Search" {{focus}} /></template>
```

## IonInputPasswordToggle

Put it in the `end` slot of a password input. It switches the input's `type` between `password` and `text`:

```gts
<IonInput type="password" label="Password" @value={{this.password}} @onUpdate={{this.setPassword}}>
  <IonInputPasswordToggle slot="end" />
</IonInput>
```

`@showIcon` and `@hideIcon` take icons from `ionicons/icons`.

## IonTextarea

Same labels, fill, helper/error text and counter as `IonInput`. `@autoGrow={{true}}` grows the textarea with its
content; otherwise `@rows` sets the height.

```gts
<IonTextarea
  label="Bio"
  @labelPlacement="stacked"
  @autoGrow={{true}}
  @counter={{true}}
  @maxlength={{280}}
  @value={{this.bio}}
  @onUpdate={{this.setBio}}
/>
```

## IonInputOtp

A one-time code input: one box per character. Block content is shown under the boxes.

```gts
<IonInputOtp @value={{this.code}} @onUpdate={{this.setCode}} @onIonComplete={{this.verify}}>
  Didn't get a code? <a href="#" {{on "click" this.resend}}>Resend</a>
</IonInputOtp>

<IonInputOtp type="text" @length={{6}} separators="3" fill="solid" shape="soft" size="small" />
```

- `@length` (default 4), `type="number"` (default) or `"text"`, `@pattern` for the allowed characters.
- `separators`: positions after which a separator is drawn (`"3"`, `"2,4"`, or `@separators={{array 2 4}}`).
- `fill` (`outline` by default, or `solid`), `shape` (`round`, `soft`, `rectangular`), `size` (`small`, `medium`,
  `large`).
- `@onIonComplete` fires when every box is filled; its `event.detail.value` is the code.

## IonSearchbar

```gts
<IonSearchbar
  placeholder="Search fruit"
  @showCancelButton="focus"
  @debounce={{250}}
  @value={{this.query}}
  @onUpdate={{this.setQuery}}
/>
<IonList>
  {{#each this.results as |fruit|}}<IonItem><IonLabel>{{fruit}}</IonLabel></IonItem>{{/each}}
</IonList>
```

`@showCancelButton` and `@showClearButton` take `"never"`, `"focus"` or `"always"`. Events: `@onIonCancel`,
`@onIonClear`, `@onIonFocus`, `@onIonBlur`. A searchbar usually goes in its own `IonToolbar` in the page header.
