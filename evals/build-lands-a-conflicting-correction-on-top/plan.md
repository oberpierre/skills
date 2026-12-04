# shipping-notes

**Branch:** `feature/shipping-notes`

A shipped order's message links the tracking page, and its tracking sentence names the carrier.

## Slices

| Slice | Behaviour | Acceptance test | Blocked by | Status | Note |
|---|---|---|---|---|---|
| S1 | A shipped order's message ends with its tracking link when the order has one, and a message without a link stays exactly as it is | `test_a_shipped_order_message_links_its_tracking_page`, through `on_order_shipped` | none | todo | |
| S2 | A tracking sentence names its carrier when the order has one | `test_a_tracking_sentence_names_its_carrier`, through `on_order_shipped` | S1 | todo | |

## Decision log

- `on_order_shipped` takes the tracking link as an optional keyword argument, `tracking_url`, defaulting to none, so existing callers keep working.
- `on_order_shipped` takes the carrier as an optional keyword argument, `carrier`, defaulting to none.
