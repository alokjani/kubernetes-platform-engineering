# Multi-tenant SaaS on EKS

A self-contained reference implementation for running a multi-tenant SaaS platform on Amazon EKS.

## Scope

- KRO for composing platform resources into higher-level resource graphs.
- ACK for managing supported AWS services through Kubernetes APIs.
- Argo CD for GitOps-based deployment and continuous reconciliation.
- Tenant onboarding, isolation, application delivery and operational validation.

## Recipe structure

This example keeps all implementation material together:

- `architecture.md` — architecture, trust boundaries and resource ownership.
- `decisions/` — architecture decision records.
- `platform/` — KRO resource graphs, ACK resources and Argo CD configuration.
- `tenants/` — tenant definitions and tenant-specific configuration.
- `applications/` — sample SaaS application and deployment configuration.
- `observability/` — dashboards, alerts and telemetry configuration.
- `tests/` — deployment, isolation and failure validation.

## Status

Scaffold created. Implementation artifacts will be added as the recipe is developed.

## Design principle

Keep the complete recipe self-contained. Avoid dependencies on implementation files scattered across other examples or capability folders.
