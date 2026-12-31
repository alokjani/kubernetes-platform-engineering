# Multi-tenant SaaS on EKS

A reference recipe for a multi-tenant SaaS platform on Amazon EKS using KRO, ACK and Argo CD.

## What this demonstrates

- KRO exposes a platform-owned Tenant API and composes Kubernetes resources.
- ACK reconciles an AWS S3 bucket from a Kubernetes custom resource.
- Argo CD deploys platform and tenant configuration from Git.
- Kubernetes namespaces, quotas and network policies provide baseline tenant controls.
- A sample HTTP application runs in a tenant namespace.

This is a learning/reference implementation, not a production SaaS control plane. Namespace isolation is not a strong security boundary for mutually untrusted tenants. Use separate clusters or accounts and/or sandboxed runtimes where your threat model requires stronger isolation.

## Layout

- platform/kro: Tenant ResourceGraphDefinition.
- platform/ack: example ACK S3 Bucket resource.
- gitops: Argo CD Applications for platform and tenant stages.
- tenants: tenant declaration and sample workload.
- scripts: local validation helper.

## Prerequisites

- AWS account and EKS cluster.
- kubectl, AWS CLI and Argo CD CLI.
- Argo CD installed in the cluster.
- KRO installed or enabled as an EKS capability.
- ACK S3 controller installed or enabled, with an IAM role scoped to required S3 operations.
- Git repository reachable by Argo CD.

KRO uses kro.run/v1alpha1. ACK CRD schemas vary by controller/capability version. Validate the Bucket manifest against the CRD installed in your cluster before applying it.

## Deploy

Update repoURL and targetRevision in both files under gitops.

1. Check required CRDs:

       kubectl get crd resourcegraphdefinitions.kro.run
       kubectl get crd buckets.s3.services.k8s.aws

2. Deploy the platform API:

       kubectl apply -f gitops/platform-application.yaml
       argocd app sync saas-platform
       kubectl wait --for=condition=Established crd/tenants.platform.example.com --timeout=120s

3. Deploy the tenant only after the Tenant CRD is established:

       kubectl apply -f gitops/tenants-application.yaml
       argocd app sync saas-tenants

4. Inspect resources:

       kubectl get tenants -A
       kubectl get namespaces
       kubectl get resourcequota -A
       kubectl get networkpolicy -A
       kubectl get buckets.s3.services.k8s.aws -A

5. Access the sample app:

       kubectl -n tenant-acme port-forward svc/storefront 8080:80

Open http://localhost:8080.

## Tenant lifecycle

Edit tenants/acme/tenant.yaml to declare a tenant. KRO creates its namespace, quota and default-deny NetworkPolicy. ACK manages the bucket from its manifest. Argo CD deploys the sample workload.

Deletion is intentionally conservative. Review bucket contents, retention and recovery requirements before deleting an ACK Bucket. Do not enable automatic bucket deletion for production data without an explicit data lifecycle policy.

## Security notes

- The NetworkPolicy is default-deny. Add explicit DNS, ingress, telemetry and dependency rules before deploying real workloads.
- NetworkPolicy enforcement depends on the cluster CNI.
- Apply least-privilege RBAC, Pod Security Admission, admission controls and image policies.
- Keep secrets out of Git. Integrate a secrets manager.
- Give ACK only the AWS permissions it needs. Do not use static AWS credentials.
- Define encryption, backup, restore and deletion policies for tenant data.
- Use separate clusters/accounts where tenant risk or compliance requires stronger isolation.

## Validate

Run ./scripts/validate.sh. It checks local tools, YAML syntax when yamllint is installed, cluster connectivity and required CRDs. It does not replace server-side validation against installed CRDs.

## Versioning

Pin Kubernetes/EKS, KRO, ACK and Argo CD versions in the environment. Confirm API compatibility before upgrades. See [architecture.md](architecture.md) and its official references.