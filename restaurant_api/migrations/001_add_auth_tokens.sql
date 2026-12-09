-- Adds token-based authentication ("login wristband") support.
--
-- Run this once against the `rsmc` database before deploying the new
-- login.php / auth.php code. Safe to re-run (IF NOT EXISTS).
--
-- Usage:
--   mysql -u root rsmc < migrations/001_add_auth_tokens.sql

CREATE TABLE IF NOT EXISTS auth_tokens (
    tokenId INT AUTO_INCREMENT PRIMARY KEY,
    token VARCHAR(64) NOT NULL,
    userId INT NOT NULL,
    restaurantId INT NOT NULL,
    role VARCHAR(20) NOT NULL,
    expiresAt DATETIME NOT NULL,
    createdAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uniq_token (token),
    KEY idx_userId (userId),
    KEY idx_expiresAt (expiresAt)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
