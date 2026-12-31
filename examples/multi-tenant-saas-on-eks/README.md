# Multi-tenant SaaS on EKS

A reference recipe for a multi-tenant SaaS platform on Amazon EKS using KRO, ACK and Argo CD.

## What this demonstrates

- KRO exposes a platform-owned Tenant API and composes Kubernetes resources.
- ACK reconciles an AWS S3 bucket from a Kubernetes custom resource.
- Argo CD deploys platform, tenant and workload configuration from Git.
- Kubernetes namespaces, quotas and network policies provide baseline tenant controls.
- A sample HTTP application runs in a tenant namespace.

This is a learning/reference implementation, not a production SaaS control plane. Namespace isolation is not a strong security boundary for mutually untrusted tenants. Use separate clusters or accounts and/or sandboxed runtimes where your threat model requires stronger isolation.

## Layout

- platform/kro: Tenant ResourceGraphDefinition.
- gitops: Argo CD Applications for ordered deployment stages.
- tenants/acme/bootstrap: tenant declaration.
- tenants/acme/resources: ACK S3 Bucket and sample workload.
- scripts: local validation helper.

## Architecture references

### Tier-based tenant composition with KRO

![KRO tenant tier composition](docs/images/kro-tenant-tier-composition.webp)

### EKS managed capabilities and account boundaries

![EKS managed capabilities and account boundaries](docs/images/eks-managed-capabilities-accounts.webp)

## Prerequisites

- AWS account and EKS cluster.
- kubectl, AWS CLI and Argo CD CLI.
- Argo CD installed in the cluster.
- KRO installed or enabled as an EKS capability.
- ACK S3 controller installed or enabled, with an IAM role scoped to required S3 operations.
- Git repository reachable by Argo CD.

KRO uses kro.run/v1alpha1. ACK CRD schemas vary by controller/capability version. Validate the Bucket manifest against the CRD installed in your cluster before applying it.

## Deploy

The Argo CD Applications point to this repository's main branch. For a fork, update repoURL and targetRevision in the files under gitops.

1. Check required CRDs:

       kubectl get crd resourcegraphdefinitions.kro.run
       kubectl get crd buckets.s3.services.k8s.aws

2. Deploy the platform API:

       kubectl apply -f gitops/platform-application.yaml
       argocd app sync saas-platform
       kubectl wait --for=condition=Established crd/tenants.platform.example.com --timeout=120s

3. Create the tenant namespace and baseline controls:

       kubectl apply -f gitops/tenants-application.yaml
       argocd app sync saas-tenants
       kubectl wait --for=jsonpath='{.status.phase}'=Active namespace/tenant-acme --timeout=120s

4. Deploy tenant AWS resources and workload after the namespace exists:

       kubectl apply -f gitops/tenant-resources-application.yaml
       argocd app sync saas-tenant-resources

5. Inspect resources:

       kubectl get tenants -A
       kubectl get resourcequota -n tenant-acme
       kubectl get networkpolicy -n tenant-acme
       kubectl get buckets.s3.services.k8s.aws -n tenant-acme
       kubectl get deploy,svc -n tenant-acme

6. Access the sample app:

       kubectl -n tenant-acme port-forward svc/storefront 8080:80

Open http://localhost:8080.

## Tenant lifecycle

Edit tenants/acme/bootstrap/tenant.yaml to declare a tenant. KRO creates its namespace, quota and default-deny NetworkPolicy. The resources stage then applies the ACK bucket and sample workload.

Deletion is intentionally conservative. Review bucket contents, retention and recovery requirements before deleting an ACK Bucket. Prune is disabled on the Argo CD Applications to avoid accidental deletion of persistent resources. Define an explicit data lifecycle policy before enabling pruning.

## Security notes

- The NetworkPolicy is default-deny. Add explicit DNS, ingress, telemetry and dependency rules before deploying real workloads.
- NetworkPolicy enforcement depends on the cluster CNI.
- Apply least-privilege RBAC, Pod Security Admission, admission controls and image policies.
- Keep secrets out of Git. Integrate a secrets manager.
- Give ACK only the AWS permissions it needs. Do not use static AWS credentials.
- Define encryption, backup, restore and deletion policies for tenant data.
- Use separate clusters/accounts where tenant risk or compliance requires stronger isolation.

## Validate

Run bash scripts/validate.sh. It checks local tools, YAML syntax when yamllint is installed, cluster connectivity and required CRDs. It does not replace server-side validation against installed CRDs.

## Versioning

Pin Kubernetes/EKS, KRO, ACK and Argo CD versions in the environment. Confirm API compatibility before upgrades. See [architecture.md](architecture.md) and its official references.