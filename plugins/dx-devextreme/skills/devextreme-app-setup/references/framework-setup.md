# Framework setup

**When you need to:** Scaffold a project, install DevExtreme, or repair its theme integration for the selected framework.

## Overview

Read only the selected framework section. Resolve `RESOLVED_VERSION` using [Select the version](../SKILL.md#select-the-version). `SCAFFOLD_VERSION`, `CLI_VERSION`, and `JQUERY_VERSION` denote independently verified compatible tool/library versions. Substitute actual registry values before executing commands.

Each sample below renders a Button whose text changes from "Ready" to "Clicked" on click, so the interaction step of the [visual check](visual-check.md) has a visible result to confirm. Keep the handler when you adapt a sample.

When you replace a fresh scaffold's starter component, also remove the starter's demo CSS and files that nothing imports any more. Starter stylesheets center the body, cap the root width, or force a color scheme, and they fight the DevExtreme theme. Delete or empty them and drop their imports; keep only rules the app needs. Check with a project-wide search that nothing still references a file before deleting it. Clean up only files the scaffold just generated; in an existing project, leave the developer's styles and files alone.

## CLI setup routes

`npm init -y` creates a package manifest. React, Angular, and Vue need a framework scaffold first. For an existing supported project, these CLI commands install DevExtreme and register its theme; run only the matching command in the app root:

```text
npx devextreme-cli@CLI_VERSION add devextreme-react
npx devextreme-cli@CLI_VERSION add devextreme-angular
npx devextreme-cli@CLI_VERSION add devextreme-vue
```

The `add` route can change a pinned project's DevExtreme version. Use it only when the project has no DevExtreme version requirement; otherwise use the explicit installation below.

For a DevExtreme layout template, the documented shortcuts are:

```text
npx devextreme-cli@CLI_VERSION new react-app app-name --empty --app-type=vite --template=typescript
npx devextreme-cli@CLI_VERSION new angular-app app-name --empty
npx devextreme-cli@CLI_VERSION new vue-app app-name --empty
```

`--empty` skips sample content, but layout and theme infrastructure can remain. For a minimal page, prefer a framework scaffold and the explicit installation below. Check the selected CLI's engines and project support. Its bundled dependency defaults need not be the latest DevExtreme release. For a requested older release, use explicit installation unless the CLI's version-selection path is verified.

React supports Vite/Next.js; Vue's add command expects `src/main.js`, while its new-app path generates JavaScript and does not forward `empty`. For Vue TypeScript, use the explicit route below unless the published CLI has corrected those limitations. The documented Vue `--version` flag refers to Vue, not DevExtreme. There is no jQuery app/add command in the inspected dispatcher.

Sources: [CLI guide](https://js.devexpress.com/Angular/Documentation/Guide/Common/DevExtreme_CLI/), [dispatcher](https://github.com/DevExpress/devextreme-cli/blob/master/packages/devextreme-cli/src/application.js), [React implementation](https://github.com/DevExpress/devextreme-cli/blob/master/packages/devextreme-cli/src/applications/application.react.js), [Vue implementation](https://github.com/DevExpress/devextreme-cli/blob/master/packages/devextreme-cli/src/applications/application.vue.js), [bundled versions](https://github.com/DevExpress/devextreme-cli/blob/master/packages/devextreme-cli/src/utility/latest-versions.js). Verify the selected published CLI rather than assuming it matches `master`.

## React

For a new app with no tooling preference, use Vite's React TypeScript template:

```text
npm create vite@SCAFFOLD_VERSION app-name -- --template react-ts
cd app-name
npm install --save-exact devextreme@RESOLVED_VERSION devextreme-react@RESOLVED_VERSION
```

Minimal application component:

```tsx
import 'devextreme/dist/css/dx.fluent.blue.light.css';
import { useCallback, useState } from 'react';
import Button from 'devextreme-react/button';

export default function App() {
    const [clicked, setClicked] = useState(false);
    const onClick = useCallback(() => setClicked(true), []);
    return <Button text={clicked ? 'Clicked' : 'Ready'} onClick={onClick} />;
}
```

In a fresh Vite scaffold, delete `src/App.css` and the starter's assets (such as `src/assets/react.svg`). Remove the `index.css` import from `src/main.tsx` and delete the file, or trim it to the rules the app needs.

Preserve Next.js or other selected frameworks. For SSR, follow the release's client-boundary and global-CSS guidance. Run the project's existing checks.

Source: [React installation](https://js.devexpress.com/React/Documentation/Guide/React_Components/Add_DevExtreme_to_a_React_Application/).

## Angular

For a new app, choose an Angular CLI release supported by DevExtreme and Node:

```text
npx --package=@angular/cli@SCAFFOLD_VERSION ng new app-name --standalone --style=css
cd app-name
npm install --save-exact devextreme@RESOLVED_VERSION devextreme-angular@RESOLVED_VERSION
```

Import the theme in global `styles.css`:

```css
@import 'devextreme/dist/css/dx.fluent.blue.light.css';
```

For the 26.2 standalone exports, the application component can be:

```ts
import { Component, signal } from '@angular/core';
import { DxButtonComponent } from 'devextreme-angular/ui/button';

@Component({
    selector: 'app-root',
    standalone: true,
    imports: [DxButtonComponent],
    template: '<dx-button [text]="clicked() ? \'Clicked\' : \'Ready\'" (onClick)="onClick()"></dx-button>'
})
export class AppComponent {
    clicked = signal(false);

    onClick() {
        this.clicked.set(true);
    }
}
```

With an inline `template`, delete the generated component template (`app.html` or `app.component.html`) and remove `templateUrl`. Delete the component stylesheet too and remove `styleUrl`/`styleUrls`, or empty the stylesheet if you want to keep it. Keep the theme import in `styles.css`. Keep the scaffold's bootstrap import consistent with the exported class. Preserve an existing NgModule app; older wrappers may require `DxButtonModule`. Use `ng build` to check templates.

A DevExtreme theme exceeds Angular's default `initial` budget (error at 1 MB), so `ng build` fails on size. Raise the `initial` entry under `budgets` in `angular.json`, for example `maximumWarning` `2MB` and `maximumError` `4MB`.

Do not use `ng test` to decide whether setup worked. The generated spec still expects the starter `<h1>`, which the replacement component removes. Under the Vitest builder, the test run also can't resolve the `devextreme/ui/button` directory import inside `devextreme-angular`, even though `ng build` resolves it. Neither failure means setup is broken. Rely on `ng build` and the visual check, and report that `ng test` was not used and why.

Sources: [Angular installation](https://js.devexpress.com/Angular/Documentation/Guide/Angular_Components/Getting_Started/Add_DevExtreme_to_an_Angular_CLI_Application/), [Angular compatibility](https://angular.dev/reference/versions).

## Vue

Choose `SCAFFOLD_VERSION` before scaffolding. Read the latest `create-vue` with `npm view create-vue version`, then compare `npm view create-vue@SCAFFOLD_VERSION engines` with `node -v`. If the local Node doesn't satisfy it, pick the newest release whose `engines` it does satisfy instead of upgrading Node unasked. Pin that exact version rather than `@latest`, so the command and the result can be reproduced.

Create a Vue 3 TypeScript app non-interactively:

```text
npm create vue@SCAFFOLD_VERSION app-name -- --ts
cd app-name
npm install --save-exact devextreme@RESOLVED_VERSION devextreme-vue@RESOLVED_VERSION
```

`create-vue` prompts unless you pass at least one feature flag and a valid package-name directory. Without a terminal, the prompt gets no answer and nothing is created. The `--` passes the flags through `npm create`. Add other feature flags (`--router`, `--pinia`, `--vitest`, `--eslint`) only when requested. Add `--bare` to skip the example code when `npx create-vue@SCAFFOLD_VERSION --help` lists it; the cleanup below then isn't needed. Check that `src/main.ts` exists before continuing.

Minimal `App.vue`:

```vue
<script setup lang="ts">
import 'devextreme/dist/css/dx.fluent.blue.light.css';
import { ref } from 'vue';
import DxButton from 'devextreme-vue/button';

const clicked = ref(false);
</script>

<template>
    <DxButton :text="clicked ? 'Clicked' : 'Ready'" @click="clicked = true" />
</template>
```

In a fresh `create-vue` scaffold without `--bare`, delete the starter components that nothing imports any more (`HelloWorld.vue`, `TheWelcome.vue`, `WelcomeItem.vue`, `components/icons/`) and `src/assets/logo.svg`. Remove the `./assets/main.css` import from `src/main.ts` and delete `main.css` and `base.css`, or trim them to the rules the app needs. If you selected the router, update or remove the starter views as well.

Use the existing Vue typecheck/build scripts. Plain `tsc` does not check Vue templates. Preserve Nuxt/SSR and follow the release's client integration guidance.

Source: [Vue installation](https://js.devexpress.com/Vue/Documentation/Guide/Vue_Components/Add_DevExtreme_to_a_Vue_Application/).

## jQuery

For a new script-bundle project, initialize npm in its own directory:

```text
npm init -y
npm install --save-exact devextreme-dist@RESOLVED_VERSION jquery@JQUERY_VERSION
```

Create `index.html` in that directory and serve it over HTTP:

```html
<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <title>DevExtreme starter</title>
    <link rel="stylesheet" href="node_modules/devextreme-dist/css/dx.fluent.blue.light.css">
    <script src="node_modules/jquery/dist/jquery.min.js"></script>
    <script src="node_modules/devextreme-dist/js/dx.all.js"></script>
</head>
<body class="dx-viewport">
    <div id="ready-button"></div>
    <script>
        $(function() {
            $('#ready-button').dxButton({
                text: 'Ready',
                onClick(e) {
                    e.component.option('text', 'Clicked');
                }
            });
        });
    </script>
</body>
</html>
```

Verify the installed files; `devextreme-dist` has no extra `/dist/` path segment. Preserve relative CSS font/icon paths when copying assets. Preserve an existing module-based `devextreme` setup; do not also load `dx.all.js`.

### CDN, no npm

Resolve the version over HTTP. Do not use the `latest` tag, which can point to a beta. Read the dist-tags and take the highest `NN.N-stable` value, or pass that release line to jsDelivr, which returns its latest stable patch in a `version` field:

```text
curl -s https://registry.npmjs.org/-/package/devextreme-dist/dist-tags
curl -s "https://data.jsdelivr.com/v1/packages/npm/devextreme-dist/resolved?specifier=26.1"
```

For another release line, change the specifier (for example `specifier=25.2`). Resolve jQuery the same way with `jquery` in place of `devextreme-dist`. Use the exact version in every URL; never use `latest` or a bare release line in a page:

```html
<link rel="stylesheet" href="https://cdn3.devexpress.com/jslib/RESOLVED_VERSION/css/dx.fluent.blue.light.css">
<script src="https://code.jquery.com/jquery-JQUERY_VERSION.min.js"></script>
<script src="https://cdn3.devexpress.com/jslib/RESOLVED_VERSION/js/dx.all.js"></script>
```

The DevExpress CDN layout matches `devextreme-dist` (`css/`, `js/`), so fonts and icons resolve relative to the theme file. If the DevExpress CDN isn't reachable, use `https://cdn.jsdelivr.net/npm/devextreme-dist@RESOLVED_VERSION/` with the same paths. Before reporting setup as done, check that each URL returns HTTP 200 (`curl -sI URL`).

Sources: [Distribution channels](https://js.devexpress.com/jQuery/Documentation/Guide/Common/Distribution_Channels/), [jQuery installation](https://js.devexpress.com/jQuery/Documentation/Guide/jQuery_Components/Add_DevExtreme_to_a_jQuery_Application/).

## ASP.NET Core Controls

Follow [aspnet-core-setup.md](aspnet-core-setup.md): NuGet version choice, client assets from `devextreme-dist`, layout script order, Razor imports, license behavior, and a render check. After that integration, a Razor view can contain:

```cshtml
@(Html.DevExtreme().Button()
    .ID("readyButton")
    .Text("Ready")
    .OnClick("function(e) { e.component.option('text', 'Clicked'); }")
)
```

Run `dotnet build` and any existing client build, then check the rendered view. Report an inaccessible package source directly.

Source: [ASP.NET Core setup](https://docs.devexpress.com/AspNetCore/401027/devextreme-based-controls/get-started/configure-a-non-visual-studio-project).
