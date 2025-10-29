echo "=== Gatekeeper Controls ==="
echo "1. Installing gatekeeper first"
kubectl apply -f https://raw.githubusercontent.com/open-policy-agent/gatekeeper/master/deploy/gatekeeper.yaml 
kubectl apply -f ./gatekeeper/constraint-templates/
kubectl apply -f ./gatekeeper/constraints/

echo ""
echo "2.Creating namepsace gatekeeper-zone"
kubectl apply -f ./02-gatekeeper-namespace.yaml

echo ""
echo "2. Deleting old pods in ns"
kubectl delete pods --all -n gatekeeper-zone

echo ""
echo "3. Applying gatekeeper manifests"
kubectl apply -f ./gatekeeper/constraint-templates/
sleep 5
kubectl apply -f ./gatekeeper/constraints/

echo ""
echo "4. Check insecure-manifests in gatekeeper-zone without restrictions"
kubectl apply -f ./insecure-manifests/ -n gatekeeper-zone

echo ""
echo "5. Check secure-manifests in gatekeeper-zone without restrictions"
kubectl apply -f ./secure-manifests/ -n gatekeeper-zone

