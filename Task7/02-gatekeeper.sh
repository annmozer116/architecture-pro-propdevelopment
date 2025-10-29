kubectl apply -f https://raw.githubusercontent.com/open-policy-agent/gatekeeper/master/deploy/gatekeeper.yaml
sleep 10
kubectl get pods -n gatekeeper-system

kubectl apply -f gatekeeper/constraint-templates/ kubectl apply -f gatekeeper/constraints/