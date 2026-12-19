-- Her satır bir kuralı dener; biri bozulursa betik hata ile durur.
insert into auth.users select ('00000000-0000-0000-0000-00000000000' || n)::uuid from generate_series(1, 5) n;
-- 1,2 müşteri; 3,4 kurye; 5 admin
update public.profiller set rol = 'kurye' where id::text ~ '[34]$';
update public.profiller set rol = 'admin' where id::text ~ '5$';
insert into public.marketler (id, ad, adres, enlem, boylam) values
  ('10000000-0000-0000-0000-000000000001', 'Nikos', 'Merkez', 41.1349, 24.8880);
insert into public.urunler (id, market_id, ad, fiyat) values
  ('20000000-0000-0000-0000-000000000001', '10000000-0000-0000-0000-000000000001', 'Elma', 2.50);

create function public.kim(n int) returns void language sql as $$
  select set_config('test.uid', case when n = 0 then '' else '00000000-0000-0000-0000-00000000000' || n end, false) $$;
create function public.esit(ad text, a anyelement, b anyelement) returns void language plpgsql as $$
begin if a is distinct from b then raise exception 'BAŞARISIZ %: % <> %', ad, a, b; end if;
  raise notice 'tamam: %', ad; end $$;
create function public.hata(ad text, komut text) returns void language plpgsql as $$
begin
  begin execute komut; exception when others then raise notice 'tamam: % (%)', ad, sqlerrm; return; end;
  raise exception 'BAŞARISIZ %: hata bekleniyordu', ad;
end $$;
create function public.ver(adet int, enlem float8 default 41.14) returns bigint language sql as $$
  select public.siparis_ver('10000000-0000-0000-0000-000000000001',
    jsonb_build_array(jsonb_build_object('urun_id', '20000000-0000-0000-0000-000000000001', 'adet', adet)),
    'Ayşe', '25410', 'Sokak 1', enlem, 24.888) $$;
grant execute on function public.kim, public.esit, public.hata, public.ver to anon, authenticated;

set role anon;
select public.kim(0);
select public.esit('misafir marketi görür', (select count(*) from public.marketler), 1::bigint);
select public.esit('yakın market', (select count(*) from public.yakin_marketler(41.14, 24.888)), 1::bigint);
select public.esit('Kavala kapsam dışı', (select count(*) from public.yakin_marketler(40.9396, 24.4069)), 0::bigint);
select public.hata('misafir sipariş veremez', 'select public.ver(2)');
select public.hata('misafir siparişleri okuyamaz', 'select * from public.siparisler');

set role authenticated;
select public.kim(1);
select public.hata('minimum tutar', 'select public.ver(1)');
select public.hata('bölge dışı', 'select public.ver(2, 40.9)');
select public.hata('negatif adet', 'select public.ver(-2)');
select public.hata('boş sepet', $$select public.siparis_ver('10000000-0000-0000-0000-000000000001', '[]', 'a', '1', 'x', 41.14, 24.888)$$);
select public.esit('sipariş numarası döner', public.ver(2) > 1000, true);
select id as sip from public.siparisler \gset
select public.esit('tutar sunucuda hesaplanır', (select ara_toplam from public.siparisler), 5.00);
select public.hata('müşteri onaylayamaz', format('select public.siparis_ilerlet(%s, ''hazirlaniyor'')', :sip));
select public.hata('müşteri kendini admin yapamaz', $$update public.profiller set rol = 'admin'$$);
select public.hata('sipariş doğrudan değiştirilemez', 'update public.siparisler set ara_toplam = 0');
with x as (update public.urunler set fiyat = 0.01 returning 1)
  select public.esit('müşteri fiyat değiştiremez', count(*), 0::bigint) from x;

select public.kim(2);
select public.esit('başka müşteri siparişi göremez', (select count(*) from public.siparisler), 0::bigint);
select public.esit('başka müşteri kalemleri göremez', (select count(*) from public.siparis_kalemleri), 0::bigint);

select public.kim(5);
select public.hata('aşama atlanamaz', format('select public.siparis_ilerlet(%s, ''kurye_bekliyor'')', :sip));
select public.siparis_ilerlet(:sip, 'hazirlaniyor');
select public.siparis_ilerlet(:sip, 'kurye_bekliyor');

select public.kim(3);
select public.esit('kurye işi listede görür', (select count(*) from public.bekleyen_teslimatlar()), 1::bigint);
select public.esit('almadan müşteriyi göremez', (select count(*) from public.siparisler), 0::bigint);
select public.siparis_ilerlet(:sip, 'yolda');
select public.esit('alınca konumu görür', (select enlem from public.siparisler), 41.14::float8);
insert into public.kurye_konumlari (kurye_id, enlem, boylam) values (auth.uid(), 41.136, 24.888);

select public.kim(4);
select public.hata('ikinci kurye alamaz', format('select public.siparis_ilerlet(%s, ''yolda'')', :sip));
select public.hata('başkasının siparişini teslim edemez', format('select public.siparis_ilerlet(%s, ''teslim_edildi'')', :sip));
select public.esit('diğer kuryenin konumunu göremez', (select count(*) from public.kurye_konumlari), 0::bigint);

select public.kim(1);
select public.esit('müşteri kuryesini izler', (select count(*) from public.kurye_konumlari), 1::bigint);
select public.hata('müşteri konum yazamaz', 'insert into public.kurye_konumlari values (auth.uid(), 1, 1)');
select public.kim(2);
select public.esit('başkası kuryeyi izleyemez', (select count(*) from public.kurye_konumlari), 0::bigint);

select public.kim(5);
select public.hata('yoldaki sipariş iptal edilemez', format('select public.siparis_ilerlet(%s, ''iptal'')', :sip));
select public.kim(3);
select public.siparis_ilerlet(:sip, 'teslim_edildi');
select public.esit('teslimden sonra müşteri bilgisi kapanır', (select count(*) from public.siparisler), 0::bigint);
select public.kim(1);
select public.esit('teslimden sonra kurye izlenemez', (select count(*) from public.kurye_konumlari), 0::bigint);
\echo TUM KURALLAR GECTI
