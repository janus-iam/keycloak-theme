# Janus Keycloak login theme

Consumer Keycloakify project for the Janus login theme. Login pages, flows, and i18n come from the published extension [`@oussemasahbeni/keycloakify-login-shadcn@250005.0.0`](https://www.npmjs.com/package/@oussemasahbeni/keycloakify-login-shadcn). Branding, Allo, and the Europe palette come from [`@janus-iam/ui@0.1.1`](https://www.npmjs.com/package/@janus-iam/ui).

`@janus-iam/ui` on npm is `0.1.1`. Source on [`janus-iam/domus`](https://github.com/janus-iam/domus) `v4` is already `0.2.0`, and that source adds `dialog` and `alert-dialog`. This repo pins `0.1.1`, the version that is actually published. After `0.2.0` is on npm, bump the pin and switch those two wrappers to re-exports.

The npm extension is login only. Account and email themes are not part of this package.

## Develop

```bash
pnpm install
pnpm dev
pnpm storybook
pnpm build-keycloak-theme
```

The JAR is written to `dist_keycloak/janus.jar` for Keycloak 26 and other current releases. Drop it into Keycloak `providers/`, or into the image build in [`janus-iam/container`](https://github.com/janus-iam/container).

Maven is required for the JAR step.

## What this repo owns

| Owned here | Left to the extension |
| --- | --- |
| Vite and Keycloakify config, `themeName: "janus"`, logos | Unowned login pages and Keycloak flow wiring |
| `src/login/index.css`, `src/kc-env.ts`, `src/components/ui/*` | `keycloakify sync-extensions` copies |
| CI that builds the JAR | Upstream editor and Storybook app |

`postinstall` runs `keycloakify sync-extensions`. Unowned files are refreshed on the next install and stay out of git. Owned files are committed and are not overwritten.

Login pages import `#/components/ui/*`. Overlapping primitives re-export `@janus-iam/ui`, so page files can stay unowned:

- From `@janus-iam/ui@0.1.1`: button, input, input-group, label, card, checkbox, badge, dropdown-menu, sheet, sidebar, separator, empty, tooltip, skeleton, textarea
- Kept local and restyled for Janus density: field, input-otp, select, radio-group, alert
- Kept local because `0.1.1` does not ship them: dialog, alert-dialog

Janus buttons and inputs are `h-8` / `text-xs`. Login forms use those sizes through the re-exports.

## Styles

`src/login/index.css` imports `@janus-iam/ui/globals.css`, which loads Allo and the Europe tokens (`--radius: 0.875rem`, Reflex blue, star gold). Tailwind scans this theme and the UI package so Janus class names stay in the CSS.

The upstream login theme writes colors, radius, and font at runtime from `SHADCN_THEME_*` through `applyThemePreset`. This stylesheet does not read those `--keycloakify-shadcn-*` variables. `body` forces `--theme-font` to Allo after the preset runs.

Layout, logo, placeholder, and welcome-message variables still apply. Color, base, radius, and font presets do not change the Janus palette.

The login theme keeps its own color-scheme provider. `next-themes` is not a direct dependency. `sonner` is a peer of `@janus-iam/ui` and is unused by the login pages.

## Upgrade

1. Bump `@oussemasahbeni/keycloakify-login-shadcn`, and bump `keycloakify` / `@keycloakify/login-ui` when that changelog says so.
2. `pnpm install` — unowned pages, flows, and i18n refresh.
3. Diff owned files against the new copies under `node_modules/@oussemasahbeni/keycloakify-login-shadcn` and rebase the Janus styling.
4. `pnpm build-keycloak-theme`.

Own as little as possible. To customize another upstream file:

```bash
npx keycloakify own --path "login/pages/login/Page.tsx"
```

## Defaults

`src/kc-env.ts` sets the Janus logos and email accent colors. Override any `SHADCN_THEME_*` value on the Keycloak server, then restart Keycloak.
