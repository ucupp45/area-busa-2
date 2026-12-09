-- ========================================================
-- SKEMA LENGKAP DATABASE SISTEM OPTIFOAM (AREA BUSA 2)
-- Database: dashboard_vertikal | Total: 17 Tabel Relasional
-- Catatan: Murni DDL (Struktur Tabel, Index & Foreign Key)
-- ========================================================

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- --------------------------------------------------------
-- Struktur Tabel: audit_logs
-- --------------------------------------------------------
CREATE TABLE IF NOT EXISTS `audit_logs` (
  `id` int NOT NULL AUTO_INCREMENT,
  `action` varchar(50) NOT NULL,
  `target_entity` varchar(50) NOT NULL,
  `target_id` varchar(100) DEFAULT NULL,
  `user_id` int DEFAULT NULL,
  `username` varchar(100) DEFAULT NULL,
  `user_role` varchar(50) DEFAULT NULL,
  `ip_address` varchar(100) DEFAULT NULL,
  `details` json DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_action` (`action`),
  KEY `idx_target` (`target_entity`,`target_id`),
  KEY `idx_user` (`user_id`),
  KEY `idx_created` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------
-- Struktur Tabel: cycle_time_matrix
-- --------------------------------------------------------
CREATE TABLE IF NOT EXISTS `cycle_time_matrix` (
  `id` int NOT NULL AUTO_INCREMENT,
  `nama_item` varchar(150) NOT NULL,
  `varians` varchar(50) DEFAULT NULL,
  `tipe_mesin` varchar(50) DEFAULT 'Vertikal',
  `cycle_time_menit` decimal(10,2) NOT NULL,
  `keterangan` text,
  `ct_c1` decimal(10,2) DEFAULT NULL,
  `ct_c2` decimal(10,2) DEFAULT NULL,
  `ct_ptu` decimal(10,2) DEFAULT NULL,
  `ct_pma` decimal(10,2) DEFAULT NULL,
  `ct_pmu` decimal(10,2) DEFAULT NULL,
  `ct_c3` decimal(10,2) DEFAULT NULL,
  `tinggi_balokan_standar` decimal(8,2) DEFAULT NULL COMMENT 'Tinggi standar balokan per kualitas busa (CM), dipakai hitung prediksi SB',
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_item_mesin` (`nama_item`,`tipe_mesin`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------
-- Struktur Tabel: machine_health
-- --------------------------------------------------------
CREATE TABLE IF NOT EXISTS `machine_health` (
  `id` int NOT NULL AUTO_INCREMENT,
  `mesin_id` varchar(10) NOT NULL,
  `tanggal` date NOT NULL,
  `shift` tinyint NOT NULL,
  `downtime` float DEFAULT '0',
  `output_pcs` int DEFAULT '0',
  `defects` int DEFAULT '0',
  `loading_time` float DEFAULT '420',
  `availability` float DEFAULT '100',
  `performance_eff` float DEFAULT '0',
  `quality_rate` float DEFAULT '100',
  `oee` float DEFAULT '0',
  `status` enum('Operational','Warning','Maintenance') DEFAULT 'Operational',
  `catatan` varchar(255) DEFAULT '',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_mesin_tanggal_shift` (`mesin_id`,`tanggal`,`shift`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------
-- Struktur Tabel: machines
-- --------------------------------------------------------
CREATE TABLE IF NOT EXISTS `machines` (
  `id` int NOT NULL AUTO_INCREMENT,
  `kode_mesin` varchar(10) NOT NULL,
  `status` enum('Aktif','Maintenance') DEFAULT 'Aktif',
  PRIMARY KEY (`id`),
  UNIQUE KEY `kode_mesin` (`kode_mesin`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------
-- Struktur Tabel: mesin_manpower
-- --------------------------------------------------------
CREATE TABLE IF NOT EXISTS `mesin_manpower` (
  `id` int NOT NULL AUTO_INCREMENT,
  `tipe_mesin` varchar(50) NOT NULL,
  `total_mesin` int NOT NULL DEFAULT '1',
  `manpower_per_mesin` int NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `tipe_mesin` (`tipe_mesin`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------
-- Struktur Tabel: oee_metrics
-- --------------------------------------------------------
CREATE TABLE IF NOT EXISTS `oee_metrics` (
  `id` int NOT NULL AUTO_INCREMENT,
  `tanggal` date NOT NULL,
  `tipe_mesin` varchar(50) NOT NULL,
  `shift_time` float DEFAULT '480',
  `efficiency` float DEFAULT '1',
  `downtime` float DEFAULT '0',
  `machine_qty` int DEFAULT '1',
  `cycle_time_per_machine` float DEFAULT '0',
  `operating_time` float DEFAULT '0',
  `total_input` float DEFAULT '0',
  `defect_qty` float DEFAULT '0',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_date_machine` (`tanggal`,`tipe_mesin`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------
-- Struktur Tabel: production_realizations
-- --------------------------------------------------------
CREATE TABLE IF NOT EXISTS `production_realizations` (
  `id` int NOT NULL AUTO_INCREMENT,
  `spk_item_id` int NOT NULL,
  `machine_id` int NOT NULL,
  `operator_count` int DEFAULT '4',
  `waktu_mulai` datetime DEFAULT NULL,
  `waktu_selesai` datetime DEFAULT NULL,
  `qty_bagus` int DEFAULT '0',
  `qty_tidak_bagus` int DEFAULT '0',
  `status_produksi` enum('Sedang Berjalan','Selesai') DEFAULT 'Sedang Berjalan',
  PRIMARY KEY (`id`),
  KEY `spk_item_id` (`spk_item_id`),
  KEY `machine_id` (`machine_id`),
  CONSTRAINT `production_realizations_ibfk_1` FOREIGN KEY (`spk_item_id`) REFERENCES `spk_items` (`id`) ON DELETE CASCADE,
  CONSTRAINT `production_realizations_ibfk_2` FOREIGN KEY (`machine_id`) REFERENCES `machines` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------
-- Struktur Tabel: quality_logs
-- --------------------------------------------------------
CREATE TABLE IF NOT EXISTS `quality_logs` (
  `id` int NOT NULL AUTO_INCREMENT,
  `history_id` int NOT NULL,
  `nama_item` varchar(150) NOT NULL,
  `qty_ok` int DEFAULT '0',
  `qty_ng` int DEFAULT '0',
  `catatan` varchar(255) DEFAULT 'Menunggu Produksi',
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_item_spk` (`history_id`,`nama_item`),
  CONSTRAINT `quality_logs_ibfk_1` FOREIGN KEY (`history_id`) REFERENCES `upload_history` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------
-- Struktur Tabel: realisasi_carousel
-- --------------------------------------------------------
CREATE TABLE IF NOT EXISTS `realisasi_carousel` (
  `id` int NOT NULL AUTO_INCREMENT,
  `identitas_id` int DEFAULT NULL,
  `no_wo` varchar(100) DEFAULT NULL,
  `source_block` varchar(50) DEFAULT 'Utama',
  `hasil_p` decimal(10,2) DEFAULT NULL,
  `hasil_l` decimal(10,2) DEFAULT NULL,
  `hasil_t` decimal(10,2) DEFAULT NULL,
  `hasil_qty` int DEFAULT NULL,
  `waste_kulit_t` decimal(10,2) DEFAULT NULL,
  `waste_kulit_qty` int DEFAULT NULL,
  `sispot_p` decimal(10,2) DEFAULT NULL,
  `sispot_l` decimal(10,2) DEFAULT NULL,
  `sispot_t` decimal(10,2) DEFAULT NULL,
  `sispot_qty` int DEFAULT NULL,
  `waste_potong_t` decimal(10,2) DEFAULT NULL,
  `waste_potong_qty` int DEFAULT NULL,
  `waste_produksi_p` decimal(10,2) DEFAULT NULL,
  `waste_produksi_l` decimal(10,2) DEFAULT NULL,
  `waste_produksi_t` decimal(10,2) DEFAULT NULL,
  `waste_produksi_qty` int DEFAULT NULL,
  `waste_produksi_keterangan` text,
  `tipe_mesin` varchar(50) DEFAULT 'Horizontal',
  `status` varchar(20) DEFAULT 'OK',
  `alasan_reject` text,
  `waste_kulit_p` decimal(10,2) DEFAULT NULL,
  `waste_kulit_l` decimal(10,2) DEFAULT NULL,
  `keterangan` text,
  `sispot_keterangan` text,
  `waste_potong_p` decimal(10,2) DEFAULT NULL,
  `waste_potong_l` decimal(10,2) DEFAULT NULL,
  `no_disk` varchar(100) DEFAULT NULL,
  `tanggal_wo` date DEFAULT NULL,
  `no_mesin` varchar(50) DEFAULT NULL,
  `dt_kode` varchar(50) DEFAULT NULL,
  `dt_jam_awal` time DEFAULT NULL,
  `dt_jam_akhir` time DEFAULT NULL,
  `dt_keterangan` text,
  PRIMARY KEY (`id`),
  KEY `identitas_id` (`identitas_id`),
  CONSTRAINT `realisasi_carousel_ibfk_1` FOREIGN KEY (`identitas_id`) REFERENCES `realisasi_identitas` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------
-- Struktur Tabel: realisasi_identitas
-- --------------------------------------------------------
CREATE TABLE IF NOT EXISTS `realisasi_identitas` (
  `id` int NOT NULL AUTO_INCREMENT,
  `kualitas` varchar(100) DEFAULT NULL,
  `no_barcode` varchar(100) DEFAULT NULL,
  `tanggal` date DEFAULT NULL,
  `no_spk` varchar(100) DEFAULT NULL,
  `nama_operator` varchar(100) DEFAULT NULL,
  `shift` varchar(50) DEFAULT NULL,
  `asal_p` decimal(10,2) DEFAULT NULL,
  `asal_l` decimal(10,2) DEFAULT NULL,
  `asal_t` decimal(10,2) DEFAULT NULL,
  `asal_qty` int DEFAULT NULL,
  `keterangan_kondisi` text,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `grup` varchar(50) DEFAULT NULL,
  `status` varchar(20) DEFAULT 'SUBMITTED',
  `waste_produksi_p` decimal(10,2) DEFAULT '0.00',
  `waste_produksi_l` decimal(10,2) DEFAULT '0.00',
  `waste_produksi_t` decimal(10,2) DEFAULT '0.00',
  `waste_produksi_qty` int DEFAULT '0',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------
-- Struktur Tabel: realisasi_vertical
-- --------------------------------------------------------
CREATE TABLE IF NOT EXISTS `realisasi_vertical` (
  `id` int NOT NULL AUTO_INCREMENT,
  `identitas_id` int DEFAULT NULL,
  `hasil_p` decimal(10,2) DEFAULT NULL,
  `hasil_l` decimal(10,2) DEFAULT NULL,
  `hasil_t` decimal(10,2) DEFAULT NULL,
  `hasil_qty` int DEFAULT NULL,
  `waste_samping_p` decimal(10,2) DEFAULT NULL,
  `waste_samping_l` decimal(10,2) DEFAULT NULL,
  `waste_samping_t` decimal(10,2) DEFAULT NULL,
  `waste_samping_qty` int DEFAULT NULL,
  `sisa_p` decimal(10,2) DEFAULT NULL,
  `sisa_l` decimal(10,2) DEFAULT NULL,
  `sisa_t` decimal(10,2) DEFAULT NULL,
  `sisa_qty` int DEFAULT NULL,
  `dt_kode` varchar(50) DEFAULT NULL,
  `dt_jam_awal` time DEFAULT NULL,
  `dt_jam_akhir` time DEFAULT NULL,
  `dt_keterangan` text,
  `waste_dpn_blk_p` decimal(10,2) DEFAULT NULL,
  `waste_dpn_blk_l` decimal(10,2) DEFAULT NULL,
  `waste_dpn_blk_t` decimal(10,2) DEFAULT NULL,
  `waste_dpn_blk_qty` int DEFAULT NULL,
  `sisa_keterangan` text,
  `no_mesin` varchar(50) DEFAULT NULL,
  `sisa_potong_id_used` int DEFAULT NULL,
  `waste_produksi_p` decimal(10,2) DEFAULT '0.00',
  `waste_produksi_l` decimal(10,2) DEFAULT '0.00',
  `waste_produksi_t` decimal(10,2) DEFAULT '0.00',
  `waste_produksi_qty` int DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `identitas_id` (`identitas_id`),
  CONSTRAINT `realisasi_vertical_ibfk_1` FOREIGN KEY (`identitas_id`) REFERENCES `realisasi_identitas` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------
-- Struktur Tabel: short_blocks
-- --------------------------------------------------------
CREATE TABLE IF NOT EXISTS `short_blocks` (
  `id` int NOT NULL AUTO_INCREMENT,
  `nama_item` varchar(150) NOT NULL,
  `varians` varchar(50) DEFAULT NULL,
  `quantity_request` int DEFAULT '0',
  `waktu_pemotongan` date DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------
-- Struktur Tabel: spk_documents
-- --------------------------------------------------------
CREATE TABLE IF NOT EXISTS `spk_documents` (
  `id` int NOT NULL AUTO_INCREMENT,
  `no_dokumen` varchar(50) DEFAULT NULL,
  `file_name` varchar(255) NOT NULL,
  `uploaded_by` int NOT NULL,
  `shift_target` enum('Shift 1','Shift 2','Shift 3') NOT NULL,
  `status_dokumen` enum('Draft','Locked') DEFAULT 'Draft',
  `total_estimasi_waktu` decimal(10,2) DEFAULT NULL,
  `prediksi_jumlah_mesin` int DEFAULT NULL,
  `prediksi_manpower` int DEFAULT NULL,
  `status_utilisasi` enum('Efisien','Cukup','Tidak Efisien','Dialihkan') DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `uploaded_by` (`uploaded_by`),
  CONSTRAINT `spk_documents_ibfk_1` FOREIGN KEY (`uploaded_by`) REFERENCES `users` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------
-- Struktur Tabel: spk_items
-- --------------------------------------------------------
CREATE TABLE IF NOT EXISTS `spk_items` (
  `id` int NOT NULL AUTO_INCREMENT,
  `history_id` int NOT NULL,
  `no_wo` text,
  `customer` text,
  `nama_item` varchar(150) NOT NULL,
  `qty` decimal(10,3) NOT NULL,
  `estimasi_waktu_menit` decimal(10,2) NOT NULL,
  `match_db` tinyint(1) DEFAULT '0',
  `spk_cutting` varchar(100) DEFAULT NULL,
  `ukuran_p` decimal(10,2) DEFAULT NULL,
  `ukuran_l` decimal(10,2) DEFAULT NULL,
  `ukuran_t` decimal(10,2) DEFAULT NULL,
  `qty_cutting` int DEFAULT NULL,
  `bahan_baku_p` decimal(10,2) DEFAULT NULL,
  `bahan_baku_l` decimal(10,2) DEFAULT NULL,
  `bahan_baku_t` decimal(10,2) DEFAULT NULL,
  `keterangan` text,
  `tipe_mesin` varchar(50) DEFAULT NULL,
  `tinggi_balokan` decimal(10,2) DEFAULT NULL,
  `prediksi_sb` decimal(10,2) DEFAULT NULL,
  `wo_details` text,
  PRIMARY KEY (`id`),
  KEY `history_id` (`history_id`),
  CONSTRAINT `spk_items_ibfk_1` FOREIGN KEY (`history_id`) REFERENCES `upload_history` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------
-- Struktur Tabel: stok_sisa_potong
-- --------------------------------------------------------
CREATE TABLE IF NOT EXISTS `stok_sisa_potong` (
  `id` int NOT NULL AUTO_INCREMENT,
  `no_barcode` varchar(255) DEFAULT NULL,
  `kualitas` varchar(255) DEFAULT NULL,
  `sumber_potong` varchar(50) NOT NULL,
  `p` float NOT NULL,
  `l` float NOT NULL,
  `t` float NOT NULL,
  `qty` int NOT NULL,
  `is_used` tinyint(1) DEFAULT '0',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `identitas_id` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_no_barcode` (`no_barcode`),
  KEY `idx_is_used` (`is_used`),
  KEY `idx_identitas` (`identitas_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------
-- Struktur Tabel: upload_history
-- --------------------------------------------------------
CREATE TABLE IF NOT EXISTS `upload_history` (
  `id` int NOT NULL AUTO_INCREMENT,
  `nama_file` varchar(255) NOT NULL,
  `file_unik` varchar(255) DEFAULT NULL,
  `tipe_file` varchar(10) NOT NULL,
  `diupload_oleh` varchar(100) NOT NULL,
  `tanggal_upload` datetime DEFAULT CURRENT_TIMESTAMP,
  `shift` int DEFAULT NULL,
  `total_item` int NOT NULL,
  `status` varchar(50) DEFAULT 'Locked',
  `mesin_digunakan` text,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------
-- Struktur Tabel: users
-- --------------------------------------------------------
CREATE TABLE IF NOT EXISTS `users` (
  `id` int NOT NULL AUTO_INCREMENT,
  `username` varchar(50) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `role` enum('PPC','Supervisor','Operator','Superadmin') NOT NULL,
  `name` varchar(100) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

SET FOREIGN_KEY_CHECKS = 1;
