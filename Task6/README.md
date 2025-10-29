# Задание 6. Аудит активности пользователей и обнаружение инцидентов
Вам необходимо настроить аудит активности пользователей, чтобы своевременно обнаруживать аномалии, попытки несанкционированного доступа и другие угрозы.

# Запуск
1. Поднимаем minikube
```
bash ./1_minikube_init.sh
```
- политика аудита исправлена по рекомендациям наставника, т.к. политика из урока не работает и не позволяет даже запустить кластер

2. Запускаем симуляцию атаки
```
bash ./simulate-incident.sh
```
Вывод команды:
```
❯ bash ./simulate-incident.sh
namespace/secure-ops created
Context "minikube" modified.
serviceaccount/monitoring created
pod/attacker-pod created
no
Error from server (Forbidden): secrets is forbidden: User "system:serviceaccount:secure-ops:monitoring" cannot list resource "secrets" in API group "" in the namespace "kube-system"
pod/privileged-pod created
OCI runtime exec failed: exec failed: unable to start container process: exec: "cat": executable file not found in $PATH: unknown
command terminated with exit code 127
error: the path "/etc/kubernetes/audit-policy.yaml" does not exist
rolebinding.rbac.authorization.k8s.io/escalate-binding created

```
- Видно, что при проверке не удалось прочитать секреты, и выполнить команду вставки текстовых данных cat
- Также видим, что у хакеров не правильный путь к редактированию конфигурации аудит-политики
Нейросеть подсказывает, что нельзя так просто удалить файл, что не может не радовать.

3. Запускаем запись логов в файл 
```
kubectl logs -f kube-apiserver-minikube -n  kube-system --tail=10000 > audit.log
```

Для упрощения отладки взяты только логи из неймспейса secure-ops
4. Запускаем скрипт парсинга
```
python3 log-parser.py
```

5. Результат работы скрипта: файл audit-extract.json, analysis.md

- По результатам видны возможности компрометации кластера: создание пода с привилегиями, выдача cluster-admin, получение секретов
- Недочёты RBAC-политики: отсутствие ограничений на создание привилегированных pod'ов; возможность читать secrets из чужих namespace; возможность связывать ServiceAccount с cluster-admin.


