-- Criminal (หัวแดง) System upgrade
-- Adds criminal_until column to store when criminal status expires (UNIX timestamp, 0 = none)
ALTER TABLE `char` ADD COLUMN `criminal_until` INT UNSIGNED NOT NULL DEFAULT 0;
