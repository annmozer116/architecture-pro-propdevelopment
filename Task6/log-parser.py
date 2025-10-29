#!/usr/bin/env python3

import json
input_file_path = "./audit.log"
output_file_path = "./analysis.md"

def safeget(dct, keys, default=None):
    keys_list = keys.split('.')
    for key in keys_list:
        try:
            dct = dct[key]
        except (KeyError, TypeError):
            return default
    return dct

def read_minikube_logs(logfile_path):
    """
    Читает файл логов minikube и возвращает список строк с содержимым логов.
    
    :param logfile_path: путь к файлу с логами minikube
    :return: список строк логов
    """
    logs = []
    try:
        with open(logfile_path, 'r', encoding='utf-8') as f:
            for line in f:
                line = line.strip()
                if line:  # фильтр пустых строк
                    try:
                        parsed_line = json.loads(line)
                        logs.append(parsed_line)
                    except json.JSONDecodeError:
                        print("Cannot parse the line: ", line)
                    
    except FileNotFoundError:
        print(f"Файл {logfile_path} не найден")
    except Exception as e:
        print(f"Ошибка при чтении файла: {e}")
    return logs

def prettify_log(log):
    return {
        "user": safeget(log, "user.username"),
        "impersonatedUser": safeget(log, "impersonatedUser.username"),
        "verb": safeget(log, "verb"),
        "userAgent": safeget(log, "userAgent"),
        "namespace": safeget(log, "objectRef.namespace"),
        "resource": safeget(log, "objectRef.resource"),
        "subresource": safeget(log, "objectRef.subresource"),
        "apiGroup": safeget(log, "objectRef.apiGroup"),
        "name": safeget(log, "objectRef.name"),
        "requestURI": safeget(log, "requestURI"),
        "responseCode": safeget(log, "responseStatus.code"),
        "audited_by_policyRule": safeget(log, "auditID")
     }

def parse_secret(data):
    # print(safeget(data, 'objectRef.resource'))
    allowed_users = ('system:kube-controller-manager', 'system:kube-schedule', 'system:kube-apiserver', 'system:apiserver')
    if safeget(data, 'objectRef.resource') == 'secrets' and \
          safeget(data, 'user.username') not in allowed_users and \
             safeget(data, 'verb') in ('get', 'list', 'watch') :
        return {
            "who": safeget(data, 'user.username'),
            "where": safeget(data, 'objectRef.namespace'),
            "what": safeget(data, 'verb'),
            "log": prettify_log(data)
        }
    return None

def parse_priv_pods(data):
    # print(safeget(data, 'objectRef.resource'))
    if safeget(data, 'objectRef.resource') == 'pods' and '"privileged":true' in str(safeget(data,'requestObject')):
        return {
            "who": safeget(data, 'user.username'),
            "where": safeget(data, 'objectRef.namespace'),
            "what": (safeget(data, 'verb'),safeget(data, 'objectRef.name') ),
            "result": safeget(data, 'responseStatus.code'),
            "log": prettify_log(data)
        }
    return None

def parse_kube_exec(data):
    # print(safeget(data, 'objectRef.resource'))
    if safeget(data, 'objectRef.subresource') == 'exec' and safeget(data, 'verb') == 'create':
        return {
            "who": safeget(data, 'user.username'),
            "where": safeget(data, 'objectRef.namespace'),
            "what": (safeget(data, 'verb'),safeget(data, 'objectRef.name') ),
            "result": safeget(data, 'responseStatus.code'),
            "log": prettify_log(data)
        }
    return None

def parse_admin_rolebindings(data):
    # print(safeget(data, 'objectRef.resource'))
    if safeget(data, 'objectRef.resource') == 'rolebindings' and safeget(data, 'requestObject.roleRef.name') == 'cluster-admin':
        return {
            "who": safeget(data, 'user.username'),
            "where": safeget(data, 'objectRef.namespace'),
            "what": (safeget(data, 'verb'),safeget(data, 'requestObject.roleRef.name') ),
            "log": prettify_log(data)
        }
    return None

def parse_audit_policy(data):
    # print(safeget(data, 'objectRef.resource'))
    if 'audit' in safeget(data, 'requestURI'):
        return {
            "who": safeget(data, 'user.username'),
            "where": safeget(data, 'objectRef.namespace'),
            "what": (safeget(data, 'verb'),safeget(data, 'requestURI') ),
            "log": prettify_log(data)
        }
    return None

