# Тендерная площадка — схема PostgreSQL

Решение **задания 4**: архитектура БД мониторинга госзакупок (компании, тендеры, лоты, ставки, исполнители), внешние ключи, индексы и два аналитических запроса.

Подробная логика и алгоритм — в [SOLUTION.md](SOLUTION.md). Лицензия — [MIT](LICENSE).

## Состав

| Файл | Назначение |
| --- | --- |
| `sql/01_schema.sql` | Таблицы, CHECK, FK |
| `sql/02_indexes.sql` | Индексы под JOIN и аналитику |
| `sql/03_seed.sql` | Демо-данные, чтобы запросы что-то возвращали |
| `sql/04_analytics.sql` | Два сложных запроса из ТЗ |

## Запуск

```sql
CREATE DATABASE tender_marketplace;
```

```bash
psql -d tender_marketplace -v ON_ERROR_STOP=1 -f sql/01_schema.sql
psql -d tender_marketplace -v ON_ERROR_STOP=1 -f sql/02_indexes.sql
psql -d tender_marketplace -v ON_ERROR_STOP=1 -f sql/03_seed.sql
psql -d tender_marketplace -v ON_ERROR_STOP=1 -f sql/04_analytics.sql
```

Ожидаемый результат на сиде:

1. Топ-3 исполнителей за прошлый месяц — три компании с ненулевыми суммами выигрышей.
2. Рейтинг заказчиков по экономии — агрегаты по завершённым лотам за 90 дней.
