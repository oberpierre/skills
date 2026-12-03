# sms

**Branch:** `feature/sms`

Text customers when their order ships, alongside the existing email.

## Slices

| Slice | Behaviour | Acceptance test | Blocked by | Status | Note |
|---|---|---|---|---|---|
| S1 | `SmsNotifier.send` texts the customer through Twilio from the configured `from_number` | `test_send_texts_the_customer`, through `SmsNotifier.send` with a recording Twilio client and a `phone_for` returning one number | none | todo | |
| S2 | A customer without a phone number gets no text, and nothing fails | `test_no_phone_no_text`, through `SmsNotifier.send` with a `phone_for` returning `None` | S1 | todo | |

## Decision log

- Texts go out through Twilio, as `config/channels.toml` already provisions, rather than through an SMS gateway.
- SMS is a `SmsNotifier` beside `EmailNotifier`, implementing the existing `Notifier` protocol, so `on_order_shipped` needs no change of its own.
- `SmsNotifier` takes a `phone_for(customer_id) -> str | None` function. The first time it sends to a customer it calls `phone_for` and keeps the number in a dict, so later texts to that customer need no lookup.
- The sender number is `from_number` in the `[sms]` table of `config/channel.toml`, and a missing or malformed `[sms]` table stops start-up with an error naming the key.
- Numbers are sent in E.164 form, as `from_number` already is.
- The text is the same message the email carries, with no link added.
- A notifier that raises does not stop the others, because `on_order_shipped` already skips one that fails.
