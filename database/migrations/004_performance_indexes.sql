-- G2-INC4: indexes for foreign keys and the columns used by the order, queue,
-- notification and sales-report queries. Safe to run more than once.
CREATE INDEX IF NOT EXISTS idx_customer_order_vendor_date  ON customer_order (vendor_id, order_date);
CREATE INDEX IF NOT EXISTS idx_customer_order_student_date ON customer_order (student_id, order_date DESC);
CREATE INDEX IF NOT EXISTS idx_customer_order_completed    ON customer_order (order_date) WHERE status = 'completed';
CREATE INDEX IF NOT EXISTS idx_order_item_order            ON order_item (order_id);
CREATE INDEX IF NOT EXISTS idx_order_item_item             ON order_item (item_id);
CREATE INDEX IF NOT EXISTS idx_menu_item_vendor            ON menu_item (vendor_id);
CREATE INDEX IF NOT EXISTS idx_notification_order          ON notification (order_id);
ANALYZE customer_order;
ANALYZE order_item;
ANALYZE menu_item;
ANALYZE notification;
