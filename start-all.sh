#!/bin/bash
# Complete setup and expose script

echo "Starting minikube..."
minikube start

echo "Waiting for pods to be ready..."
kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=vault -n vault --timeout=300s
kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=grafana -n monitoring --timeout=300s
kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=prometheus -n monitoring --timeout=300s

echo "Setting up Vault..."
kubectl exec -n vault vault-0 -- vault auth enable kubernetes 2>/dev/null || echo "Kubernetes auth already enabled"
kubectl exec -n vault vault-0 -- vault write auth/kubernetes/config kubernetes_host="https://kubernetes.default.svc.cluster.local:443"
kubectl exec -n vault vault-0 -- sh -c 'vault policy write myapp-policy - <<EOF
path "minikube/data/myapp" {
  capabilities = ["read"]
}
EOF'
kubectl exec -n vault vault-0 -- vault write auth/kubernetes/role/demo bound_service_account_names=default bound_service_account_namespaces=default policies=myapp-policy ttl=24h
kubectl exec -n vault vault-0 -- vault secrets enable -path=minikube kv-v2 2>/dev/null || echo "KV engine already enabled"
kubectl exec -n vault vault-0 -- vault kv put minikube/myapp TOKEN="$(echo 'pod-token-xyz' | base64)"
kubectl label pod vault-0 -n vault app=vault --overwrite

echo "Deploying myapp-fixed pod..."
kubectl delete pod myapp-fixed --ignore-not-found=true
kubectl apply -f "C:\Users\Tamer Yehia\Downloads\vault_1.21.0_windows_amd64\myapp-pod.yaml"
kubectl wait --for=condition=ready pod myapp-fixed --timeout=120s

echo "Starting port forwards..."
kubectl port-forward -n monitoring pod/$(kubectl get pods -n monitoring -l app.kubernetes.io/name=grafana -o jsonpath='{.items[0].metadata.name}') 3000:3000 &
kubectl port-forward -n monitoring pod/$(kubectl get pods -n monitoring -l app.kubernetes.io/name=prometheus -o jsonpath='{.items[0].metadata.name}') 9090:9090 &
kubectl port-forward -n vault pod/vault-0 8200:8200 &
kubectl port-forward -n argocd svc/argocd-server 8080:443 &

echo "Setup complete!"
echo "Access services at:"
echo "- Grafana: http://localhost:3000"
echo "- Prometheus: http://localhost:9090"
echo "- Vault: http://localhost:8200"
echo "- ArgoCD: https://localhost:8080 (admin/$(kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d))"
echo ""
echo "Press Ctrl+C to stop all port forwards"
wait