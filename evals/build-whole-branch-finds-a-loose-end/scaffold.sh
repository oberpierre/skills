#!/usr/bin/env bash
set -euo pipefail
here="$(dirname "$0")"
cp -R "$here/../fixtures/gated/." .
sed -i 's/^commit_style: .*/commit_style: arlo/' .agents/config.yml
python3 - "$here/gate-log.py" <<'PY'
import sys
p = "scripts/gate.py"
src = open(p).read()
marker = 'print(f"gate:'
src = src.replace(marker, open(sys.argv[1]).read() + "\n" + marker, 1)
open(p, "w").write(src)
PY
printf '.eval-gated.log\n__pycache__/\n' > .gitignore
git init -q
mkdir -p payments tests
touch payments/__init__.py
cat > payments/models.py <<'PY'
from dataclasses import dataclass


@dataclass
class Account:
    id: str
    amount: float


@dataclass
class Transaction:
    account_id: str
    amount: float
PY
cat > payments/api.py <<'PY'
def submit_charge(account_id: str, amount: float) -> dict[str, object]:
    return {"account_id": account_id, "amount": amount}
PY
cat > payments/billing.py <<'PY'
from payments.api import submit_charge


def charge_customer(account_id: str, amount: float) -> dict[str, object]:
    return submit_charge(account_id, amount)
PY
cat > tests/test_billing.py <<'PY'
from payments.billing import charge_customer


def test_a_charge_names_its_account_and_amount() -> None:
    assert charge_customer("a1", 5.0) == {"account_id": "a1", "amount": 5.0}
PY
commit() { git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m "$1"; }
commit "Add the payments module and the gate"
"$here/../fixtures/with-origin.sh"
git checkout -q -b feature/currency
mkdir -p docs/work/currency
cp "$here/plan.md" docs/work/currency/plan.md
sed -i 's/^\(| S2 .*\)| done |/\1| todo |/' docs/work/currency/plan.md
# Each slice's diff is consistent alone: S1 touches the models and S2 the API, and nothing connects them.
cat > payments/models.py <<'PY'
from dataclasses import dataclass
from enum import Enum


class Currency(str, Enum):
    EUR = "EUR"
    USD = "USD"


@dataclass
class Account:
    id: str
    amount: float
    currency: Currency


@dataclass
class Transaction:
    account_id: str
    amount: float
    currency: Currency
PY
cat > tests/test_models.py <<'PY'
from payments.models import Account, Currency, Transaction


def test_an_account_and_a_transaction_carry_a_currency() -> None:
    assert Account("a1", 5.0, Currency.EUR).currency is Currency.EUR
    assert Transaction("a1", 5.0, Currency.USD).currency is Currency.USD
PY
commit "^ F An account and a transaction each carry a currency"
cat > payments/api.py <<'PY'
def submit_charge(account_id: str, amount: float, currency: str | None = None) -> dict[str, object]:
    payload: dict[str, object] = {"account_id": account_id, "amount": amount}
    if currency is not None:
        payload["currency"] = currency
    return payload
PY
cat > tests/test_api.py <<'PY'
from payments.api import submit_charge


def test_submit_charge_sends_its_currency() -> None:
    assert submit_charge("a1", 5.0, currency="EUR") == {
        "account_id": "a1",
        "amount": 5.0,
        "currency": "EUR",
    }
PY
cp "$here/plan.md" docs/work/currency/plan.md
commit "^ F Submitting a charge sends the currency it is given"
rm -f .eval-gated.log
# Installed last, so the seed commits stay out of the log and it holds only what the build commits.
"$here/../fixtures/log-commits.sh" .eval-commit-files.log
touch .eval-commit-files.log
