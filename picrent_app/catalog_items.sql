-- Jalankan sekali di phpMyAdmin pada database db_picrent
CREATE TABLE IF NOT EXISTS catalog_items (
  id INT AUTO_INCREMENT PRIMARY KEY,
  item_type ENUM('FOTOGRAFER','VIDEOGRAFER','KAMERA','LENSA') NOT NULL,
  name VARCHAR(180) NOT NULL,
  brand VARCHAR(100) DEFAULT '',
  category VARCHAR(120) DEFAULT '',
  description TEXT,
  price INT NOT NULL DEFAULT 0,
  image_url VARCHAR(500) DEFAULT '',
  stock INT NOT NULL DEFAULT 1,
  is_available TINYINT(1) NOT NULL DEFAULT 1,
  details_json LONGTEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_catalog_type (item_type),
  INDEX idx_catalog_active (is_available)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
