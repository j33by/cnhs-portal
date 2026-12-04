-- Run after 020. Safe to run more than once.
-- The terminal is the truth for "who is device ID N": a fingerprint is stored under the ID on the terminal, so an ID that holds
-- a fingerprint must never be re-used for another student. These columns let the server know that.
alter table device_people add column if not exists has_fingerprint boolean;            -- null = unknown (no UserInfo.dat seen yet)
alter table device_people add column if not exists on_device boolean not null default true;   -- false = was on the terminal, gone from its last full export
