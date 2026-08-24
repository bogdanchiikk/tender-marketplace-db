-- Демо-данные: прошлый календарный месяц и окно 90 дней, чтобы оба запроса
-- возвращали непустой результат.

BEGIN;

INSERT INTO companies (id, inn, kpp, name, legal_address, company_type) VALUES
    (1,  '7701234567', '770101001', 'ГБУ «Городские закупки»',     'Москва',           'customer'),
    (2,  '7801987654', '780101001', 'ГУП «Северные поставки»',     'Санкт-Петербург',  'customer'),
    (3,  '5401123456', '540101001', 'АО «СибЗаказ»',               'Новосибирск',      'customer'),
    (4,  '7703555123', '770301001', 'ООО «Оператор торгов»',       'Москва',           'organizer'),
    (5,  '7704001111', '770401001', 'ООО «Альфа Строй»',           'Москва',           'both'),
    (6,  '7704002222', '770401002', 'ООО «Бета ИТ»',               'Москва',           'both'),
    (7,  '7704003333', '770401003', 'ООО «Гамма Сервис»',          'Казань',           'both'),
    (8,  '7704004444', '770401004', 'ООО «Дельта Логистика»',      'Екатеринбург',     'both'),
    (9,  '7704005555', '770401005', 'ООО «Эпсилон Клининг»',       'Москва',           'both'),
    (10, '7704006666', '770401006', 'ИП Орлов А.В.',               'Тула',             'both');

SELECT setval('companies_id_seq', (SELECT MAX(id) FROM companies));

INSERT INTO contractors (id, company_id, display_name, rating, is_active, accreditation_valid_until) VALUES
    (1, 5,  'Альфа Строй',       4.70, TRUE, CURRENT_DATE + 180),
    (2, 6,  'Бета ИТ',           4.40, TRUE, CURRENT_DATE + 90),
    (3, 7,  'Гамма Сервис',      4.10, TRUE, CURRENT_DATE + 365),
    (4, 8,  'Дельта Логистика',  3.90, TRUE, CURRENT_DATE + 60),
    (5, 9,  'Эпсилон Клининг',   4.00, TRUE, CURRENT_DATE + 30),
    (6, 10, 'ИП Орлов А.В.',     3.50, TRUE, CURRENT_DATE + 120);

SELECT setval('contractors_id_seq', (SELECT MAX(id) FROM contractors));

-- Даты относительно now(): лоты прошлого месяца и текущего окна 90 дней.
INSERT INTO tenders (
    id, customer_id, organizer_id, registry_number, title, fz_type, status, published_at, bidding_end_at
) VALUES
    (1, 1, 4, '001-ФЗ-44', 'Поставка серверов',              '44-FZ',  'completed',
        date_trunc('month', now()) - INTERVAL '2 months' + INTERVAL '3 days',
        date_trunc('month', now()) - INTERVAL '1 month' - INTERVAL '10 days'),
    (2, 1, 4, '002-ФЗ-44', 'Разработка портала закупок',     '44-FZ',  'completed',
        date_trunc('month', now()) - INTERVAL '2 months' + INTERVAL '5 days',
        date_trunc('month', now()) - INTERVAL '1 month' - INTERVAL '8 days'),
    (3, 2, 4, '003-ФЗ-223', 'Клининг административных зданий','223-FZ', 'completed',
        date_trunc('month', now()) - INTERVAL '40 days',
        date_trunc('month', now()) - INTERVAL '20 days'),
    (4, 3, 4, '004-ФЗ-44', 'Логистика складских остатков',   '44-FZ',  'completed',
        date_trunc('month', now()) - INTERVAL '50 days',
        date_trunc('month', now()) - INTERVAL '25 days'),
    (5, 2, 4, '005-ФЗ-44', 'Сопровождение 1С',                '44-FZ',  'bidding',
        now() - INTERVAL '5 days',
        now() + INTERVAL '10 days');

SELECT setval('tenders_id_seq', (SELECT MAX(id) FROM tenders));

INSERT INTO lots (id, tender_id, lot_number, title, nmck, status, awarded_at) VALUES
    (1, 1, 1, 'Серверы x86',                 5000000.00, 'awarded', date_trunc('month', now()) - INTERVAL '1 month' + INTERVAL '2 days'),
    (2, 1, 2, 'СХД и СКС',                   3000000.00, 'awarded', date_trunc('month', now()) - INTERVAL '1 month' + INTERVAL '3 days'),
    (3, 2, 1, 'Backend и интеграции',        8000000.00, 'awarded', date_trunc('month', now()) - INTERVAL '1 month' + INTERVAL '5 days'),
    (4, 3, 1, 'Ежедневная уборка',           1200000.00, 'awarded', date_trunc('month', now()) - INTERVAL '15 days'),
    (5, 4, 1, 'Магистральные перевозки',     4500000.00, 'awarded', date_trunc('month', now()) - INTERVAL '18 days'),
    (6, 5, 1, 'Лицензии и работы',           900000.00,  'open',    NULL);

SELECT setval('lots_id_seq', (SELECT MAX(id) FROM lots));

INSERT INTO bids (lot_id, contractor_id, amount, status, submitted_at) VALUES
    -- Лот 1: победитель Альфа (прошлый месяц)
    (1, 1, 4100000.00, 'winner', date_trunc('month', now()) - INTERVAL '1 month' - INTERVAL '5 days'),
    (1, 2, 4300000.00, 'loser',  date_trunc('month', now()) - INTERVAL '1 month' - INTERVAL '5 days'),
    (1, 3, 4600000.00, 'loser',  date_trunc('month', now()) - INTERVAL '1 month' - INTERVAL '4 days'),
    -- Лот 2: победитель Бета
    (2, 2, 2500000.00, 'winner', date_trunc('month', now()) - INTERVAL '1 month' - INTERVAL '4 days'),
    (2, 1, 2700000.00, 'loser',  date_trunc('month', now()) - INTERVAL '1 month' - INTERVAL '4 days'),
    -- Лот 3: победитель Альфа (крупный контракт)
    (3, 1, 7200000.00, 'winner', date_trunc('month', now()) - INTERVAL '1 month' - INTERVAL '3 days'),
    (3, 2, 7400000.00, 'loser',  date_trunc('month', now()) - INTERVAL '1 month' - INTERVAL '3 days'),
    (3, 6, 7800000.00, 'loser',  date_trunc('month', now()) - INTERVAL '1 month' - INTERVAL '2 days'),
    -- Лот 4: победитель Эпсилон (текущее окно 90 дней)
    (4, 5,  980000.00, 'winner', now() - INTERVAL '22 days'),
    (4, 3, 1050000.00, 'loser',  now() - INTERVAL '22 days'),
    -- Лот 5: победитель Дельта
    (5, 4, 3900000.00, 'winner', now() - INTERVAL '26 days'),
    (5, 1, 4100000.00, 'loser',  now() - INTERVAL '26 days'),
    (5, 3, 4200000.00, 'loser',  now() - INTERVAL '25 days'),
    -- Лот 6: активный, победителя нет
    (6, 2,  850000.00, 'submitted', now() - INTERVAL '2 days'),
    (6, 6,  870000.00, 'submitted', now() - INTERVAL '1 day');

COMMIT;
