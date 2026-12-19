-- Grooceries veritabanı: müşteri, admin ve kurye uygulamaları aynı tabloları
-- kullanır. Kimin neyi görebileceğini uygulama değil, buradaki kurallar belirler.

create type public.rol as enum ('musteri', 'kurye', 'admin');
create type public.siparis_durumu as enum
  ('bekliyor', 'hazirlaniyor', 'kurye_bekliyor', 'yolda', 'teslim_edildi', 'iptal');

-- ---------- Tablolar ----------

create table public.profiller (
  id uuid primary key references auth.users (id) on delete cascade,
  rol public.rol not null default 'musteri',
  ad text not null default '',
  telefon text not null default ''
);

create table public.marketler (
  id uuid primary key default gen_random_uuid(),
  ad text not null,
  adres text not null,
  enlem double precision not null check (enlem between -90 and 90),
  boylam double precision not null check (boylam between -180 and 180),
  teslimat_yaricapi_km numeric(5, 2) not null default 5 check (teslimat_yaricapi_km > 0),
  min_siparis numeric(10, 2) not null default 5 check (min_siparis >= 0),
  teslimat_ucreti numeric(10, 2) not null default 1.5 check (teslimat_ucreti >= 0),
  teslimat_dk int not null default 30 check (teslimat_dk > 0),
  acik boolean not null default true
);

create table public.urunler (
  id uuid primary key default gen_random_uuid(),
  market_id uuid not null references public.marketler (id) on delete cascade,
  ad text not null,
  fiyat numeric(10, 2) not null check (fiyat > 0),
  stokta boolean not null default true
);
create index on public.urunler (market_id);

create table public.siparisler (
  id bigint generated always as identity (start with 1001) primary key,
  musteri_id uuid not null references public.profiller (id),
  market_id uuid not null references public.marketler (id),
  kurye_id uuid references public.profiller (id),
  durum public.siparis_durumu not null default 'bekliyor',
  musteri_ad text not null check (trim(musteri_ad) <> ''),
  telefon text not null check (trim(telefon) <> ''),
  adres text not null check (trim(adres) <> ''),
  enlem double precision not null,
  boylam double precision not null,
  ara_toplam numeric(10, 2) not null,
  teslimat_ucreti numeric(10, 2) not null,
  olusturulma timestamptz not null default now()
);
create index on public.siparisler (musteri_id);
create index on public.siparisler (market_id);
create index on public.siparisler (kurye_id);
create index on public.siparisler (durum);

-- Ad ve fiyat kopyalanır: sonradan zam gelse de eski sipariş değişmez.
create table public.siparis_kalemleri (
  siparis_id bigint not null references public.siparisler (id) on delete cascade,
  urun_id uuid not null,
  ad text not null,
  fiyat numeric(10, 2) not null,
  adet int not null check (adet between 1 and 99),
  primary key (siparis_id, urun_id)
);

-- Kuryenin yalnızca son konumu tutulur, geçmişi saklanmaz.
create table public.kurye_konumlari (
  kurye_id uuid primary key references public.profiller (id) on delete cascade,
  enlem double precision not null check (enlem between -90 and 90),
  boylam double precision not null check (boylam between -180 and 180),
  guncellenme timestamptz not null default now()
);

-- ---------- Yardımcılar ----------

-- Her yeni üye müşteri olarak başlar. Kurye/admin rolünü admin verir.
create function public.yeni_uye() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiller (id) values (new.id);
  return new;
end $$;
create trigger yeni_uye after insert on auth.users
  for each row execute function public.yeni_uye();

create function public.rolum() returns public.rol
language sql stable security definer set search_path = '' as $$
  select rol from public.profiller where id = auth.uid()
$$;

create function public.mesafe_km(e1 double precision, b1 double precision,
                                 e2 double precision, b2 double precision)
