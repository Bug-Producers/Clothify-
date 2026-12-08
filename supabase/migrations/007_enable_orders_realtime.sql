-- Clothify — Enable Supabase Realtime Postgres Changes for public.orders
-- Allows live synchronization between customer mobile order tracking
-- and the web Admin Dashboard order management console.

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_publication_tables
    WHERE pubname = 'supabase_realtime'
      AND schemaname = 'public'
      AND tablename = 'orders'
  ) THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.orders;
  END IF;
END
$$;
