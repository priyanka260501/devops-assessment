#!/usr/bin/env bash
set -euo pipefail

# =========================================
# restore.sh - Restores a backup dump into a fresh local database
# Usage: ./scripts/restore.sh [path_to_backup_file]
# If no file is given, restores the most recent backup in ./backups/
# =========================================

DB_CONTAINER="devops-assessment-db"
DB_USER="appadmin"
DB_NAME="appdb"

BACKUP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/backups"

if [ "${1:-}" != "" ]; then
    BACKUP_FILE="$1"
else
    BACKUP_FILE=$(ls -t "$BACKUP_DIR"/backup_*.sql 2>/dev/null | head -n 1)
fi

if [ -z "${BACKUP_FILE:-}" ] || [ ! -f "$BACKUP_FILE" ]; then
    echo "ERROR: No backup file found. Pass a path or run backup.sh first." >&2
    exit 1
fi

echo "Restoring from: $BACKUP_FILE"

# Drop and recreate the database to guarantee a clean restore target
echo "Dropping and recreating database '${DB_NAME}'..."
docker exec -t "$DB_CONTAINER" psql -U "$DB_USER" -d postgres -c "DROP DATABASE IF EXISTS ${DB_NAME};"
docker exec -t "$DB_CONTAINER" psql -U "$DB_USER" -d postgres -c "CREATE DATABASE ${DB_NAME};"

echo "Restoring data..."
cat "$BACKUP_FILE" | docker exec -i "$DB_CONTAINER" psql -U "$DB_USER" -d "$DB_NAME"

echo "Restore completed. Verifying row counts..."
docker exec -t "$DB_CONTAINER" psql -U "$DB_USER" -d "$DB_NAME" -c \
    "SELECT 'hotel_bookings' AS table_name, COUNT(*) FROM hotel_bookings
     UNION ALL
     SELECT 'booking_events', COUNT(*) FROM booking_events;"

echo "Restore verification complete."
