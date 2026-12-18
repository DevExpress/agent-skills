# Predefined Users, Roles & Permissions — Code Snippets

In `Updater.cs` (`ModuleUpdater.UpdateDatabaseAfterUpdateSchema`):

## Administrative Role and User

The administrative role and the development-only `Admin` user are shown in SKILL.md ("Creating Predefined Users, Roles & Permissions"). Use `FirstOrDefault` (or `FindObject`) guards for both users and roles because the updater runs on every startup. Do not put password literals in seed code; seed empty-password demo users only inside `#if !RELEASE`.

## Non-Administrative Role with Permissions

```csharp
private PermissionPolicyRole CreateDefaultRole() {
    var defaultRole = ObjectSpace.FirstOrDefault<PermissionPolicyRole>(
        r => r.Name == "Default");
    if (defaultRole == null) {
        defaultRole = ObjectSpace.CreateObject<PermissionPolicyRole>();
        defaultRole.Name = "Default";

        // Secure baseline: deny until granted
        defaultRole.PermissionPolicy = SecurityPermissionPolicy.DenyAllByDefault;

        // Type permissions
        defaultRole.AddTypePermission<Contact>(
            SecurityOperations.ReadOnlyAccess, SecurityPermissionState.Allow);

        // Explicit deny example
        defaultRole.AddTypePermission<Contact>(
            SecurityOperations.Delete, SecurityPermissionState.Deny);

        // Object permission (lambda)
        defaultRole.AddObjectPermissionFromLambda<ApplicationUser>(
            SecurityOperations.Read,
            u => u.ID == (Guid)CurrentUserIdOperator.CurrentUserId(),
            SecurityPermissionState.Allow);

        // Object permission (criteria string)
        defaultRole.AddObjectPermission<ApplicationUser>(
            SecurityOperations.Read,
            "[ID] = CurrentUserId()",
            SecurityPermissionState.Allow);

        // Member permission (semicolon-delimited member names)
        defaultRole.AddMemberPermission<ApplicationUser>(
            SecurityOperations.ReadWriteAccess,
            "ChangePasswordOnFirstLogon",
            null,
            SecurityPermissionState.Allow);

        // Member permission lambda variant
        defaultRole.AddMemberPermissionFromLambda<ApplicationUser>(
            SecurityOperations.Read,
            nameof(ApplicationUser.UserName),
            u => u.UserName != null,
            SecurityPermissionState.Allow);

        // Navigation permission
        defaultRole.AddNavigationPermission(
            @"Application/NavigationItems/Items/Default/Items/MyDetails",
            SecurityPermissionState.Allow);

        ObjectSpace.CommitChanges();
    }
    return defaultRole;
}
```
