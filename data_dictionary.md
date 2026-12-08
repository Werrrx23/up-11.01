# Словарь данных БД сервисного центра (`service_center`)

## 1. `clients` (Клиенты)
Хранит контактную информацию клиентов сервисного центра.
* `client_id` — `SERIAL`, `PK`, `NOT NULL`: Уникальный идентификатор клиента.
* `full_name` — `VARCHAR(150)`, `NOT NULL`: ФИО клиента.
* `phone` — `VARCHAR(20)`, `NOT NULL`, `UNIQUE`: Контактный номер телефона.
* `email` — `VARCHAR(100)`, `NULL`, `UNIQUE`: Электронная почта клиента.
* `created_at` — `TIMESTAMP`, `NOT NULL`, `DEFAULT CURRENT_TIMESTAMP`: Дата и время регистрации клиента.

## 2. `devices` (Устройства)
Хранит сведения об устройствах, принадлежащих клиентам (связь 1:N с `clients`).
* `device_id` — `SERIAL`, `PK`, `NOT NULL`: Уникальный идентификатор устройства.
* `client_id` — `INT`, `FK -> clients(client_id)`, `NOT NULL` (`ON DELETE RESTRICT`): Владелец устройства.
* `device_type` — `VARCHAR(50)`, `NOT NULL`: Тип техники (смартфон, ноутбук, ПК и т.д.).
* `brand` — `VARCHAR(50)`, `NOT NULL`: Производитель.
* `model` — `VARCHAR(100)`, `NOT NULL`: Модель устройства.
* `serial_number` — `VARCHAR(100)`, `NOT NULL`, `UNIQUE`: Серийный номер или IMEI.

## 3. `employees` (Сотрудники)
Справочник мастеров и приёмщиков сервисного центра.
* `employee_id` — `SERIAL`, `PK`, `NOT NULL`: Уникальный идентификатор сотрудника.
* `full_name` — `VARCHAR(150)`, `NOT NULL`: ФИО сотрудника.
* `position` — `VARCHAR(100)`, `NOT NULL`: Должность.
* `phone` — `VARCHAR(20)`, `NOT NULL`, `UNIQUE`: Рабочий телефон.
* `is_active` — `BOOLEAN`, `NOT NULL`, `DEFAULT TRUE`: Признак действующего сотрудника.

## 4. `services` (Каталог услуг)
Справочник типовых работ и их актуального прайса.
* `service_id` — `SERIAL`, `PK`, `NOT NULL`: Уникальный идентификатор услуги.
* `service_name` — `VARCHAR(200)`, `NOT NULL`, `UNIQUE`: Наименование услуги.
* `current_price` — `NUMERIC(10,2)`, `NOT NULL`, `CHECK (current_price >= 0)`: Текущая цена услуги.

## 5. `orders` (Заказы на ремонт)
Учёт заявок на ремонт конкретного устройства (связи 1:N с `devices` и `employees`).
* `order_id` — `SERIAL`, `PK`, `NOT NULL`: Номер заказа.
* `device_id` — `INT`, `FK -> devices(device_id)`, `NOT NULL` (`ON DELETE RESTRICT`): Ремонтируемое устройство.
* `employee_id` — `INT`, `FK -> employees(employee_id)`, `NOT NULL` (`ON DELETE RESTRICT`): Ответственный сотрудник.
* `accepted_date` — `DATE`, `NOT NULL`, `DEFAULT CURRENT_DATE`: Дата приёма в ремонт.
* `planned_end_date` — `DATE`, `NULL`, `CHECK (>= accepted_date)`: Плановая дата готовности.
* `actual_end_date` — `DATE`, `NULL`: Фактическая дата выдачи/завершения.
* `status` — `VARCHAR(20)`, `NOT NULL`, `DEFAULT 'accepted'`: Статус (`accepted`, `in_progress`, `completed`, `cancelled`).
* `problem_description` — `TEXT`, `NOT NULL`: Описание неисправности со слов клиента.

## 6. `order_items` (Позиции заказа)
Таблица-связка (M:N между `orders` и `services`), фиксирующая состав и цену работ на момент заказа.
* `order_item_id` — `SERIAL`, `PK`, `NOT NULL`: Уникальный идентификатор позиции.
* `order_id` — `INT`, `FK -> orders(order_id)`, `NOT NULL` (`ON DELETE CASCADE`): Ссылка на заказ.
* `service_id` — `INT`, `FK -> services(service_id)`, `NOT NULL` (`ON DELETE RESTRICT`): Ссылка на услугу.
* `quantity` — `INT`, `NOT NULL`, `DEFAULT 1`, `CHECK (quantity > 0)`: Количество единиц услуги.
* `unit_price` — `NUMERIC(10,2)`, `NOT NULL`, `CHECK (unit_price >= 0)`: Цена за единицу на момент оформления заказа.
