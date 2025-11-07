# SystemAdministration

This repository serves as a central stash of lightweight scripts and cron helpers the team uses to manage day‑to‑day system administration tasks across lab servers. All directories and filenames follow `snake_case` for clarity.

## Repo Layout
- `scripts/` – execution-ready utilities grouped by domain.
  - `storage_management/` – storage permission sync and scratch cleanup helpers.
  - `utility/` – reserved for general-purpose helpers (add as needed).
- `cron_jobs/` – `.cron` snippets ready to drop into system/user crontabs (e.g., `storage_tasks.cron`).

## Usage
1. Clone or pull the repository onto the target host (`git clone git@github.com:.../SystemAdministration.git`).
2. Review the script you intend to run (e.g., `scripts/storage_management/ch_group_script.sh`) and adjust any environment‑specific variables.
3. Execute scripts directly with your preferred shell, or copy the desired cron snippet from `cron_jobs/` into your user or system crontab (e.g., `crontab cron_jobs/storage_tasks.cron` for review before deployment).

Please keep scripts idempotent where possible, include a short comment header describing purpose/params, and submit changes through the usual review channel so the rest of the team stays in sync.
