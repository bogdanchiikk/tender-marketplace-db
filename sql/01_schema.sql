-- Схема «Тендерная площадка»: сущности, ограничения, внешние ключи.
-- PostgreSQL 14+.

BEGIN;

CREATE TABLE companies (
    id              BIGSERIAL PRIMARY KEY,
    inn             VARCHAR(12) NOT NULL,
    kpp             VARCHAR(9),
    name            TEXT NOT NULL,
    legal_address   TEXT,
    company_type    TEXT NOT NULL,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT companies_inn_format CHECK (inn ~ '^[0-9]{10}$' OR inn ~ '^[0-9]{12}$'),
    CONSTRAINT companies_type_check CHECK (company_type IN ('customer', 'organizer', 'both')),
    CONSTRAINT companies_inn_unique UNIQUE (inn)
);

COMMENT ON TABLE companies IS 'Юридические лица: заказчики, организаторы торгов, а также юрлица исполнителей.';
COMMENT ON COLUMN companies.inn IS 'ИНН: 10 цифр (юрлицо) или 12 (ИП).';

CREATE TABLE contractors (
    id                         BIGSERIAL PRIMARY KEY,
    company_id                 BIGINT NOT NULL,
    display_name               TEXT NOT NULL,
    rating                     NUMERIC(3, 2),
    is_active                  BOOLEAN NOT NULL DEFAULT TRUE,
    accreditation_valid_until  DATE,
    created_at                 TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT contractors_company_fk
        FOREIGN KEY (company_id) REFERENCES companies (id) ON DELETE RESTRICT,
    CONSTRAINT contractors_company_unique UNIQUE (company_id),
    CONSTRAINT contractors_rating_range CHECK (rating IS NULL OR (rating >= 0 AND rating <= 5))
);

COMMENT ON TABLE contractors IS 'Профиль исполнителя: участие в торгах, рейтинг, аккредитация.';

CREATE TABLE tenders (
    id                BIGSERIAL PRIMARY KEY,
    customer_id       BIGINT NOT NULL,
    organizer_id      BIGINT,
    registry_number   VARCHAR(32) NOT NULL,
    title             TEXT NOT NULL,
    fz_type           TEXT NOT NULL,
    status            TEXT NOT NULL,
    published_at      TIMESTAMPTZ,
    bidding_end_at    TIMESTAMPTZ,
    created_at        TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT tenders_customer_fk
        FOREIGN KEY (customer_id) REFERENCES companies (id) ON DELETE RESTRICT,
    CONSTRAINT tenders_organizer_fk
        FOREIGN KEY (organizer_id) REFERENCES companies (id) ON DELETE RESTRICT,
    CONSTRAINT tenders_registry_unique UNIQUE (registry_number),
    CONSTRAINT tenders_fz_check CHECK (fz_type IN ('44-FZ', '223-FZ')),
    CONSTRAINT tenders_status_check CHECK (
        status IN ('draft', 'published', 'bidding', 'completed', 'cancelled')
    ),
    CONSTRAINT tenders_dates_check CHECK (
        bidding_end_at IS NULL OR published_at IS NULL OR bidding_end_at >= published_at
    )
);

COMMENT ON TABLE tenders IS 'Извещение о закупке (тендер) с привязкой к заказчику.';

CREATE TABLE lots (
    id           BIGSERIAL PRIMARY KEY,
    tender_id    BIGINT NOT NULL,
    lot_number   INTEGER NOT NULL,
    title        TEXT NOT NULL,
    nmck         NUMERIC(18, 2) NOT NULL,
    currency     CHAR(3) NOT NULL DEFAULT 'RUB',
    status       TEXT NOT NULL,
    awarded_at   TIMESTAMPTZ,
    CONSTRAINT lots_tender_fk
        FOREIGN KEY (tender_id) REFERENCES tenders (id) ON DELETE CASCADE,
    CONSTRAINT lots_number_positive CHECK (lot_number > 0),
    CONSTRAINT lots_nmck_positive CHECK (nmck > 0),
    CONSTRAINT lots_status_check CHECK (
        status IN ('open', 'awarded', 'failed', 'cancelled')
    ),
    CONSTRAINT lots_awarded_requires_date CHECK (
        status <> 'awarded' OR awarded_at IS NOT NULL
    ),
    CONSTRAINT lots_tender_number_unique UNIQUE (tender_id, lot_number)
);

COMMENT ON TABLE lots IS 'Лот внутри извещения: отдельная НМЦК и свой исход.';
COMMENT ON COLUMN lots.nmck IS 'Начальная (максимальная) цена контракта.';

CREATE TABLE bids (
    id             BIGSERIAL PRIMARY KEY,
    lot_id         BIGINT NOT NULL,
    contractor_id  BIGINT NOT NULL,
    amount         NUMERIC(18, 2) NOT NULL,
    status         TEXT NOT NULL,
    submitted_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
    comment        TEXT,
    CONSTRAINT bids_lot_fk
        FOREIGN KEY (lot_id) REFERENCES lots (id) ON DELETE CASCADE,
    CONSTRAINT bids_contractor_fk
        FOREIGN KEY (contractor_id) REFERENCES contractors (id) ON DELETE RESTRICT,
    CONSTRAINT bids_amount_positive CHECK (amount > 0),
    CONSTRAINT bids_status_check CHECK (
        status IN ('submitted', 'withdrawn', 'rejected', 'winner', 'loser')
    ),
    CONSTRAINT bids_lot_contractor_unique UNIQUE (lot_id, contractor_id)
);

COMMENT ON TABLE bids IS 'Ставка исполнителя на лот. Победитель — status = winner.';

COMMIT;
