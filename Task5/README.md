# Задание 5. Управление трафиком внутри кластера Kubertnetes
В этом задании вам нужно разграничить трафик между сервисами, которые развёрнуты в кластере Kubernetes:
- Вам необходимо добавить новый сервис. В терминах Kubernetes это под (pod). При этом нужно запретить другим подам с ним взаимодействовать.
- Необходимо изолировать трафик к новому сервису от других подов.
**Что нужно сделать**
1. В кластере, внутри одного namespace, вам необходимо развернуть четыре сервиса. В качестве самого сервиса используйте образ Nginx (вам не нужно создавать логику приложения в этом заданий).
2. Назначьте метки для сервисов.
Метки выполняют функцию ролей для сервиса (переименованы из-за нервного тика на дефисы):
- frontend
- backend
- admin-frontend
- admin-backend

3. Создайте сетевые политики.
Cетевые политики должны разрешить сетевой трафик в обе стороны между парой сервисов front-end и back-end-api, а также admin-front-end и admin-back-end-api.

# Проверка
## Как проверять
1. Поднимаем пустой minikube
```
bash ./1_minikube_init.sh
```
2. Запускаем создание бэкэндов (фронтенды будем создавать в момент тестирования)
```
bash ./2_deploy.sh
```
Ожидаемый вывод:
```
namespace/propdev created
No resources found
statefulset.apps/backend created
statefulset.apps/admin-backend created
service/backend-headless created
service/admin-backend-headless created
Проверка статуса
NAME              READY   STATUS              RESTARTS   AGE
admin-backend-0   0/1     ContainerCreating   0          6s
backend-0         0/1     ContainerCreating   0          6s
```
3. Запускаем проверку. коорая включает в себя создание политик
```
bash ./3_check_access.sh
```
Ожидаемый вывод:
```
Применяем сетевые политики
networkpolicy.networking.k8s.io/backend-ingress-policy created
networkpolicy.networking.k8s.io/admin-backend-ingress-policy created
networkpolicy.networking.k8s.io/frontend-egress-policy created
networkpolicy.networking.k8s.io/admin-frontend-egress-policy created
networkpolicy.networking.k8s.io/default-deny-all created

📍 Проверка доступа из frontend к backend
Error from server (AlreadyExists): pods "test-pod-1" already exists
Connecting to backend-headless (10.244.120.69:80)
  HTTP/1.1 200 OK
  Server: nginx/1.29.2
  Date: Thu, 23 Oct 2025 14:04:57 GMT
  Content-Type: text/html
  Content-Length: 615
  Last-Modified: Tue, 07 Oct 2025 18:13:31 GMT
  Connection: close
  ETag: "68e5584b-267"
  Accept-Ranges: bytes
  
remote file exists
pod "test-pod-1" deleted

📍 Проверка доступа из frontend к admin-backend
pod/test-pod-2 created
Connecting to admin-backend-headless (10.244.120.68:80)
wget: download timed out
pod "test-pod-2" deleted

📍 Проверка доступа из admin-frontend к backend
pod/test-pod-3 created
Connecting to backend-headless (10.244.120.69:80)
wget: download timed out
pod "test-pod-3" deleted

📍 Проверка доступа из admin-frontend к admin-backend
pod/test-pod-4 created
Connecting to admin-backend-headless (10.244.120.68:80)
  HTTP/1.1 200 OK
  Server: nginx/1.29.2
  Date: Thu, 23 Oct 2025 14:05:47 GMT
  Content-Type: text/html
  Content-Length: 615
  Last-Modified: Tue, 07 Oct 2025 18:13:31 GMT
  Connection: close
  ETag: "68e5584b-267"
  Accept-Ranges: bytes
  
remote file exists
pod "test-pod-4" deleted
```
- Наличие коннекта с HTTP/1.1 200 OK означает полученную сетевую связность
- wget: download timed out говорит о том что связи нет (admin-frontend к backend и frontend к admin-backend)