# Licensing

**When you need to:** Explain or resolve the orange "For evaluation purposes only. Redistribution prohibited…" banner (and the matching console warning) that DevExtreme shows when no valid license key is registered.

## Overview

DevExtreme is commercial software with a 30-day evaluation. On first component creation it checks for a license key. Without a valid one, it shows the on-screen banner and a console warning. The banner means the license check failed; the code is not at fault.

Tell the developer to register a license. Do not hide the banner with CSS, patch the library, or otherwise bypass the check, and do not invent or embed a key. If the developer has no license, point them to the [purchase page](https://js.devexpress.com/Buy/) or let them continue the trial.

After the trial expires without a key, the documented behavior is warning messages in the browser console at runtime. The components do not stop working.

## Register a key

1. Get the key from the [DevExpress Download Manager](https://www.devexpress.com/ClientCenter/DownloadManager/) and register it on the machine, following [Set up your DevExpress license key](https://docs.devexpress.com/GeneralInformation/405494/trial-register/set-up-your-dev-express-license-key).
2. Generate a DevExtreme runtime key file with `devextreme-license`. The command depends on how DevExtreme is loaded.
3. Load the key before the first DevExtreme component is created.
4. Reload and confirm that the banner and console warning are gone.

Use the Licensing guide for the selected framework and release. The docs also describe setting the key in global config (`DevExpress.config({ licenseKey: '…' })`); confirm the exact form for the selected release before using it.

ASP.NET Core Controls read the machine-level license file instead; see the License section of [aspnet-core-setup.md](aspnet-core-setup.md).

## If the banner persists with a valid license

- Confirm the key was generated for the same DevExtreme version line as the installed package.
- Confirm the license script is actually loaded (Network tab, no 404) and runs before the first component is created.
- Check the console for the specific license message.

## Sources

- [License Key for DevExpress Products](https://docs.devexpress.com/GeneralInformation/405494/trial-register/set-up-your-dev-express-license-key)
- [Licensing FAQ](https://js.devexpress.com/Licensing/)
