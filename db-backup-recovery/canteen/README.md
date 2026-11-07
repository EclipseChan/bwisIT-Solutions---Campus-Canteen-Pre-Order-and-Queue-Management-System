# Canteen database backup (canteen_db)

`backup.ps1` dumps `canteen_db` (name read from `.env`, default `canteen_db`) as `canteen_admin`,
verifies the file with `pg_restore --list`, deletes a failed partial file, and removes dumps older than 14 days.
Keep the backup folder outside the repository.

Run once:

    powershell -NoProfile -File db-backup-recovery\canteen\backup.ps1 -BackupDir "D:\canteen-backups"

Nightly at 02:00 (Windows Task Scheduler, run from an account that can read `.env`):

    schtasks /Create /SC DAILY /ST 02:00 /TN "CanteenNightlyBackup" /TR "powershell -NoProfile -File \"<repo>\db-backup-recovery\canteen\backup.ps1\" -BackupDir \"D:\canteen-backups\""

Check: Task Scheduler "Last Run Result" must be 0x0, and a new `.dump` appears each morning.
Restore test: restore into a new database with `pg_restore -d <new_db> <file>`, never over `canteen_db`.
