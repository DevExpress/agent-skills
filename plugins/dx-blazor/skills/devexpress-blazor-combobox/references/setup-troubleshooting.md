# Setup & Hosting Troubleshooting

When you need to: diagnose a build, runtime or hosting failure that is not specific to `DxComboBox` behavior.

| Symptom | Likely Cause | Fix |
|---|---|---|
| `"Unhandled exception on the current circuit"` with no detail | `CircuitOptions.DetailedErrors` not set | Add `builder.Services.Configure<CircuitOptions>(o => o.DetailedErrors = true);` in `Program.cs` (development only) |
| `dx-blazor.js` not found (404) behind a reverse proxy | Reverse proxy strips the app base path | Add `app.UsePathBase("/subpath")` before `app.MapBlazorHub()`, or set `<base href="/subpath/" />` in `App.razor` |
| Static assets return 404 (`dx-blazor.css`, `dx-blazor.js`) | `UseStaticWebAssets()` not called | Add `builder.WebHost.UseStaticWebAssets();` in `Program.cs` before `builder.Build()` |
| `"Could not find 'X' in 'window.DxBlazor'"` JavaScript error | Stale browser-cached JS from an older DevExpress version | Hard-refresh the browser (Ctrl+Shift+R), clear site data, or verify all DevExpress NuGet packages are the same version |
| `"Cannot pass the parameter 'X' to component 'Y' with rendermode"` | Non-serializable parameter passed across a render mode boundary | Move the component to a child `.razor` file with its own `@rendermode` directive; pass only serializable parameters |
