# Security Setup — Code Snippets

## EF Core Integrated Mode (Blazor/Win)

```csharp
using DevExpress.Persistent.BaseImpl.EF;
using DevExpress.Persistent.BaseImpl.EF.PermissionPolicy;

builder.Security
    .UseIntegratedMode(options => {
        options.RoleType = typeof(PermissionPolicyRole);
        options.UserType = typeof(ApplicationUser);
        options.UserLoginInfoType = typeof(ApplicationUserLoginInfo); // EF Core only
    })
    .AddPasswordAuthentication(options => {
        options.IsSupportChangePassword = true;
    })
    .AddWindowsAuthentication(options => {
        options.CreateUserAutomatically();
    });
```

`AddWindowsAuthentication` is typically used in intranet/domain scenarios where users are already authenticated by Active Directory.

## XPO Integrated Mode (Win/Blazor)

```csharp
using DevExpress.Persistent.BaseImpl.PermissionPolicy;

builder.Security
    .UseIntegratedMode(options => {
        options.RoleType = typeof(PermissionPolicyRole);
        options.UserType = typeof(ApplicationUser);
        // No UserLoginInfoType in the XPO integrated setup path
    })
    .AddPasswordAuthentication(options => {
        options.IsSupportChangePassword = true;
    });
```

## OAuth2 / Microsoft Entra ID in Blazor

External providers need both ASP.NET Core authentication handlers and an XAF authentication provider that maps the external identity to an XAF user. Follow the XAF article step by step instead of writing this wiring from memory: `devexpress_docs_get_content(url="https://docs.devexpress.com/content/eXpressAppFramework/402197/data-security-and-safety/security-system/authentication/oauth-and-custom-authentication/active-directory-and-oauth2-authentication-providers-in-blazor-applications?md=true")`.

- `ApplicationUserLoginInfo` must be registered in the EF Core `DbContext` to store external logins.
- `ClientId` and `ClientSecret` are read from configuration sections such as `Authentication:Google` or `Authentication:AzureAd`. Store the values with Secret Manager (`dotnet user-secrets set "Authentication:Google:ClientSecret" "<value>"`, entered by the developer) in development and with environment variables or a secret vault in production. Do not write them into `appsettings*.json` or code, and do not invent placeholder values.

## Required EF Core DbContext Entities

```csharp
public class MyDbContext : DbContext {
    public DbSet<ApplicationUser> Users { get; set; }
    public DbSet<ApplicationUserLoginInfo> UserLoginInfos { get; set; }
    public DbSet<PermissionPolicyRole> Roles { get; set; }
    public DbSet<ModelDifference> ModelDifferences { get; set; }
    public DbSet<ModelDifferenceAspect> ModelDifferenceAspects { get; set; }
    // ... your business entities
}
```
