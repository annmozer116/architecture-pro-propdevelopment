minikube delete

minikube start --driver=docker --cni=calico

minikube addons enable metrics-server
# To avoid PVC errors
minikube addons enable default-storageclass
minikube addons enable storage-provisioner

echo "Статус minikube:"
minikube status