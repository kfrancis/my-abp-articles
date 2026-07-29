# ABP Migration Checklist

## Preflight

- [ ] Current ABP, .NET, EF Core, UI, and theme versions recorded
- [ ] Target version and official migration guides reviewed
- [ ] Previous issue log reviewed
- [ ] Custom ABP interfaces, base classes, and service replacements identified
- [ ] Working tree state understood
- [ ] Code recovery point created
- [ ] Database backup confirmed
- [ ] Rollback procedure documented

## Dependency Update

- [ ] ABP CLI or Studio tooling version recorded
- [ ] NuGet package changes reviewed
- [ ] Direct pins checked against new transitive lower bounds
- [ ] npm package changes reviewed
- [ ] Theme packages checked for independent versioning
- [ ] Lock files refreshed intentionally
- [ ] `global.json` and target frameworks aligned
- [ ] Container and CI SDK versions aligned

## Compilation and Schema

- [ ] Restore succeeds without missing-package or downgrade errors
- [ ] Full solution builds without errors
- [ ] New obsolete warnings reviewed
- [ ] Custom ABP extension points compile against current contracts
- [ ] Pending EF Core model changes checked explicitly
- [ ] Generated migration reviewed for data loss
- [ ] Database migration applied only after approval and backup confirmation

## Validation

- [ ] Unit tests pass
- [ ] Integration tests pass
- [ ] Test processes terminate normally
- [ ] Application starts and health checks pass
- [ ] Authentication and token flows pass
- [ ] Authorization and multi-tenancy pass
- [ ] Representative CRUD operations pass
- [ ] Localization and audit logging pass
- [ ] Cache and background processing pass
- [ ] Critical business integrations pass

## Completion

- [ ] Deployment-specific changes reviewed
- [ ] Unverified warnings documented
- [ ] Encountered-issues log updated
- [ ] Final diff reviewed for unrelated changes
- [ ] Rollback point retained until production validation completes
