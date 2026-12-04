# Selection

<DemoFrame path="/components/selection" class="float" />

`IonCheckbox`, `IonRadioGroup`, `IonRadio`, `IonToggle`, `IonRange`, `IonSelect`, `IonSelectOption`, `IonSegment`,
`IonSegmentButton`, `IonSegmentView` and `IonSegmentContent` wrap the matching `ion-*` elements. The form controls
take two-way binding through `@onUpdate`:

| Component                                  | Value arg  | `@onUpdate` is called on    |
| ------------------------------------------ | ---------- | --------------------------- |
| `IonCheckbox`, `IonToggle`                 | `@checked` | `ionChange`                 |
| `IonRadioGroup`, `IonSelect`, `IonSegment` | `@value`   | `ionChange`                 |
| `IonRange`                                 | `@value`   | `ionInput` (while dragging) |

`@onUpdate` only reacts to events dispatched by its own element, so a checkbox inside an item, or a radio inside a
group, never triggers the parent's handler.

## IonCheckbox

The block is the label. In an `IonItem`, the whole item toggles the checkbox.

```gts
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { IonItem, IonCheckbox } from 'ionic-ember';

export default class Terms extends Component {
  @tracked accepted = false;

  setAccepted = (checked: boolean) => (this.accepted = checked);

  <template>
    <IonItem>
      <IonCheckbox @checked={{this.accepted}} @onUpdate={{this.setAccepted}}>I
        accept the terms</IonCheckbox>
    </IonItem>
  </template>
}
```

- `@indeterminate={{true}}` draws the mixed state (a "select all" whose children are partly checked).
- `@labelPlacement` (`start`, `end`, `fixed`, `stacked`), `@justify` (`start`, `end`, `space-between`) and
  `@alignment` place the label.
