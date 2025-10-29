# Задание 4. Защита доступа к кластеру Kubernetes

**Что нужно сделать**

1. Поднимите пустой Minikube. В этот раз вы будете работать без тестового приложения. Изучать код не нужно, поэтому сфокусируйтесь на подготовке скриптов. Они должны будут отражать решения, которые получились у вас по итогу работы над первыми тремя заданиями. Для этого вам понадобится пустой Minikube.
2. Определите все роли и их полномочия при работе с Kubernetes. Мы подготовили шаблон таблицы. Заполните её: укажите там роли, их полномочия и группы пользователей, которые им соответствуют.
3. Подготовьте скрипты для создания пользователей. Рекомендуем создать не менее двух пользователей.
4. Подготовьте скрипты, чтобы создать роли. Они должны соответствовать ролям из вашей таблицы.
5. Подготовьте скрипты, чтобы связать пользователей с ролями.

Когда вы выполните задание, у вас должно получиться три файла: по одному скрипту на третий, четвёртый и пятый пункты задания. Когда будете сдавать работу, загрузите заполненную таблицу и скрипты в директорию Task4 в рамках пул-реквеста.

## Как проверять

1. Поднимаем пустой minikube
```
bash ./1_minikube_init.sh
```
2. Создаем namespaces

```
bash ./2_namespace_init.sh
```
Ожидаемый вывод:
```
namespace/authorization-prod created
namespace/tenant-app-prod created
namespace/smart-home-app-prod created
namespace/sales-client-app-prod created
namespace/analytics-prod created
namespace/account-app-prod created
namespace/infra-prod created
NAME                    STATUS   AGE
account-app-prod        Active   0s
analytics-prod          Active   0s
authorization-prod      Active   1s
default                 Active   12s
infra-prod              Active   0s
kube-node-lease         Active   12s
kube-public             Active   12s
kube-system             Active   12s
sales-client-app-prod   Active   0s
smart-home-app-prod     Active   1s
tenant-app-prod         Active   1s
```
3. Создаем роли и привязываем их к группам
```
bash ./3_roles_init.sh
```
Ожидаемый вывод:
```
Namespace Roles creating...
  - Применяем в namespace: account-app-prod
role.rbac.authorization.k8s.io/deployer-role created
role.rbac.authorization.k8s.io/engineering-role created
role.rbac.authorization.k8s.io/secret-reader created
role.rbac.authorization.k8s.io/secret-updater created
role.rbac.authorization.k8s.io/viewer-role created
  - Применяем в namespace: analytics-prod
role.rbac.authorization.k8s.io/deployer-role created
role.rbac.authorization.k8s.io/engineering-role created
role.rbac.authorization.k8s.io/secret-reader created
role.rbac.authorization.k8s.io/secret-updater created
role.rbac.authorization.k8s.io/viewer-role created
  - Применяем в namespace: authorization-prod
role.rbac.authorization.k8s.io/deployer-role created
role.rbac.authorization.k8s.io/engineering-role created
role.rbac.authorization.k8s.io/secret-reader created
role.rbac.authorization.k8s.io/secret-updater created
role.rbac.authorization.k8s.io/viewer-role created
  - Применяем в namespace: infra-prod
role.rbac.authorization.k8s.io/deployer-role created
role.rbac.authorization.k8s.io/engineering-role created
role.rbac.authorization.k8s.io/secret-reader created
role.rbac.authorization.k8s.io/secret-updater created
role.rbac.authorization.k8s.io/viewer-role created
  - Применяем в namespace: sales-client-app-prod
role.rbac.authorization.k8s.io/deployer-role created
role.rbac.authorization.k8s.io/engineering-role created
role.rbac.authorization.k8s.io/secret-reader created
role.rbac.authorization.k8s.io/secret-updater created
role.rbac.authorization.k8s.io/viewer-role created
  - Применяем в namespace: smart-home-app-prod
role.rbac.authorization.k8s.io/deployer-role created
role.rbac.authorization.k8s.io/engineering-role created
role.rbac.authorization.k8s.io/secret-reader created
role.rbac.authorization.k8s.io/secret-updater created
role.rbac.authorization.k8s.io/viewer-role created
  - Применяем в namespace: tenant-app-prod
role.rbac.authorization.k8s.io/deployer-role created
role.rbac.authorization.k8s.io/engineering-role created
role.rbac.authorization.k8s.io/secret-reader created
role.rbac.authorization.k8s.io/secret-updater created
role.rbac.authorization.k8s.io/viewer-role created
Namespace role bindings...
rolebinding.rbac.authorization.k8s.io/deployer-role-binding-account-app-prod created
rolebinding.rbac.authorization.k8s.io/deployer-role-binding-analytics-prod created
rolebinding.rbac.authorization.k8s.io/deployer-role-binding-authorization-prod created
rolebinding.rbac.authorization.k8s.io/deployer-role-binding-sales-client-app-prod created
rolebinding.rbac.authorization.k8s.io/deployer-role-binding-smart-home-app-prod created
rolebinding.rbac.authorization.k8s.io/deployer-role-binding-tenant-app-prod created
rolebinding.rbac.authorization.k8s.io/engineering-role-binding-account-app-prod created
rolebinding.rbac.authorization.k8s.io/engineering-role-binding-analytics-prod created
rolebinding.rbac.authorization.k8s.io/engineering-role-binding-authorization-prod created
rolebinding.rbac.authorization.k8s.io/engineering-role-binding-sales-client-app-prod created
rolebinding.rbac.authorization.k8s.io/engineering-role-binding-smart-home-app-prod created
rolebinding.rbac.authorization.k8s.io/engineering-role-binding-tenant-app-prod created
rolebinding.rbac.authorization.k8s.io/secret-reader-binding-account-app-prod created
rolebinding.rbac.authorization.k8s.io/secret-reader-binding-analytics-prod created
rolebinding.rbac.authorization.k8s.io/secret-reader-binding-authorization-prod created
rolebinding.rbac.authorization.k8s.io/secret-reader-binding-sales-client-app-prod created
rolebinding.rbac.authorization.k8s.io/secret-reader-binding-smart-home-app-prod created
rolebinding.rbac.authorization.k8s.io/secret-reader-binding-tenant-app-prod created
rolebinding.rbac.authorization.k8s.io/secret-updater-binding-account-app-prod created
rolebinding.rbac.authorization.k8s.io/secret-updater-binding-analytics-prod created
rolebinding.rbac.authorization.k8s.io/secret-updater-binding-authorization-prod created
rolebinding.rbac.authorization.k8s.io/secret-updater-binding-sales-client-app-prod created
rolebinding.rbac.authorization.k8s.io/secret-updater-binding-smart-home-app-prod created
rolebinding.rbac.authorization.k8s.io/secret-updater-binding-tenant-app-prod created
rolebinding.rbac.authorization.k8s.io/app-viewer-binding-account-app-prod created
rolebinding.rbac.authorization.k8s.io/app-viewer-binding-analytics-prod created
rolebinding.rbac.authorization.k8s.io/app-viewer-binding-authorization-prod created
rolebinding.rbac.authorization.k8s.io/app-viewer-binding-sales-client-app-prod created
rolebinding.rbac.authorization.k8s.io/app-viewer-binding-smart-home-app-prod created
rolebinding.rbac.authorization.k8s.io/app-viewer-binding-tenant-app-prod created

Cluster roles creating...
clusterrole.rbac.authorization.k8s.io/cluster-access-manager created
clusterrole.rbac.authorization.k8s.io/cluster-viewer created

Cluster roles bindings...
clusterrolebinding.rbac.authorization.k8s.io/cluster-accesser-binding created
clusterrolebinding.rbac.authorization.k8s.io/cluster-viewer-binding created
```

