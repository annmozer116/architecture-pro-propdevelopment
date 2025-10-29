# Создаем namespace
kubectl create namespace propdev
# Подчистим
kubectl delete all --all -n propdev

# Развертывание подов
kubectl apply -f ./backend-statefullset.yaml -n propdev
sleep 5
# Статус
echo "Проверка статуса"
kubectl get pods -n propdev




