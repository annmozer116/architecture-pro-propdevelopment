#!/usr/bin/env bash
# Проверка наличия доступов у пользователей

if [[ $# -lt 2 ]]; then
  echo "Usage: $0 <username> <group>[ <group> ...]"
  exit 1
fi

USER=$1
shift
USER_GROUPS=()
for arg in "$@"; do
    USER_GROUPS+=("$arg")
done

NAMESPACES=$(kubectl get namespaces -o jsonpath='{.items[*].metadata.name}')

for group in ${USER_GROUPS[@]}; do
  echo "🟢 Check for group: {$group}"
#   echo "Setting context..."

#   WORKDIR="./certs/${user}"
#   KCONF="${WORKDIR}/${user}-kubeconfig"

#   kubectl config --kubeconfig="$KCONF" set-credentials "$user"   --client-certificate="${WORKDIR}/${user}.crt"   --client-key="${WORKDIR}/${user}.key"   --embed-certs=true
#   kubectl config --kubeconfig="$KCONF" set-context "${user}@${CLUSTER_NAME}"   --cluster="$CLUSTER_NAME"   --user="$user"
#   kubectl config --kubeconfig="$KCONF" use-context "${user}@${CLUSTER_NAME}"

  for ns in $NAMESPACES; do
    echo ""
    echo "- Namespace: {$ns}"
    # Проверка get pods
    echo "Can get pods:"
    if kubectl auth can-i get pods -n "$ns" --as="$USER" --as-group="$group" &>/dev/null; then
        echo "✅ yes"
    else
      echo "❌ no"
    fi

    # Проверка create secrets
    echo "Can create pods:"
    if kubectl auth can-i create pods -n "$ns" --as="$USER" --as-group="$group" &>/dev/null; then
        echo "✅ yes"
    else
      echo "❌ no"
    fi

    echo "Can get secrets:"
    if kubectl auth can-i get secrets -n "$ns" --as="$USER" --as-group="$group"  &>/dev/null; then
        echo "✅ yes"
    else
      echo "❌ no"
    fi

  done
  echo ""
done