# NEXUS 5G Telco — PostgreSQL Database Guide

**Multi-Platform Guide: Azure VM (PostgreSQL 14) | Standalone Docker (`Dockerfile` + `docker-compose.yml`) | Kubernetes (`k8s/database.yaml`)**

A step-by-step guide to deploy PostgreSQL, enforce private network isolation, and load idempotent schema (`01_schema.sql`) and seed data (`02_seed.sql`) across VMs, Docker, or Azure AKS.

---

## 1. Enterprise Database HLD (Pipeline Delivery & VNet Isolation)

![Database Enterprise HLD](./docs/diagrams/database-hld.png)

*Editable Mermaid Source: [docs/diagrams/database-hld.mmd](./docs/diagrams/database-hld.mmd)*

---

## 2. Enterprise Database LLD (12 Normalized Tables & Relationships)

![Database Enterprise LLD](./docs/diagrams/database-lld.png)

*Editable Mermaid Source: [docs/diagrams/database-lld.mmd](./docs/diagrams/database-lld.mmd)*

---

## 3. Repository Files & Prerequisites

- `01_schema.sql` & `02_seed.sql` — 12 relational tables & idempotent seed data (`ON CONFLICT DO NOTHING`)
- `Dockerfile` & `docker-compose.yml` — Self-contained `postgres:16-alpine` database image with schema + seed baked in
- `k8s/database.yaml` — Kubernetes `Namespace`, `Secret`, `StatefulSet` (`10Gi` PVC), and `ClusterIP :5432` Service
- `azure-pipelines.yml` — Automated Azure DevOps VM deployment pipeline

*(Default seeded RBAC accounts: `admin / Nexus@2026`, `noc / Noc@2026`, `operator / Operator@2026`, `viewer / Viewer@2026`.)*

---

## Track 1A: Azure VM via Azure DevOps Pipeline (`Telco_Agent` Required)

1. Push this `database/` folder to Azure Repos (`database`), unchecking **"Add a README"**.
2. Verify `vm-telco-database-dev` is running, **`telco-database-ssh-sc`** exists in ADO Project Settings, and **`Telco_Agent`** is Online.
3. Run **`/azure-pipelines.yml`** in Azure DevOps -> installs PostgreSQL 14, sets `listen_addresses = '*'`, opens `10.0.0.0/8` `scram-sha-256`, creates `nexus_app` + `nexus5g`, and runs `01_schema.sql` & `02_seed.sql`.

---

## Track 1B: Direct Manual Setup on Azure VM (No Agent Needed)

### Step 1: Confirm Port `5432` Restriction in Azure NSG
Verify `nsg-telco-database-dev` allows TCP `5432` **only** from `10.10.2.0/24` (Backend subnet) and TCP `22` for SSH.

### Step 2: Connect to the Database VM
```bash
ssh azureadmin@<DATABASE_VM_PUBLIC_IP>
```

### Step 3: Install Git & PostgreSQL 14
```bash
sudo apt update && sudo apt install -y git postgresql postgresql-contrib
sudo systemctl enable postgresql && sudo systemctl start postgresql
```

### Step 4: Configure VNet Listener (`postgresql.conf` & `pg_hba.conf`)
```bash
PG_CONF_DIR=$(dirname "$(sudo -u postgres psql -tAc 'SHOW config_file' | xargs)")
sudo sed -i "s/^#*listen_addresses.*/listen_addresses = '*'/" "$PG_CONF_DIR/postgresql.conf"
sudo grep -q "10.0.0.0/8" "$PG_CONF_DIR/pg_hba.conf" || echo "host all all 10.0.0.0/8 scram-sha-256" | sudo tee -a "$PG_CONF_DIR/pg_hba.conf"
sudo systemctl restart postgresql
```

### Step 5: Create Role `nexus_app` & Database `nexus5g`
```bash
sudo -u postgres psql -c "CREATE ROLE nexus_app WITH LOGIN PASSWORD 'Nexus5gDb2026';"
sudo -u postgres psql -c "CREATE DATABASE nexus5g OWNER nexus_app;"
sudo -u postgres psql -d nexus5g -c "GRANT ALL PRIVILEGES ON SCHEMA public TO nexus_app;"
```

### Step 6: Clone Repository & Load Schema + Seed Files
```bash
sudo mkdir -p /opt/nexus5g/database
sudo chown -R azureadmin:azureadmin /opt/nexus5g
git clone https://github.com/Irshad50/nexus5g-telco-database.git /opt/nexus5g/database
sed -i 's/\r$//' /opt/nexus5g/database/*.sql
sudo -u postgres psql -d nexus5g -v ON_ERROR_STOP=1 -f /opt/nexus5g/database/01_schema.sql
sudo -u postgres psql -d nexus5g -v ON_ERROR_STOP=1 -f /opt/nexus5g/database/02_seed.sql
sudo -u postgres psql -d nexus5g -c "GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO nexus_app;"
sudo -u postgres psql -d nexus5g -c "GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO nexus_app;"
```

### Step 7: Verify Tables & Seeded Users
```bash
sudo -u postgres psql -d nexus5g -c "\dt"
sudo -u postgres psql -d nexus5g -c "SELECT username, role FROM users ORDER BY id;"
```

