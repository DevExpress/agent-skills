# AI Agent Skills for the DevExpress MCP Server

This plugin contains AI agent skills that drive the [DevExpress MCP Server](https://docs.devexpress.com/GeneralInformation/405551) — the retrieval layer that gives coding assistants access to official DevExpress documentation, the public Support Center knowledge base, and structured breaking-change data.

The skills exist to remove one failure mode: an agent answering DevExpress questions, or generating DevExpress code, from training data. DevExpress ships two major releases per year, so APIs, defaults, package names, and licensing rules move faster than any model's memory. The skills make the agent retrieve instead of recall.

---

## Install

In GitHub Copilot CLI and Claude Code:

```bash
/plugin marketplace add DevExpress/agent-skills
/plugin install dx-mcp-server@DevExpress-agent-skills
```

In Codex CLI:

```bash
codex plugin marketplace add DevExpress/agent-skills
codex plugin add dx-mcp-server@DevExpress-agent-skills
```

---

## Prerequisites

- The DevExpress MCP Server registered with your agent — see the [setup guide](https://docs.devexpress.com/GeneralInformation/405551). Installing this plugin registers both endpoints automatically:
  - `dxdocs` (`https://api.devexpress.com/mcp/docs`), the Documentation Endpoint: searches online documentation. No sign-in. Available to all software developers, including those using a trial version, a free offer, or a paid DevExpress license (active or expired).
  - `dxadvanced` (`https://api.devexpress.com/mcp/advanced`), the Advanced Endpoint, available from v26.2: searches public DevExpress Support resources: support tickets, knowledge base articles, code examples, and breaking changes. When your AI tool first connects, it opens a browser window with a DevExpress login form. Your AI tool must support MCP authorization (OAuth). See [Advanced Endpoint Sign In](https://docs.devexpress.com/GeneralInformation/405551#advanced-endpoint-sign-in).

  Without `dxadvanced`, the upgrade assistant can still fix build errors, but it cannot review breaking and silent behavior changes. It says so before it edits anything.
- An active license to a qualifying [DevExpress subscription](https://www.devexpress.com/buy/winforms-wpf-blazor-asp-net-maui/) with active access to DevExpress Support Services. `dxadvanced` requires it. Licenses obtained through a free DevExpress offer do not include access to DevExpress Support Services. If your AI tool does not list the `dxadvanced` tools after you sign in, your DevExpress account has no active subscription that includes these tools. See [DevExpress MCP Server](https://www.devexpress.com/mcp-server/).

Each skill declares the exact MCP tools it needs in its `compatibility:` frontmatter, and tells the agent what to do when those tools are not connected — rather than answering from memory as if it had checked.

---

## Included AI Agent Skills

| Skill | Capabilities | Docs |
|---|---|---|
| [devexpress-upgrade-assistant](skills/devexpress-upgrade-assistant/) | Runs a DevExpress or DevExtreme version upgrade — inventory, clarify, convert, bump, find breaking changes, fix, verify, report — with a build after every step. Asks before it edits, runs the Project Converter where it applies, starts each app before and after the upgrade (web apps in a browser, with your consent), leaves the changes uncommitted, and saves a report that lists the silent behavior changes for you to confirm. | [Upgrade Guide](https://docs.devexpress.com/GeneralInformation/2221) <br> [AI Skills: Upgrade Assistant](https://docs.devexpress.com/GeneralInformation/405961/help-resources/devexpress-ai-skills#upgrade-assistant) |

---

## Skill Folder Content

Each skill is self-contained:

```
devexpress-<name>/
├── SKILL.md      -- YAML frontmatter (activators, required MCP tools), workflow, and tool-routing tables
└── references/   -- loaded on demand; devexpress-upgrade-assistant keeps the MCP tool contract in tool-usage.md
```

---

## Privacy

The MCP endpoints are operated by DevExpress. See the [DevExpress Privacy Policy](https://www.devexpress.com/aboutus/privacy-policy.xml).

---

For agent-specific and IDE-specific setup instructions, see the [repository README](../../README.md).
