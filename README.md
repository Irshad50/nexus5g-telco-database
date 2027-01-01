# NEXUS 5G Telco — PostgreSQL Database Guide

**Multi-Platform Guide: Azure VM (PostgreSQL 14) | Docker | Kubernetes (Azure AKS & AWS EKS)**

An enterprise step-by-step guide to provision PostgreSQL, enforce network isolation, and load idempotent schema (`01_schema.sql`) and seed telemetry (`02_seed.sql`) across VMs, Docker, or Kubernetes.

---

## 1. Enterprise Database HLD (Pipeline Delivery & VNet Isolation)

![Database Enterprise HLD](./docs/diagrams/database-hld.png)

*Editable Mermaid Source: [docs/diagrams/database-hld.mmd](./docs/diagrams/database-hld.mmd)*

---

## 2. Enterprise Database LLD (12 Normalized Tables & Relationships)

![Database Enterprise LLD](./docs/diagrams/database-lld.png)

*Editable Mermaid Source: [docs/diagrams/database-lld.mmd](./docs/diagrams/database-lld.mmd)*

---

## 3. Prerequisites & Deployment Options (Choose ONE Track Only)

| Track | Required Prerequisites | Where DB Runs | Agent Needed? |
| :--- | :--- | :--- | :--- |
| **Track 1A: ADO Pipeline -> VM** | `vm-telco-database-dev` up, `telco-database-ssh-sc` created, `Telco_Agent` Online | PostgreSQL 14 inside Azure VM (`10.10.3.10:5432`) | **Yes** (`Telco_Agent`) |
| **Track 1B: Direct SSH -> VM** | `vm-telco-database-dev` up, SSH access (`ssh azureadmin@...`), port `5432` open to `10.10.2.0/24` | PostgreSQL 14 inside Azure VM (`10.10.3.10:5432`) | **No** |
| **Track 2: Docker Container** | Docker Desktop / Engine + Docker Compose v2 | `postgres:16-alpine` container (`:5432`) | **No** |
| **Track 3: Kubernetes (AKS / EKS)** | Running AKS or EKS cluster, `kubectl` connected, Namespace `nexus5g`, StorageClass (`managed-csi` in AKS or `gp3` in EKS) | PostgreSQL `StatefulSet` + PersistentVolumeClaim + `ClusterIP :5432` | **No** |

*(Default seeded RBAC accounts loaded by `02_seed.sql`: `admin / Nexus@2026`, `noc / Noc@2026`, `operator / Operator@2026`, `viewer / Viewer@2026`.)*

---

## Track 1A: Automated Azure DevOps Pipeline -> VM (`Telco_Agent` Required)

> **Why you skip Track 1B completely:** Running `/azure-pipelines.yml` makes `Telco_Agent` SSH into `vm-telco-database-dev`, install PostgreSQL 14, configure `postgresql.conf` + `pg_hba.conf`, create `nexus_app` + `nexus5g`, execute `01_schema.sql` & `02_seed.sql` with `ON_ERROR_STOP=1`, and apply all `GRANT` permissions automatically.

### Step 1: Push `database/` to Your `database` Azure Repo
*(When creating the repo in Azure DevOps, **uncheck "Add a README"** and keep **".gitignore: None"**.)*
```powershell
cd "c:\MY_LAB\telco project\database"
git init
git add .
git commit -m "Add NEXUS 5G PostgreSQL schema, seed and pipeline"
git branch -M main
git remote add origin https://docker-aks-azure-services@dev.azure.com/docker-aks-azure-services/infra_lab/_git/database
git push -u origin main
```

### Step 2: Verify Prerequisites in Azure DevOps
1. `vm-telco-database-dev` is running in `RG-dev`.
2. SSH service connection **`telco-database-ssh-sc`** exists in **Project Settings -> Service connections**.
3. Self-hosted agent **`Telco_Agent`** is **Online** (PostgreSQL is **not** needed on the agent).

### Step 3: Create & Run the Pipeline (`/azure-pipelines.yml`)
1. Go to **Azure DevOps -> Pipelines -> New pipeline -> Azure Repos Git -> `database`**.
2. Choose **Existing Azure Pipelines YAML file** -> **`/azure-pipelines.yml`** -> **Continue -> Run**.
3. Once both stages succeed, skip Track 1B and move to [../backend/README.md](../backend/README.md).

