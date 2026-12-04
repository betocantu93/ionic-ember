import { LinkTo } from '@ember/routing';

<template>
  <nav>
    <LinkTo @route="index">home</LinkTo>
    <LinkTo @route="slow" id="to-slow">slow</LinkTo>
    <LinkTo @route="broken" id="to-broken">broken</LinkTo>
  </nav>
  <main>{{outlet}}</main>
</template>
