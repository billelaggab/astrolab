# Data and Storage

## 1. Principles

- Core calculations do not depend on persistence.
- No account or backend is required.
- Store only data needed for history and settings.
- Persistence failures must not crash successful calculations.
- Presentation code must not access SQLite or SharedPreferences directly.

## 2. History Storage

Use SQLite for calculation history.

Suggested initial schema:

```sql
CREATE TABLE history_entries (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  expression TEXT NOT NULL,
  result_text TEXT NOT NULL,
  result_value REAL,
  angle_mode TEXT NOT NULL,
  created_at INTEGER NOT NULL
);
```

Field notes:

- `expression` stores a restorable expression or a documented canonical representation.
- `result_text` stores the displayed result.
- `result_value` is optional and stores the finite numeric result when appropriate.
- `angle_mode` is `deg` or `rad`.
- `created_at` stores UTC epoch milliseconds.

Add indexes only when justified by the query patterns or measured performance.

## 3. History Behavior

- Insert a history entry only after a successful equals operation.
- Do not save live previews.
- Display the newest entries first by default.
- Keep at most the latest 200 entries unless requirements change.
- Support individual deletion and clear-all.
- Confirm destructive clear-all actions.
- Restoring an entry must not automatically create a duplicate history record.
- Preserve the angle mode used for each calculation.

## 4. Database Versions

Start with database schema version 1.

For each incompatible schema change:

1. Increment the database version.
2. Add a migration.
3. Preserve existing data where practical.
4. Add migration tests or documented verification.
5. Update this document.

## 5. Settings Storage

SharedPreferences may store:

| Setting | Example |
|---|---|
| Theme mode | `system`, `light`, `dark` |
| Locale | `system`, `en`, `ar` |
| Angle mode | `deg`, `rad` |
| Haptics | Boolean |
| Display precision | Validated integer, if implemented |

Centralize setting keys and apply safe defaults for missing or invalid values.

Do not store calculation history in SharedPreferences.

## 6. Privacy and Lifecycle

History and settings are stored locally by the application. Provide an action to clear history.

Review Android backup behavior before public release and document the final behavior. V1 has no analytics or remote data transmission.

## 7. Persistence Errors

If saving a history entry fails:

- Keep the successful calculation visible.
- Avoid silently duplicating entries through uncontrolled retries.
- Show a non-blocking message if appropriate.
- Do not display raw technical exception details.