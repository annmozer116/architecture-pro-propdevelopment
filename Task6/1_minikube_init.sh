BASEDIR=$(cd "$(dirname "$0")"; pwd)

minikube stop
minikube delete

# 1 var
# mkdir -p ~/.minikube/files/etc/ssl/certs
# echo "$BASEDIR"
# cp "$BASEDIR/audit-policy.yaml" ~/.minikube/files/etc/ssl/certs/audit-policy.yaml
# minikube start --driver=docker \
#   --mount \
#   --mount-string="$BASEDIR/audit-policy.yaml:~/.minikube/files/etc/ssl/certs" \
#   --extra-config=apiserver.audit-log-path=- \
#   --extra-config=apiserver.audit-policy-file="~/.minikube/files/etc/ssl/certs"


# 2 var

# mkdir -p ~/.minikube/files/etc/ssl/certs
# cp $BASEDIR/audit-policy.yaml ~/.minikube/files/etc/ssl/certs/audit-policy.yaml

# minikube start --driver=docker \
#   --extra-config=apiserver.audit-log-path=- \
#   --extra-config=apiserver.audit-policy-file="/etc/ssl/certs/audit-policy.yaml" \

# minikube addons enable metrics-server
# # To avoid PVC errors
# minikube addons enable default-storageclass
# minikube addons enable storage-provisioner

# 3 var

BASEDIR=$(dirname "$0")

mkdir -p ~/.minikube/files/etc/ssl/certs

cp "$BASEDIR/audit-policy.yaml" ~/.minikube/files/etc/ssl/certs/audit-policy.yaml

minikube start --driver=docker \
  --extra-config=apiserver.audit-policy-file=/etc/ssl/certs/audit-policy.yaml \
  --extra-config=apiserver.audit-log-path=-
#  --extra-config=apiserver.audit-log-path=/var/log/audit.log

minikube addons enable metrics-server
# To avoid PVC errors
minikube addons enable default-storageclass
minikube addons enable storage-provisioner

echo "Проверяем статус minikube:"


minikube status