| Роль (Role Name) | Права роли (Permissions) | Группы пользователей (User Groups) |
| :--- | :--- | :--- |
| **`propdev-viewer`** | `GET, LIST, WATCH` на Pods, Deployments, Services, ConfigMaps, Ingresses. (Только просмотр, без доступа к Secrets). | `propdev:viewers`, `propdev:analysts`, `propdev:qa` |
| **`propdev-developer`** | `GET, LIST, WATCH, CREATE, DELETE, UPDATE, PATCH` на Pods, Deployments, Services, ConfigMaps, Ingresses, PVCs. (CRUD на рабочие ресурсы). | `team-a:dev`, `team-b:dev`, `propdev:devops` |
| **`propdev-secrets-reader`** | `GET, LIST, WATCH` на **Secrets**. (Привилегированное право). | `propdev:ops`, `propdev:security`, `propdev:sre` |
| **`propdev-cluster-admin`** | `*` (все действия) на все ресурсы (`*`) в кластере. (Полный доступ к настройке кластера). | `propdev:sre`, `propdev:admins` |

---

```bash
./initusers.sh
```

```bash
kubectl create namespace propdevelopment
```

```bash
kubectl apply -f create_roles.yaml
```

```bash
 kubectl apply -f bind_users.yaml
```



## Команды для проверки RBAC в Kubernetes

### 1\. Проверка создания пользователей и аутентификации

Проверяем, что объекты `CertificateSigningRequest` (CSR) были созданы и одобрены, и что они содержат правильную информацию о группе.

Проверка статуса запросов CSR:

```bash
kubectl get csr
```

Проверка, что группа пользователя (`O=Organization`) правильно закодирована в CSR:

```bash
kubectl describe csr dev-user
```

Проверка локально сгенерированных файлов ключей и запросов:

```bash
ls *.key *.csr
```

-----

### 2\. Проверка объектов RBAC (Роли и Привязки)

Проверяем наличие всех созданных объектов ролевой модели.

Проверка Namespace-scoped ролей (`Role`):

```bash
kubectl get role -n propdevelopment
```

Проверка глобальной роли (`ClusterRole`):

```bash
kubectl get clusterrole propdev-cluster-admin
```

Проверка Namespace-scoped привязок (`RoleBinding`):

```bash
kubectl get rolebinding -n propdevelopment
```

Проверка глобальной привязки (`ClusterRoleBinding`):

```bash
kubectl get clusterrolebinding cluster-admin-binding
```

-----

## 3\. Тестирование авторизации (Проверка прав доступа)

Используйте команду `kubectl auth can-i` с обязательным указанием флага `--as=<пользователь>`, чтобы имитировать запросы от имени групп.

### Тест 1: Разработчик (Группа `team-a:dev`)

Имитируем пользователя `dev-user`, который входит в группу `team-a:dev`. Проверяем, что разработчик может управлять ресурсами, но **не имеет** доступа к секретам.

```bash
# Проверка права на создание пода (CRUD-право, Ожидаемый результат: yes)
kubectl auth can-i create pod -n propdevelopment --as=dev-user --as-group=team-a:dev
```

```bash
# Проверка права на просмотр секрета (Право отсутствует, Ожидаемый результат: no)
kubectl auth can-i get secrets -n propdevelopment --as=dev-user --as-group=team-a:dev
```

### Тест 2: Оператор / ИБ (Группа `propdev:ops`)

Имитируем пользователя, который входит только в группу `propdev:ops`. Поскольку мы не создавали отдельного пользователя для этой группы, используем фиктивное имя, например, `ops-test`.

```bash
# Проверка права на просмотр секрета (Право дано через RoleBinding, Ожидаемый результат: yes)
kubectl auth can-i get secrets -n propdevelopment --as=ops-test --as-group=propdev:ops
```

```bash
# Проверка права на создание пода (Нет права на CRUD, Ожидаемый результат: no)
kubectl auth can-i create pod -n propdevelopment --as=ops-test --as-group=propdev:ops
```

### Тест 3: Администратор (Группа `propdev:admins`)

Имитируем пользователя `admin-user`, который входит в глобальную группу `propdev:admins`. Проверяем глобальный доступ.

```bash
# Проверка права на создание Namespace (глобальное право)
# Ожидаемый результат: yes
kubectl auth can-i create namespace --as=admin-user --as-group=propdev:admins
```