- `@helperText` and `@errorText`, as on [inputs](./inputs#helper-text-error-text-and-counter).

## IonRadioGroup and IonRadio

The group holds the value; each radio has its own `@value`. Only the group fires `ionChange`.

```gts
<IonList>
  <IonRadioGroup @value={{this.plan}} @onUpdate={{this.setPlan}}>
    <IonItem><IonRadio @value="free">Free</IonRadio></IonItem>
    <IonItem><IonRadio @value="pro">Pro</IonRadio></IonItem>
    <IonItem><IonRadio @value="legacy" @disabled={{true}}>Legacy</IonRadio></IonItem>
  </IonRadioGroup>
</IonList>
```

`@allowEmptySelection={{true}}` lets a second tap clear the value. Values can be any type; for objects, pass
`@compareWith` (a property name or a function).

## IonToggle

```gts
<IonItem>
  <IonToggle @checked={{this.wifi}} @onUpdate={{this.setWifi}}>Wi-Fi</IonToggle>
</IonItem>
<IonItem>
  <IonToggle color="success" @enableOnOffLabels={{true}} @checked={{this.airplane}} @onUpdate={{this.setAirplane}}>
    Airplane mode
  </IonToggle>
</IonItem>
```

## IonRange

```gts
<IonRange aria-label="Brightness" @value={{this.brightness}} @onUpdate={{this.setBrightness}}>
  <IonIcon slot="start" @icon={{sunnyOutline}} />
  <IonIcon slot="end" @icon={{sunny}} />
</IonRange>

<IonRange label="Rating" @min={{0}} @max={{10}} @pin={{true}} @snaps={{true}} @ticks={{true}} />

<IonRange
  label="Price"
  @dualKnobs={{true}}
  @min={{0}}
  @max={{500}}
  @step={{10}}
  @pin={{true}}
  @pinFormatter={{this.dollars}}
  @value={{this.price}}
  @onUpdate={{this.setPrice}}
/>
```

```ts
@tracked price = { lower: 100, upper: 350 };
setPrice = (value: number | { lower: number; upper: number }) => (this.price = value as { lower: number; upper: number });
dollars = (value: number) => `$${value}`;
```

- With `@dualKnobs`, the value is `{ lower, upper }`; otherwise a number.
- `@pin` shows the value above the knob while dragging; `@pinFormatter` formats it.
- Ticks are drawn when `@snaps` is on (`@ticks` defaults to `true`).
- `@onUpdate` follows the drag (`ionInput`); `@onIonChange` fires once, on release. `@onIonKnobMoveStart` and
  `@onIonKnobMoveEnd` report the gesture.

## IonSelect

`IonSelect` opens its own overlay; you don't render an `IonAlert` or `IonModal` for it. `interface` picks it:
`alert` (default), `action-sheet`, `popover` or `modal`.

```gts
<IonItem>
  <IonSelect label="Fruit" placeholder="Pick one" @value={{this.fruit}} @onUpdate={{this.setFruit}}>
    <IonSelectOption @value="apple">Apple</IonSelectOption>
    <IonSelectOption @value="mango">Mango</IonSelectOption>
  </IonSelect>
</IonItem>

<IonItem>
  <IonSelect label="Size" interface="action-sheet" @interfaceOptions={{this.sheetOptions}} @value={{this.size}} @onUpdate={{this.setSize}}>
    <IonSelectOption @value="s">Small</IonSelectOption>
    <IonSelectOption @value="l">Large</IonSelectOption>
  </IonSelect>
</IonItem>

<IonItem>
  <IonSelect label="Extras" @multiple={{true}} @value={{this.extras}} @onUpdate={{this.setExtras}}>
    <IonSelectOption @value="wifi">Wi-Fi</IonSelectOption>
    <IonSelectOption @value="pool">Pool</IonSelectOption>
  </IonSelect>
</IonItem>
```

- `@multiple={{true}}` takes and reports an array (alert, popover and modal interfaces; not action sheet).
- `@interfaceOptions` is passed to the overlay (`{ header: 'Size', subHeader: '...' }`); it is an object, so it is an
  arg, not an attribute.
- The alert interface commits on OK; popover and modal commit on tap (single value).
- `@compareWith` for object values, `@selectedText` to override the displayed text, `@cancelText`, `@okText`.
- Events: `@onIonCancel`, `@onIonDismiss`, `@onIonFocus`, `@onIonBlur`.
- `fill` and `shape`, like `IonInput`, are Material only.

## IonSegment

```gts
<IonSegment @value={{this.view}} @onUpdate={{this.setView}}>
  <IonSegmentButton @value="list"><IonIcon @icon={{list}} /><IonLabel>List</IonLabel></IonSegmentButton>
  <IonSegmentButton @value="grid"><IonIcon @icon={{grid}} /><IonLabel>Grid</IonLabel></IonSegmentButton>
</IonSegment>
```

The value is a `string | number | undefined`. `@scrollable={{true}}` for many buttons, `@layout` on a button
(`icon-top`, `icon-start`, ...) to place its icon.

### IonSegmentView and IonSegmentContent

Swipeable panes linked to the segment: each button's `@contentId` is the `id` of an `IonSegmentContent`.

```gts
<IonSegment @value={{this.tab}} @onUpdate={{this.setTab}}>
  <IonSegmentButton @value="photos" @contentId="photos"><IonLabel>Photos</IonLabel></IonSegmentButton>
  <IonSegmentButton @value="albums" @contentId="albums"><IonLabel>Albums</IonLabel></IonSegmentButton>
</IonSegment>
<IonSegmentView>
  <IonSegmentContent id="photos">…</IonSegmentContent>
  <IonSegmentContent id="albums">…</IonSegmentContent>
</IonSegmentView>
```

Tapping a button scrolls the view; swiping the view selects the button and fires `ionChange`, so `@onUpdate` keeps
your value in sync either way. Content ids are document-wide: keep them unique when a page can be stacked twice.
