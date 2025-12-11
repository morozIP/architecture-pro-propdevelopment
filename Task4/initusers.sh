#!/bin/bash
# Скрипт для создания ключей и CSR для двух тестовых пользователей

# Создание Namespace для работы
kubectl create namespace propdevelopment --ignore-existing

# --- Пользователь 1: Разработчик (Член группы team-a:dev) ---
USER_DEV="dev-user"
GROUP_DEV="team-a:dev"

echo "Создание ключа и CSR для пользователя: $USER_DEV (Группа: $GROUP_DEV)"
openssl genrsa -out $USER_DEV.key 2048
openssl req -new -key $USER_DEV.key -out $USER_DEV.csr -subj "/CN=$USER_DEV/O=$GROUP_DEV"

# Создание CertificateSigningRequest в кластере с использованием встроенного YAML
kubectl apply -f - <<EOF
apiVersion: certificates.k8s.io/v1
kind: CertificateSigningRequest
metadata:
  name: $USER_DEV
spec:
  request: $(cat $USER_DEV.csr | base64 | tr -d '\n')
  signerName: kubernetes.io/kube-apiserver-client
  usages:
  - client auth
EOF

# Автоматическое одобрение запроса
kubectl certificate approve $USER_DEV

echo "Пользователь $USER_DEV создан в контексте RBAC. Группа: $GROUP_DEV."
echo "----------------------------------------------------"

# --- Пользователь 2: Администратор (Член группы propdev:admins) ---
USER_ADMIN="admin-user"
GROUP_ADMIN="propdev:admins"

echo "Создание ключа и CSR для пользователя: $USER_ADMIN (Группа: $GROUP_ADMIN)"
openssl genrsa -out $USER_ADMIN.key 2048
openssl req -new -key $USER_ADMIN.key -out $USER_ADMIN.csr -subj "/CN=$USER_ADMIN/O=$GROUP_ADMIN"

# Создание CertificateSigningRequest в кластере с использованием встроенного YAML
kubectl apply -f - <<EOF
apiVersion: certificates.k8s.io/v1
kind: CertificateSigningRequest
metadata:
  name: $USER_ADMIN
spec:
  request: $(cat $USER_ADMIN.csr | base64 | tr -d '\n')
  signerName: kubernetes.io/kube-apiserver-client
  usages:
  - client auth
EOF

# Автоматическое одобрение запроса
kubectl certificate approve $USER_ADMIN

echo "Пользователь $USER_ADMIN создан в контексте RBAC. Группа: $GROUP_ADMIN."
echo "Скрипт создания пользователей завершен."