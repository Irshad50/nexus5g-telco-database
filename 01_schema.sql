-- NEXUS 5G | Network Operations Platform Schema (PostgreSQL 14+)

CREATE TABLE IF NOT EXISTS users (
    id SERIAL PRIMARY KEY,
    username VARCHAR(64) UNIQUE NOT NULL,
    full_name VARCHAR(120) NOT NULL,
    email VARCHAR(160) UNIQUE NOT NULL,
    role VARCHAR(32) NOT NULL CHECK (role IN ('Admin', 'NOC', 'Operator', 'Viewer')),
    password_hash TEXT NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS clusters (
    id VARCHAR(32) PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    region VARCHAR(80) NOT NULL,
    state_name VARCHAR(80) NOT NULL,
    latitude DOUBLE PRECISION NOT NULL,
    longitude DOUBLE PRECISION NOT NULL,
    total_sites INTEGER NOT NULL,
    online_sites INTEGER NOT NULL,
    offline_sites INTEGER NOT NULL,
    degraded_sites INTEGER NOT NULL DEFAULT 0,
    sites_4g INTEGER NOT NULL DEFAULT 0,
    sites_5g INTEGER NOT NULL DEFAULT 0,
    sites_hybrid INTEGER NOT NULL DEFAULT 0,
    status VARCHAR(24) NOT NULL CHECK (status IN ('Online', 'Offline', 'Degraded'))
);

CREATE TABLE IF NOT EXISTS sites (
    id VARCHAR(32) PRIMARY KEY,
    cluster_id VARCHAR(32) NOT NULL REFERENCES clusters(id) ON DELETE CASCADE,
    name VARCHAR(120) NOT NULL,
    technology VARCHAR(64) NOT NULL,
    site_type VARCHAR(40) NOT NULL,
    location_name VARCHAR(120) NOT NULL,
    latitude DOUBLE PRECISION NOT NULL,
    longitude DOUBLE PRECISION NOT NULL,
    tower_height_m INTEGER NOT NULL,
    status VARCHAR(24) NOT NULL CHECK (status IN ('ONLINE', 'OFFLINE', 'DEGRADED')),
    ran_health NUMERIC(5,2) NOT NULL,
    transmission_health NUMERIC(5,2) NOT NULL,
    infra_health NUMERIC(5,2) NOT NULL,
    power_health NUMERIC(5,2) NOT NULL,
    environment_health NUMERIC(5,2) NOT NULL,
    core_connectivity NUMERIC(5,2) NOT NULL
);

CREATE TABLE IF NOT EXISTS sectors (
    id SERIAL PRIMARY KEY,
    site_id VARCHAR(32) NOT NULL REFERENCES sites(id) ON DELETE CASCADE,
    sector_name VARCHAR(24) NOT NULL,
    azimuth_deg INTEGER NOT NULL,
    technology VARCHAR(32) NOT NULL,
    rsrp_dbm INTEGER NOT NULL,
    sinr_db NUMERIC(5,2) NOT NULL,
    active_users INTEGER NOT NULL,
    dl_mbps NUMERIC(7,2) NOT NULL,
    ul_mbps NUMERIC(7,2) NOT NULL,
    load_pct INTEGER NOT NULL,
    UNIQUE(site_id, sector_name)
);

CREATE TABLE IF NOT EXISTS site_equipment (
    id SERIAL PRIMARY KEY,
    site_id VARCHAR(32) NOT NULL REFERENCES sites(id) ON DELETE CASCADE,
    unit_name VARCHAR(48) NOT NULL,
    category VARCHAR(32) NOT NULL,
    status VARCHAR(16) NOT NULL,
    temp_c INTEGER NOT NULL,
    cpu_pct INTEGER NOT NULL,
    alarm_count INTEGER NOT NULL DEFAULT 0,
    slot_order INTEGER NOT NULL DEFAULT 1,
    UNIQUE(site_id, unit_name)
);

CREATE TABLE IF NOT EXISTS site_environment (
    site_id VARCHAR(32) PRIMARY KEY REFERENCES sites(id) ON DELETE CASCADE,
    hvac_temp_c NUMERIC(4,1) NOT NULL,
    fire_status VARCHAR(24) NOT NULL,
    humidity_pct INTEGER NOT NULL,
    door_status VARCHAR(24) NOT NULL,
    ac_status VARCHAR(24) NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS site_power (
    site_id VARCHAR(32) PRIMARY KEY REFERENCES sites(id) ON DELETE CASCADE,
    grid_voltage_v INTEGER NOT NULL,
    grid_status VARCHAR(24) NOT NULL,
    ats_mode VARCHAR(32) NOT NULL,
    ats_status VARCHAR(24) NOT NULL,
    pdb_status VARCHAR(24) NOT NULL,
    rectifier_dc_v INTEGER NOT NULL,
    rectifier_load_pct INTEGER NOT NULL,
    battery_soc_pct INTEGER NOT NULL,
    battery_backup_hrs NUMERIC(4,1) NOT NULL,
    dg_status VARCHAR(24) NOT NULL,
    site_load_kw NUMERIC(5,2) NOT NULL,
    daily_consumption_kwh NUMERIC(7,2) NOT NULL,
    availability_pct NUMERIC(5,2) NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS core_network_nodes (
    id SERIAL PRIMARY KEY,
    generation VARCHAR(16) NOT NULL CHECK (generation IN ('4G EPC', '5G Core')),
    node_name VARCHAR(32) UNIQUE NOT NULL,
    full_name VARCHAR(120) NOT NULL,
    status VARCHAR(16) NOT NULL,
    cpu_pct INTEGER NOT NULL,
    latency_ms NUMERIC(5,2) NOT NULL,
    throughput_gbps NUMERIC(6,2) NOT NULL
);

CREATE TABLE IF NOT EXISTS transmission_links (
    id SERIAL PRIMARY KEY,
    site_id VARCHAR(32) NOT NULL REFERENCES sites(id) ON DELETE CASCADE,
    link_name VARCHAR(80) NOT NULL,
    link_type VARCHAR(24) NOT NULL,
    status VARCHAR(16) NOT NULL,
    bandwidth_label VARCHAR(32) NOT NULL,
    utilization_pct INTEGER NOT NULL,
    latency_ms NUMERIC(5,2) NOT NULL,
    UNIQUE(site_id, link_name)
);

CREATE TABLE IF NOT EXISTS alarms (
    id SERIAL PRIMARY KEY,
    site_id VARCHAR(32) NOT NULL REFERENCES sites(id) ON DELETE CASCADE,
    occurred_time VARCHAR(16) NOT NULL,
    severity VARCHAR(16) NOT NULL CHECK (severity IN ('Critical', 'Major', 'Minor', 'Warning')),
    source VARCHAR(48) NOT NULL,
    description TEXT NOT NULL,
    acknowledged BOOLEAN NOT NULL DEFAULT FALSE,
    acknowledged_by VARCHAR(64),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE(site_id, occurred_time, source)
);

CREATE TABLE IF NOT EXISTS kpi_timeseries (
    id SERIAL PRIMARY KEY,
    recorded_label VARCHAR(24) NOT NULL UNIQUE,
    traffic_gbps NUMERIC(6,2) NOT NULL,
    energy_kwh NUMERIC(7,2) NOT NULL,
    availability_pct NUMERIC(5,2) NOT NULL,
    sort_order INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS automation_policies (
    id SERIAL PRIMARY KEY,
    name VARCHAR(120) NOT NULL UNIQUE,
    trigger_condition VARCHAR(160) NOT NULL,
    action_summary VARCHAR(200) NOT NULL,
    enabled BOOLEAN NOT NULL DEFAULT TRUE,
    last_triggered VARCHAR(40) NOT NULL
);
