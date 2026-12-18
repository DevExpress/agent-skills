# Runtime checks for web apps

These instructions are applicable for ASP.NET Core, MVC and Web Forms, Blazor, DevExtreme (Angular, React, Vue, jQuery) and web Reporting or Dashboard apps. 
A green build and HTTP 200 responses do not confirm that a page works.

## Browser

Use a browser automation tool you already have (a browser MCP server, Playwright). When none is connected, install Playwright only if the user agreed in the step 1 question round: put `playwright-core` in your scratchpad, outside the project, and launch a browser that is already installed (`channel: 'msedge'` or `channel: 'chrome'`). Download a browser (`npx playwright install chromium`) only when none is installed and the user explicitly agreed to the download in the step 1 question round. Without that yes, use the HTTP checks below. Use a fresh browser profile, so cached scripts and theme files from the old version do not hide a change.

Without a browser, run the HTTP checks below, write "not checked in a browser" for each app, and list the interactions from check 3 for the developer to try. Do not say that such an app works.

## Checks

Run them on the step 1 baseline and again after step 5, for every app:

1. Every page and every `<link>` and `<script>` URL in the layout or host page returns 200. Removed CSS and renamed theme files show up only as 404s.
2. Open the main page and read the browser console. Every error and every DevExtreme warning (`W0001` deprecated option, `W3001` generic configuration component, and others) is a finding.
3. Exercise the one interaction the app exists for: open the edit form, send a chat message, drag a node, open a drill-down, export a file.
4. For a component that keeps state (state storing, column widths, sorting, filters, selection): change one thing, reload the page and confirm it is restored.
5. For each applicable breaking change that alters appearance or behavior, and each hit on DevExtreme internals that [devextreme.md](devextreme.md) leaves for step 6 (code that depends on component markup), open the page that uses the component and do what the change touches.

A failure the baseline already had is pre-existing; report it as such. A failure the baseline did not have belongs to the upgrade, even when the build is green.
