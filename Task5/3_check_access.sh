# Применяем сетевые политики
echo "Применяем сетевые политики"
kubectl apply -f ./non-admin-api-allow.yaml -n propdev

POD_NAME="test-pod-1"
echo ""
echo "📍 Проверка доступа из frontend к backend"
#kubectl delete pod $POD_NAME -n propdev
kubectl run $POD_NAME -n propdev --restart=Never --labels='app=frontend,role=frontend' --image=alpine -- wget --spider --server-response --timeout=2 http://backend-headless
sleep 10
kubectl logs -f $POD_NAME -n propdev
kubectl delete pod $POD_NAME -n propdev

POD_NAME="test-pod-2"
echo ""
echo "📍 Проверка доступа из frontend к admin-backend"
#kubectl delete pod $POD_NAME -n propdev
kubectl run $POD_NAME -n propdev --restart=Never --labels='app=frontend,role=frontend' --image=alpine -- wget --spider --server-response --timeout=2 http://admin-backend-headless
sleep 10
kubectl logs -f $POD_NAME -n propdev
kubectl delete pod $POD_NAME -n propdev


POD_NAME="test-pod-3"
echo ""
echo "📍 Проверка доступа из admin-frontend к backend"
#kubectl delete pod $POD_NAME -n propdev
kubectl run $POD_NAME -n propdev --restart=Never --labels='app=admin-frontend,role=admin-frontend' --image=alpine -- wget --spider --server-response --timeout=2 http://backend-headless
sleep 10
kubectl logs -f $POD_NAME -n propdev
kubectl delete pod $POD_NAME -n propdev


POD_NAME="test-pod-4"
echo ""
echo "📍 Проверка доступа из admin-frontend к admin-backend"
kubectl run $POD_NAME -n propdev --restart=Never --labels='app=admin-frontend,role=admin-frontend' --image=alpine -- wget --spider --server-response --timeout=2 http://admin-backend-headless
sleep 10
kubectl logs -f $POD_NAME -n propdev
kubectl delete pod $POD_NAME -n propdev