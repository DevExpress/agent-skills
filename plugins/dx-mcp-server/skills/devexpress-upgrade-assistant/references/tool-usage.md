# DevExpress MCP Server — Tool Usage

A cheat sheet for the DevExpress MCP Server tools: names, parameters, and what each returns. Read it when you choose `platforms` for a breaking-change query, and whenever a call is rejected or returns nothing you expected.

## Check Tool Availability First 

Installing this skill as a full plugin registers the DevExpress MCP server automatically, but a skill copied in on its own may not have it connected, and the host may prefix tool names. Match on any tool whose name *contains* `devexpress_docs_search`, `devexpress_kb_search`, or `devexpress_breaking_changes_search` rather than on an exact string. If none is present, say so plainly and fall back to this skill's own content and the documentation links it carries in the [troubleshooting.md](troubleshooting.md). Do not answer as though you had verified something.

If only the `devexpress_docs_*` tools are present, the server is connected but this connection does not expose Support Center or breaking-change search: tell the user that the breaking-change assessment needs the advanced endpoint (`https://api.devexpress.com/mcp/advanced`, from v26.2, signed in with a DevExpress account that has an active license to a qualifying DevExpress subscription with active access to DevExpress Support Services; see https://www.devexpress.com/mcp-server/), and point them to the Version History page (https://supportcenter.devexpress.com/versionhistory) meanwhile. SKILL.md step 1 runs this check before any edit.

## Tools Overview

| Tool | Use it to | Returns |
|---|---|---|
| `devexpress_docs_search(technologies, question)` | Find documentation topics | Titles, snippets, valid `url` fields |
| `devexpress_docs_get_content(url)` | Read one topic in full | Complete article markdown |
| `devexpress_kb_search(platforms, question)` | Search the Support Center: Q&A tickets, bug reports, KB articles, suggestions | Rows with `type`, `products`, snippet, `kb_url` |
| `devexpress_examples_search(platforms, question)` | Find a DevExpress code example: a complete project in its own GitHub repository | Rows with title, `products`, excerpt, `github_url`, `kb_url` |
| `devexpress_kb_get_content(kb_url)` | Read one Support Center entry or code example in full | Full text, `type`, `builds` |
| `devexpress_breaking_changes_search(platforms, products, from_version, to_version, question, page)` | List breaking changes between two versions, both inclusive | Compact scored rows + `total_count`, `page`, `total_pages` |

Search gives breadth, fetch gives depth. Snippets orient you; they are not an answer. Fetch the entry before you rely on its content.

## Parameter Vocabularies

The tools take **two different vocabularies, and they are not interchangeable.** Each parameter validates against a fixed list, so a value borrowed from the other tool fails before the query ever runs.

- `devexpress_docs_search` takes **`technologies`**: `XtraReports`, `eXpressAppFramework`, `OfficeFileAPI`, `WindowsForms`, `WPF`, `Blazor`, `AspNetCore`, `Angular`, `React`, `Vue`, `jQuery`, `GeneralInformation`, and the rest of that set. Single tokens, no spaces.
- `devexpress_kb_search` and `devexpress_breaking_changes_search` take Support Center **`platforms`** (`"WinForms"`, `"WPF"`, `"ASP.NET Core"`, `"Blazor"`, etc.). Spaced and platform-qualified.
- Only `devexpress_breaking_changes_search` also takes Support Center **`products`** (`"Reporting for ASP.NET Core"`, `"Reporting for Blazor"`, `"XtraGrid Suite"`, `"Dashboard for JavaScript"`, etc.). `devexpress_kb_search` has no `products` parameter and silently ignores one; check the `products` field of its rows instead.

`XtraReports` is a `technologies` value. The `platforms` equivalent is `Reporting`. Passing several platforms broadens a search deliberately; passing the wrong vocabulary just fails.

Some products sit under an umbrella platform rather than the UI platform they target. Pass the umbrella platform alongside the UI one:

- Dashboard under `Business Intelligence`
- XAF under `App Frameworks (UI, API, ORM)`
- Reports under `Reporting`.
- Office & PDF File API under `Office & PDF File API for .NET` **and** under `WinForms` / `WPF` (see the table below).

## Platforms to Query

A query only returns entries tagged with the platforms you pass. Entries may be tagged with a *different* platform than the UI the app uses, so querying only the app's own platform may silently miss them. 

Valid `platforms` values are a fixed list (the tool prints it when you pass an invalid one): `Blazor`, `ASP.NET Core`, `ASP.NET MVC`, `ASP.NET Web Forms`, `Angular`, `React`, `Vue`, `HTML JS`, `WinForms`, `WPF`, `Reporting`, `Business Intelligence`, `App Frameworks (UI, API, ORM)`, `Office & PDF File API for .NET`, `General`, `.NET/JS Installation & Tools`, and others. 

| The app uses | Query these `platforms`, one query per area |
|---|---|
| Plain JavaScript or jQuery DevExtreme (CDN, npm, libman) | `HTML JS` (there is no `jQuery` platform) |
| DevExtreme inside ASP.NET Core or ASP.NET MVC (the `Html.DevExtreme()` helpers, Razor views with client scripts) | The server platform **and** `HTML JS`: Scheduler, DataGrid, Form, theme and default-value changes are filed only under `Angular`/`React`/`Vue`/`HTML JS` |
| Angular, React or Vue DevExtreme | That platform **and** `HTML JS` |
| Office & PDF File API (Word, Spreadsheet, PDF, document protection, encryption, zip) | `Office & PDF File API for .NET` **and** `WinForms` **and** `WPF` |
| Reports or a Report Viewer | `Reporting` **and** the UI platform  |
| Dashboard | `Business Intelligence` **and** the UI platform |
| XAF | `App Frameworks (UI, API, ORM)` **and** `WinForms` / `Blazor` / `ASP.NET Web Forms` for the UI in use |
| Any platform, restore fails with NU1605 on a non-DevExpress package | Search the package name under `General`, `WinForms` and `WPF`, and raise the package to the version DevExpress needs |

Run the same area queries for every platform in the row. It costs a few calls and is the difference between a complete and an incomplete assessment.

**The `question` parameter of every search tool is semantic.** Phrase it as a short descriptive sentence fragment naming a component, an area, or an error — not a lone keyword. Semantic search is recall-limited by construction: no single query returns everything, so run one query per area you actually care about rather than one broad query. Useful shapes: `"grid column filtering and sorting"`, `"editor mask input behavior"`, `"skin and appearance rendering"`, `"report designer custom report storage behavior"`.

## Documentation tools

```
devexpress_docs_search(technologies=["WindowsForms"], question="grid column filtering and sorting")
devexpress_docs_get_content(url="<url-from-search>")
```

Pass several technologies when a question spans products — a reporting question inside a Blazor app is `["XtraReports", "Blazor"]`, not one or the other. Only ever fetch a URL that a search returned or that [troubleshooting.md](troubleshooting.md) lists; never construct a documentation URL yourself.

## Knowledge base tools

```
devexpress_kb_search(platforms=["WinForms"], question="grid column layout not restored after upgrade")
devexpress_kb_get_content(kb_url="<kb_url-from-search>")
```

**Entity types.** Both `devexpress_kb_search` rows and `devexpress_kb_get_content` responses carry `type`: `Question`, `Bug Report`, `Example`, `KB Article`, `Suggestion`. A fetched breaking change carries `Breaking Change`. Read it before you trust a result.

- `Suggestion` means the feature may be planned and not implemented — do not assume the API exists.
- `Bug Report` may still be open, may already be fixed in one of the builds it names, or may carry a workaround.
- `Example` is a curated GitHub example repository, mirrored as a README that carries the source of the files it lists. Find them with `devexpress_examples_search`.
- `devexpress_kb_search` does not return breaking changes. Find them with the `devexpress_breaking_changes_search` tool and fetch them with `devexpress_kb_get_content`.

Search rows also carry `products` — the applicability check, because one query for a control often matches entries for the same control on other platforms. An empty `products` means the entry applies to every component of the platforms in its full text (`platforms`): check it against all of the project's code on those platforms. Full texts carry `builds`, a list of the product versions the entry covers, oldest first; when the project targets a specific version, check that list before copying anything. An empty `builds` means fall back to the entry's own text for version compatibility.

**Passing a URL.** `devexpress_kb_get_content` takes `kb_url`, not `url`. Normally you pass back the exact `kb_url` a `devexpress_kb_search`, `devexpress_examples_search` or `devexpress_breaking_changes_search` row returned. The exceptions are a ticket ID the user supplies (for example `T1091679`) and one a compiler or exception message links: in a `go.devexpress.com/<Product>_BC<number>` link, replace `BC` with `T` (`BC1018632` → `T1018632`). Substitute the ID into `https://supportcenter.devexpress.com/ticket/details/<ID>` and fetch it directly. Make sure not to invent IDs, or assemble a URL from a title, a guess, or memory.

## GitHub Code Examples tool

Find DevExpress-maintained code examples with `devexpress_examples_search`, for example to see how a replacement API is used. For an `Example`, `devexpress_kb_get_content` returns the README mirrored from GitHub, containing source of the files it lists under the "Files to Review", so you can review the code from the response. Alternatively, fetch required files through your `web_fetch`/`fetch` tools, a GitHub MCP server, or the `gh` CLI.

**Example repository branches.** DevExpress-Examples repositories have no `main` or `master`. A branch named `24.2.1+` covers 24.2.1 and every version after it, so read the code from the highest version-shaped branch at or below the project's version — a repository with `23.2.3+`, `24.2.1+`, and `26.1.2+` serves a 25.1 project from `24.2.1+`. Ignore branches that are not version-shaped, such as `copilot/...`. The mirrored README describes one branch only; for any other version, go to the matching branch on GitHub.

## Breaking changes tool

```json
devexpress_breaking_changes_search({
  "platforms": ["ASP.NET Core", "Blazor"],
  "products": ["Reporting for ASP.NET Core", "Reporting for Blazor"],
  "from_version": "25.1",
  "to_version": "26.2",
  "question": "report designer custom report storage behavior",
  "page": 1
})
```

Both versions are inclusive and need a minor (`25.1`, not `25`). A version without a patch means its latest patch, so `"to_version": "26.2"` covers every 26.2.x build; pass exact builds (`"24.1.6"` to `"24.1.8"`) when the project pins one, because a patch release can carry a breaking change, a security-related fix for example. Keep a range to at most six major versions and split a wider upgrade into separate calls.

The response is a **compact list**, never full texts, plus `total_count`, the current `page`, and `total_pages`. Each row looks like this:

```json
{
  "title": "DXAIChat.SendMessage method is now obsolete",
  "kb_url": "https://supportcenter.devexpress.com/ticket/details/T1328418",
  "products": ["AI Integration for WPF"],
  "versions": ["25.2.3"],
  "score": 0.83
}
```

- `versions` lists the builds inside the requested range that carry the change, oldest first. A backported change lists several; use them to place each change in the version that introduced it.
- `score` is semantic relevance, and rows come sorted by it. A low score does not make a row irrelevant: read every page (SKILL.md step 4). Flat scores on the first page mean the question is too broad; narrow it.
- More pages exist while `page` is less than `total_pages`.
- Row titles state what changed. Decide which rows to fetch with `devexpress_kb_get_content(kb_url)` by the rules in SKILL.md step 4: a row whose title names no API (e.g., "Deprecated API members have been removed") is fetched unless it lists products and none of them is in the app.
