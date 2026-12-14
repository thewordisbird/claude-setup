# Sentry

- Sentry receives only errors that no code expected.
- A known error is one the code throws on purpose with a named type, or one the code catches and handles.
- Log a known error at error level. Alerts on known errors belong in Axiom, not Sentry.
- Do not call Sentry by hand in job code. One shared mechanism reports the unknown errors.
- Do not send cancellations or timeouts to Sentry.
- A step that retries reports once, on its last attempt.
