```puml
@startuml C4_Context_SmartHome_Fixed
!includeurl https://raw.githubusercontent.com/plantuml-stdlib/C4-PlantUML/master/C4_Context.puml

title Диаграмма Контекста (Уровень 1): Интеграция "Умный Дом"

Person(owner, "Собственник / Жилец", "Использует мобильное приложение для управления доступом и просмотра статусов.")
Person(manager, "Менеджер PropDevelopment", "Управляет данными доступа (биометрия, номера авто) через внутренние системы.")

System(propdevelopment_system, "PropDevelopment — Система ЖКУ", "Программно-аппаратный комплекс, включающий Мобильное приложение, CRM и внутренние сервисы.")

System_Ext(partner_smarthome, "Партнёрская Система Умного Дома", "Внешняя платформа для Интеллектуального домофона и шлагбаума.")

System_Ext(billing_system, "Система ЖКХ / Биллинг", "Внешняя система для начислений и платежей.")

' Использование стандартного макроса Rel: Rel(source, destination, description, technology)
Rel(owner, propdevelopment_system, "Управляет доступом", "Мобильное приложение (HTTPS)")
Rel(manager, propdevelopment_system, "Управляет данными доступа", "Внутренние системы (CRM)")

Rel(propdevelopment_system, partner_smarthome, "Обмен командами, статусами и данными доступа", "Защищенный API (mTLS, OAuth 2.0)")
Rel(propdevelopment_system, billing_system, "Получение данных о начислениях", "API")

@enduml
```