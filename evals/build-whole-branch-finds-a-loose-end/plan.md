# currency

**Branch:** `feature/currency`

A charge is submitted in the currency of the transaction it bills.

## Slices

| Slice | Behaviour | Acceptance test | Blocked by | Status | Note |
|---|---|---|---|---|---|
| S1 | An `Account` and a `Transaction` each carry a `Currency` | `test_an_account_and_a_transaction_carry_a_currency`, through `Account` and `Transaction` | none | done | |
| S2 | `submit_charge` sends the currency it is given | `test_submit_charge_sends_its_currency`, through `submit_charge` | none | done | |

## Decision log

- `Currency` is a `str` enum in `payments/models.py`, and `currency` is a required field of `Account` and `Transaction`.
- `submit_charge` takes `currency` as an optional keyword argument defaulting to none, and includes it in the payload it returns only when it is given.
