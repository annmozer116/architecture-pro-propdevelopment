echo "=== AdmissionControl ==="
echo "1. Deleting gatekeeper first"

kubectl delete -f ./gatekeeper/constraints/ --ignore-not-found=true || true
kubectl delete -f ./gatekeeper/constraint-templates/ --ignore-not-found=true || true
kubectl delete -f https://raw.githubusercontent.com/open-policy-agent/gatekeeper/master/deploy/gatekeeper.yaml --ignore-not-found=true || true
kubectl delete crd constrainttemplates.templates.gatekeeper.sh --ignore-not-found=true || true
kubectl delete crd k8sdisallowhostpath.constraints.gatekeeper.sh --ignore-not-found=true || true
kubectl delete crd k8sdisallowprivileged.constraints.gatekeeper.sh --ignore-not-found=true || true
kubectl delete crd k8srequiresecuritycontext.constraints.gatekeeper.sh --ignore-not-found=true || true

echo ""
echo "2. Creating namespace audit-zone with restrictions"
kubectl apply -f ./01-secure-namespace.yaml

echo "3. Deleting old pods in ns"
kubectl delete pods --all -n audit-zone
echo ""

echo ""
echo "4. Check insecure-manifests in audit-zone with restrictions"
kubectl apply -f ./insecure-manifests/ -n audit-zone


echo ""
echo "5. Check secure-manifests in audit-zone with restrictions"
kubectl apply -f ./secure-manifests/ -n audit-zone