4. Создаем тестовых пользвоателей:
- anna разработчик по авторизации
- ivan специалист ИБ

```
bash ./4_create_example_users.sh
```
5. Проверим доступы
Для упрощения отладки в проверку включены простейшие действия:
- get pods
- create pods
- get secrets

```
bash ./5_check_users.sh anna authorization-dev
```
Ожидаемый вывод: доступно только чтение подов в NS authorization-prod
```
🟢 Check for group: {authorization-dev}

- Namespace: {account-app-prod}
Can get pods:
❌ no
Can create pods:
❌ no
Can get secrets:
❌ no

- Namespace: {analytics-prod}
Can get pods:
❌ no
Can create pods:
❌ no
Can get secrets:
❌ no

- Namespace: {authorization-prod}
Can get pods:
✅ yes
Can create pods:
❌ no
Can get secrets:
❌ no

- Namespace: {default}
Can get pods:
❌ no
Can create pods:
❌ no
Can get secrets:
❌ no

- Namespace: {infra-prod}
Can get pods:
❌ no
Can create pods:
❌ no
Can get secrets:
❌ no

- Namespace: {kube-node-lease}
Can get pods:
❌ no
Can create pods:
❌ no
Can get secrets:
❌ no

- Namespace: {kube-public}
Can get pods:
❌ no
Can create pods:
❌ no
Can get secrets:
❌ no

- Namespace: {kube-system}
Can get pods:
❌ no
Can create pods:
❌ no
Can get secrets:
❌ no

- Namespace: {sales-client-app-prod}
Can get pods:
❌ no
Can create pods:
❌ no
Can get secrets:
❌ no

- Namespace: {smart-home-app-prod}
Can get pods:
❌ no
Can create pods:
❌ no
Can get secrets:
❌ no

- Namespace: {tenant-app-prod}
Can get pods:
❌ no
Can create pods:
❌ no
Can get secrets:
❌ no
```
Проверка доступов ИБ:
```
bash ./5_check_users.sh ivan security-group
```
Ожидаемый вывод: доступно только чтение подов во всех NS, но не доступно чтение секретов например
```
🟢 Check for group: {security-group}

- Namespace: {account-app-prod}
Can get pods:
✅ yes
Can create pods:
❌ no
Can get secrets:
❌ no

- Namespace: {analytics-prod}
Can get pods:
✅ yes
Can create pods:
❌ no
Can get secrets:
❌ no

- Namespace: {authorization-prod}
Can get pods:
✅ yes
Can create pods:
❌ no
Can get secrets:
❌ no

- Namespace: {default}
Can get pods:
✅ yes
Can create pods:
❌ no
Can get secrets:
❌ no

- Namespace: {infra-prod}
Can get pods:
✅ yes
Can create pods:
❌ no
Can get secrets:
❌ no

- Namespace: {kube-node-lease}
Can get pods:
✅ yes
Can create pods:
❌ no
Can get secrets:
❌ no

- Namespace: {kube-public}
Can get pods:
✅ yes
Can create pods:
❌ no
Can get secrets:
❌ no

- Namespace: {kube-system}
Can get pods:
✅ yes
Can create pods:
❌ no
Can get secrets:
❌ no

- Namespace: {sales-client-app-prod}
Can get pods:
✅ yes
Can create pods:
❌ no
Can get secrets:
❌ no

- Namespace: {smart-home-app-prod}
Can get pods:
✅ yes
Can create pods:
❌ no
Can get secrets:
❌ no

- Namespace: {tenant-app-prod}
Can get pods:
✅ yes
Can create pods:
❌ no
Can get secrets:
❌ no
```


