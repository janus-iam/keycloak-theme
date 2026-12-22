# Janus Keycloak theme

Native Keycloak theme built from the [Keycloak theme guide](https://www.keycloak.org/ui-customization/themes). It extends the bundled themes and restyles login, account, admin, email, and welcome with:

- the **Allo** typeface (`allo-font`)
- the **Europe** colors from `@janus-iam/ui` (Reflex blue `#003399`, star gold `#FFCC00`, `--radius: 0.875rem`)

The theme name is `janus`.

## Setup

```bash
npm install
```

`npm install` copies the Allo webfonts into the theme and writes the Europe tokens from `@janus-iam/ui`.

## Run locally

```bash
npm run dev
```

This downloads Keycloak 26.8.4 if needed, copies `themes/janus` into the server, imports the `janus` realm, and starts the server in development mode with theme caching disabled.

- Login: [http://localhost:8080/realms/janus/account](http://localhost:8080/realms/janus/account)
- Admin console: [http://localhost:8080/admin](http://localhost:8080/admin) (`admin` / `admin`)

To use the theme on another realm: **Realm settings → Themes**, then set Login, Account, Admin, and Email to `janus`.

The Admin Console theme is read from the `master` realm. Set **master → Realm settings → Themes → Admin Console theme** to `janus` as well.

## Deploy

Copy the theme directory into the Keycloak `themes` folder:

```bash
cp -R themes/janus "$KEYCLOAK_HOME/themes/janus"
```

Or package it as a JAR and drop the archive in `providers/`:

```bash
npm run package
cp dist/janus-theme.jar "$KEYCLOAK_HOME/providers/"
```

The JAR contains `META-INF/keycloak-themes.json` and `theme/janus`, as described in the Keycloak theme guide.

## Layout

```
themes/janus/
  login/      parent=keycloak.v2
  account/    parent=keycloak.v3
  admin/      parent=keycloak.v2
  email/      parent=keycloak
  welcome/    parent=keycloak
```

Login keeps the parent `css/styles.css` and adds `allo.css`, `tokens.css`, and `login.css`. Token values come from `@janus-iam/ui/globals.css`.