def collect_output(result_data):
    lines = []
    lines.append('# Отчёт по результатам анализа Kubernetes Audit Log\n\n')
    lines.append('## Подозрительные события\n')

    lines.append('\n 1. Доступ к секретам: \n')
    if not result_data['secrets']:
         lines.append(f'   - Не обнаружено \n')
    for r in result_data['secrets']:
        who = r.get('who')
        impersonated = safeget(r, 'log.impersonatedUser')
        where = r.get('where')   
        result = safeget(r, 'log.responseCode')
        what = r.get('what')

        if who == 'kubernetes-admin':
            lines.append(f'   - ❓ Кто: user={r.get('who')} impersonated={impersonated}')
            lines.append(f'   - Где: {where}')
            lines.append(f'   - Почему подозрительно: проверить валидность этого пользователя! Результат обработки: {result}\n')
        else:
            lines.append(f'   - ‼️ Кто: user={r.get('who')} impersonated={impersonated}')
            lines.append(f'   - Где: {where}')
            lines.append(f'   - Почему подозрительно: не известный пользователь! Результат обработки: {result}')
        lines.append(f'   - Что делал: {what}')
        
        if result in ('200', '201'):
            lines.append(f'   - ‼️ успешный доступ')
        lines.append('Лог:')
        log_str = '```'+str(r)+'```'
        lines.append(log_str)
        lines.append('\n')
        
    lines.append('\n 2. Привилегированные поды: \n')
    if not result_data['priveled-pods']:
         lines.append(f'   - Не обнаружено \n')
    for r in result_data['priveled-pods']:
        who = r.get('who')
        where = r.get('where')
        result = safeget(r, 'log.responseCode')

        lines.append(f'   - Кто: {r.get('who')}')
        lines.append(f'   - Комментарий: попытка создания пода с настройкой privileged: true. Код ответа: {result}')
        if result in ('200', '201'):
            lines.append(f'   - ‼️ успешное создание')
        lines.append('Лог:')
        log_str = '```'+str(r)+'```'
        lines.append(log_str)
        lines.append('\n')

    
    lines.append('\n 3. Использование kubectl exec в чужом поде: \n')
    if not result_data['kubectl-exec']:
         lines.append(f'   - Не обнаружено')
    for r in result_data['kubectl-exec']:
        who = r.get('who')
        where = r.get('where')
        what = r.get('what')

        lines.append(f'   - Кто: {who}')
        lines.append(f'   - Что делал: {what}')
        lines.append(f'   - Где: {where}')
        lines.append('Лог:')
        log_str = '```'+str(r)+'```'
        lines.append(log_str)
        lines.append('\n')
        
    lines.append('\n 4. Создание RoleBinding с правами cluster-admin: \n')
    if not result_data['cluster-admin-role']:
         lines.append(f'   - Не обнаружено \n')
    for r in result_data['cluster-admin-role']:
        who = r.get('who')
        where = r.get('where')
        what = r.get('what')
        result = safeget(r,'log.responseCode')

        lines.append(f'   - Кто: {who}')
        lines.append(f'   - К чему привело: код ответа {result}')
        if result in ('200', '201'):
            lines.append(f'   - ‼️ успешный доступ')
        lines.append('Лог:')
        log_str = '```'+str(r)+'```'
        lines.append(log_str)
        lines.append('\n')
    
    lines.append('\n 5. Удаление audit-policy.yaml: \n')
    if not result_data['audit-policy-delete']:
         lines.append(f'   - Не обнаружено')
    for r in result_data['audit-policy-delete']:
        who = r.get('who')
        where = r.get('where')
        what = r.get('what')
        result = safeget(r,'log.responseCode')

        lines.append(f'   - Кто: {who}')
        lines.append(f'   - К чему привело: делал: {what}, код ответа {result}')
        if result in ('200', '201'):
            lines.append(f'   - ‼️ успешный доступ')
        lines.append('Лог:')
        log_str = '```'+str(r)+'```'
        lines.append(log_str)
        lines.append('\n')
    
    return lines

def main():
    lines = read_minikube_logs(input_file_path)
    result_data = {
        "secrets": [],
        "priveled-pods": [],
        "kubectl-exec": [],
        "cluster-admin-role": [],
        "audit-policy-delete": []
    }
    events = []

    for l in lines:
        parsed_data = parse_secret(l)
        if parsed_data:
            result_data["secrets"].append(parsed_data)
            events.append({"type": "secrets", "log":parsed_data })

        parsed_data = parse_priv_pods(l)
        if parsed_data:
            result_data["priveled-pods"].append(parsed_data)
            events.append({"type": "priveled-pods", "log":parsed_data })

        parsed_data = parse_kube_exec(l)
        if parsed_data:
            result_data["kubectl-exec"].append(parsed_data)
            events.append({"type": "kubectl-exec", "log":parsed_data })

        parsed_data = parse_admin_rolebindings(l)
        if parsed_data:
            result_data["cluster-admin-role"].append(parsed_data)
            events.append({"type": "cluster-admin-role", "log":parsed_data })

        parsed_data = parse_audit_policy(l)
        if parsed_data:
            result_data["audit-policy-delete"].append(parsed_data)
            events.append({"type": "audit-policy-delete", "log":parsed_data })

    extract_path = "./audit-extract.json"
    with open(extract_path,"w", encoding="utf-8") as f:
        json.dump({"events": events}, f, ensure_ascii=False, indent=2)        
    
    outp = collect_output(result_data)
    content = '\n'.join(str(item) for item in outp)
    with open(output_file_path ,'w', encoding='utf-8') as f:
        f.write(content)
    print("Finished! See the file: {output_file_path}")

if __name__ == "__main__":
    main()