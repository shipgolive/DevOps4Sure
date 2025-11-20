# Setup Commands

## Export Current Resources (Run these to capture your current setup)

```bash
# Export Vault resources
kubectl get all -n vault -o yaml > vault/vault-current.yaml

# Export Monitoring resources  
kubectl get all -n monitoring -o yaml > monitoring/monitoring-current.yaml

# Export ArgoCD resources
kubectl get all -n argocd -o yaml > argocd/argocd-current.yaml

# Export custom pod
kubectl get pod myapp-fixed -o yaml > myapp/myapp-current.yaml
```

## Git Setup

```bash
cd k8s-gitops
git init
git add .
git commit -m "Initial Kubernetes GitOps setup"
git remote add origin https://github.com/yourusername/k8s-gitops.git
git push -u origin main
```

## Deploy ArgoCD Applications

```bash
# Apply ArgoCD applications
kubectl apply -f argocd-applications/

# Check application status
kubectl get applications -n argocd
```

## Access Applications

- **ArgoCD**: https://localhost:8080
- **Vault**: http://localhost:8200  
- **Grafana**: http://localhost:3000
- **Prometheus**: http://localhost:9090