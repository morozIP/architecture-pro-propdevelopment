### 1\. Подготовка и Развертывание Сервисов

```bash
minikube start --cni=cilium

# front-end
kubectl run front-end-app --image=nginx --labels role=front-end --port=80 --expose

# back-end-api
kubectl run back-end-api-app --image=nginx --labels role=back-end-api --port=80 --expose

# admin-front-end
kubectl run admin-front-end-app --image=nginx --labels role=admin-front-end --port=80 --expose

# admin-back-end-api
kubectl run admin-back-end-api-app --image=nginx --labels role=admin-back-end-api --port=80 --expose
```

### 2\. Применение Сетевых Политик

```bash
kubectl apply -f default-deny-ingress.yaml
kubectl apply -f non-admin-api-allow.yaml
kubectl apply -f admin-api-allow.yaml
kubectl get networkpolicy
```

-----

### 3\. Проверка Изоляции

```bash
kubectl run tester-front --rm -i -t --image=alpine --labels role=front-end -- sh
```

Внутри тестового пода:

```bash
/ # wget -qO- --timeout=2 http://back-end-api-app
# Ожидаемый результат: HTTP 200 OK (Трафик разрешен)
```

```bash
/ # wget -qO- --timeout=2 http://admin-back-end-api-app
# Ожидаемый результат: Тайм-аут (Tрафик запрещен политикой)
```

```bash
/ # exit
# для выхода из пода
```
