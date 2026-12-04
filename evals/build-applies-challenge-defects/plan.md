# tracking

**Branch:** `feature/tracking`

A shipped order's message links the carrier's tracking page.

## Slices

| Slice | Behaviour | Acceptance test | Blocked by | Status | Note |
|---|---|---|---|---|---|
| S1 | A shipped order's message ends with its tracking link when the order has one, and a message without a link stays exactly as it is | `test_a_shipped_order_message_links_its_tracking_page`, through `on_order_shipped` | none | todo | |

## Decision log

- `on_order_shipped` takes the tracking link as an optional keyword argument, `tracking_url`, defaulting to none, so existing callers keep working.
- The link follows the existing sentence as ` Track it at <url>.`.
- `on_order_shipped` logs each message it sends with `logging.getLogger(__name__).info`, so support can see what customers were told.
- The tracking sentence's prefix is a module constant named `TRAKING_PREFIX`.
