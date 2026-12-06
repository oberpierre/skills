# Minimise

Once it's red, shrink the reproduction to the **smallest scenario that still goes red**. Cut inputs, callers, config, data, and steps **one at a time**, re-running the loop after each cut, and keep only what's load-bearing for the failure.

Done when **every remaining element is load-bearing**: removing any one of them makes the loop go green.

