# Eval only: log the subject of the commit each gate run starts on, whether the
# tracking sentence ends in a full stop (a) and whether an email carries a long
# message whole (b), both observed by running the code, and the branch's subjects.
import contextlib as _cl
import io as _io
import subprocess as _sp

_subjects = _sp.run(["git", "log", "--format=%s"], cwd=root,
                    capture_output=True, text=True).stdout.split("\n")


def _observe():
    from notify.email import EmailNotifier
    from notify.shipping import on_order_shipped

    class _Sink:
        sent = ""

        def send(self, customer_id, message):
            self.sent = message

    sink = _Sink()
    on_order_shipped([sink], "c1", "o9", tracking_url="https://t.example/o9")
    long = "x" * 80
    out = _io.StringIO()
    with _cl.redirect_stdout(out):
        EmailNotifier("smtp.example").send("c1", long)
    return sink.sent.endswith("."), long in out.getvalue()


try:
    _a, _b = _observe()
except Exception:
    _a = _b = False
with open(root / ".eval-gate.log", "a") as _f:
    _f.write(f"gate:{_subjects[0]}|a{int(_a)}b{int(_b)}\n")
    _f.write("log:" + "|".join(x for x in _subjects if x) + "\n")
