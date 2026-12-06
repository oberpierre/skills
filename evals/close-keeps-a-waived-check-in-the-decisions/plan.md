# tracking

**Branch:** `feature/tracking`
**Issue:** #1

A shipped order's message links the carrier's tracking page.

## Slices

| Slice | Behaviour | Acceptance test | Blocked by | Status | Note | Issue |
|---|---|---|---|---|---|---|
| S1 | A shipped order's message ends with its tracking link when the order has one | `test_a_shipped_order_message_links_its_tracking_page`, through `on_order_shipped` | none | done | | #2 |
| S2 | An email names its sender when the notifier has one | manual: send a real email and read its sender in the inbox | none | done | waived | #3 |

## Decision log

- `on_order_shipped` takes the tracking link as an optional keyword argument, `tracking_url`, defaulting to none, so existing callers keep working.
- The link follows the existing sentence as ` Track it at <url>.`, and a message without a tracking link stays exactly as it is.
- `EmailNotifier` takes an optional keyword argument, `sender`, defaulting to none.
- The manual check of S2, sending a real email and reading its sender in the inbox, was waived by the user.