returns double precision language sql immutable set search_path = '' as $$
  select 12742 * asin(least(1, sqrt(
    power(sin(radians(e2 - e1) / 2), 2)
    + cos(radians(e1)) * cos(radians(e2)) * power(sin(radians(b2 - b1) / 2), 2))))
$$;

-- Müşteri, yoldaki siparişinin kuryesini izleyebilir.
create function public.kuryem_mi(k uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.siparisler
    where musteri_id = auth.uid() and kurye_id = k and durum = 'yolda')
$$;

-- ---------- İşlemler ----------

create function public.yakin_marketler(p_enlem double precision, p_boylam double precision)
returns table (market public.marketler, uzaklik_km double precision)
language sql stable set search_path = '' as $$
  select m, public.mesafe_km(m.enlem, m.boylam, p_enlem, p_boylam)
  from public.marketler m
  where public.mesafe_km(m.enlem, m.boylam, p_enlem, p_boylam) <= m.teslimat_yaricapi_km
  order by 2
$$;

-- Fiyatlar telefondan değil veritabanından alınır.
-- p_kalemler: [{"urun_id": "...", "adet": 2}]
create function public.siparis_ver(
  p_market_id uuid, p_kalemler jsonb, p_ad text, p_telefon text, p_adres text,
  p_enlem double precision, p_boylam double precision)
returns bigint language plpgsql security definer set search_path = '' as $$
declare
  m public.marketler;
  v_id bigint;
  v_toplam numeric(10, 2);
  v_adet int;
begin
  if auth.uid() is null then raise exception 'Giriş yapmalısınız'; end if;
  select * into m from public.marketler where id = p_market_id;
  if not found then raise exception 'Market bulunamadı'; end if;
  if not m.acik then raise exception 'Market şu anda kapalı'; end if;
  if p_enlem is null or p_boylam is null
     or public.mesafe_km(m.enlem, m.boylam, p_enlem, p_boylam) > m.teslimat_yaricapi_km then
    raise exception 'Market bu konuma teslimat yapmıyor';
  end if;

  insert into public.siparisler (musteri_id, market_id, musteri_ad, telefon, adres,
    enlem, boylam, ara_toplam, teslimat_ucreti)
  values (auth.uid(), m.id, p_ad, p_telefon, p_adres, p_enlem, p_boylam, 0, m.teslimat_ucreti)
  returning id into v_id;

  insert into public.siparis_kalemleri (siparis_id, urun_id, ad, fiyat, adet)
  select v_id, u.id, u.ad, u.fiyat, k.adet
  from jsonb_to_recordset(p_kalemler) as k (urun_id uuid, adet int)
  join public.urunler u on u.id = k.urun_id and u.market_id = m.id and u.stokta;
  get diagnostics v_adet = row_count;

  if v_adet = 0 or v_adet <> jsonb_array_length(p_kalemler) then
    raise exception 'Sepetteki bazı ürünler artık yok';
  end if;
  select sum(fiyat * adet) into v_toplam from public.siparis_kalemleri where siparis_id = v_id;
  if v_toplam < m.min_siparis then raise exception 'Minimum sipariş tutarının altında'; end if;
  update public.siparisler set ara_toplam = v_toplam where id = v_id;
  return v_id;
end $$;

-- Aşamalar atlanamaz. Tek bir UPDATE olduğu için iki kurye aynı siparişi alamaz.
create function public.siparis_ilerlet(p_id bigint, p_yeni public.siparis_durumu)
returns void language plpgsql security definer set search_path = '' as $$
declare r public.rol := public.rolum();
begin
  update public.siparisler s
  set durum = p_yeni,
      kurye_id = case when p_yeni = 'yolda' then auth.uid() else s.kurye_id end
  where s.id = p_id and (
    (r = 'admin' and (
      (s.durum = 'bekliyor' and p_yeni = 'hazirlaniyor')
      or (s.durum = 'hazirlaniyor' and p_yeni = 'kurye_bekliyor')
      or (s.durum in ('bekliyor', 'hazirlaniyor', 'kurye_bekliyor') and p_yeni = 'iptal')))
    or (r = 'kurye' and (
      (s.durum = 'kurye_bekliyor' and p_yeni = 'yolda')
      or (s.durum = 'yolda' and p_yeni = 'teslim_edildi' and s.kurye_id = auth.uid()))));
  if not found then raise exception 'Bu işlem şu anda yapılamaz'; end if;
