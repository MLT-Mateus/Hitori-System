CREATE TABLE public.portfolios (
  owner_id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  name text NOT NULL DEFAULT '' CHECK (length(name) <= 120),
  draft_slug text NOT NULL DEFAULT '' CHECK (length(draft_slug) <= 63),
  bio text NOT NULL DEFAULT '' CHECK (length(bio) <= 2000),
  sections jsonb NOT NULL DEFAULT '[]' CHECK (jsonb_typeof(sections) = 'array')
);
ALTER TABLE public.portfolios ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.portfolios FROM PUBLIC, anon, authenticated;
GRANT SELECT, INSERT, UPDATE ON public.portfolios TO authenticated;
CREATE POLICY own_draft ON public.portfolios TO authenticated
  USING ((SELECT auth.uid()) = owner_id) WITH CHECK ((SELECT auth.uid()) = owner_id);

-- Snapshot independente. A leitura anônima expõe somente as colunas públicas.
CREATE TABLE public.publications (
  owner_id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  slug text UNIQUE NOT NULL CHECK (slug ~ '^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$'
    AND slug NOT IN ('painel','login','cadastro','auth','api','www','portfolio','portifolio',
      'portfolio-api','design-system','healthz','recuperar-senha','redefinir-senha','mail','admin')),
  name text NOT NULL CHECK (length(trim(name)) BETWEEN 1 AND 120),
  bio text NOT NULL CHECK (length(bio) <= 2000)
);
ALTER TABLE public.publications ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.publications FROM PUBLIC, anon, authenticated;
GRANT SELECT (slug,name,bio) ON public.publications TO anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.publications TO authenticated;
CREATE POLICY read_publication ON public.publications FOR SELECT TO anon USING (true);
CREATE POLICY manage_publication ON public.publications TO authenticated
  USING (owner_id = (SELECT auth.uid())) WITH CHECK (owner_id = (SELECT auth.uid()));

INSERT INTO storage.buckets (id,name,public,file_size_limit,allowed_mime_types)
VALUES ('portfolio-media','portfolio-media',false,52428800,
  ARRAY['image/jpeg','image/png','image/webp','video/mp4','video/webm']);
CREATE POLICY own_portfolio_files ON storage.objects TO authenticated
  USING (bucket_id='portfolio-media' AND (storage.foldername(name))[1]=(SELECT auth.uid())::text)
  WITH CHECK (bucket_id='portfolio-media' AND (storage.foldername(name))[1]=(SELECT auth.uid())::text);

NOTIFY pgrst, 'reload schema';
