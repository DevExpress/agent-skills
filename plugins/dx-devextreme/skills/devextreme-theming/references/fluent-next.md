# Fluent Next Themes (DevExtreme 26.2+)

Fluent Next is an evolution of the Fluent themes, built on the DevExpress Design System. Its styles use design tokens exposed as CSS variables, so colors, typography and spacing can be customized without ThemeBuilder.

> Available in DevExtreme 26.2+. Check the installed version first: `devextreme` or `devextreme-dist` in `package.json`, or the CDN URL. On 26.1 or earlier these stylesheets do not exist: use a Fluent theme (see [predefined-themes.md](predefined-themes.md)).

## Stylesheets

Import exactly one theme stylesheet, the same way as any other predefined theme.

| Theme | CSS file | Theme name |
|---|---|---|
| Blue Light | `dx.fluent-next.blue.light.css` | `fluent-next.blue.light` |
| Blue Light Compact | `dx.fluent-next.blue.light.compact.css` | `fluent-next.blue.light.compact` |
| Blue Dark | `dx.fluent-next.blue.dark.css` | `fluent-next.blue.dark` |
| Blue Dark Compact | `dx.fluent-next.blue.dark.compact.css` | `fluent-next.blue.dark.compact` |

Blue is the only color variant of Fluent Next in 26.2. Use the theme name with `data-theme` when you register themes and with `themes.current(name)`, for example to switch between the standard and compact size (see [runtime-switching.md](runtime-switching.md)). For light and dark, use the mode classes below instead of a second stylesheet.

The prebuilt stylesheets load icons from `icons/dxiconsfluent.woff2`, relative to the file, as Fluent does. When you copy a stylesheet out of `node_modules`, copy the `icons` folder next to it (see [icons.md](icons.md)).

```ts
// main.ts or main.tsx
import 'devextreme/dist/css/dx.fluent-next.blue.light.css';
```

## Accent Colors

Any Fluent Next variation (light or dark, standard or compact) accepts an accent color. Fluent Next calculates all primary shades from it.

### Predefined accent

Eleven predefined accents ship in `devextreme/dist/css/accents/`: `blue`, `cool-blue`, `desert`, `mint`, `moss`, `orchid`, `purple`, `rose`, `rust`, `steel`, `storm`. Import the accent **after** the theme stylesheet. Blue is the default, so it needs no import.

```ts
import 'devextreme/dist/css/dx.fluent-next.blue.light.css';
import 'devextreme/dist/css/accents/rose.css';
```

```html
<!-- jQuery with devextreme-dist: the CSS path differs from the devextreme package -->
<link rel="stylesheet" href="node_modules/devextreme-dist/css/dx.fluent-next.blue.light.css" />
<link rel="stylesheet" href="node_modules/devextreme-dist/css/accents/rose.css" />
```

### Custom accent

In CSS, set `--dx-accent-color` on `:root`:

```css
:root {
    --dx-accent-color: SlateBlue;
}
```

In JavaScript, call `customAccentColor(color)`. It sets `--dx-accent-color` as an inline style on `<html>`, which overrides the stylesheet value. Pass `null` or an empty string to remove it.

```ts
import { customAccentColor } from 'devextreme/ui/themes';

customAccentColor('#6b4fbb');
```

```js
// jQuery without modules (dx.all.js comes from devextreme-dist or the CDN, not from the devextreme package)
DevExpress.ui.themes.customAccentColor('#6b4fbb');
```

- `customAccentColor()` with no argument returns the current accent color.
- An invalid color is ignored: DevExtreme logs warning W0024 and keeps the previous accent. On a theme that is not Fluent Next it logs W0025, so load a Fluent Next theme first.
- The value applies only in `:root`.
- Shades are calculated with `oklch()`. Override a single shade with a variable such as `--dx-accent-color-90` in `:root`, in a stylesheet loaded after the Fluent Next stylesheet.
- Use a vivid color with high contrast.
- Accent colors affect HTML-based components, plus the selected range, slider handles and slider markers of RangeSelector. They do not affect other SVG-based components.