---

## Track 1B: Direct Manual Setup on Azure VM (No Agent Needed)

> **Why no Agent is needed:** You SSH directly into `vm-telco-database-dev` and run commands yourself — zero Pipelines or `Telco_Agent` needed.

1. **Step 1 — Confirm Port `5432` Restriction in Azure NSG:** Verify `nsg-telco-database-dev` allows TCP `5432` **only** from `10.10.2.0/24` and TCP `22` for SSH.
2. **Step 2 — Connect to Database VM:**
   ```bash
   ssh azureadmin@<DATABASE_VM_PUBLIC_IP>
   ```
3. **Step 3 — Install Git, PostgreSQL 14 & Contrib:**
   ```bash
   sudo apt update && sudo apt install -y git postgresql postgresql-contrib
   sudo systemctl enable postgresql && sudo systemctl start postgresql
   ```
4. **Step 4 — Configure VNet Listener (`postgresql.conf` & `pg_hba.conf`):**
   ```bash
   PG_CONF_DIR=$(dirname "$(sudo -u postgres psql -tAc 'SHOW config_file' | xargs)")
   sudo sed -i "s/^#*listen_addresses.*/listen_addresses = '*'/" "$PG_CONF_DIR/postgresql.conf"
   sudo grep -q "10.0.0.0/8" "$PG_CONF_DIR/pg_hba.conf" || echo "host all all 10.0.0.0/8 scram-sha-256" | sudo tee -a "$PG_CONF_DIR/pg_hba.conf"
   sudo systemctl restart postgresql
   ```
5. **Step 5 — Create Role `nexus_app` & Database `nexus5g`:**
   ```bash
   sudo -u postgres psql -c "CREATE ROLE nexus_app WITH LOGIN PASSWORD 'Nexus5gDb2026';"
   sudo -u postgres psql -c "CREATE DATABASE nexus5g OWNER nexus_app;"
   sudo -u postgres psql -d nexus5g -c "GRANT ALL PRIVILEGES ON SCHEMA public TO nexus_app;"
   ```
6. **Step 6 — Clone SQL Scripts & Load Schema + Seed Files:**
   ```bash
   sudo mkdir -p /opt/nexus5g/database
   sudo chown -R azureadmin:azureadmin /opt/nexus5g
   git clone https://docker-aks-azure-services@dev.azure.com/docker-aks-azure-services/infra_lab/_git/database /opt/nexus5g/database
   sed -i 's/\r$//' /opt/nexus5g/database/*.sql
   sudo -u postgres psql -d nexus5g -v ON_ERROR_STOP=1 -f /opt/nexus5g/database/01_schema.sql
   sudo -u postgres psql -d nexus5g -v ON_ERROR_STOP=1 -f /opt/nexus5g/database/02_seed.sql
   sudo -u postgres psql -d nexus5g -c "GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO nexus_app;"
   sudo -u postgres psql -d nexus5g -c "GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO nexus_app;"
   ```
7. **Step 7 — Verify Tables & Seeded Users:**
   ```bash
   sudo -u postgres psql -d nexus5g -c "\dt"
   sudo -u postgres psql -d nexus5g -c "SELECT username, role FROM users ORDER BY id;"
   ```

---

## Track 2: Run Database Using Docker

### Option A: Using Repo `docker-compose.yml` (Built-In)
Root [../docker-compose.yml](../docker-compose.yml) mounts `./database/01_schema.sql` and `./database/02_seed.sql` into `/docker-entrypoint-initdb.d/` on `postgres:16-alpine` automatically:
```powershell
cd "c:\MY_LAB\telco project"
docker compose up -d postgres
docker compose exec postgres psql -U nexus_app -d nexus5g -c "\dt"
```

