NAMESPACES=("account-app-prod" "analytics-prod" "authorization-prod" "infra-prod" "sales-client-app-prod" "smart-home-app-prod" "tenant-app-prod")
#ROLES_FILES=("viewer-role.yaml" "deployer-role.yaml" "engineering-role.yaml" "secret-reader.yaml" "secret-updater.yaml")
ROLES_DIR="./manifests/roles"
# применяем viewer_role.yaml

echo "Namespace Roles creating..."
for namespace in "${NAMESPACES[@]}"; do
    echo "  - Применяем в namespace: $namespace"
    for role in "$ROLES_DIR"/*.yaml; do
        kubectl apply -f $role -n $namespace
    done
done


echo "Namespace role bindings..."
ROLES_BINDINGS_DIR="./manifests/roles-bindings"
for role in "$ROLES_BINDINGS_DIR"/*.yaml; do
        kubectl apply -f $role
done
echo ""

echo "Cluster roles creating..."
CLUSTER_ROLES_DIR="./manifests/cluster-roles"
for role in "$CLUSTER_ROLES_DIR"/*.yaml; do
        kubectl apply -f $role
done
echo ""

echo "Cluster roles bindings..."
CLUSTER_ROLES_BINDINGS_DIR="./manifests/cluster-roles-bindings"
for role in "$CLUSTER_ROLES_BINDINGS_DIR"/*.yaml; do
        kubectl apply -f $role
done

