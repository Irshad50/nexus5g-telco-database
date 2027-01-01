-- NEXUS 5G | Initial NOC Topology, Telemetry, and RBAC Seed Data

-- Password hashes generated with PBKDF2-HMAC-SHA256 matching backend/auth.py
-- Default passwords:
--   admin    / Nexus@2026
--   noc      / Noc@2026
--   operator / Operator@2026
--   viewer   / Viewer@2026
INSERT INTO users (username, full_name, email, role, password_hash) VALUES
('admin', 'Prashant Admin', 'admin@nexus5g.io', 'Admin', 'pbkdf2_sha256$120000$nexus5gsalt01$94c860172da13046208d17802b6cf806a9681fad6b586e1b9ef4477dd8ecb572'),
('noc', 'NOC Lead Engineer', 'noc@nexus5g.io', 'NOC', 'pbkdf2_sha256$120000$nexus5gsalt02$059d1596dcab1231235c1214a973a1e3c1e855521c8e6bb4981ad0e435c55db5'),
('operator', 'Field Operator', 'operator@nexus5g.io', 'Operator', 'pbkdf2_sha256$120000$nexus5gsalt03$dd288f1b8e7e2101984e3526a20e7a8073b1c752b2abd09fe4de3ca99cfb05fc'),
('viewer', 'Executive Viewer', 'viewer@nexus5g.io', 'Viewer', 'pbkdf2_sha256$120000$nexus5gsalt04$286d14fd7cb6c5fb1beb1aae681c02afeae0401cb084f39cd6756b1c8b2bbfba')
ON CONFLICT (username) DO NOTHING;

-- Clusters across India (sums to 42 clusters / 2,842 sites across platform)
INSERT INTO clusters (id, name, region, state_name, latitude, longitude, total_sites, online_sites, offline_sites, degraded_sites, sites_4g, sites_5g, sites_hybrid, status) VALUES
('CL-A', 'Cluster A', 'South', 'Karnataka', 12.9716, 77.5946, 65, 62, 3, 0, 40, 25, 0, 'Online'),
('CL-B', 'Cluster B', 'West', 'Maharashtra', 19.0760, 72.8777, 142, 138, 2, 2, 72, 58, 12, 'Online'),
('CL-C', 'Cluster C', 'North', 'Delhi NCR', 28.6139, 77.2090, 168, 159, 6, 3, 80, 74, 14, 'Online'),
('CL-D', 'Cluster D', 'South', 'Tamil Nadu', 13.0827, 80.2707, 124, 118, 4, 2, 64, 48, 12, 'Online'),
('CL-E', 'Cluster E', 'South', 'Telangana', 17.3850, 78.4867, 110, 107, 2, 1, 52, 48, 10, 'Online'),
('CL-F', 'Cluster F', 'East', 'West Bengal', 22.5726, 88.3639, 98, 91, 5, 2, 58, 32, 8, 'Degraded'),
('CL-G', 'Cluster G', 'West', 'Gujarat', 23.0225, 72.5714, 116, 113, 2, 1, 60, 46, 10, 'Online'),
('CL-H', 'Cluster H', 'North', 'Uttar Pradesh', 26.8467, 80.9462, 134, 126, 6, 2, 82, 40, 12, 'Degraded'),
('CL-I', 'Cluster I', 'Central', 'Madhya Pradesh', 23.2599, 77.4126, 85, 81, 3, 1, 55, 24, 6, 'Online'),
('CL-J', 'Cluster J', 'North', 'Rajasthan', 26.9124, 75.7873, 92, 88, 3, 1, 56, 28, 8, 'Online'),
('CL-K', 'Cluster K', 'North', 'Punjab', 30.7333, 76.7794, 76, 74, 2, 0, 42, 28, 6, 'Online'),
('CL-L', 'Cluster L', 'East', 'Odisha', 20.2961, 85.8245, 68, 63, 4, 1, 44, 18, 6, 'Offline')
ON CONFLICT (id) DO NOTHING;

