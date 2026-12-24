#!/usr/bin/env bun
/**
 * Copy Allo webfonts, shared SVGs, and Europe tokens into the Keycloak theme.
 */
import { copyFileSync, mkdirSync, readFileSync, writeFileSync, existsSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const alloRoot = join(root, "node_modules", "allo-font");
const uiCssPath = join(root, "node_modules", "@janus-iam", "ui", "src", "styles", "globals.css");
const svgRoot = join(root, "assets", "svg");

const SVG_COPIES = [
  ["favicon.svg", "themes/janus/login/resources/img/favicon.svg"],
  ["favicon.svg", "themes/janus/welcome/resources/img/favicon.svg"],
  ["favicon.svg", "themes/janus/account/resources/img/favicon.svg"],
  ["favicon.svg", "themes/janus/admin/resources/img/favicon.svg"],
  ["logo.svg", "themes/janus/login/resources/img/logo.svg"],
  ["logo-dark.svg", "themes/janus/login/resources/img/logo-dark.svg"],
  ["logo.svg", "themes/janus/account/resources/img/logo.svg"],
  ["logo-dark.svg", "themes/janus/account/resources/img/logo-dark.svg"],
  ["logo-wordmark.svg", "themes/janus/welcome/resources/logo.svg"],
  ["background.svg", "themes/janus/welcome/resources/background.svg"],
];

const FONT_FILES = [
  "AlloVariable.woff2",
  "Allo-ThinOblique.woff2",
  "Allo-ExtraLightOblique.woff2",
  "Allo-LightOblique.woff2",
  "Allo-Oblique.woff2",
  "Allo-MediumOblique.woff2",
  "Allo-SemiBoldOblique.woff2",
  "Allo-BoldOblique.woff2",
  "Allo-ExtraBoldOblique.woff2",
  "Allo-BlackOblique.woff2",
];

const THEME_TYPES_WITH_FONTS = ["login", "welcome", "account", "admin"];

function ensureDir(path) {
  mkdirSync(path, { recursive: true });
}

function alloFaceCss() {
  const faces = [
    ['AlloVariable.woff2', "100 900", "normal"],
    ["Allo-ThinOblique.woff2", "100", "italic"],
    ["Allo-ExtraLightOblique.woff2", "200", "italic"],
    ["Allo-LightOblique.woff2", "300", "italic"],
    ["Allo-Oblique.woff2", "400", "italic"],
    ["Allo-MediumOblique.woff2", "500", "italic"],
    ["Allo-SemiBoldOblique.woff2", "600", "italic"],
    ["Allo-BoldOblique.woff2", "700", "italic"],
    ["Allo-ExtraBoldOblique.woff2", "800", "italic"],
    ["Allo-BlackOblique.woff2", "900", "italic"],
  ];

  const blocks = faces
    .map(
      ([file, weight, style]) => `@font-face {
  font-family: "Allo";
  src: url("../fonts/${file}") format("woff2");
  font-weight: ${weight};
  font-style: ${style};
  font-display: swap;
}`,
    )
    .join("\n\n");

  return `/* Allo webfonts copied from the allo-font package. SIL Open Font License 1.1. */\n\n${blocks}\n`;
}

function extractBlock(css, selector) {
  const start = css.indexOf(`${selector} {`);
  if (start === -1) {
    throw new Error(`Could not find ${selector} in @janus-iam/ui globals.css`);
  }
  const open = css.indexOf("{", start);
  let depth = 0;
  for (let i = open; i < css.length; i += 1) {
    if (css[i] === "{") depth += 1;
    if (css[i] === "}") {
      depth -= 1;
      if (depth === 0) {
        return css.slice(open + 1, i).trim();
      }
    }
  }
  throw new Error(`Unclosed ${selector} block in @janus-iam/ui globals.css`);
}

function tokensCss(uiCss) {
  const root = extractBlock(uiCss, ":root");
  const dark = extractBlock(uiCss, ".dark");
  return `/* Europe tokens generated from @janus-iam/ui globals.css. Do not edit by hand. */

:root {
${root
  .split("\n")
  .map((line) => (line.trim() ? `  ${line.trim()}` : ""))
  .join("\n")}
  --font-sans: "Allo", system-ui, sans-serif;
  --radius-sm: calc(var(--radius) - 4px);
  --radius-md: calc(var(--radius) - 2px);
  --radius-lg: var(--radius);
  --radius-xl: calc(var(--radius) + 4px);
}

html.pf-v5-theme-dark,
.pf-v5-theme-dark {
${dark
  .split("\n")
  .map((line) => (line.trim() ? `  ${line.trim()}` : ""))
  .join("\n")}
}
`;
}

if (!existsSync(alloRoot) || !existsSync(uiCssPath)) {
  console.error("Install dependencies first: bun install");
  process.exit(1);
}

for (const [source] of SVG_COPIES) {
  const sourcePath = join(svgRoot, source);
  if (!existsSync(sourcePath)) {
    console.error(`Missing SVG source: assets/svg/${source}`);
    process.exit(1);
  }
}

const uiCss = readFileSync(uiCssPath, "utf8");
const tokens = tokensCss(uiCss);
const faces = alloFaceCss();
const ofl = readFileSync(join(alloRoot, "OFL.txt"));

for (const type of THEME_TYPES_WITH_FONTS) {
  const resources = join(root, "themes", "janus", type, "resources");
  const fontsDir = join(resources, "fonts");
  const cssDir = join(resources, "css");
  ensureDir(fontsDir);
  ensureDir(cssDir);

  for (const file of FONT_FILES) {
    copyFileSync(join(alloRoot, "fonts", "webfonts", file), join(fontsDir, file));
  }
  writeFileSync(join(fontsDir, "OFL.txt"), ofl);
  writeFileSync(join(cssDir, "allo.css"), faces);
  writeFileSync(join(cssDir, "tokens.css"), tokens);
}

for (const [source, destination] of SVG_COPIES) {
  const destinationPath = join(root, destination);
  ensureDir(dirname(destinationPath));
  copyFileSync(join(svgRoot, source), destinationPath);
}

console.log("Synced Allo fonts, SVGs, and @janus-iam/ui Europe tokens into themes/janus");
