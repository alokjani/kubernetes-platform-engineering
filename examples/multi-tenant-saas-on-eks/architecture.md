# Architecture

## Design

The platform exposes a Tenant API. Product teams request a tenant by committing a Tenant custom resource. KRO expands the request into namespace-scoped Kubernetes controls. ACK reconciles the tenant S3 bucket. Argo CD delivers declarations and workload configuration.

## Control flow

1. A tenant definition is committed to Git.
2. Argo CD applies it after the platform Tenant API exists.
3. KRO reconciles the namespace, quota and network policy.
4. ACK reconciles the S3 Bucket custom resource with AWS.
5. Argo CD deploys the tenant application.
6. Each controller reports its own reconciliation status.

## Ownership boundaries

| Component | Owns | Does not own |
|---|---|---|
| Argo CD | Git-to-cluster delivery | AWS lifecycle implementation |
| KRO | Composition and lifecycle of graph resources | Git source of truth or AWS API reconciliation |
| ACK | AWS resources represented by ACK custom resources | Tenant application deployment |
| Kubernetes | Workload scheduling and namespace controls | Strong isolation between hostile tenants by default |

Do not let Terraform, ACK and another controller manage the same AWS resource. Assign one lifecycle owner per resource. Terraform remains suitable for the EKS cluster, VPC, IAM roles and shared foundations. ACK owns the example tenant S3 bucket.

## Isolation model

This example uses one namespace per tenant, ResourceQuota and default-deny NetworkPolicy. These are baseline controls, not a complete isolation boundary. NetworkPolicy enforcement depends on the CNI. Add explicit policies for required platform traffic. Use separate clusters/accounts or sandboxed runtimes for stronger isolation requirements.

## Failure considerations

- Argo CD outage: existing controllers continue reconciling; Git changes wait.
- KRO outage: Tenant objects remain stored; graph reconciliation pauses.
- ACK outage: AWS resources remain in AWS; ACK reconciliation pauses.
- AWS API outage: ACK reconciliation is delayed or reports errors.
- Tenant deletion: data retention and S3 deletion require explicit review.

## References

- [KRO ResourceGraphDefinition API](https://kro.run/api/crds/resourcegraphdefinition/)
- [KRO overview](https://kro.run/docs/concepts/rgd/overview/)
- [ACK on Amazon EKS](https://docs.aws.amazon.com/eks/latest/userguide/ack.html)
- [ACK concepts](https://docs.aws.amazon.com/eks/latest/userguide/ack-concepts.html)
- [Argo CD automated sync](https://argo-cd.readthedocs.io/en/stable/user-guide/auto_sync/)
- [Argo CD Application specification](https://argo-cd.readthedocs.io/en/stable/user-guide/application-specification/)