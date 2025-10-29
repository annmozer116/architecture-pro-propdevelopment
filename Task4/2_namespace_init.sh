for ns in authorization-prod tenant-app-prod smart-home-app-prod sales-client-app-prod analytics-prod account-app-prod infra-prod; do
  kubectl get ns "$ns" >/dev/null 2>&1 || kubectl create namespace "$ns"
done
kubectl get ns