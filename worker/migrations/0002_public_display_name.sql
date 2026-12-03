ALTER TABLE users ADD COLUMN display_name TEXT;
UPDATE users SET display_name='Islandora Player' WHERE display_name IS NULL OR trim(display_name)='';
