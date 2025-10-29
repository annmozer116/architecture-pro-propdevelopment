
# Задание 7. Аудит и обеспечение соответствия политике безопасности контейнеров (PSP / PodSecurity / OPA Gatekee

В кластере происходят развёртывания подов, которые нарушают требования безопасной конфигурации. Ваша задача — выявить такие случаи и организовать аудит.

### Проверка
1. Запускаем minikube
```
bash ./1_minikube_init.sh
```
2. Запускаем проверку
Проверка включает в себя:
- удаление гейткипера (для упрощения отладки)
- создание namespace audit-zone
- удаление подов из этого namespace (при повторном запуске для чистоты эксперимента)
- создание небезопасных подов
- создание безопасных подов
```
bash ./verify/verify-admission.sh
```
Частичный вывод команды:
```
=== AdmissionControl ===
1. Deleting gatekeeper first
...

4. Check insecure-manifests in audit-zone with restrictions
Error from server (Forbidden): error when creating "insecure-manifests/01-privileged-pod.yaml": pods "pod-privileged" is forbidden: violates PodSecurity "restricted:latest": privileged (container "nginx" must not set securityContext.privileged=true), allowPrivilegeEscalation != false (container "nginx" must set securityContext.allowPrivilegeEscalation=false), unrestricted capabilities (container "nginx" must set securityContext.capabilities.drop=["ALL"]), runAsNonRoot != true (pod or container "nginx" must set securityContext.runAsNonRoot=true), seccompProfile (pod or container "nginx" must set securityContext.seccompProfile.type to "RuntimeDefault" or "Localhost")

Error from server (Forbidden): error when creating "insecure-manifests/02-hostpath-pod.yaml": pods "hostpath-pod" is forbidden: violates PodSecurity "restricted:latest": allowPrivilegeEscalation != false (container "hostpath-container" must set securityContext.allowPrivilegeEscalation=false), unrestricted capabilities (container "hostpath-container" must set securityContext.capabilities.drop=["ALL"]), restricted volume types (volume "host-volume" uses restricted volume type "hostPath"), runAsNonRoot != true (pod or container "hostpath-container" must set securityContext.runAsNonRoot=true), seccompProfile (pod or container "hostpath-container" must set securityContext.seccompProfile.type to "RuntimeDefault" or "Localhost")

Error from server (Forbidden): error when creating "insecure-manifests/03-root-user-pod.yaml": pods "root-user-pod" is forbidden: violates PodSecurity "restricted:latest": allowPrivilegeEscalation != false (container "root-container" must set securityContext.allowPrivilegeEscalation=false), unrestricted capabilities (container "root-container" must set securityContext.capabilities.drop=["ALL"]), runAsNonRoot != true (pod or container "root-container" must set securityContext.runAsNonRoot=true), runAsUser=0 (container "root-container" must not set runAsUser=0), seccompProfile (pod or container "root-container" must set securityContext.seccompProfile.type to "RuntimeDefault" or "Localhost")

5. Check secure-manifests in audit-zone with restrictions
pod/pod-no-privileged created
pod/no-hostpath-pod created
pod/no-root-user-pod created
```
- Видно, что при создании небезопасных подов ошибку отдает admission controller, а безопасные создаются успешно

3. Запускаем проверку работы Gatekeeper
Проверка включает в себя:
- установку гейткипера
- установку constraints, constraint-templates
- создание namespace gatekeeper-zone без restrictions (чтобы не перебивались ошибки gatekeeper vs admission controller)
- удаление подов из этого namespace (при повторном запуске для чистоты эксперимента)
- создание небезопасных подов
- создание безопасных подов
```
bash ./verify/validate-security.sh
```
Частичный вывод команды:
```
=== Gatekeeper Controls ===
1. Installing gatekeeper first
...

2.Creating namepsace gatekeeper-zone
namespace/gatekeeper-zone created
...

3. Applying gatekeeper manifests
...

4. Check insecure-manifests in gatekeeper-zone without restrictions
Error from server (Forbidden): error when creating "insecure-manifests/01-privileged-pod.yaml": admission webhook "validation.gatekeeper.sh" denied the request: [require-non-root-and-readonly] Должен быть установлен runAsNonRoot: true
[disallow-privileged] Использование privileged: true запрещено
[require-non-root-and-readonly] Обязательный readOnlyRootFilesystem: true

Error from server (Forbidden): error when creating "insecure-manifests/02-hostpath-pod.yaml": admission webhook "validation.gatekeeper.sh" denied the request: [require-non-root-and-readonly] Должен быть установлен runAsNonRoot: true
[disallow-hostpath] Использование hostPath запрещено
[require-non-root-and-readonly] Обязательный readOnlyRootFilesystem: true

Error from server (Forbidden): error when creating "insecure-manifests/03-root-user-pod.yaml": admission webhook "validation.gatekeeper.sh" denied the request: [require-non-root-and-readonly] Должен быть установлен runAsNonRoot: true
[require-non-root-and-readonly] Обязательный readOnlyRootFilesystem: true

5. Check secure-manifests in gatekeeper-zone without restrictions
pod/pod-no-privileged created
pod/no-hostpath-pod created
pod/no-root-user-pod created
```
- Видим, что ```validation.gatekeeper.sh" denied the request``` по специальным политиккам для каждого небезопасного пода