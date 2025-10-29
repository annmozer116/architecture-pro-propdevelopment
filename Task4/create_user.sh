#!/usr/bin/env bash
# Создание пользователя через Kubernetes CSR API.

if [[ $# -lt 2 ]]; then
  echo "Usage: $0 <username> <group1>[ <group2> ...]"
  exit 1
fi

USER=$1
shift
USER_GROUPS=()
for arg in "$@"; do
    USER_GROUPS+=("$arg")
done

WORKDIR="./certs/${USER}"
mkdir -p "$WORKDIR"

# Удаляем старые данные для этого пользователя, если есть
if [ -d "$WORKDIR" ]; then
  echo "Удаление старых данных пользователя $USER из $WORKDIR"
  rm -rf "$WORKDIR"
fi
mkdir -p "$WORKDIR"

echo "Генерируем ключ и CSR..."
# 1) Генерируем ключ и CSR (с множественными O= для групп)
openssl genrsa -out "${WORKDIR}/${USER}.key" 2048

# Формируем subject: /CN=<user>/O=<group1>/O=<group2>/...
echo "Группы для пользователя: ${USER_GROUPS[@]}"

SUBJ="/CN=${USER}"
for g in "${USER_GROUPS[@]}"; do
  SUBJ="${SUBJ}/O=${g}"
done
echo "Subject для сертификата: $SUBJ"

openssl req -new -key "${WORKDIR}/${USER}.key" -out "${WORKDIR}/${USER}.csr" -subj "${SUBJ}"

# 2) Создаём объект CSR в Kubernetes
echo "Создаём объект CSR в Kubernetes..."

cat > "${WORKDIR}/${USER}-csr.yaml" <<EOF
apiVersion: certificates.k8s.io/v1
kind: CertificateSigningRequest
metadata:
  name: ${USER}-csr
spec:
  request: $(base64 < "${WORKDIR}/${USER}.csr" | tr -d '\n')
  signerName: kubernetes.io/kube-apiserver-client
  usages:
  - client auth
EOF

kubectl delete csr "${USER}-csr" >/dev/null 2>&1 || true
kubectl apply -f "${WORKDIR}/${USER}-csr.yaml"

# 3) Одобряем CSR и получаем сертификат
kubectl certificate approve "${USER}-csr"
kubectl get csr "${USER}-csr" -o jsonpath='{.status.certificate}' | base64 -d > "${WORKDIR}/${USER}.crt"

echo "Сертификат пользователя сохранён в ${WORKDIR}/${USER}.crt"

# Генерация kubeconfig для пользователя.

if [[ ! -f "${WORKDIR}/${USER}.crt" ]]; then
  echo "User cert not found: ${WORKDIR}/${USER}.crt. Run 40-create-user.sh first."
  exit 1
fi

# Получаем параметры текущего кластера из kubectl
CLUSTER_NAME=$(kubectl config view -o jsonpath='{.clusters[0].name}')
CLUSTER_SERVER=$(kubectl config view -o jsonpath='{.clusters[0].cluster.server}')
CLUSTER_CA=$(mktemp)
kubectl config view --raw -o jsonpath='{.clusters[0].cluster.certificate-authority-data}' | base64 -d > "$CLUSTER_CA"

KCONF="${WORKDIR}/${USER}-kubeconfig"

kubectl config --kubeconfig="$KCONF" set-cluster "$CLUSTER_NAME"   --server="$CLUSTER_SERVER"   --certificate-authority="$CLUSTER_CA"   --embed-certs=true

kubectl config --kubeconfig="$KCONF" set-credentials "$USER"   --client-certificate="${WORKDIR}/${USER}.crt"   --client-key="${WORKDIR}/${USER}.key"   --embed-certs=true

kubectl config --kubeconfig="$KCONF" set-context "${USER}@${CLUSTER_NAME}"   --cluster="$CLUSTER_NAME"   --user="$USER"

kubectl config --kubeconfig="$KCONF" use-context "${USER}@${CLUSTER_NAME}"

echo "Kubeconfig для пользователя сохранён: ${KCONF}"
