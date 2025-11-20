# Kubernetes GitOps Repository

This repository contains Kubernetes manifests for managing applications with ArgoCD.

## Structure

- `vault/` - HashiCorp Vault deployment
- `monitoring/` - Prometheus and Grafana monitoring stack
- `myapp/` - Custom application pod
- `argocd/` - ArgoCD deployment manifests

## Usage

1. Create ArgoCD applications pointing to each directory
2. ArgoCD will sync from this Git repo to your Kubernetes cluster
3. Any changes to YAML files will be automatically deployed

## Applications

- **Vault**: Secret management at http://localhost:8200
- **Grafana**: Monitoring dashboard at http://localhost:3000  
- **Prometheus**: Metrics collection at http://localhost:9090
- **ArgoCD**: GitOps management at https://localhost:8080

## Commands to Export Current Resources

```bash
kubectl get all -n vault -o yaml > vault/vault-resources.yaml
kubectl get all -n monitoring -o yaml > monitoring/monitoring-resources.yaml
kubectl get pod myapp-fixed -o yaml > myapp/myapp-pod.yaml
kubectl get all -n argocd -o yaml > argocd/argocd-resources.yaml
```