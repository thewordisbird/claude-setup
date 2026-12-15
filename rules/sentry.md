# Sentry

## What Sentry receives
- Sentry receives only errors that no code expected.
- Do not send cancellations or timeouts to Sentry.
- A step that retries reports once, on its last attempt.

## Known and unknown
- An error is known only when the code names it: a throw with a named type, or a catch that tests for one specific failure.
- A catch that takes every error does not make the error known. The error stays unknown.
- A catch that takes known and unknown errors has one branch for each.

## Where each error goes
- Log a known error at error level. Alerts on known errors belong in Axiom, not Sentry.
- An unknown error reaches Sentry through one shared mechanism. Do not call Sentry by hand in job code.
- A catch that takes every error throws the error again, or the shared mechanism reports it.

## Moving a known error out of Sentry
- Do the steps in this order: add the error log, add the Axiom monitor, remove the Sentry call.
- The Axiom monitor is necessary only when a person acts on that Sentry report today.
