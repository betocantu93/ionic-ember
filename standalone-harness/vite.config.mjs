import { defineConfig } from 'vite';
import { babel } from '@rollup/plugin-babel';
import { templateTag } from '@embroider/vite';
import { createRequire } from 'node:module';

const require = createRequire(import.meta.url);

/**
 * No Ember application, no Embroider resolver. The only Ember-specific pieces are:
 * - `templateTag()` + babel's template compiler, to compile <template> in .gts/.gjs;
 * - aliases from `@ember/*` / `@glimmer/*` to ember-source's ES modules (an app gets these from Embroider);
 * - Vite's own TypeScript transform (oxc) turned off: it runs before babel and turns `@tracked` fields into plain
 *   own properties, which silently breaks reactivity. Babel strips the types instead.
 */
export default defineConfig({
  oxc: false,
  plugins: [
    templateTag(),
    babel({
      babelHelpers: 'bundled',
      extensions: ['.js', '.ts', '.gjs', '.gts'],
      plugins: [
        ['@babel/plugin-transform-typescript', { allExtensions: true, onlyRemoveTypeImports: true }],
        ['babel-plugin-ember-template-compilation', {}],
        ['module:decorator-transforms', { runtime: { import: require.resolve('decorator-transforms/runtime-esm') } }],
      ],
    }),
  ],
  resolve: {
    extensions: ['.gts', '.gjs', '.ts', '.js'],
    alias: [
      { find: /^@ember\/(.*)$/, replacement: 'ember-source/@ember/$1/index.js' },
      { find: /^@glimmer\/(tracking|validator|reference|runtime|manager|destroyable|owner|util|env)(\/.*)?$/, replacement: 'ember-source/@glimmer/$1$2/index.js' },
    ],
  },
});
