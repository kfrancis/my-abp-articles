---
name: upgrade-abp-solution
description: Safely upgrade an ABP Framework solution across ABP, .NET, NuGet, npm, Entity Framework Core, and deployment dependencies. Use when upgrading ABP packages, moving between ABP or .NET versions, resolving upgrade-related breaking changes, generating upgrade migrations, validating an ABP upgrade, or documenting lessons from a completed upgrade.
---

# Upgrade an ABP Solution

Treat an upgrade as a controlled migration of the complete solution. Produce evidence for each gate: inventory, recovery, dependency alignment, compilation, schema safety, automated tests, and runtime behavior.

## Safety Rules

- Preserve unrelated user changes.
- Never apply a destructive database migration without explicit approval.
- Never flush a shared cache, truncate authentication tables, deploy, or change cloud resources without explicit approval.
- Require a database backup before applying schema changes.
- Stop when rollback is not credible or a generated migration presents unexplained data-loss risk.
- Report warnings as unverified conditions, not successes.

## Workflow

### 1. Inspect the Solution

1. Locate solution files, `global.json`, central package files, project files, `package.json` files, lock files, containers, and CI definitions.
2. Read [references/encountered-issues.md](references/encountered-issues.md) before editing.
3. Run:

   ```powershell
   .\scripts\Get-AbpInventory.ps1 -SolutionDir "<solution-root>"
   ```

4. Identify custom ABP extension points:
   - Implemented ABP interfaces
   - Subclassed ABP services and managers
   - Replaced application services
   - Custom `DbContext` contracts
   - Authentication and OpenIddict customization
   - Custom event buses, caches, and background workers
5. Record the current ABP, .NET SDK, target framework, EF Core, UI, and theme versions.

### 2. Research the Target

1. Confirm the exact target version from official ABP release notes.
2. Read every migration guide between the current and target versions.
3. Check the target .NET and EF Core requirements.
4. Compare known risks against [references/migration-checklist.md](references/migration-checklist.md).
5. Create a short upgrade plan with explicit validation gates.

### 3. Establish Recovery

1. Require a clean working tree unless the user explicitly accepts existing changes.
2. Run:

   ```powershell
   .\scripts\New-PreUpgradeSnapshot.ps1 -SolutionDir "<solution-root>"
   ```

3. Confirm that a database backup exists outside the script.
4. Record any external state that may need restoration, including cache key versions, identity data, and deployment configuration.

### 4. Update Dependencies

1. Close tools that may lock project files.
2. Prefer the supported ABP updater:

   ```powershell
   dotnet tool update -g Volo.Abp.Cli
   abp update --version <target-version>
   ```

3. Inspect every changed dependency file.
4. Verify npm packages, themes, lock files, direct NuGet pins, SDK versions, container images, and CI SDK configuration independently.
5. If the updater repeatedly fails for a confirmed environmental reason, use a controlled manual version bump. Change only known ABP-related dependencies and document the fallback.

### 5. Restore and Compile

Run restore and build separately:

```powershell
dotnet restore
dotnet build --no-restore
```

Classify failures before fixing them:

- **Restore:** missing package, invalid version, source failure, downgrade, or mixed dependency versions.
- **Compile:** new constructor dependency, interface member, override signature, namespace, `DbSet`, or infrastructure contract.

Resolve root causes. Do not suppress dependency downgrades or compiler errors merely to obtain a green build.

### 6. Review Database Changes

Check for model drift before creating a migration:

```powershell
dotnet ef migrations has-pending-model-changes `
    --project "<ef-project>" `
    --startup-project "<startup-project>"
```

If changes are pending, create a clearly named migration and review it for:

- Dropped tables, columns, or indexes
- Narrowed types or lengths
- Unexpected ABP system-table changes
- Provider-specific changes
- Conflicts with custom mappings

Remove an empty migration. Do not apply a migration until its effect is understood and the database backup is confirmed.

### 7. Validate

Run:

```powershell
.\scripts\Test-AbpUpgrade.ps1 -SolutionDir "<solution-root>" -Detailed
```

Then perform solution-specific smoke tests:

- Application startup and health checks
- Login, logout, two-factor authentication, and password reset
- Authorization and tenant switching
- Representative CRUD operations
- Localization and audit logging
- Distributed cache serialization
- Background workers and scheduled jobs
- Critical business and external integrations

Treat a hanging test runner as a failed or incomplete validation, even when compilation succeeds.

### 8. Capture New Knowledge

After the upgrade, append an entry to [references/encountered-issues.md](references/encountered-issues.md) containing:

- Source and target versions
- Duration
- Exact errors or symptoms
- Proven solutions and affected files
- Runtime behavior to retest
- Advice for the next upgrade

Keep reusable guidance in the checklist and upgrade-specific evidence in the issue log.
