-- Keep the existing Firebase account as Islandora Super Admin.
-- The INSERT is a no-op if this account is not present in the users table.
INSERT INTO admin_users(firebase_uid,role,is_active)
SELECT firebase_uid,'super_admin',1
FROM users
WHERE firebase_uid='T6oFHXzviqSb1cqoTVk5rZqGxiZ2'
ON CONFLICT(firebase_uid) DO UPDATE SET
  role='super_admin',
  is_active=1;
