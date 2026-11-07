-- G2-INC3: one vendor must not have two menu items with the same name.
-- Duplicates are merged first: past order lines are re-pointed to the oldest
-- copy so sales history is kept and the sales report shows one row per item.
UPDATE order_item oi
SET item_id = k.keep_id
FROM (
    SELECT item_id,
           MIN(item_id) OVER (PARTITION BY vendor_id, item_name) AS keep_id
    FROM menu_item
) k
WHERE oi.item_id = k.item_id AND k.item_id <> k.keep_id;

DELETE FROM menu_item m
USING menu_item d
WHERE m.vendor_id = d.vendor_id
  AND m.item_name = d.item_name
  AND m.item_id > d.item_id;

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'uq_menu_item_vendor_name') THEN
        ALTER TABLE menu_item
            ADD CONSTRAINT uq_menu_item_vendor_name UNIQUE (vendor_id, item_name);
    END IF;
END
$$;
