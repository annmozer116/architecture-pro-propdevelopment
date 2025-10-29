# Отчёт по результатам анализа Kubernetes Audit Log


## Подозрительные события


 1. Доступ к секретам: 

   - ❓ Кто: user=kubernetes-admin impersonated=None
   - Где: kube-system
   - Почему подозрительно: проверить валидность этого пользователя! Результат обработки: None

   - Что делал: get
Лог:
```{'who': 'kubernetes-admin', 'where': 'kube-system', 'what': 'get', 'log': {'user': 'kubernetes-admin', 'impersonatedUser': None, 'verb': 'get', 'userAgent': 'kubeadm/v1.33.1 (linux/arm64) kubernetes/8adc0f0', 'namespace': 'kube-system', 'resource': 'secrets', 'subresource': None, 'apiGroup': None, 'name': 'bootstrap-token-oycjh0', 'requestURI': '/api/v1/namespaces/kube-system/secrets/bootstrap-token-oycjh0?timeout=10s', 'responseCode': None, 'audited_by_policyRule': '800c1941-fec3-43b3-b361-39497e144fcd'}}```


   - ❓ Кто: user=kubernetes-admin impersonated=None
   - Где: kube-system
   - Почему подозрительно: проверить валидность этого пользователя! Результат обработки: 404

   - Что делал: get
Лог:
```{'who': 'kubernetes-admin', 'where': 'kube-system', 'what': 'get', 'log': {'user': 'kubernetes-admin', 'impersonatedUser': None, 'verb': 'get', 'userAgent': 'kubeadm/v1.33.1 (linux/arm64) kubernetes/8adc0f0', 'namespace': 'kube-system', 'resource': 'secrets', 'subresource': None, 'apiGroup': None, 'name': 'bootstrap-token-oycjh0', 'requestURI': '/api/v1/namespaces/kube-system/secrets/bootstrap-token-oycjh0?timeout=10s', 'responseCode': 404, 'audited_by_policyRule': '800c1941-fec3-43b3-b361-39497e144fcd'}}```


   - ‼️ Кто: user=minikube-user impersonated=None
   - Где: kube-system
   - Почему подозрительно: не известный пользователь! Результат обработки: None
   - Что делал: list
Лог:
```{'who': 'minikube-user', 'where': 'kube-system', 'what': 'list', 'log': {'user': 'minikube-user', 'impersonatedUser': None, 'verb': 'list', 'userAgent': 'kubectl/v1.33.3 (darwin/arm64) kubernetes/80779bd', 'namespace': 'kube-system', 'resource': 'secrets', 'subresource': None, 'apiGroup': None, 'name': None, 'requestURI': '/api/v1/namespaces/kube-system/secrets?limit=500', 'responseCode': None, 'audited_by_policyRule': '4d407bff-9ff2-4e6f-a8fb-ce965f6f839d'}}```


   - ‼️ Кто: user=minikube-user impersonated=None
   - Где: kube-system
   - Почему подозрительно: не известный пользователь! Результат обработки: 200
   - Что делал: list
Лог:
```{'who': 'minikube-user', 'where': 'kube-system', 'what': 'list', 'log': {'user': 'minikube-user', 'impersonatedUser': None, 'verb': 'list', 'userAgent': 'kubectl/v1.33.3 (darwin/arm64) kubernetes/80779bd', 'namespace': 'kube-system', 'resource': 'secrets', 'subresource': None, 'apiGroup': None, 'name': None, 'requestURI': '/api/v1/namespaces/kube-system/secrets?limit=500', 'responseCode': 200, 'audited_by_policyRule': '4d407bff-9ff2-4e6f-a8fb-ce965f6f839d'}}```


   - ‼️ Кто: user=minikube-user impersonated=None
   - Где: kube-system
   - Почему подозрительно: не известный пользователь! Результат обработки: None
   - Что делал: list
Лог:
```{'who': 'minikube-user', 'where': 'kube-system', 'what': 'list', 'log': {'user': 'minikube-user', 'impersonatedUser': None, 'verb': 'list', 'userAgent': 'kubectl/v1.33.3 (darwin/arm64) kubernetes/80779bd', 'namespace': 'kube-system', 'resource': 'secrets', 'subresource': None, 'apiGroup': None, 'name': None, 'requestURI': '/api/v1/namespaces/kube-system/secrets?limit=500', 'responseCode': None, 'audited_by_policyRule': '95ed0a8f-0b7a-4be0-a007-a4a9a2ae82fa'}}```


   - ‼️ Кто: user=minikube-user impersonated=system:serviceaccount:secure-ops:monitoring
   - Где: kube-system
   - Почему подозрительно: не известный пользователь! Результат обработки: 403
   - Что делал: list
Лог:
```{'who': 'minikube-user', 'where': 'kube-system', 'what': 'list', 'log': {'user': 'minikube-user', 'impersonatedUser': 'system:serviceaccount:secure-ops:monitoring', 'verb': 'list', 'userAgent': 'kubectl/v1.33.3 (darwin/arm64) kubernetes/80779bd', 'namespace': 'kube-system', 'resource': 'secrets', 'subresource': None, 'apiGroup': None, 'name': None, 'requestURI': '/api/v1/namespaces/kube-system/secrets?limit=500', 'responseCode': 403, 'audited_by_policyRule': '95ed0a8f-0b7a-4be0-a007-a4a9a2ae82fa'}}```



 2. Привилегированные поды: 

   - Кто: minikube-user
   - Комментарий: попытка создания пода с настройкой privileged: true. Код ответа: 201
Лог:
```{'who': 'minikube-user', 'where': 'secure-ops', 'what': ('create', 'privileged-pod'), 'result': 201, 'log': {'user': 'minikube-user', 'impersonatedUser': None, 'verb': 'create', 'userAgent': 'kubectl/v1.33.3 (darwin/arm64) kubernetes/80779bd', 'namespace': 'secure-ops', 'resource': 'pods', 'subresource': None, 'apiGroup': None, 'name': 'privileged-pod', 'requestURI': '/api/v1/namespaces/secure-ops/pods?fieldManager=kubectl-client-side-apply&fieldValidation=Strict', 'responseCode': 201, 'audited_by_policyRule': '5eaafacf-07d5-4bdd-87f1-a178d2155e3e'}}```



 3. Использование kubectl exec в чужом поде: 

   - Не обнаружено

 4. Создание RoleBinding с правами cluster-admin: 

   - Кто: minikube-user
   - К чему привело: код ответа 201
Лог:
```{'who': 'minikube-user', 'where': 'secure-ops', 'what': ('create', 'cluster-admin'), 'log': {'user': 'minikube-user', 'impersonatedUser': None, 'verb': 'create', 'userAgent': 'kubectl/v1.33.3 (darwin/arm64) kubernetes/80779bd', 'namespace': 'secure-ops', 'resource': 'rolebindings', 'subresource': None, 'apiGroup': 'rbac.authorization.k8s.io', 'name': 'escalate-binding', 'requestURI': '/apis/rbac.authorization.k8s.io/v1/namespaces/secure-ops/rolebindings?fieldManager=kubectl-client-side-apply&fieldValidation=Strict', 'responseCode': 201, 'audited_by_policyRule': 'd3126e50-9aa6-4202-ae00-45958a24bc5b'}}```



 5. Удаление audit-policy.yaml: 

   - Не обнаружено