import { defineConfig } from 'vite';
import { babel } from '@rollup/plugin-babel';
import { templateTag } from '@embroider/vite';
import { createRequire } from 'node:module';
import { dirname } from 'node:path';

const require = createRequire(import.meta.url);
// Absolute, so packages that cannot see ember-source under pnpm's strict layout (@glimmer/component) still get it.
const emberPackages = `${dirname(require.resolve('ember-source/package.json'))}/dist/prod/packages`;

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
      // `@ember/owner` is a folder with an index; `@ember/component/template-only` is a file.
      { find: /^@ember\/([^/]+)$/, replacement: `${emberPackages}/@ember/$1/index.js` },
      { find: /^@ember\/(.+)$/, replacement: `${emberPackages}/@ember/$1.js` },
      { find: /^@glimmer\/(tracking|validator|reference|runtime|manager|destroyable|owner|util|env)(\/.*)?$/, replacement: `${emberPackages}/@glimmer/$1$2/index.js` },
    ],
  },
});
