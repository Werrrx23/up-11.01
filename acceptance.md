# Протокол приёмочных испытаний (УП 11.01)

| Код | Действие | Ожидаемый результат | Фактический результат | Статус | Подтверждение |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **A01** | Сверка ER-диаграммы и словаря данных с системным каталогом БД | Полное совпадение таблиц, полей, типов и связей | Совпадает (6 таблиц в схеме `service_center`) | PASS | `design/erd.png`, `design/data_dictionary.md` |
| **A02** | Выполнение `01_create_database.sql` и `02_schema.sql` на чистом сервере | Создана БД `service_center_db`, схема `service_center` и 6 таблиц | Создано без ошибок | PASS | `sql/01_create_database.sql`, `sql/02_schema.sql` |
| **A03** | Попытка вставки заказа с несуществующим `device_id = 9999` | Отказ по нарушению внешнего ключа (`FOREIGN KEY`) | `ERROR: insert or update on table "orders" violates foreign key constraint "orders_device_id_fkey"` | PASS | Временный тест (очищен) |
| **A04** | Вставка дубликата телефона клиента, отрицательной цены услуги и завершённого заказа без `actual_end_date` | Отказы по ограничениям `UNIQUE` и `CHECK` | Получены ошибки `duplicate key value violates unique constraint` и `violates check constraint` | PASS | Временный тест (очищен) |
