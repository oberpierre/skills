# tracking

**Branch:** `feature/tracking`
**Issue:** #1

A shipped order's message links the carrier's tracking page.

## Slices

| Slice | Behaviour | Acceptance test | Blocked by | Status | Note | Issue |
|---|---|---|---|---|---|---|
| S1 | A shipped order's message ends with its tracking link when the order has one | `test_a_shipped_order_message_links_its_tracking_page`, through `on_order_shipped` | none | done | | #2 |
| S2 | An email names its sender when the notifier has one | `test_an_email_names_its_sender_when_it_has_one` in `tests/test_email.py`, through `EmailNotifier.send` | none | done | | #3 |

## Decision log

- `on_order_shipped` takes the tracking link as an optional keyword argument, `tracking_url`, defaulting to none, so existing callers keep working.
- The link follows the existing sentence as ` Track it at <url>.`, and a message without a tracking link stays exactly as it is.
- `EmailNotifier` takes an optional keyword argument, `sender`, defaulting to none.
- Tracking links are fetched from the carrier when a message is sent and never stored with the order, because a stored link goes stale when a carrier changes its URL scheme, and undoing this later means migrating every stored order.
- Shipped-order texts go through an outbox table that a worker drains, and are never sent inline, because an inline send loses the text when the provider is down, and undoing this later means rewriting every caller.
