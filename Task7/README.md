
```bash
minikube delete
minikube start
```
```bash
kubectl apply -f 01-create-namespace.yaml
```

```bash
kubectl apply -f ./insecure-manifests/01-privileged-pod.yaml
kubectl apply -f ./insecure-manifests/02-hostpath-pod.yaml
kubectl apply -f ./insecure-manifests/03-root-user-pod.yaml
```

```bash
kubectl apply -f ./secure-manifests/01-secure.yaml
kubectl apply -f ./secure-manifests/02-secure.yaml
kubectl apply -f ./secure-manifests/03-secure.yaml
```

```bash
helm repo add gatekeeper https://open-policy-agent.github.io/gatekeeper/charts
helm repo update
helm install gatekeeper gatekeeper/gatekeeper --namespace gatekeeper-system --create-namespace
kubectl get pod -n gatekeeper-system
```

```bash
kubectl apply -f ./gatekeeper/constraint-templates/
```
```bash
kubectl get crd | grep k8spsp
```
```bash
kubectl apply -f ./gatekeeper/constraints/
```