end $$;

-- Kurye işi almadan önce müşterinin adını, telefonunu ve tam konumunu göremez.
create function public.bekleyen_teslimatlar()
returns table (id bigint, market_ad text, market_adres text,
               market_enlem double precision, market_boylam double precision, mesafe_km numeric)
language sql stable security definer set search_path = '' as $$
  select s.id, m.ad, m.adres, m.enlem, m.boylam,
         round(public.mesafe_km(m.enlem, m.boylam, s.enlem, s.boylam)::numeric, 1)
  from public.siparisler s join public.marketler m on m.id = s.market_id
  where s.durum = 'kurye_bekliyor' and public.rolum() = 'kurye'
  order by s.olusturulma
$$;

-- ---------- Yetkiler ----------

revoke all on all tables in schema public from anon, authenticated;
revoke execute on all functions in schema public from public, anon, authenticated;

grant select on public.marketler, public.urunler to anon, authenticated;
grant insert, update, delete on public.marketler, public.urunler to authenticated;
grant select on public.profiller, public.siparisler, public.siparis_kalemleri,
  public.kurye_konumlari to authenticated;
grant update (ad, telefon) on public.profiller to authenticated; -- rol bilerek yok
grant insert, update, delete on public.kurye_konumlari to authenticated;

grant execute on function public.mesafe_km, public.yakin_marketler to anon, authenticated;
grant execute on function public.rolum, public.kuryem_mi, public.siparis_ver,
  public.siparis_ilerlet, public.bekleyen_teslimatlar to authenticated;

alter table public.profiller enable row level security;
alter table public.marketler enable row level security;
alter table public.urunler enable row level security;
alter table public.siparisler enable row level security;
alter table public.siparis_kalemleri enable row level security;
alter table public.kurye_konumlari enable row level security;

create policy "kendi profili veya admin" on public.profiller for select to authenticated
  using (id = auth.uid() or public.rolum() = 'admin');
create policy "kendi profilini düzenler" on public.profiller for update to authenticated
  using (id = auth.uid()) with check (id = auth.uid());

create policy "herkes görür" on public.marketler for select to anon, authenticated using (true);
create policy "admin yönetir" on public.marketler for all to authenticated
  using (public.rolum() = 'admin') with check (public.rolum() = 'admin');
create policy "herkes görür" on public.urunler for select to anon, authenticated using (true);
create policy "admin yönetir" on public.urunler for all to authenticated
  using (public.rolum() = 'admin') with check (public.rolum() = 'admin');

create policy "müşteri, admin, teslim eden kurye" on public.siparisler for select to authenticated
  using (musteri_id = auth.uid() or public.rolum() = 'admin'
         or (kurye_id = auth.uid() and durum = 'yolda'));
create policy "siparişi gören kalemleri görür" on public.siparis_kalemleri for select to authenticated
  using (exists (select 1 from public.siparisler s where s.id = siparis_id));

create policy "kurye kendi konumunu yazar" on public.kurye_konumlari for all to authenticated
  using (kurye_id = auth.uid() and public.rolum() = 'kurye')
  with check (kurye_id = auth.uid() and public.rolum() = 'kurye');
create policy "admin ve bekleyen müşteri görür" on public.kurye_konumlari for select to authenticated
  using (public.rolum() = 'admin' or public.kuryem_mi(kurye_id));

-- Ekranların anında güncellenmesi için (Supabase Realtime).
alter publication supabase_realtime add table public.siparisler, public.kurye_konumlari;
