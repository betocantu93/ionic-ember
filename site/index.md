---
layout: home

hero:
  name: ionic-ember
  text: Ionic Framework for Ember
  tagline: Ionic 9's components, overlays and native-feeling page stacks, on Ember's router and Glimmer components.
  image:
    src: /hero.webp
    alt: The ionic-ember demo app on three phones, in Material dark mode and iOS mode
  actions:
    - theme: brand
      text: Get started
      link: /guide/getting-started
    - theme: alt
      text: Live demo
      link: /demo

features:
  - title: Every component
    details: The 72 components of @ionic/core 9 as Glimmer components. Args become properties, @onIonChange becomes a listener, @onUpdate gives two-way binding.
  - title: Stack navigation on Ember's router
    details: IonRouterOutlet keeps each route's page mounted while you push, animates with the platform transition, swipes back on iOS, and keeps a stack per tab.
  - title: Pages move before the data
    details: A push shows the route's loading template at once; back to a mounted page never waits for its model hook.
  - title: Overlays both ways
    details: Inline (<IonModal @isOpen>) or from code (useIonModal, useIonAlert, controllers). Modal and popover contents are Glimmer components with your app's services.
  - title: Close to @ionic/react, 1:1 where Ember allows
    details: Same names, same behavior; 432 of React's 533 tests ported as they are, 72 adapted, and every difference written down.
  - title: Also without an Ember app
    details: ionic-ember/standalone mounts Glimmer + Ionic into any page with renderComponent. Overlays, IonNav and tabs work there.
---

<DemoFrame path="/components" />

<p style="text-align: center; color: var(--vp-c-text-2); font-size: 14px">
  The demo above is an Ember app built with ionic-ember. Tap around: push pages, swipe back, switch tabs.
</p>

::: warning Pre-release
Community project, not affiliated with or endorsed by Ionic. Not published to npm yet.
:::
