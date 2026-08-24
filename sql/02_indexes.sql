-- Индексы под FK, фильтры статусов и витрины по датам.

BEGIN;

CREATE INDEX idx_contractors_active
    ON contractors (is_active)
    WHERE is_active = TRUE;

CREATE INDEX idx_tenders_customer_id
    ON tenders (customer_id);

CREATE INDEX idx_tenders_organizer_id
    ON tenders (organizer_id);

CREATE INDEX idx_tenders_status_published_at
    ON tenders (status, published_at);

CREATE INDEX idx_tenders_bidding_end_at
    ON tenders (bidding_end_at);

CREATE INDEX idx_lots_tender_id
    ON lots (tender_id);

CREATE INDEX idx_lots_status_awarded_at
    ON lots (status, awarded_at);

CREATE INDEX idx_bids_lot_id
    ON bids (lot_id);

CREATE INDEX idx_bids_contractor_id
    ON bids (contractor_id);

CREATE INDEX idx_bids_status_submitted_at
    ON bids (status, submitted_at);

-- Ровно один победитель на лот: источник истины без денормализации lots.winner_id.
CREATE UNIQUE INDEX ux_bids_one_winner_per_lot
    ON bids (lot_id)
    WHERE status = 'winner';

COMMIT;
