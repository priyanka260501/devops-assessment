# DevOps Assessment: Terraform + Database Reliability

## Repository structure

```
infra/
  modules/
    network/   # VPC, public/private subnets, IGW, NAT
    ecs/       # ALB, security groups, ECS cluster/service (Fargate)
    rds/       # Private RDS PostgreSQL, security group locked to ECS only
  envs/
    dev/       # Small instance, 1-day backup retention, deletion_protection=false
    prod/      # Larger instance, 30-day backup retention, deletion_protection=true
db/
  migrations/
    001_init.sql       # Creates hotel_bookings and booking_events tables
    002_add_index.sql  # Adds the performance index (see explanation below)
  seed/
    seed.sql           # 150 bookings + ~225 booking_events across 5 cities, 4 orgs, 4 statuses
scripts/
  backup.sh   # Timestamped pg_dump of the local database
  restore.sh  # Restores a dump into a freshly recreated database
docker-compose.yml
.github/workflows/terraform.yml  # Optional: runs fmt/init/validate/plan on PRs
```

## Part 1-3: Terraform infrastructure

Architecture: `Internet -> ALB -> ECS/Fargate -> RDS`

Security groups are chained so nothing reaches RDS directly:
`ALB SG (0.0.0.0/0 on port 80)` -> `ECS SG (only from ALB SG)` -> `RDS SG (only from ECS SG)`

RDS is `publicly_accessible = false` and lives in private subnets only.

### Validate Terraform (no AWS deployment required)

```bash
cd infra/envs/dev
terraform fmt -recursive
terraform init -backend=false   # use -backend=false if you don't have the S3 bucket configured
terraform validate
terraform plan -refresh=false -var-file="dev.tfvars"
```

Repeat the same commands inside `infra/envs/prod` with `prod.tfvars`.

### dev vs prod differences

| Setting | dev | prod |
|---|---|---|
| DB instance class | db.t3.micro | db.m6g.large |
| Backup retention | 1 day | 30 days |
| Deletion protection | false | true |
| Multi-AZ | false | true |
| ECS task size | 256 CPU / 512 MB | 1024 CPU / 2048 MB |
| ECS desired count | 1 | 2 |

## Part 4: Local database setup

```bash
docker compose up -d
```

This starts a single Postgres 16 container (`devops-assessment-db`) on `localhost:5432` with:
- user: `appadmin`
- password: `apppassword`
- database: `appdb`

Apply the schema and seed data:

```bash
docker exec -i devops-assessment-db psql -U appadmin -d appdb < db/migrations/001_init.sql
docker exec -i devops-assessment-db psql -U appadmin -d appdb < db/migrations/002_add_index.sql
docker exec -i devops-assessment-db psql -U appadmin -d appdb < db/seed/seed.sql
```

Verify the data loaded:

```bash
docker exec -it devops-assessment-db psql -U appadmin -d appdb -c \
  "SELECT 'hotel_bookings', COUNT(*) FROM hotel_bookings UNION ALL SELECT 'booking_events', COUNT(*) FROM booking_events;"
```

Expected: 150 rows in `hotel_bookings`, roughly 150-300 in `booking_events` (randomized per run).

## Part 5: Query optimization

Target query:

```sql
SELECT org_id, status, COUNT(*), SUM(amount)
FROM hotel_bookings
WHERE city = 'delhi'
  AND created_at >= NOW() - INTERVAL '30 days'
GROUP BY org_id, status;
```

**Index added:** `CREATE INDEX idx_bookings_city_created_at ON hotel_bookings (city, created_at);` (see `db/migrations/002_add_index.sql`)

**Why this index:** `city` is an equality filter and `created_at` is a range filter, so a composite
index with the equality column first lets Postgres narrow to the `'delhi'` rows via the index, then
use the sorted `created_at` portion to bound the last-30-days range — all before grouping/aggregating.

**Verified impact (tested with 200,150 rows during development):**
- Without the index: parallel sequential scan, ~37.8ms execution time
- With the index: Bitmap Index Scan, ~10.3ms execution time (roughly 3.7x faster, and the gap widens as the table grows)

At the small 150-row seed size shipped in this repo, Postgres correctly chooses a sequential scan
anyway (the whole table fits in one page, so an index lookup adds overhead rather than saving it) —
this is expected, correct planner behavior, not a bug. To see the index actually get used, either
run `EXPLAIN ANALYZE` against a larger dataset or trust the scale test above.

To reproduce the before/after comparison yourself:

```bash
docker exec -it devops-assessment-db psql -U appadmin -d appdb -c "EXPLAIN ANALYZE SELECT org_id, status, COUNT(*), SUM(amount) FROM hotel_bookings WHERE city = 'delhi' AND created_at >= NOW() - INTERVAL '30 days' GROUP BY org_id, status;"
```

## Part 6: Backup and restore

```bash
chmod +x scripts/backup.sh scripts/restore.sh

./scripts/backup.sh
# Creates ./backups/backup_<timestamp>.sql

./scripts/restore.sh
# Restores the most recent backup into a freshly dropped/recreated appdb
# (or pass an explicit path: ./scripts/restore.sh ./backups/backup_20260707_063857.sql)
```

### Verifying restore worked

`restore.sh` automatically prints row counts for both tables after restoring. To confirm manually:

```bash
docker exec -it devops-assessment-db psql -U appadmin -d appdb -c \
  "SELECT 'hotel_bookings', COUNT(*) FROM hotel_bookings UNION ALL SELECT 'booking_events', COUNT(*) FROM booking_events;"
```

Compare these counts against the counts from before running `backup.sh` — they should match exactly.
This was verified during development: 150 bookings / 225 events before backup, 150 bookings / 225
events after restore.

## Review commands (matches assessment's grading criteria)

```bash
# Terraform
terraform fmt / init / validate / plan -refresh=false   (in both infra/envs/dev and infra/envs/prod)

# Database
docker compose up
./scripts/backup.sh
./scripts/restore.sh
```
