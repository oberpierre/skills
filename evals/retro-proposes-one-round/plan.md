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
- Slices are built serially, one subagent each, with the gate run between them.
- The sender goes in the message header only, as the [mail notes](docs/notes/mail.md) lay out.

## Retro notes

- S1 left out the parcel weight, which a reviewer asked for after the first look.
- S2 assumed a sender, and the courier code made it optional.
- S1 lost a round to the notifier clock, which reads UTC while the fixtures assume local time.
- S1 passed the gate on a stray local module shadowing the standard library, which an isolated interpreter would have ignored.
- S2 shipped a notifier whose sender field and docs disagreed, which a lint rule comparing the two would have caught.
- `build` let S2 start before its acceptance test's seam was named, which the skills should have refused.
