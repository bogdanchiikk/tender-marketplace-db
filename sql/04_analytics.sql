-- Два аналитических запроса для мониторинга госзакупок.

-- ---------------------------------------------------------------------------
-- 1. Топ-3 компании по сумме выигранных тендеров за прошлый календарный месяц
-- Выигрыш = сумма ставок-победителей по лотам, подведённым в прошлом месяце.
-- Группировка по юрлицу исполнителя (companies), не по отдельному лоту.
-- ---------------------------------------------------------------------------
WITH period AS (
    SELECT
        date_trunc('month', now()) - INTERVAL '1 month' AS period_from,
        date_trunc('month', now())                      AS period_to
),
won_lots AS (
    SELECT
        co.id                         AS company_id,
        co.inn,
        co.name                       AS company_name,
        b.amount                      AS win_amount,
        l.id                          AS lot_id,
        t.id                          AS tender_id
    FROM bids b
    JOIN lots l        ON l.id = b.lot_id
    JOIN tenders t     ON t.id = l.tender_id
    JOIN contractors c ON c.id = b.contractor_id
    JOIN companies co  ON co.id = c.company_id
    CROSS JOIN period p
    WHERE b.status = 'winner'
      AND l.status = 'awarded'
      AND l.awarded_at >= p.period_from
      AND l.awarded_at <  p.period_to
)
SELECT
    company_id,
    inn,
    company_name,
    COUNT(DISTINCT tender_id) AS tenders_won,
    COUNT(lot_id)             AS lots_won,
    SUM(win_amount)           AS won_sum
FROM won_lots
GROUP BY company_id, inn, company_name
ORDER BY won_sum DESC, tenders_won DESC, company_id
LIMIT 3;


-- ---------------------------------------------------------------------------
-- 2. Заказчики: экономия относительно НМЦК и конкуренция по лотам за 90 дней
-- Экономия лота = nmck − цена победителя.
-- Конкуренция = среднее число ставок на лот и доля лотов с ≥ 2 ставками.
-- ---------------------------------------------------------------------------
WITH awarded AS (
    SELECT
        t.customer_id,
        l.id              AS lot_id,
        l.nmck,
        b.amount          AS winner_amount,
        (l.nmck - b.amount) AS savings
    FROM lots l
    JOIN tenders t ON t.id = l.tender_id
    JOIN bids b    ON b.lot_id = l.id AND b.status = 'winner'
    WHERE l.status = 'awarded'
      AND l.awarded_at >= now() - INTERVAL '90 days'
      AND l.awarded_at <  now()
),
competition AS (
    SELECT
        a.lot_id,
        COUNT(b.id) AS bid_count
    FROM awarded a
    JOIN bids b ON b.lot_id = a.lot_id
    WHERE b.status IN ('submitted', 'winner', 'loser', 'rejected')
    GROUP BY a.lot_id
)
SELECT
    co.id                         AS customer_id,
    co.inn,
    co.name                       AS customer_name,
    COUNT(a.lot_id)               AS awarded_lots,
    ROUND(SUM(a.nmck), 2)         AS nmck_sum,
    ROUND(SUM(a.winner_amount), 2) AS paid_sum,
    ROUND(SUM(a.savings), 2)      AS savings_sum,
    ROUND(
        100.0 * SUM(a.savings) / NULLIF(SUM(a.nmck), 0),
        2
    )                             AS savings_pct,
    ROUND(AVG(c.bid_count), 2)    AS avg_bids_per_lot,
    ROUND(
        100.0 * AVG((c.bid_count >= 2)::INT),
        2
    )                             AS lots_with_competition_pct
FROM awarded a
JOIN competition c ON c.lot_id = a.lot_id
JOIN companies co  ON co.id = a.customer_id
GROUP BY co.id, co.inn, co.name
HAVING COUNT(a.lot_id) > 0
ORDER BY savings_sum DESC, awarded_lots DESC, customer_id;
