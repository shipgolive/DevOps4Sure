#!/bin/bash
# Vault setup script - run after minikube start

echo "Setting up Vault..."
kubectl exec -n vault vault-0 -- vault auth enable kubernetes
kubectl exec -n vault vault-0 -- vault write auth/kubernetes/config kubernetes_host="https://kubernetes.default.svc.cluster.local:443"
kubectl exec -n vault vault-0 -- sh -c 'vault policy write myapp-policy - <<EOF
path "minikube/data/myapp" {
  capabilities = ["read"]
}
EOF'
kubectl exec -n vault vault-0 -- vault write auth/kubernetes/role/demo bound_service_account_names=default bound_service_account_namespaces=default policies=myapp-policy ttl=24h
kubectl exec -n vault vault-0 -- vault secrets enable -path=minikube kv-v2
kubectl exec -n vault vault-0 -- vault kv put minikube/myapp TOKEN="$(echo 'pod-token-xyz' | base64)"
kubectl label pod vault-0 -n vault app=vault --overwrite

echo "Vault setup complete!"