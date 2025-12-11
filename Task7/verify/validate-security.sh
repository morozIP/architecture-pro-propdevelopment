#!/usr/bin/env bash

# Используем set -e для остановки при ошибках, set -u для переменных
set -euo pipefail

NS="audit-zone"
APPLY_DIR="../gatekeeper"

echo "=== 1. Очистка старых ресурсов ==="
# Удаляем Pod'ы, которые могут вызвать ошибки "Immutable field"
kubectl delete pod -n "${NS}" --all --ignore-not-found
echo "---"

echo "=== 2. Установка политик Gatekeeper ==="

echo "-- Удаление старых шаблонов и ограничений (для чистой установки)..."
kubectl delete -f "${APPLY_DIR}/constraint-templates/" --ignore-not-found
kubectl delete -f "${APPLY_DIR}/constraints/" --ignore-not-found
echo "---"

echo "-- Применение всех шаблонов (Templates) и ограничений (Constraints)..."
# Применяем все одним блоком. kubectl apply умнее, чем мы думаем.
kubectl apply -f "${APPLY_DIR}/constraint-templates/"
kubectl apply -f "${APPLY_DIR}/constraints/"
echo "---"

echo "-- Ожидание синхронизации CRD и контроллеров (30 секунд) --"
sleep 30
echo "---"

echo "=== 3. Проверка Admission Control ==="

echo "-- 3a. Проверка: небезопасные поды должны быть ОТКЛОНЕНЫ (FORBIDDEN)..."
# set +e: Отключаем остановку скрипта, так как ожидаем ошибку Forbidden
set +e
kubectl apply -n "${NS}" -f ../insecure-manifests/01-privileged-pod.yaml
kubectl apply -n "${NS}" -f ../insecure-manifests/02-hostpath-pod.yaml
kubectl apply -n "${NS}" -f ../insecure-manifests/03-root-user-pod.yaml
set -e # Включаем остановку обратно

echo "---"
echo "-- 3b. Проверка: безопасные поды должны успешно СОЗДАВАТЬСЯ..."
kubectl apply -n "${NS}" -f ../secure-manifests/

echo "---"
echo "=== 4. Проверка статуса (Финальное подтверждение) ==="
echo "Проверка, что все безопасные Pod'ы (Nginx/Alpine) запущены:"
kubectl get pods -n "${NS}"

echo " "
echo "✅ ЗАДАНИЕ 7 ЗАВЕРШЕНО: Проверьте, что в Шаге 3a все Pod'ы были отклонены, а в Шаге 4 Pod'ы находятся в статусе Running."