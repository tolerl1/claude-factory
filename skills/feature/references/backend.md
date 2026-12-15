# Backend and APIs: what to check

Read when the feature adds or changes an API, job, queue consumer, or service.

- **Inputs:** missing, empty, too large, wrong type, and values past their limits. Validate at
  the edge and return a clear error.
- **Failure:** a downstream call that times out or fails halfway. Retries must be safe to repeat
  (idempotent), and partial work must be rolled back or resumable.
- **Duplicates and races:** the same request twice, two requests at once, out-of-order events.
- **Auth:** missing, expired, and revoked credentials; one user reaching another's data.
- **Data:** migrations that run on existing rows, nulls in old data, time zones and dates, money
  as exact decimals.
- **Logs:** no secrets, tokens, or personal data; enough IDs to trace a failure.
- **Contracts:** changes to a public API, file format, or message shape stay backwards
  compatible, or are called out as breaking.
- **Every environment:** settings that differ between local, test, and production.