-- Primary featured Site 4G1 + sibling Cluster A sites
INSERT INTO sites (id, cluster_id, name, technology, site_type, location_name, latitude, longitude, tower_height_m, status, ran_health, transmission_health, infra_health, power_health, environment_health, core_connectivity) VALUES
('4G1', 'CL-A', 'Site 4G1 - Bengaluru Rural', '4G LTE | 5G NSA', 'Macro', 'Bengaluru (Rural)', 12.9716, 77.5946, 45, 'ONLINE', 99.95, 99.92, 99.93, 99.91, 99.90, 99.97),
('4G2', 'CL-A', 'Site 4G2 - Hoskote Hub', '4G LTE | 5G SA', 'Macro', 'Hoskote, Karnataka', 13.0707, 77.7981, 42, 'ONLINE', 99.82, 99.78, 99.90, 99.65, 99.88, 99.91),
('4G3', 'CL-A', 'Site 4G3 - Devanahalli Tech', '5G NR', 'Micro', 'Devanahalli, Karnataka', 13.2473, 77.7115, 35, 'ONLINE', 99.91, 99.84, 99.89, 99.75, 99.81, 99.95),
('4G4', 'CL-A', 'Site 4G4 - Doddaballapur', '4G LTE', 'Macro', 'Doddaballapur, Karnataka', 13.2957, 77.5376, 48, 'OFFLINE', 0.00, 42.10, 68.00, 21.50, 88.20, 0.00),
('4G5', 'CL-A', 'Site 4G5 - Nelamangala', '4G LTE | 5G NSA', 'Macro', 'Nelamangala, Karnataka', 13.0998, 77.3941, 40, 'ONLINE', 99.60, 99.55, 99.72, 99.40, 99.65, 99.80),
('5G1', 'CL-B', 'Site 5G1 - Andheri Core', '5G SA', 'Rooftop', 'Andheri East, Mumbai', 19.1136, 72.8697, 30, 'ONLINE', 99.98, 99.95, 99.94, 99.92, 99.89, 99.99),
('5G2', 'CL-C', 'Site 5G2 - Connaught Hub', '5G SA', 'Macro', 'New Delhi', 28.6315, 77.2167, 50, 'DEGRADED', 94.20, 96.40, 98.10, 89.40, 95.30, 99.10)
ON CONFLICT (id) DO NOTHING;

-- Sectors for 4G1 (exact values from NOC dashboard)
INSERT INTO sectors (site_id, sector_name, azimuth_deg, technology, rsrp_dbm, sinr_db, active_users, dl_mbps, ul_mbps, load_pct) VALUES
('4G1', 'ALPHA', 0, '4G/5G', -85, 19.4, 4210, 512.30, 98.50, 62),
('4G1', 'BETA', 120, '4G/5G', -88, 18.7, 4055, 486.10, 95.20, 62),
('4G1', 'GAMMA', 240, '4G/5G', -90, 17.9, 4235, 421.90, 87.60, 67),
('4G2', 'ALPHA', 0, '5G', -83, 21.2, 3810, 640.40, 112.40, 58),
('4G2', 'BETA', 120, '5G', -86, 19.8, 3690, 598.10, 104.80, 61),
('4G2', 'GAMMA', 240, '5G', -89, 18.1, 3420, 512.70, 91.20, 55)
ON CONFLICT (site_id, sector_name) DO NOTHING;

-- Shelter & RAN/BBU/RRU Equipment
INSERT INTO site_equipment (site_id, unit_name, category, status, temp_c, cpu_pct, alarm_count, slot_order) VALUES
('4G1', 'BBU-01', 'RAN', 'Up', 36, 28, 0, 1),
('4G1', 'RRU-A', 'RAN', 'Up', 42, 32, 0, 2),
('4G1', 'RRU-B', 'RAN', 'Up', 41, 29, 0, 3),
('4G1', 'RRU-C', 'RAN', 'Up', 40, 31, 0, 4),
('4G1', 'PRI', 'Shelter', 'Up', 34, 24, 0, 5),
('4G1', 'Router', 'Shelter', 'Up', 38, 35, 0, 6),
('4G1', 'ODF', 'Shelter', 'Up', 27, 0, 0, 7),
('4G1', 'Switch', 'Shelter', 'Up', 37, 29, 0, 8),
('4G1', 'SMPS', 'Shelter', 'Up', 43, 62, 1, 9),
('4G1', 'Battery', 'Shelter', 'Up', 28, 0, 1, 10)
ON CONFLICT (site_id, unit_name) DO NOTHING;

INSERT INTO site_environment (site_id, hvac_temp_c, fire_status, humidity_pct, door_status, ac_status) VALUES
('4G1', 24.2, 'Normal', 52, 'Closed', 'On'),
('4G2', 23.8, 'Normal', 48, 'Closed', 'On'),
('4G3', 25.1, 'Normal', 55, 'Closed', 'On')
ON CONFLICT (site_id) DO NOTHING;

