# DevExpress Documentation MCP Server

`devexpress_docs_search` and `devexpress_docs_get_content` come from the public DevExpress Documentation
MCP server: name `dxdocs`, URL `https://api.devexpress.com/mcp/docs`, Streamable HTTP, no authentication.

## A server is already configured

If any connected server provides both tools, whatever its name, use it as configured. Do not register
`dxdocs` in addition. If several servers provide them, use one per question.

## No server provides the tools

1. Tell the developer the DevExpress Documentation MCP server is not connected, and in the same reply offer
   to register `dxdocs` (`https://api.devexpress.com/mcp/docs`), even when you answer from source.
2. Register it only after the developer agrees, and only if their configuration does not already contain
   that URL under any name: add an HTTP server named `dxdocs` with that URL to the MCP configuration of
   the AI tool you run in.
3. The server becomes available after the AI tool restarts.
