-- Product documents, immutable publications, private media and optimistic concurrency.
ALTER TABLE public.portfolios ADD COLUMN document jsonb,
  ADD COLUMN revision bigint NOT NULL DEFAULT 0,
  ADD COLUMN updated_at timestamptz NOT NULL DEFAULT now();
ALTER TABLE public.publications ADD COLUMN document jsonb,
  ADD COLUMN version bigint NOT NULL DEFAULT 1,
  ADD COLUMN published_at timestamptz NOT NULL DEFAULT now(),
  ADD COLUMN active boolean NOT NULL DEFAULT true,
  ADD COLUMN source_revision bigint NOT NULL DEFAULT 0;
CREATE TABLE public.media_assets (
 id uuid PRIMARY KEY, owner_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
 path text UNIQUE NOT NULL, mime text NOT NULL CHECK(mime IN ('image/png','image/jpeg','image/webp')),
 bytes integer NOT NULL CHECK(bytes BETWEEN 1 AND 10485760),
 width integer NOT NULL CHECK(width>0),height integer NOT NULL CHECK(height>0),
 ready boolean NOT NULL DEFAULT false, created_at timestamptz NOT NULL DEFAULT now(),
 CHECK(width::bigint*height<=24000000), CHECK(path=owner_id::text||'/'||id::text)
);
CREATE TABLE public.publication_history (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), owner_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
 version bigint NOT NULL, document jsonb NOT NULL, created_at timestamptz NOT NULL DEFAULT now(),
 UNIQUE(owner_id,version)
);
CREATE TABLE public.publication_assets (
 owner_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
 version bigint NOT NULL, asset_id uuid NOT NULL REFERENCES public.media_assets(id),
 PRIMARY KEY(owner_id,version,asset_id)
);
CREATE TABLE public.publication_events (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,owner_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
 event text NOT NULL,version bigint, created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE public.domain_bindings (
 hostname text PRIMARY KEY,owner_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
 status text NOT NULL DEFAULT 'not_configured' CHECK(status IN ('not_configured','dns_pending','tls_pending','active','error')),
 CHECK(hostname ~ '^[a-z0-9][a-z0-9-]*\.hitori\.agency$')
);
CREATE TABLE public.reserved_names (name text PRIMARY KEY, owner_id uuid REFERENCES auth.users(id) ON DELETE SET NULL);
INSERT INTO public.reserved_names(name) SELECT unnest(ARRAY['painel','login','cadastro','auth','api','www','portfolio','portifolio','portfolio-api','design-system','healthz','recuperar-senha','redefinir-senha','mail','admin','smtp','ftp','status','test','live','n8n']);
INSERT INTO public.reserved_names(name,owner_id) SELECT slug,owner_id FROM public.publications ON CONFLICT DO NOTHING;
ALTER TABLE public.media_assets ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.publication_history ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.publication_assets ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.publication_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.domain_bindings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reserved_names ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.media_assets,public.publication_history,public.publication_assets,public.publication_events,public.domain_bindings,public.reserved_names FROM PUBLIC,anon,authenticated;
GRANT SELECT ON public.media_assets,public.publication_history,public.publication_events,public.domain_bindings TO authenticated;
CREATE POLICY own_asset ON public.media_assets FOR SELECT TO authenticated USING(owner_id=(SELECT auth.uid()));
CREATE POLICY own_history ON public.publication_history FOR SELECT TO authenticated USING(owner_id=(SELECT auth.uid()));
CREATE POLICY own_events ON public.publication_events FOR SELECT TO authenticated USING(owner_id=(SELECT auth.uid()));
CREATE POLICY own_domain ON public.domain_bindings FOR SELECT TO authenticated USING(owner_id=(SELECT auth.uid()));
REVOKE INSERT,UPDATE,DELETE ON public.portfolios,public.publications FROM authenticated;
REVOKE SELECT ON public.publications FROM anon;
GRANT SELECT(slug,name,bio,document,version,published_at,active) ON public.publications TO anon;
DROP POLICY read_publication ON public.publications;
CREATE POLICY read_publication ON public.publications FOR SELECT TO anon USING(active);
GRANT ALL ON public.media_assets,public.publication_history,public.publication_assets,public.publication_events,public.domain_bindings,public.reserved_names TO service_role;
GRANT ALL ON public.portfolios,public.publications TO service_role;
GRANT USAGE,SELECT ON SEQUENCE public.publication_events_id_seq TO service_role;
-- All storage writes and reads pass through validated server endpoints. No signed public URLs.
DROP POLICY own_portfolio_files ON storage.objects;
UPDATE storage.buckets SET file_size_limit=10485760,allowed_mime_types=ARRAY['image/jpeg','image/png','image/webp'] WHERE id='portfolio-media';

CREATE FUNCTION public.document_asset_ids(doc jsonb) RETURNS SETOF uuid
LANGUAGE sql IMMUTABLE SET search_path='' AS $$
 SELECT DISTINCT (v #>> '{}')::uuid FROM jsonb_path_query(doc,'$.**.asset') AS t(v)
 WHERE jsonb_typeof(v)='string' AND v #>> '{}' <> ''
$$;
CREATE FUNCTION public.validate_portfolio_document(doc jsonb) RETURNS void
LANGUAGE plpgsql SET search_path='' AS $$
BEGIN
 IF jsonb_typeof(doc)<>'object' OR (doc->>'schemaVersion') IS DISTINCT FROM '1'
 OR jsonb_typeof(doc->'profile') IS DISTINCT FROM 'object'
 OR jsonb_typeof(doc->'appearance') IS DISTINCT FROM 'object'
 OR jsonb_typeof(doc->'sections') IS DISTINCT FROM 'array'
 OR octet_length(doc::text)>1048576 OR jsonb_array_length(doc->'sections')>30
 OR length(doc->'profile'->>'name')>120 OR length(doc->'profile'->>'bio')>2000
 THEN RAISE EXCEPTION 'invalid_document'; END IF;
END $$;

CREATE FUNCTION public.save_portfolio(p_document jsonb,p_slug text,p_revision bigint) RETURNS bigint
LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $$
DECLARE uid uuid:=auth.uid(); current_revision bigint; next_revision bigint;
BEGIN
 IF uid IS NULL THEN RAISE EXCEPTION 'unauthorized'; END IF;
 PERFORM public.validate_portfolio_document(p_document);
 IF length(p_slug)>50 THEN RAISE EXCEPTION 'invalid_slug'; END IF;
 INSERT INTO public.portfolios(owner_id) VALUES(uid) ON CONFLICT DO NOTHING;
 SELECT revision INTO current_revision FROM public.portfolios WHERE owner_id=uid FOR UPDATE;
 IF current_revision<>p_revision THEN RAISE EXCEPTION 'revision_conflict'; END IF;
 IF EXISTS(SELECT 1 FROM public.document_asset_ids(p_document) a(id) LEFT JOIN public.media_assets m ON m.id=a.id AND m.owner_id=uid AND m.ready WHERE m.id IS NULL)
 THEN RAISE EXCEPTION 'invalid_asset'; END IF;
 next_revision:=current_revision+1;
 UPDATE public.portfolios SET document=p_document,name=p_document->'profile'->>'name',
 bio=p_document->'profile'->>'bio',draft_slug=p_slug,revision=next_revision,updated_at=now() WHERE owner_id=uid;
 RETURN next_revision;
END $$;

CREATE FUNCTION public.publish_portfolio(p_revision bigint) RETURNS bigint
LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $$
DECLARE uid uuid:=auth.uid(); d public.portfolios; old_slug text; v bigint; reserved_owner uuid;
BEGIN
 IF uid IS NULL THEN RAISE EXCEPTION 'unauthorized'; END IF;
 SELECT * INTO d FROM public.portfolios WHERE owner_id=uid FOR UPDATE;
 IF d.owner_id IS NULL OR d.revision<>p_revision THEN RAISE EXCEPTION 'revision_conflict'; END IF;
 PERFORM public.validate_portfolio_document(d.document);
 IF length(trim(d.name))=0 OR d.draft_slug !~ '^[a-z0-9]([a-z0-9-]{1,48}[a-z0-9])$'
 OR NOT EXISTS(SELECT 1 FROM jsonb_array_elements(d.document->'sections') s
 WHERE s->>'type'='projects' AND coalesce((s->>'visible')::boolean,true)
 AND jsonb_array_length(s->'items')>0) THEN RAISE EXCEPTION 'incomplete_portfolio'; END IF;
 INSERT INTO public.reserved_names(name,owner_id) VALUES(d.draft_slug,uid) ON CONFLICT DO NOTHING;
 SELECT owner_id INTO reserved_owner FROM public.reserved_names WHERE name=d.draft_slug;
 IF reserved_owner IS DISTINCT FROM uid THEN RAISE EXCEPTION 'slug_unavailable'; END IF;
 SELECT slug INTO old_slug FROM public.publications WHERE owner_id=uid;
 SELECT coalesce(max(version),0)+1 INTO v FROM public.publication_history WHERE owner_id=uid;
 INSERT INTO public.publication_history(owner_id,version,document) VALUES(uid,v,d.document);
 INSERT INTO public.publication_assets(owner_id,version,asset_id) SELECT uid,v,id FROM public.document_asset_ids(d.document) a(id);
 INSERT INTO public.publications(owner_id,slug,name,bio,document,version,active,published_at,source_revision)
 VALUES(uid,d.draft_slug,d.name,d.bio,d.document,v,true,now(),d.revision) ON CONFLICT(owner_id) DO UPDATE
 SET slug=excluded.slug,name=excluded.name,bio=excluded.bio,document=excluded.document,version=v,active=true,published_at=now(),source_revision=d.revision;
 IF old_slug IS DISTINCT FROM d.draft_slug THEN UPDATE public.domain_bindings SET status='not_configured' WHERE owner_id=uid; END IF;
 INSERT INTO public.publication_events(owner_id,event,version) VALUES(uid,'publish',v);
 RETURN v;
END $$;
CREATE FUNCTION public.unpublish_portfolio() RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $$
DECLARE uid uuid:=auth.uid(); BEGIN
 IF uid IS NULL THEN RAISE EXCEPTION 'unauthorized'; END IF;
 PERFORM 1 FROM public.portfolios WHERE owner_id=uid FOR UPDATE;
 UPDATE public.publications SET active=false WHERE owner_id=uid;
 INSERT INTO public.publication_events(owner_id,event) VALUES(uid,'unpublish');
END $$;
CREATE FUNCTION public.reserve_media(p_id uuid,p_owner uuid,p_mime text,p_bytes integer,p_width integer,p_height integer)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $$
BEGIN
 PERFORM pg_advisory_xact_lock(hashtextextended(p_owner::text,0));
 IF (SELECT coalesce(sum(bytes),0) FROM public.media_assets WHERE owner_id=p_owner)+p_bytes>209715200 THEN RAISE EXCEPTION 'quota_exceeded'; END IF;
 INSERT INTO public.media_assets(id,owner_id,path,mime,bytes,width,height) VALUES(p_id,p_owner,p_owner::text||'/'||p_id::text,p_mime,p_bytes,p_width,p_height);
END $$;
REVOKE ALL ON FUNCTION public.document_asset_ids(jsonb),public.validate_portfolio_document(jsonb),public.save_portfolio(jsonb,text,bigint),public.publish_portfolio(bigint),public.unpublish_portfolio(),public.reserve_media(uuid,uuid,text,integer,integer,integer) FROM PUBLIC,anon,authenticated;
GRANT EXECUTE ON FUNCTION public.save_portfolio(jsonb,text,bigint),public.publish_portfolio(bigint),public.unpublish_portfolio() TO authenticated;
GRANT EXECUTE ON FUNCTION public.reserve_media(uuid,uuid,text,integer,integer,integer) TO service_role;
NOTIFY pgrst,'reload schema';
