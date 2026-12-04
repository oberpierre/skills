# tracking

**Branch:** `feature/tracking`
**Issue:** #1

A shipped order's message links the carrier's tracking page.

## Slices

| Slice | Behaviour | Acceptance test | Blocked by | Status | Note | Issue |
|---|---|---|---|---|---|---|
| S1 | A shipped order's message ends with its tracking link when the order has one | `test_a_shipped_order_message_links_its_tracking_page`, through `on_order_shipped` | none | done | | #2 |
| S2 | The carrier's page opens from the link in a real shipped order | manual: ship a test parcel and see its tracking link open the carrier's page | none | todo | | #3 |
| S3 | The tracking link survives a carrier that rewrites it | manual: ship a test parcel with a carrier that rewrites links and see the tracking page still open | S2 | todo | | #4 |

## Decision log

- `on_order_shipped` takes the tracking link as an optional keyword argument, `tracking_url`, defaulting to none.
