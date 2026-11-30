-- =====================================================================
-- NEXORA CAMPAIGN MANAGEMENT & PNL TRACKER - SQL DATABASE SCHEMA & SEED
-- Kompatibel dengan MySQL 8.0+ / MariaDB 10.5+ (dengan penyesuaian ringan)
-- =====================================================================

CREATE DATABASE IF NOT EXISTS nexora_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE nexora_db;

-- ---------------------------------------------------------------------
-- 1. TABEL KARYAWAN & HAK AKSES (EMPLOYEES)
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS employees;
CREATE TABLE employees (
    id VARCHAR(20) PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    department VARCHAR(120) NOT NULL,
    role VARCHAR(60) NOT NULL DEFAULT 'Campaign Manager',
    is_master TINYINT(1) NOT NULL DEFAULT 0,
    status ENUM('Aktif', 'Nonaktif') NOT NULL DEFAULT 'Aktif',
    joined_at DATE NOT NULL,
    permissions_json JSON NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

INSERT INTO employees (
    id, name, email, password_hash, department, role, is_master, status, joined_at, permissions_json
) VALUES
(
    'EMP-000',
    'Master Administrator',
    'master@nexora.id',
    'master123',
    'Executive & System Owner',
    'Master',
    1,
    'Aktif',
    '2025-01-01',
    JSON_OBJECT(
        'createPackage', true, 'editPackage', true, 'inputEntry', true,
        'editEntry', true, 'approveEntry', true, 'payInvoice', true,
        'deleteEntry', true, 'manageVendors', true, 'exportCsv', true
    )
),
(
    'EMP-001',
    'Nadia Kusumawardhani',
    'admin@nexora.id',
    'admin123',
    'Head of Finance & AdOps',
    'Admin / Finance',
    0,
    'Aktif',
    '2025-01-10',
    JSON_OBJECT(
        'createPackage', true, 'editPackage', true, 'inputEntry', true,
        'editEntry', true, 'approveEntry', true, 'payInvoice', true,
        'deleteEntry', false, 'manageVendors', true, 'exportCsv', true
    )
),
(
    'EMP-002',
    'Dimas Pratama Putra',
    'cm@nexora.id',
    'cm123',
    'Senior Campaign Manager',
    'Campaign Manager',
    0,
    'Aktif',
    '2025-03-14',
    JSON_OBJECT(
        'createPackage', true, 'editPackage', true, 'inputEntry', true,
        'editEntry', true, 'approveEntry', false, 'payInvoice', false,
        'deleteEntry', false, 'manageVendors', true, 'exportCsv', true
    )
),
(
    'EMP-003',
    'Alya Maharani',
    'ae@nexora.id',
    'ae123',
    'Enterprise Account Executive',
    'Account Executive',
    0,
    'Aktif',
    '2025-06-01',
    JSON_OBJECT(
        'createPackage', true, 'editPackage', false, 'inputEntry', true,
        'editEntry', false, 'approveEntry', false, 'payInvoice', false,
        'deleteEntry', false, 'manageVendors', false, 'exportCsv', false
    )
),
(
    'EMP-004',
    'Reza Firmansyah',
    'reza.ops@nexora.id',
    'reza123',
    'KOL & Media Buyer Specialist',
    'Campaign Manager',
    0,
    'Aktif',
    '2025-08-20',
    JSON_OBJECT(
        'createPackage', true, 'editPackage', true, 'inputEntry', true,
        'editEntry', true, 'approveEntry', false, 'payInvoice', false,
        'deleteEntry', false, 'manageVendors', true, 'exportCsv', true
    )
);

-- ---------------------------------------------------------------------
-- 2. TABEL MASTER DATA VENDOR & REKENING (VENDORS)
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS vendors;
CREATE TABLE vendors (
    id VARCHAR(20) PRIMARY KEY,
    name VARCHAR(180) NOT NULL,
    bank_name VARCHAR(80) NOT NULL,
    account_number VARCHAR(50) NOT NULL,
    ktp VARCHAR(20) NULL,
    npwp VARCHAR(25) NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

INSERT INTO vendors (id, name, bank_name, account_number, ktp, npwp) VALUES
('VND-001', 'Tasya Farasya Management', 'BCA', '8840192831', '3174055205920004', '092542943407000'),
('VND-002', 'Meta Platforms Ireland (Paid Ads)', 'Citibank Indonesia', '0109283746', NULL, '010016293092000'),
('VND-003', 'Abel Cantika & Micro KOL Tier (5 Talents)', 'Bank Mandiri', '1240009812734', '3275014808950011', NULL),
('VND-004', 'ByteDance / TikTok Ads Indonesia', 'BCA', '5260331920', NULL, '849201934056000'),
('VND-005', 'Studio Visual Kreatif Jakarta', 'BNI', '0892341122', NULL, '718293045012000');

-- ---------------------------------------------------------------------
-- 3. TABEL PAKET CAMPAIGN & BASIS PNL (PACKAGES)
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS packages;
CREATE TABLE packages (
    id VARCHAR(50) PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    detail TEXT NULL,
    client VARCHAR(180) NOT NULL,
    pic_id VARCHAR(20) NOT NULL,
    status ENUM('Draft', 'Softbook', 'Hardbook', 'Running', 'Completed') NOT NULL DEFAULT 'Draft',
    total_budget BIGINT NOT NULL DEFAULT 0,
    discount BIGINT NOT NULL DEFAULT 0,
    target_margin DECIMAL(5,2) NOT NULL DEFAULT 25.00,
    created_at DATE NOT NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_packages_pic FOREIGN KEY (pic_id) REFERENCES employees(id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

INSERT INTO packages (
    id, name, detail, client, pic_id, status, total_budget, discount, target_margin, created_at
) VALUES
(
    'PKG-2026-001',
    'Ramadan Glow & Hydration Campaign',
    '1x Hero Reels + 3x IG Story + CPAS Whitelisting + 5 Micro KOL TikTok Review (Periode Mar-Apr 2026)',
    'PT Paragon Technology (Wardah)',
    'EMP-002',
    'Running',
    450000000,
    0,
    28.00,
    '2026-11-02'
),
(
    'PKG-2026-002',
    '12.12 Mega Brand Festival Takeover',
    'TikTok TopView + Spark Ads Amplification + Live Shopping Host KOL',
    'Shopee Indonesia',
    'EMP-001',
    'Hardbook',
    620000000,
    20000000,
    22.00,
    '2026-11-10'
),
(
    'PKG-2026-003',
    'Ultra-Fast 5G Fiber Launch Awareness',
    'Tech YouTuber Dedicated Review + Digital OOH & Performance Display',
    'PT Telkomsel Ekosistem Digital',
    'EMP-003',
    'Softbook',
    350000000,
    25000000,
    30.00,
    '2026-11-18'
),
(
    'PKG-2026-004',
    'Year-End Cashback QRIS Activation',
    '15 TikTok Finance Creators + Social Media Boost 30 Hari',
    'Bank Mandiri Tbk',
    'EMP-004',
    'Completed',
    180000000,
    0,
    25.00,
    '2026-10-05'
);

-- ---------------------------------------------------------------------
-- 4. TABEL BUKU BESAR QUOTATION & INVOICE (COST_ENTRIES)
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS cost_entries;
CREATE TABLE cost_entries (
    id VARCHAR(30) PRIMARY KEY,
    package_id VARCHAR(50) NOT NULL,
    doc_type ENUM('Quotation', 'Invoice') NOT NULL,
    doc_no VARCHAR(80) NOT NULL,
    vendor_name VARCHAR(180) NOT NULL,
    description TEXT NOT NULL,
    base_cost BIGINT NOT NULL DEFAULT 0,
    tax_scheme VARCHAR(40) NOT NULL DEFAULT 'NONE',
    tax_amount BIGINT NOT NULL DEFAULT 0,
    total_cost BIGINT NOT NULL DEFAULT 0,
    status ENUM('Pending Approval', 'Approved', 'Paid') NOT NULL DEFAULT 'Pending Approval',
    linked_quotation_id VARCHAR(30) NULL,
    entry_date DATE NOT NULL,
    due_date DATE NULL,
    bank_name VARCHAR(80) NULL,
    account_number VARCHAR(50) NULL,
    account_holder VARCHAR(180) NULL,
    created_by VARCHAR(150) NOT NULL,
    approved_by VARCHAR(150) NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_entries_package FOREIGN KEY (package_id) REFERENCES packages(id)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

INSERT INTO cost_entries (
    id, package_id, doc_type, doc_no, vendor_name, description,
    base_cost, tax_scheme, tax_amount, total_cost, status,
    linked_quotation_id, entry_date, due_date, bank_name, account_number, account_holder,
    created_by, approved_by
) VALUES
(
    'ENT-101', 'PKG-2026-001', 'Invoice', 'INV/KOL/2026/089',
    'Tasya Farasya Management',
    '1x Hero Reels + 3x IG Story + Usage Rights 30 Hari',
    140000000, 'PPH21_GROSSUP', 3500000, 143500000, 'Paid',
    'ENT-101-QT', '2026-11-05', '2026-11-20', 'BCA', '8840192831', 'PT Tasya Farasya Management',
    'Dimas Pratama Putra', 'Nadia Kusumawardhani'
),
(
    'ENT-102', 'PKG-2026-001', 'Invoice', 'INV/META/2026/4412',
    'Meta Platforms Ireland (Paid Ads)',
    'CPAS & Instagram Reach Whitelisting Media Buy',
    150000000, 'PPN_11', 16500000, 166500000, 'Approved',
    NULL, '2026-11-12', '2026-12-10', 'Citibank Indonesia', '0109283746', 'Meta Platforms Ireland Ltd',
    'Dimas Pratama Putra', 'Nadia Kusumawardhani'
),
(
    'ENT-103', 'PKG-2026-001', 'Quotation', 'QT/2026/11/309',
    'Abel Cantika & Micro KOL Tier (5 Talents)',
    'TikTok Review & Hashtag Challenge Wave 2',
    55000000, 'PPH21_GROSSUP', 1375000, 56375000, 'Pending Approval',
    NULL, '2026-11-21', NULL, NULL, NULL, NULL,
    'Alya Maharani', NULL
),
(
    'ENT-104', 'PKG-2026-002', 'Invoice', 'INV/TT/2026/771',
    'ByteDance / TikTok Ads Indonesia',
    'TikTok TopView + Spark Ads 12.12 Peak Day',
    380000000, 'PPN_11', 41800000, 421800000, 'Approved',
    NULL, '2026-11-15', '2026-12-15', 'BCA', '5260331920', 'PT ByteDance Indonesia',
    'Nadia Kusumawardhani', 'Nadia Kusumawardhani'
),
(
    'ENT-105', 'PKG-2026-002', 'Quotation', 'QT/2026/11/412',
    'Studio Visual Kreatif Jakarta',
    'TVC Digital Cutdown 15s & Bumper Ads',
    45000000, 'PPH23_GROSSUP', 900000, 45900000, 'Approved',
    NULL, '2026-11-19', NULL, NULL, NULL, NULL,
    'Reza Firmansyah', 'Nadia Kusumawardhani'
),
(
    'ENT-106', 'PKG-2026-004', 'Invoice', 'INV/FIN/2026/1004',
    '15 Finance & Tech Creators Collective',
    'Full Campaign Reels + TikTok Mirroring',
    132000000, 'PPH21_GROSSUP', 3300000, 135300000, 'Paid',
    NULL, '2026-10-28', '2026-11-10', 'Bank Mandiri', '1020098471230', 'PT Kreator Nusantara Digital',
    'Reza Firmansyah', 'Nadia Kusumawardhani'
);

-- ---------------------------------------------------------------------
-- 5. TABEL ARSIP QUOTATION YANG SUDAH DIKONVERSI KE INVOICE
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS quotation_archive;
CREATE TABLE quotation_archive (
    id VARCHAR(40) PRIMARY KEY,
    package_id VARCHAR(50) NOT NULL,
    doc_no VARCHAR(80) NOT NULL,
    vendor_name VARCHAR(180) NOT NULL,
    description TEXT NOT NULL,
    base_cost BIGINT NOT NULL DEFAULT 0,
    tax_scheme VARCHAR(40) NOT NULL DEFAULT 'NONE',
    tax_amount BIGINT NOT NULL DEFAULT 0,
    total_cost BIGINT NOT NULL DEFAULT 0,
    status ENUM('Pending Approval', 'Approved', 'Paid') NOT NULL DEFAULT 'Approved',
    quotation_date DATE NOT NULL,
    created_by VARCHAR(150) NOT NULL,
    approved_by VARCHAR(150) NULL,
    converted_to_invoice_id VARCHAR(30) NULL,
    converted_to_invoice_doc_no VARCHAR(80) NULL,
    converted_at DATE NULL,
    CONSTRAINT fk_qt_archive_package FOREIGN KEY (package_id) REFERENCES packages(id)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

INSERT INTO quotation_archive (
    id, package_id, doc_no, vendor_name, description,
    base_cost, tax_scheme, tax_amount, total_cost, status,
    quotation_date, created_by, approved_by,
    converted_to_invoice_id, converted_to_invoice_doc_no, converted_at
) VALUES
(
    'ENT-101-QT', 'PKG-2026-001', 'QT/KOL/2026/089',
    'Tasya Farasya Management',
    '1x Hero Reels + 3x IG Story + Usage Rights 30 Hari',
    140000000, 'PPH21_GROSSUP', 3500000, 143500000, 'Approved',
    '2026-11-01', 'Dimas Pratama Putra', 'Nadia Kusumawardhani',
    'ENT-101', 'INV/KOL/2026/089', '2026-11-05'
);

-- ---------------------------------------------------------------------
-- 6. VIEW RINGKASAN PNL PER PAKET (OPTIONAL HELPER)
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW v_package_pnl_summary AS
SELECT
    p.id AS package_id,
    p.name AS campaign_name,
    p.client,
    p.pic_id,
    e.name AS pic_name,
    p.status,
    p.total_budget,
    p.discount,
    GREATEST(p.total_budget - p.discount, 0) AS special_package,
    ROUND(GREATEST(p.total_budget - p.discount, 0) * 0.11) AS vat_11,
    GREATEST(p.total_budget - p.discount, 0) + ROUND(GREATEST(p.total_budget - p.discount, 0) * 0.11) AS paid_nett_inc_ppn,
    COALESCE(SUM(CASE WHEN ce.status IN ('Approved', 'Paid') THEN ce.total_cost ELSE 0 END), 0) AS committed_cost,
    GREATEST(p.total_budget - p.discount, 0) - COALESCE(SUM(CASE WHEN ce.status IN ('Approved', 'Paid') THEN ce.total_cost ELSE 0 END), 0) AS net_pnl
FROM packages p
LEFT JOIN employees e ON e.id = p.pic_id
LEFT JOIN cost_entries ce ON ce.package_id = p.id
GROUP BY p.id, p.name, p.client, p.pic_id, e.name, p.status, p.total_budget, p.discount;