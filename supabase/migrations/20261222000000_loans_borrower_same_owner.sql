-- Security: a loan may only reference a borrower with the SAME owner.
--
-- RLS checked loans.owner_id but not who owns borrower_id, and foreign-key
-- checks bypass RLS. A user who knew another user's borrower id could attach a
-- loan to it, which (1) let auto-nudge email that borrower and (2) blocked the
-- real owner from deleting the borrower or their account.
--
-- If this fails on existing data, inspect the mismatches first:
--   select l.id from loans l join borrowers b on b.id = l.borrower_id
--   where l.owner_id <> b.owner_id;

alter table borrowers
  add constraint borrowers_id_owner_key unique (id, owner_id);

alter table loans
  add constraint loans_borrower_same_owner_fkey
  foreign key (borrower_id, owner_id) references borrowers (id, owner_id);

-- Superseded by the composite key. Keeping both would also make PostgREST's
-- `borrowers(...)` embed ambiguous and break the auto-nudge query.
alter table loans drop constraint loans_borrower_id_fkey;
