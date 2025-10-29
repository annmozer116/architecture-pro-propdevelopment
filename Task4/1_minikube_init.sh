minikube delete

minikube start --driver=docker 

minikube addons enable metrics-server

echo "Статус minikube:"
minikube status