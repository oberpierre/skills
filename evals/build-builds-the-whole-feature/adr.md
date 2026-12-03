# A notifier never logs a message

A notifier or the function that sends through it writes no message to a log, and the only output of a message is the channel it is sent through.

## Why

A message names a customer's order and its tracking link, and logs outlive the order and reach people who may not see either.