---

## Track 2: Run Database Using Docker (Step-by-Step Guide)

![NEXUS 5G Database Docker and AKS Workflow](./docs/diagrams/database-docker-k8s.png)

*Editable Mermaid Source: [docs/diagrams/database-docker-k8s.mmd](./docs/diagrams/database-docker-k8s.mmd)*

Follow these 10 simple steps in order inside the cloned `nexus5g-telco-database` folder so there is zero confusion:

```bash
# 0. Clone repository and enter folder
git clone https://github.com/Irshad50/nexus5g-telco-database.git
cd nexus5g-telco-database
```
*Why we use this:* Downloads the PostgreSQL `Dockerfile`, `01_schema.sql`, and `02_seed.sql` files onto your machine and moves inside the project folder.

```bash
# 1. Build image
docker build -t nexus5g-database:v1 .
```
*Why we use this:* Reads the `Dockerfile` and packs PostgreSQL 16 + schema + seed SQL scripts into one reusable local image named `nexus5g-database:v1`.

```bash
# 2. List images
docker images
```
*Why we use this:* Lists every Docker image stored on your machine so you can verify `nexus5g-database:v1` was created cleanly.

```bash
# 3. Run container
docker run -d --name nexus5g-db -e POSTGRES_DB=nexus5g -e POSTGRES_USER=nexus_app -e POSTGRES_PASSWORD=Nexus5gDb2026 -p 5432:5432 nexus5g-database:v1
```
*Why we use this:* Starts the database in the background (`-d`), sets the database name and user credentials, loads all 12 tables automatically, and opens port `5432`.

```bash
# 4. Check containers
docker ps
docker ps -a
```
*Why we use this:* `docker ps` shows only running containers; `docker ps -a` shows every container (including stopped or failed ones) so you can check container status.

```bash
# 5. Enter container (or verify seeded tables)
docker exec -it nexus5g-db sh
docker exec -it nexus5g-db psql -U nexus_app -d nexus5g -c "\dt"
docker exec -it nexus5g-db psql -U nexus_app -d nexus5g -c "SELECT username, role FROM users ORDER BY id;"
```
*Why we use this:* `sh` opens an interactive shell inside the running Alpine database container (`exit` to leave), while `psql` lets you verify all 12 tables and 4 users directly.

```bash
# 6. Check logs
docker logs nexus5g-db
```
*Why we use this:* Shows PostgreSQL startup and SQL seed logs so you can confirm `database system is ready to accept connections` or catch any error.

```bash
# 7. Stop and remove
docker stop nexus5g-db
docker rm nexus5g-db
```
*Why we use this:* Stops the running database container cleanly (`stop`) and deletes the old container (`rm`) when you want a fresh restart or cleanup.

```bash
# 8. Tag image
docker tag nexus5g-database:v1 YOUR_USERNAME/nexus5g-database:v1
docker tag nexus5g-database:v1 nexustelcoacr.azurecr.io/nexus5g-database:v1
```
*Why we use this:* Renames the local image with your Docker Hub username or Azure ACR registry address so Docker knows where to push it.

```bash
# 9. Login and push
docker login
docker push YOUR_USERNAME/nexus5g-database:v1
# For Azure ACR (AKS deployment):
az acr login --name nexustelcoacr
docker push nexustelcoacr.azurecr.io/nexus5g-database:v1
```
*Why we use this:* Signs in to Docker Hub (or Azure ACR) and uploads your built database image to the remote registry for team sharing or AKS deployment.

```bash
# 10. Pull on another server
docker pull YOUR_USERNAME/nexus5g-database:v1
```
*Why we use this:* Downloads the exact ready-made database image onto another VM, server, or Kubernetes node without rebuilding from source files.

*(For AWS ECR instead of Azure ACR, log in with `aws ecr get-login-password` and tag `<AWS_ACCOUNT_ID>.dkr.ecr.<REGION>.amazonaws.com/nexus5g-database:v1`.)*

### Quick Shortcut Using Docker Compose (Automates Steps 1, 3, and 7)
```bash
docker compose up --build -d
docker compose down -v
```
*Why we use this:* Reads `docker-compose.yml` to build and start PostgreSQL with a persistent data volume in one command (`up`), and cleanly stops/resets everything (`down -v`).

---

## Track 3: Deploy Database Tier on Kubernetes (Azure AKS / AWS EKS)

*(This repository includes `k8s/database.yaml` with `Namespace`, `Secret`, `StatefulSet` using `nexus5g-database:v1`, `PGDATA=/var/lib/postgresql/data/pgdata` so cloud PVC `lost+found` never blocks `initdb`, `10Gi` PVC, CPU/memory limits, and `ClusterIP :5432` Service.)*

### Step 1: Apply Database Manifest
```bash
kubectl apply -f k8s/database.yaml
```

### Step 2: Wait for Database Pod & Verify Seeded Tables
```bash
kubectl rollout status statefulset/nexus5g-db -n nexus5g
kubectl exec -n nexus5g statefulset/nexus5g-db -- psql -U nexus_app -d nexus5g -c "\dt"
```

**Next Step:** Deploy the Backend API -> [../backend/README.md](../backend/README.md).