## Light and Dark Modes

Each Fluent Next stylesheet contains styles for both modes. The light and dark files differ only in which mode is the default, so toggle with the mode classes below instead of loading a second stylesheet. No page reload is needed.

| Where | How |
|---|---|
| Whole page | Add `dx-theme-mode-light` or `dx-theme-mode-dark` to `<html>` |
| One container | Add `dx-theme-mode-light`, `dx-theme-mode-dark` or `dx-theme-mode-inverted` to it |

`dx-theme-mode-inverted` applies the opposite of the nearest enclosing mode and can be nested.

A mode class only redeclares variables. It does not paint a background. Give the page `background: var(--dxds-color-bg-canvas)` and a container `background: var(--dxds-color-bg)`, both with `color: var(--dxds-color-content)`. For example, a dark sidebar in a light app:

```html
<nav class="sidebar dx-theme-mode-dark">...</nav>
```

```css
.sidebar {
    background: var(--dxds-color-bg);
    color: var(--dxds-color-content);
}
```

Each container stores its mode in the `--dx-theme-mode` CSS variable. Use a container style query for values the Design System variables do not cover, because `--dxds-*` colors already follow the mode:

```css
.my-element { --badge-bg: #e8f0fe; }

@container style(--dx-theme-mode: dark) {
    .my-element { --badge-bg: #1b2a41; }
}
```

In JavaScript, `mode(element)` returns `"light"` or `"dark"`. After you change a mode at runtime, call `refreshMode()` so open overlays pick it up. Both are exported from `devextreme/ui/themes` (without modules: `DevExpress.ui.themes.mode(element)`). A light and dark toggle for the whole page:

```css
body {
    background: var(--dxds-color-bg-canvas);
    color: var(--dxds-color-content);
}
```

```ts
import { refreshMode } from 'devextreme/ui/themes';

function setDark(isDark: boolean) {
    const root = document.documentElement;
    root.classList.toggle('dx-theme-mode-dark', isDark);
    root.classList.toggle('dx-theme-mode-light', !isDark);
    refreshMode();
}
```

## Design System Variables

| Prefix | Use |
|---|---|
| `--dxds-*` | Public Design System variables. Use these in your CSS. |
| `--dx-*` | Internal variables. Undocumented ones can change between versions. `--dx-accent-color[-*]` and `--dx-theme-mode` are documented. Use `--dxds-*` for everything else. |
| `--dx-viz-*` | Used by SVG-based components. |

Examples of `--dxds-*` variables:

- Colors: `--dxds-color-bg`, `--dxds-color-content`, `--dxds-color-border`, `--dxds-color-bg-hovered`, `--dxds-color-bg-primary`, `--dxds-color-content-primary`
- Spacing: `--dxds-spacing-160`, `--dxds-spacing-240`
- Typography: `--dxds-font-size-base-md`, `--dxds-line-height-base-md`, `--dxds-font-size-headline-xl`
- Borders: `--dxds-border-width-10`, `--dxds-border-radius-40`
- Shadow and opacity: `--dxds-box-shadow-sm`, `--dxds-opacity-5`

Take variable names from this list or the DevExpress Design System documentation. Size variables use `rem` units.

Typical uses:

- **App-wide:** override variables in `:root`, in a stylesheet loaded after the Fluent Next stylesheet, to apply company colors, typography or spacing. A `:root` override of a mode-dependent variable such as `--dxds-color-bg` does not reach elements inside a `dx-theme-mode-*` container: scope it, for example `.sidebar.dx-theme-mode-dark { --dxds-color-bg: #1f1f1f; }`.
- **Area-specific:** scope overrides to a container, for example to highlight a warning panel. Scoped overrides apply regardless of load order.
- **Custom elements:** use the variables in your own CSS so custom markup matches DevExtreme components.

```css
.warning-panel {
    border: var(--dxds-border-width-10) solid var(--dxds-color-border);
    border-radius: var(--dxds-border-radius-40);
    padding: var(--dxds-spacing-160);
}
```
