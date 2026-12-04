import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import {
  IonDatetime,
  IonDatetimeButton,
  IonModal,
  IonPicker,
  IonPickerColumn,
  IonPickerColumnOption,
  IonItem,
  IonLabel,
  IonList,
} from 'ionic-ember';

type DatetimeValue = string | string[] | null | undefined;
type PickerChange = CustomEvent<{ value?: string | number }>;

/** IonDatetime's value is a string, or an array with `@multiple`. */
const show = (value: DatetimeValue): string =>
  Array.isArray(value) ? value.join(', ') : (value ?? '');

const pad = (n: number) => String(n).padStart(2, '0');
/** `YYYY-MM-DD` in local time (what IonDatetime reads and writes, without a time zone). */
const isoDate = (d: Date) =>
  `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`;
const dayOfThisMonth = (day: number) => {
  const d = new Date();
  return isoDate(new Date(d.getFullYear(), d.getMonth(), day));
};

const HOURS = Array.from({ length: 12 }, (_, i) => i + 1);
const MINUTES = ['00', '15', '30', '45'];

export default class DatetimeDemo extends Component {
  today = isoDate(new Date());
  /** Last month's first day to next month's last day. */
  min = isoDate(
    new Date(new Date().getFullYear(), new Date().getMonth() - 1, 1),
  );
  max = isoDate(
    new Date(new Date().getFullYear(), new Date().getMonth() + 2, 0),
  );

  highlighted = [
    {
      date: dayOfThisMonth(8),
      textColor: 'var(--ion-color-success-contrast)',
      backgroundColor: 'var(--ion-color-success)',
    },
    {
      date: dayOfThisMonth(15),
      textColor: 'var(--ion-color-danger)',
      backgroundColor: 'rgba(var(--ion-color-danger-rgb), 0.15)',
    },
    { date: dayOfThisMonth(22), border: '1px solid var(--ion-color-warning)' },
  ];

  hours = HOURS;
  minutes = MINUTES;

  @tracked date: DatetimeValue = this.today;
  @tracked time: DatetimeValue = `${this.today}T09:30:00`;
  @tracked birthday: DatetimeValue = '1990-06-15';
  @tracked appointment: DatetimeValue = `${this.today}T14:00:00`;
  @tracked hour = 7;
  @tracked minute = '30';
  @tracked meridiem = 'pm';

  setDate = (value: DatetimeValue) => (this.date = value);
  setTime = (value: DatetimeValue) => (this.time = value);
  setBirthday = (value: DatetimeValue) => (this.birthday = value);
  setAppointment = (value: DatetimeValue) => (this.appointment = value);
  setHour = (event: PickerChange) => (this.hour = Number(event.detail.value));
  setMinute = (event: PickerChange) =>
    (this.minute = String(event.detail.value));
  setMeridiem = (event: PickerChange) =>
    (this.meridiem = String(event.detail.value));

  <template>
    <div class="demo-section">
      <h2>Inline date: min, max, highlighted dates</h2>
      <IonDatetime
        id="date-inline"
        presentation="date"
        class="demo-datetime"
        @min={{this.min}}
        @max={{this.max}}
        @highlightedDates={{this.highlighted}}
        @value={{this.date}}
        @onUpdate={{this.setDate}}
      />
      <p class="demo-value" data-value="date">date: "{{show this.date}}"</p>

      <h2>Time</h2>
      <IonDatetime
        id="time-inline"
        presentation="time"
        class="demo-datetime"
        @value={{this.time}}
        @onUpdate={{this.setTime}}
      />
      <p class="demo-value" data-value="time">time: "{{show this.time}}"</p>

      <h2>Wheel</h2>
      <IonDatetime
        id="wheel-inline"
        presentation="date"
        class="demo-datetime"
        @preferWheel={{true}}
        @value={{this.birthday}}
        @onUpdate={{this.setBirthday}}
      />
      <p class="demo-value" data-value="birthday">birthday: "{{show
          this.birthday
        }}"</p>
    </div>

    <div class="demo-section"><h2>IonDatetimeButton + IonModal</h2></div>
    <IonList>
      <IonItem>
        <IonLabel>Appointment</IonLabel>
        <IonDatetimeButton slot="end" datetime="appointment" />
      </IonItem>
    </IonList>
    <IonModal @keepContentsMounted={{true}}>
      <IonDatetime
        id="appointment"
        @showDefaultButtons={{true}}
        @minuteValues="0,15,30,45"
        @value={{this.appointment}}
        @onUpdate={{this.setAppointment}}
      />
    </IonModal>
    <div class="demo-section">
      <p class="demo-value" data-value="appointment">appointment: "{{show
          this.appointment
        }}"</p>

      <h2>IonPicker</h2>
      <IonPicker id="picker-inline">
        <IonPickerColumn
          id="picker-hour"
          @value={{this.hour}}
          @onIonChange={{this.setHour}}
        >
          {{#each this.hours as |hour|}}
            <IonPickerColumnOption
              @value={{hour}}
            >{{hour}}</IonPickerColumnOption>
          {{/each}}
        </IonPickerColumn>
        <IonPickerColumn
          id="picker-minute"
          @value={{this.minute}}
          @onIonChange={{this.setMinute}}
        >
          <div slot="prefix">:</div>
          {{#each this.minutes as |minute|}}
            <IonPickerColumnOption
              @value={{minute}}
            >{{minute}}</IonPickerColumnOption>
          {{/each}}
        </IonPickerColumn>
        <IonPickerColumn
          id="picker-meridiem"
          @value={{this.meridiem}}
          @onIonChange={{this.setMeridiem}}
        >
          <IonPickerColumnOption @value="am">AM</IonPickerColumnOption>
          <IonPickerColumnOption @value="pm">PM</IonPickerColumnOption>
        </IonPickerColumn>
      </IonPicker>
      <p class="demo-value" data-value="picker">picked:
        {{this.hour}}:{{this.minute}}
        {{this.meridiem}}</p>
    </div>
  </template>
}
