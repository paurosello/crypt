CREATE TABLE meta (k TEXT PRIMARY KEY NOT NULL, n INTEGER NOT NULL DEFAULT 0, v TEXT NOT NULL DEFAULT '') WITHOUT ROWID;
CREATE TABLE accounts (
    id TEXT PRIMARY KEY NOT NULL,
    name TEXT NOT NULL,
    kind TEXT NOT NULL,
    owner TEXT NOT NULL,
    address TEXT NOT NULL,
    hue INTEGER NOT NULL,
    ordinal INTEGER NOT NULL,
    created_ms INTEGER NOT NULL
) WITHOUT ROWID;
CREATE TABLE mailboxes (
    id TEXT PRIMARY KEY NOT NULL,
    account TEXT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    role TEXT NOT NULL,
    ordinal INTEGER NOT NULL,
    UNIQUE (account, name)
) WITHOUT ROWID;
CREATE INDEX mailboxes_role ON mailboxes (role, account);
CREATE TABLE threads (
    account TEXT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
    id TEXT NOT NULL,
    subject TEXT NOT NULL,
    category TEXT NOT NULL,
    basis TEXT NOT NULL,
    messages INTEGER NOT NULL DEFAULT 0,
    date INTEGER NOT NULL DEFAULT 0,
    PRIMARY KEY (account, id)
) WITHOUT ROWID;
CREATE TABLE messages (
    rid INTEGER PRIMARY KEY,
    account TEXT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
    id TEXT NOT NULL,
    thread TEXT NOT NULL,
    sender TEXT NOT NULL,
    address TEXT NOT NULL,
    recipients TEXT NOT NULL,
    cc TEXT NOT NULL DEFAULT '',
    subject TEXT NOT NULL,
    date INTEGER NOT NULL,
    preview TEXT NOT NULL,
    text TEXT NOT NULL,
    html TEXT NOT NULL,
    unread INTEGER NOT NULL CHECK (unread IN (0, 1)),
    starred INTEGER NOT NULL DEFAULT 0 CHECK (starred IN (0, 1)),
    from_me INTEGER NOT NULL DEFAULT 0 CHECK (from_me IN (0, 1)),
    files INTEGER NOT NULL DEFAULT 0,
    mid TEXT NOT NULL DEFAULT '',
    size INTEGER NOT NULL DEFAULT 0,
    UNIQUE (account, id)
);
CREATE INDEX messages_thread ON messages (account, thread, date, rid);
ALTER TABLE messages ADD COLUMN refs TEXT NOT NULL DEFAULT '[]';
CREATE INDEX messages_mid ON messages (account, mid);
