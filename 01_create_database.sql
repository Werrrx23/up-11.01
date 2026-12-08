-- Создание базы данных сервисного центра
-- Выполнять от имени пользователя с правом CREATEDB в подключении к базе postgres

CREATE DATABASE service_center_db
    WITH 
    OWNER = CURRENT_USER
    ENCODING = 'UTF8'
    LC_COLLATE = 'ru_RU.UTF-8'
    LC_CTYPE = 'ru_RU.UTF-8'
    TEMPLATE = template0;

COMMENT ON DATABASE service_center_db IS 'База данных сервисного центра по ремонту техники (УП 11.01)';
