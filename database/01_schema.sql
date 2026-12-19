-- ============================================================
-- BloodLink Campus - Database Schema
-- File: database/01_schema.sql
-- Jalankan di phpMyAdmin (tab SQL) setelah database bloodlink_campus dibuat
-- ============================================================

USE bloodlink_campus;

-- Tabel 1: users - akun pengguna (pendonor / penerima / admin)
CREATE TABLE IF NOT EXISTS users (
  id              VARCHAR(36)  PRIMARY KEY,
  nama            VARCHAR(100) NOT NULL,
  email           VARCHAR(150) NOT NULL UNIQUE,
  password_hash   VARCHAR(255) NOT NULL,
  role            ENUM('pendonor','penerima','admin') NOT NULL,
  no_telepon      VARCHAR(20),
  is_active       TINYINT(1)   NOT NULL DEFAULT 1,
  created_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
                              ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_users_role (role),
  INDEX idx_users_email (email)
) ENGINE=InnoDB;

-- Tabel 2: donor_profiles - profil detail khusus pendonor
CREATE TABLE IF NOT EXISTS donor_profiles (
  id              VARCHAR(36)  PRIMARY KEY,
  user_id         VARCHAR(36)  NOT NULL UNIQUE,
  golongan_darah  ENUM('A','B','AB','O') NOT NULL,
  rhesus          ENUM('+','-') NOT NULL,
  berat_badan     INT,
  tanggal_terakhir_donor DATE,
  lokasi          VARCHAR(100) NOT NULL,
  status_verifikasi TINYINT(1) NOT NULL DEFAULT 0,
  created_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
                              ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_donor_user
    FOREIGN KEY (user_id) REFERENCES users(id)
    ON DELETE CASCADE ON UPDATE CASCADE,
  INDEX idx_donor_blood (golongan_darah, rhesus),
  INDEX idx_donor_lokasi (lokasi),
  INDEX idx_donor_verifikasi (status_verifikasi)
) ENGINE=InnoDB;

-- Tabel 3: blood_requests - permintaan darah dari penerima
CREATE TABLE IF NOT EXISTS blood_requests (
  id              VARCHAR(36)  PRIMARY KEY,
  penerima_id     VARCHAR(36)  NOT NULL,
  golongan_darah_dibutuhkan ENUM('A','B','AB','O') NOT NULL,
  rhesus_dibutuhkan ENUM('+','-') NOT NULL,
  jumlah_unit     INT          NOT NULL DEFAULT 1,
  lokasi          VARCHAR(100) NOT NULL,
  catatan         TEXT,
  status          ENUM('open','matched','fulfilled','cancelled')
                  NOT NULL DEFAULT 'open',
  created_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
                              ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_request_penerima
    FOREIGN KEY (penerima_id) REFERENCES users(id)
    ON DELETE CASCADE ON UPDATE CASCADE,
  INDEX idx_request_status (status),
  INDEX idx_request_blood (golongan_darah_dibutuhkan, rhesus_dibutuhkan),
  INDEX idx_request_lokasi (lokasi)
) ENGINE=InnoDB;

-- Tabel 4: donor_matches - record matching pendonor & request
CREATE TABLE IF NOT EXISTS donor_matches (
  id              VARCHAR(36)  PRIMARY KEY,
  request_id      VARCHAR(36)  NOT NULL,
  pendonor_id     VARCHAR(36)  NOT NULL,
  status          ENUM('pending','accepted','rejected','completed')
                  NOT NULL DEFAULT 'pending',
  matched_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  responded_at    TIMESTAMP    NULL,
  CONSTRAINT fk_match_request
    FOREIGN KEY (request_id) REFERENCES blood_requests(id)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_match_pendonor
    FOREIGN KEY (pendonor_id) REFERENCES users(id)
    ON DELETE CASCADE ON UPDATE CASCADE,
  INDEX idx_match_status (status)
) ENGINE=InnoDB;

-- Tabel 5: notifications - notifikasi in-app
CREATE TABLE IF NOT EXISTS notifications (
  id              VARCHAR(36)  PRIMARY KEY,
  user_id         VARCHAR(36)  NOT NULL,
  judul           VARCHAR(150) NOT NULL,
  pesan           TEXT         NOT NULL,
  tipe            ENUM('info','request','system') NOT NULL DEFAULT 'info',
  is_read         TINYINT(1)   NOT NULL DEFAULT 0,
  created_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_notif_user
    FOREIGN KEY (user_id) REFERENCES users(id)
    ON DELETE CASCADE ON UPDATE CASCADE,
  INDEX idx_notif_user_read (user_id, is_read)
) ENGINE=InnoDB;

-- Tabel 6: audit_logs - log aktivitas admin & sistem
CREATE TABLE IF NOT EXISTS audit_logs (
  id              BIGINT       AUTO_INCREMENT PRIMARY KEY,
  user_id         VARCHAR(36)  NULL,
  aksi            VARCHAR(100) NOT NULL,
  target          VARCHAR(100),
  detail          TEXT,
  ip_address      VARCHAR(45),
  created_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_audit_user (user_id),
  INDEX idx_audit_aksi (aksi),
  INDEX idx_audit_created (created_at)
) ENGINE=InnoDB;

-- Tabel 7: refresh_tokens - untuk fitur refresh JWT (opsional)
CREATE TABLE IF NOT EXISTS refresh_tokens (
  id              VARCHAR(36)  PRIMARY KEY,
  user_id         VARCHAR(36)  NOT NULL,
  token           VARCHAR(500) NOT NULL UNIQUE,
  expires_at      TIMESTAMP    NOT NULL,
  created_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  revoked_at      TIMESTAMP    NULL,
  CONSTRAINT fk_refresh_user
    FOREIGN KEY (user_id) REFERENCES users(id)
    ON DELETE CASCADE ON UPDATE CASCADE,
  INDEX idx_refresh_token (token),
  INDEX idx_refresh_user (user_id)
) ENGINE=InnoDB;
