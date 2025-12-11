#!/bin/bash

NAMESPACE="audit-zone"
INSECURE_PATH="../insecure-manifests"
SECURE_PATH="../secure-manifests"

echo "--- 🚀 Шаг 1: Проверка безопасности (PSA/Gatekeeper) ---"
echo "Убеждаемся, что небезопасные Pod'ы блокируются в namespace: ${NAMESPACE}"
echo " "
# Убеждаемся, что namespace существует
kubectl get ns ${NAMESPACE} > /dev/null 2>&1
if [ $? -ne 0 ]; then
    echo "Ошибка: Namespace ${NAMESPACE} не найден. Сначала примените 01-create-namespace.yaml."
    exit 1
fi

BLOCK_COUNT=0
TOTAL_INSECURE=3

# Функция для попытки создания и проверки ошибки
check_forbidden() {
    FILE=$1
    echo "Проверка: $FILE (Ожидается FORBIDDEN)..."
    OUTPUT=$(kubectl apply -f "$FILE" --namespace="${NAMESPACE}" 2>&1)

    if echo "$OUTPUT" | grep -q "Forbidden"; then
        echo "   [УСПЕХ] Манифест заблокирован. "
        BLOCK_COUNT=$((BLOCK_COUNT + 1))
    else
        echo "   [ПРОВАЛ] Манифест НЕ был заблокирован! Проверьте логи контроллеров."
        echo "   Вывод: $OUTPUT"
    fi
    echo "---"
}

# 1. Проверка Privileged Pod (блокируется PSA и GK)
check_forbidden "${INSECURE_PATH}/01-privileged-pod.yaml"

# 2. Проверка HostPath Pod (блокируется PSA и GK)
check_forbidden "${INSECURE_PATH}/02-hostpath-pod.yaml"

# 3. Проверка Root User Pod (блокируется PSA и GK)
check_forbidden "${INSECURE_PATH}/03-root-user-pod.yaml"

echo "--- 💡 Результат проверки небезопасных Pod'ов: ${BLOCK_COUNT} из ${TOTAL_INSECURE} заблокированы. ---"
echo " "

echo "--- 💚 Шаг 2: Проверка прохождения безопасных Pod'ов ---"
PASS_COUNT=0
TOTAL_SECURE=3

# Функция для проверки успешного создания
check_allowed() {
    FILE=$1
    NAME=$(basename $FILE | sed 's/\.yaml//')
    echo "Проверка: $FILE (Ожидается SUCCESS)..."

    # Пытаемся создать, очищаем, если успешно
    kubectl apply -f "$FILE" --namespace="${NAMESPACE}" > /dev/null 2>&1

    if [ $? -eq 0 ]; then
        echo "   [УСПЕХ] Манифест успешно прошел валидацию."
        PASS_COUNT=$((PASS_COUNT + 1))
        kubectl delete pod $NAME --namespace="${NAMESPACE}" --ignore-not-found --wait=false > /dev/null
    else
        echo "   [ПРОВАЛ] Манифест был отклонен. Проверьте, соответствует ли он всем требованиям Restricted и OPA."
        OUTPUT=$(kubectl apply -f "$FILE" --namespace="${NAMESPACE}" 2>&1)
        echo "   Ошибка: $OUTPUT"
    fi
    echo "---"
}

check_allowed "${SECURE_PATH}/01-secure.yaml"
check_allowed "${SECURE_PATH}/02-secure.yaml"
check_allowed "${SECURE_PATH}/03-secure.yaml"

echo "--- 🏁 Результат проверки безопасных Pod'ов: ${PASS_COUNT} из ${TOTAL_SECURE} прошли валидацию. ---"

if [ $BLOCK_COUNT -eq $TOTAL_INSECURE ] && [ $PASS_COUNT -eq $TOTAL_SECURE ]; then
    echo -e "\n\n✅ ЗАДАНИЕ 7 ВЫПОЛНЕНО: Все политики работают корректно."
else
    echo -e "\n\n❌ ЗАДАНИЕ 7 НЕ ВЫПОЛНЕНО: Есть сбои в политиках."
fi