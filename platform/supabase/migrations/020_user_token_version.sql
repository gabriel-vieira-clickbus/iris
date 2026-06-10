-- F-02 fix: session invalidation on password reset.
--
-- The app uses NextAuth's JWT strategy (no server-side session store), so the
-- old `DELETE FROM sessions` in resetPassword() was a no-op and reset passwords
-- left previously-issued JWTs valid for their full 30-day maxAge.
--
-- `token_version` is a monotonic counter stamped into each JWT at sign-in and
-- re-checked in the NextAuth `session` callback. Bumping it (on password reset
-- or a forced logout) makes every token minted before the bump fail the check.
alter table public.users
  add column if not exists token_version integer not null default 0;