### Option B: Standalone PostgreSQL Container (Testing Without Compose)
```bash
docker run -d --name nexus5g-db \
  -e POSTGRES_DB=nexus5g \
  -e POSTGRES_USER=nexus_app \
  -e POSTGRES_PASSWORD=Nexus5gDb2026 \
  -v "$(pwd)/01_schema.sql:/docker-entrypoint-initdb.d/01_schema.sql:ro" \
  -v "$(pwd)/02_seed.sql:/docker-entrypoint-initdb.d/02_seed.sql:ro" \
  -p 5432:5432 postgres:16-alpine
```

---

## Track 3: Deploy Database Tier on Kubernetes (Azure AKS & AWS EKS)

*(In Kubernetes, PostgreSQL mounts `01_schema.sql` + `02_seed.sql` via a `ConfigMap` so initialization runs automatically on first boot, while data persists on Azure Disk / AWS EBS via a `PersistentVolumeClaim`. For managed enterprise DBs, you can also swap `StatefulSet` for **Azure Database for PostgreSQL Flexible Server** or **AWS RDS PostgreSQL**.)*

### Step 1: Create Namespace, Secrets & SQL ConfigMap
*(Run from the `database/` folder in Git Bash / Linux terminal, or replace `\` with `` ` `` in PowerShell:)*
```bash
cd "c:\MY_LAB\telco project\database"
kubectl create namespace nexus5g --dry-run=client -o yaml | kubectl apply -f -

kubectl create secret generic nexus5g-secrets -n nexus5g \
  --from-literal=POSTGRES_DB=nexus5g \
  --from-literal=POSTGRES_USER=nexus_app \
  --from-literal=POSTGRES_PASSWORD=Nexus5gDb2026 \
  --from-literal=DATABASE_URL=postgresql://nexus_app:Nexus5gDb2026@nexus5g-db.nexus5g.svc.cluster.local:5432/nexus5g \
  --from-literal=JWT_SECRET=nexus5g-k8s-prod-jwt-secret-2026 \
  --dry-run=client -o yaml | kubectl apply -f -

kubectl create configmap nexus5g-db-init -n nexus5g \
  --from-file=01_schema.sql \
  --from-file=02_seed.sql \
  --dry-run=client -o yaml | kubectl apply -f -
```

### Step 2: Deploy PostgreSQL `StatefulSet` & `ClusterIP` Service (`k8s-database.yaml`)
Create `k8s-database.yaml` and run `kubectl apply -f k8s-database.yaml`:
```yaml
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: nexus5g-db
  namespace: nexus5g
spec:
  serviceName: nexus5g-db
  replicas: 1
  selector:
    matchLabels:
      app: nexus5g-db
  template:
    metadata:
      labels:
        app: nexus5g-db
    spec:
      containers:
        - name: postgres
          image: postgres:16-alpine
          ports:
            - containerPort: 5432
          envFrom:
            - secretRef:
                name: nexus5g-secrets
          env:
            - name: PGDATA
              value: /var/lib/postgresql/data/pgdata
          volumeMounts:
            - name: pgdata
              mountPath: /var/lib/postgresql/data
            - name: init-sql
              mountPath: /docker-entrypoint-initdb.d
          readinessProbe:
            exec:
              command: ["pg_isready", "-U", "nexus_app", "-d", "nexus5g"]
            initialDelaySeconds: 10
            periodSeconds: 5
      volumes:
        - name: init-sql
          configMap:
            name: nexus5g-db-init
  volumeClaimTemplates:
    - metadata:
        name: pgdata
      spec:
        accessModes: ["ReadWriteOnce"]
        # Azure AKS uses default "managed-csi"; AWS EKS uses "gp2" / "gp3" (omit storageClassName to use cluster default)
        resources:
          requests:
            storage: 10Gi
---
apiVersion: v1
kind: Service
metadata:
  name: nexus5g-db
  namespace: nexus5g
spec:
  selector:
    app: nexus5g-db
  ports:
    - port: 5432
      targetPort: 5432
```

### Step 3: Verify Pod & Seeded Data
```bash
kubectl rollout status statefulset/nexus5g-db -n nexus5g
kubectl exec -n nexus5g statefulset/nexus5g-db -- psql -U nexus_app -d nexus5g -c "\dt"
```

**Next Step:** Deploy the Backend API -> [../backend/README.md](../backend/README.md).
