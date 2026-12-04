import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { registerDestructor } from '@ember/destroyable';
import type Owner from '@ember/owner';
import {
  IonProgressBar,
  IonSpinner,
  IonSkeletonText,
  IonList,
  IonItem,
  IonLabel,
  IonThumbnail,
  IonButton,
  IonToggle,
  IonText,
} from 'ionic-ember';
import type { SpinnerTypes } from 'ionic-ember';

const SPINNERS: SpinnerTypes[] = [
  'lines',
  'lines-small',
  'lines-sharp',
  'lines-sharp-small',
  'bubbles',
  'circles',
  'circular',
  'crescent',
  'dots',
];

interface Person {
  name: string;
  role: string;
  initials: string;
}

const PEOPLE: Person[] = [
  { name: 'Ada Lovelace', role: 'Analyst', initials: 'AL' },
  { name: 'Grace Hopper', role: 'Compiler author', initials: 'GH' },
  { name: 'Alan Turing', role: 'Codebreaker', initials: 'AT' },
];

export default class ProgressDemo extends Component {
  /** 0 to 1, advanced by a timer that is cleared when the page is destroyed. */
  @tracked progress = 0;
  @tracked spinnersPaused = false;
  @tracked loading = true;

  private loadTimer?: ReturnType<typeof setTimeout>;

  constructor(owner: Owner, args: object) {
    super(owner, args);
    const timer = setInterval(() => {
      this.progress =
        this.progress >= 1 ? 0 : +(this.progress + 0.02).toFixed(2);
    }, 100);
    registerDestructor(this, () => {
      clearInterval(timer);
      clearTimeout(this.loadTimer);
    });
    this.reload();
  }

  /** Buffer runs ahead of the value, as a video's downloaded part does. */
  get buffer(): number {
    return Math.min(1, this.progress + 0.2);
  }

  get percent(): number {
    return Math.round(this.progress * 100);
  }

  setPaused = (paused: boolean) => (this.spinnersPaused = paused);

  reload = () => {
    this.loading = true;
    clearTimeout(this.loadTimer);
    this.loadTimer = setTimeout(() => (this.loading = false), 1500);
  };

  <template>
    <div class="demo-section">
      <h2>IonProgressBar: determinate</h2>
      <IonProgressBar @value={{this.progress}} id="progress-determinate" />
      <span class="demo-value" id="progress-value">value:
        {{this.progress}}
        ({{this.percent}}%)</span>

      <h2>Buffer</h2>
      <IonProgressBar
        @value={{this.progress}}
        @buffer={{this.buffer}}
        color="secondary"
      />
      <span class="demo-value">buffer: value + 0.2</span>

      <h2>Indeterminate</h2>
      <div class="demo-stack">
        <IonProgressBar type="indeterminate" />
        <IonProgressBar
          type="indeterminate"
          @reversed={{true}}
          color="success"
        />
        <IonProgressBar type="indeterminate" color="warning" />
      </div>

      <h2>IonSpinner</h2>
      <div class="demo-spinners">
        {{#each SPINNERS as |name|}}
          <div class="demo-spinner">
            <IonSpinner @name={{name}} @paused={{this.spinnersPaused}} />
            <span class="demo-value">{{name}}</span>
          </div>
        {{/each}}
      </div>
      <div class="demo-row">
        <IonSpinner color="primary" />
        <IonSpinner color="success" @name="dots" />
        <IonSpinner color="danger" @name="crescent" />
        <IonSpinner @name="circular" @duration={{3000}} />
        <span class="demo-value">color, @duration=3000</span>
      </div>
    </div>
    <IonItem lines="none">
      <IonToggle
        @checked={{this.spinnersPaused}}
        @onUpdate={{this.setPaused}}
      >Pause spinners</IonToggle>
    </IonItem>

    <div class="demo-section">
      <h2>IonSkeletonText</h2>
      <div class="demo-row">
        <IonButton
          size="small"
          id="skeleton-reload"
          @disabled={{this.loading}}
          @onClick={{this.reload}}
        >Reload</IonButton>
        <span class="demo-value" id="skeleton-state">{{if
            this.loading
            "loading…"
            "loaded"
          }}</span>
      </div>
    </div>
    <IonList id="skeleton-list">
      {{#if this.loading}}
        {{#each PEOPLE}}
          <IonItem>
            <IonThumbnail slot="start">
              <IonSkeletonText @animated={{true}} />
            </IonThumbnail>
            <IonLabel>
              <h3><IonSkeletonText @animated={{true}} style="width: 60%" /></h3>
              <p><IonSkeletonText @animated={{true}} style="width: 40%" /></p>
            </IonLabel>
          </IonItem>
        {{/each}}
      {{else}}
        {{#each PEOPLE as |person|}}
          <IonItem>
            <IonThumbnail slot="start" class="demo-initials">
              {{person.initials}}
            </IonThumbnail>
            <IonLabel>
              <h3>{{person.name}}</h3>
              <p>{{person.role}}</p>
            </IonLabel>
          </IonItem>
        {{/each}}
      {{/if}}
    </IonList>
    <div class="demo-section">
      <IonText color="medium"><p class="demo-note">Skeletons keep the shape of
          the content while it loads, so nothing jumps when it arrives.</p></IonText>
    </div>
  </template>
}
