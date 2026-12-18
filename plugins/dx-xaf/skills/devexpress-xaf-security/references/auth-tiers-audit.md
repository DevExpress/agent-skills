# Authentication Providers, Security Tiers & Audit Trail — Code Snippets

## Windows Authentication

```csharp
// Startup.cs
builder.Security
    .UseIntegratedMode(options => { /* ... */ })
    .AddWindowsAuthentication(options => {
        options.CreateUserAutomatically((objectSpace, user) => {
            var defaultRole = objectSpace.FirstOrDefault<PermissionPolicyRole>(
                r => r.Name == "Default");
            ((ApplicationUser)user).Roles.Add(defaultRole);
        });
    });
```

## OAuth2 / Microsoft Entra ID

See "OAuth2 / Microsoft Entra ID in Blazor" in [security-setup.md](security-setup.md): follow the XAF article for the provider wiring, and keep `ClientSecret` in Secret Manager, environment variables, or a vault — never in code or committed configuration.

## Security Tiers

| Tier | Description | When to Use |
|------|-------------|-------------|
| **Integrated** | Security runs in the same process as the app and is enforced at the data access layer | Default for trusted deployments and server-side Blazor |
| **Middle Tier** | Security runs on a separate server; client communicates via service API and does not access DB directly | Distributed clients and sensitive data scenarios |
| **UI Level** | Client-side UI visibility only | UX convenience only; not a security boundary |

Integrated Mode is configured with `builder.Security.UseIntegratedMode(...)`. Middle Tier clients use `builder.Security.UseMiddleTierMode(...)` and set `BaseAddress` to the Middle Tier server URL; read that URL from configuration rather than hardcoding it.

Use Middle Tier when the client executable is distributed and direct database access must be blocked.

UI Level configuration can hide actions or fields but does not protect data from direct database/API access.

## Audit Trail (EF Core and XPO)

```csharp
// EF Core
builder.Modules.AddAuditTrailEFCore();

// XPO
builder.Modules.AddAuditTrailXpo();
```

### Tracked Changes

| Change Type | Description |
|-------------|-------------|
| `ObjectCreated` | Object created |
| `InitialValueAssigned` | Initial value set before first save |
| `ObjectChanged` | Property value changed |
| `ObjectDeleted` | Object deleted |
| `AddedToCollection` | Object added to collection |
| `RemovedFromCollection` | Object removed from collection |

Audit data is stored in the application database and can include authentication-related events depending on configuration.
