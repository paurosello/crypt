-- libs/post/core.blood
-- name: Revision :one
SELECT n FROM meta WHERE k = 'revision';

-- name: Bump :exec
UPDATE meta SET n = n + 1 WHERE k = 'revision';

-- name: NextNumber :exec
INSERT INTO meta (k, n) VALUES (?1, 1) ON CONFLICT (k) DO UPDATE SET n = n + 1;

-- name: Counter :one
SELECT n FROM meta WHERE k = ?1;

-- name: AccountExists :one
SELECT 1 FROM accounts WHERE id = ?1;

-- name: AccountAddress :one
SELECT address FROM accounts WHERE id = ?1;

-- name: ThreadExists :one
SELECT 1 FROM threads WHERE account = ?1 AND id = ?2 AND messages > 0;

-- name: MessageRid :one
SELECT rid FROM messages WHERE account = ?1 AND id = ?2;

-- libs/post/labels.blood
-- name: CustomName :one
SELECT name FROM mailboxes WHERE id = ?1 AND account = ?2 AND role = 'custom';

-- name: AccountBoxes :many
SELECT id, name, role FROM mailboxes WHERE account = ?1 ORDER BY name ASC, id ASC;

-- name: InsertBox :exec
INSERT INTO mailboxes (id, account, name, role, ordinal) VALUES (?1, ?2, ?3, 'custom', 8);

-- name: SetBoxName :exec
UPDATE mailboxes SET name = ?1 WHERE id = ?2;
