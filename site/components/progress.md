# Progress

<DemoFrame path="/components/progress" class="float" />

`IonProgressBar`, `IonSpinner` and `IonSkeletonText` show that something is happening. Numbers and booleans are args
(`@value={{0.4}}`, `@paused={{true}}`); `type`, `color` and a spinner `name` can be plain attributes.

## IonProgressBar

`@value` goes from 0 to 1. `@buffer` (also 0 to 1) draws a lighter bar ahead of it, with dots after it while it is
below 1. `type="indeterminate"` animates without a value; `@reversed={{true}}` runs it the other way.

```gts
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { registerDestructor } from '@ember/destroyable';
import type Owner from '@ember/owner';
import { IonProgressBar } from 'ionic-ember';

export default class Upload extends Component {
  @tracked progress = 0;

  constructor(owner: Owner, args: object) {
    super(owner, args);
    const timer = setInterval(() => {
      this.progress = Math.min(1, this.progress + 0.05);
    }, 200);
    // Stop the timer when the component goes away (the page is popped, the block re-renders).
    registerDestructor(this, () => clearInterval(timer));
  }

  <template>
    <IonProgressBar @value={{this.progress}} />
    <IonProgressBar @value={{this.progress}} @buffer={{0.8}} color="secondary" />
    <IonProgressBar type="indeterminate" />
  </template>
}
```

## IonSpinner

```gts
<IonSpinner />
<IonSpinner name="dots" color="primary" />
<IonSpinner @name={{this.kind}} @paused={{this.idle}} @duration={{3000}} />
```

Names: `bubbles`, `circles`, `circular`, `crescent`, `dots`, `lines`, `lines-small`, `lines-sharp`,
`lines-sharp-small` (the `SpinnerTypes` type, exported by `ionic-ember`). Without a name it uses the mode's default
(`lines` on iOS, `circular` on Material). `@duration` is one cycle in milliseconds.

## IonSkeletonText

Placeholder bars with the shape of the content that is loading. Size them with CSS; `@animated={{true}}` adds the
shimmer.

```gts
<IonList>
  {{#if this.loading}}
    {{#each (array 1 2 3)}}
      <IonItem>
        <IonThumbnail slot="start"><IonSkeletonText @animated={{true}} /></IonThumbnail>
        <IonLabel>
          <h3><IonSkeletonText @animated={{true}} style="width: 60%" /></h3>
          <p><IonSkeletonText @animated={{true}} style="width: 40%" /></p>
        </IonLabel>
      </IonItem>
    {{/each}}
  {{else}}
    {{#each this.people as |person|}}
      <IonItem>
        <IonThumbnail slot="start"><img src={{person.photo}} alt="" /></IonThumbnail>
        <IonLabel><h3>{{person.name}}</h3><p>{{person.role}}</p></IonLabel>
      </IonItem>
    {{/each}}
  {{/if}}
</IonList>
```

`array` needs no import: it is a template keyword since Ember 7.1. Give skeletons the size of what replaces them
(`width`, `height`, `border-radius` in CSS), so the list does not jump when the content arrives.
