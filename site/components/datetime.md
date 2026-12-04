# Date and pickers

<DemoFrame path="/components/datetime" class="float" />

`IonDatetime`, `IonDatetimeButton`, `IonPicker`, `IonPickerColumn` and `IonPickerColumnOption` wrap `ion-datetime`,
`ion-datetime-button`, `ion-picker`, `ion-picker-column` and `ion-picker-column-option`.

## IonDatetime

Values are ISO 8601 strings without a time zone (`2026-12-04`, `2026-12-04T09:30:00`). `@onUpdate` is called on
`ionChange` with the new value: a string, or an array of strings with `@multiple={{true}}`.

```gts
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { IonDatetime } from 'ionic-ember';

export default class Booking extends Component {
  @tracked date: string | string[] | null | undefined = '2026-12-04';

  highlighted = [
    {
      date: '2026-12-08',
      textColor: '#fff',
      backgroundColor: 'var(--ion-color-success)',
    },
    { date: '2026-12-22', border: '1px solid var(--ion-color-warning)' },
  ];

  setDate = (value: string | string[] | null | undefined) =>
    (this.date = value);

  <template>
    <IonDatetime
      presentation="date"
      @min="2026-11-01"
      @max="2027-01-31"
      @highlightedDates={{this.highlighted}}
      @value={{this.date}}
      @onUpdate={{this.setDate}}
    />
  </template>
}
```

- `presentation`: `date-time` (default), `time-date`, `date`, `time`, `month`, `year`, `month-year`.
- `@min` / `@max` limit navigation and selection; `@isDateEnabled` takes a function `(isoString) => boolean`.
- `@highlightedDates`: an array of `{ date, textColor?, backgroundColor?, border? }`, or a function
  `(isoString) => style | undefined`.
- `@preferWheel={{true}}` shows wheels instead of the calendar grid.
- `@showDefaultButtons={{true}}` adds Cancel and Done. The value (and `@onUpdate`) only changes on Done.
- Also: `@locale`, `@firstDayOfWeek`, `@hourCycle`, `@minuteValues="0,15,30,45"` (and `@hourValues`,
  `@dayValues`...), `@formatOptions`, `@multiple`, `@showClearButton`.

Functions and arrays are args (`@highlightedDates={{...}}`); plain strings can be attributes (`presentation="time"`).

## IonDatetimeButton

Shows the formatted date and time of a datetime and opens the overlay that holds it. The datetime goes in an
[`IonModal`](../guide/overlays) (or `IonPopover`) with `@keepContentsMounted={{true}}`, so it exists before the first
open and the button can read its value:

```gts
<IonItem>
  <IonLabel>Appointment</IonLabel>
  <IonDatetimeButton slot="end" datetime="appointment" />
</IonItem>

<IonModal @keepContentsMounted={{true}}>
  <IonDatetime
    id="appointment"
    @showDefaultButtons={{true}}
    @value={{this.appointment}}
    @onUpdate={{this.setAppointment}}
  />
</IonModal>
```

`datetime` is the datetime's `id`. The button opens and closes the modal itself: no `@isOpen` or `@trigger`. Done or
Cancel dismisses it. Ids are document-wide, so keep them unique when a page can be stacked twice.

## IonPicker

An inline wheel picker built from columns. Each column has its own `@value` and reports changes with
`@onIonChange` (`event.detail.value`); picker columns have no `@onUpdate`.

```gts
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { IonPicker, IonPickerColumn, IonPickerColumnOption } from 'ionic-ember';

type Change = CustomEvent<{ value?: string | number }>;

export default class AlarmPicker extends Component {
  hours = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12];
  @tracked hour = 7;
  @tracked meridiem = 'pm';

  setHour = (event: Change) => (this.hour = Number(event.detail.value));
  setMeridiem = (event: Change) => (this.meridiem = String(event.detail.value));

  <template>
    <IonPicker>
      <IonPickerColumn @value={{this.hour}} @onIonChange={{this.setHour}}>
        {{#each this.hours as |hour|}}
          <IonPickerColumnOption
            @value={{hour}}
          >{{hour}}</IonPickerColumnOption>
        {{/each}}
      </IonPickerColumn>
      <IonPickerColumn
        @value={{this.meridiem}}
        @onIonChange={{this.setMeridiem}}
      >
        <IonPickerColumnOption @value="am">AM</IonPickerColumnOption>
        <IonPickerColumnOption @value="pm">PM</IonPickerColumnOption>
      </IonPickerColumn>
    </IonPicker>
  </template>
}
```

- `slot="prefix"` and `slot="suffix"` inside a column add fixed text beside the wheel (a `:` between hours and
  minutes).
- `@disabled` works on a column or a single option.
- Ionic 9 removed the overlay picker (`pickerController`, `useIonPicker`). For a picker in a sheet, put `IonPicker`
  in an `IonModal`.