INSERT INTO site_power (site_id, grid_voltage_v, grid_status, ats_mode, ats_status, pdb_status, rectifier_dc_v, rectifier_load_pct, battery_soc_pct, battery_backup_hrs, dg_status, site_load_kw, daily_consumption_kwh, availability_pct) VALUES
('4G1', 230, 'Up', 'Grid', 'Healthy', 'Normal', 48, 62, 92, 4.5, 'Standby', 3.80, 91.20, 99.10),
('4G2', 232, 'Up', 'Grid', 'Healthy', 'Normal', 48, 54, 98, 6.2, 'Standby', 3.45, 82.80, 99.65),
('4G4', 0, 'Down', 'DG', 'Fault', 'Warning', 46, 88, 18, 0.4, 'Running', 4.10, 98.40, 81.20)
ON CONFLICT (site_id) DO NOTHING;

INSERT INTO core_network_nodes (generation, node_name, full_name, status, cpu_pct, latency_ms, throughput_gbps) VALUES
('4G EPC', 'MME', 'Mobility Management Entity', 'Up', 34, 4.2, 1.42),
('4G EPC', 'SGW', 'Serving Gateway', 'Up', 41, 3.8, 2.85),
('4G EPC', 'PGW', 'Packet Data Network Gateway', 'Up', 46, 4.5, 3.10),
('4G EPC', 'HSS', 'Home Subscriber Server', 'Up', 29, 2.9, 0.65),
('4G EPC', 'PCRF', 'Policy & Charging Rules Function', 'Up', 31, 3.1, 0.48),
('5G Core', 'AMF', 'Access & Mobility Management', 'Up', 38, 2.1, 2.40),
('5G Core', 'SMF', 'Session Management Function', 'Up', 36, 2.4, 2.15),
('5G Core', 'UPF', 'User Plane Function', 'Up', 52, 1.6, 5.84),
('5G Core', 'UDM', 'Unified Data Management', 'Up', 27, 2.0, 0.92),
('5G Core', 'AUSF', 'Authentication Server Function', 'Up', 24, 1.9, 0.55),
('5G Core', 'NRF', 'Network Repository Function', 'Up', 22, 1.5, 0.38)
ON CONFLICT (node_name) DO NOTHING;

INSERT INTO transmission_links (site_id, link_name, link_type, status, bandwidth_label, utilization_pct, latency_ms) VALUES
('4G1', 'MW (4G1-4G2)', 'MW', 'Up', '1 Gbps', 44, 3.2),
('4G1', 'Fiber (Primary)', 'Fiber', 'Up', '10 Gbps', 31, 1.4),
('4G2', 'Fiber (Core Ring)', 'Fiber', 'Up', '10 Gbps', 38, 1.6)
ON CONFLICT (site_id, link_name) DO NOTHING;

INSERT INTO alarms (site_id, occurred_time, severity, source, description, acknowledged) VALUES
('4G1', '10:47', 'Major', 'Power', 'Battery SOC < 90%', FALSE),
('4G1', '09:36', 'Minor', 'HVAC', 'HVAC Filter Maintenance Due', FALSE),
('4G1', '08:12', 'Minor', 'Rectifier', 'Rectifier Load High (76%)', FALSE),
('4G4', '11:05', 'Critical', 'Grid', 'Grid AC Supply Failure - Site on Low Battery', FALSE),
('4G2', '07:50', 'Warning', 'Transmission', 'MW Link Minor Rain Fade (-52 dBm)', TRUE),
('5G2', '10:15', 'Major', 'Power', 'Phase-B Voltage Fluctuation Detected', FALSE)
ON CONFLICT DO NOTHING;

INSERT INTO kpi_timeseries (recorded_label, traffic_gbps, energy_kwh, availability_pct, sort_order) VALUES
('00:00', 4.82, 74.1, 99.6, 1),
('04:00', 3.94, 71.4, 99.7, 2),
('08:00', 6.45, 83.2, 99.4, 3),
('12:00', 8.12, 91.2, 99.3, 4),
('16:00', 8.54, 94.0, 99.4, 5),
('20:00', 8.78, 96.5, 99.5, 6)
ON CONFLICT DO NOTHING;

INSERT INTO automation_policies (name, trigger_condition, action_summary, enabled, last_triggered) VALUES
('Auto-DG Failover', 'Grid Down AND Battery SOC < 30%', 'Engage ATS DG Start & Alert Field Ops', TRUE, '11:05 Today'),
('Smart HVAC Economizer', 'Shelter Temp < 22C AND Ambient < 20C', 'Switch AC to Free-Cooling Fan Mode', TRUE, '04:18 Today'),
('RRU Thermal Throttle Guard', 'RRU Temp > 65C for 5m', 'Shift Traffic to Adjacent Sector Carrier', TRUE, 'Yesterday 15:22'),
('Auto-Ticket Escalation', 'Critical Alarm Unacked > 15m', 'Create P1 Incident & Dispatch SMS', TRUE, '11:20 Today')
ON CONFLICT (name) DO NOTHING;
