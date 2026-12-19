import 'package:flutter/material.dart';
import 'package:grooceries/core/state/oturum_deposu.dart';
import 'package:grooceries/core/sunucu/sunucu.dart';
import 'package:grooceries/core/widgets/ortak.dart';

class GirisView extends StatefulWidget {
  /// Yalnızca müşteriler kendileri üye olabilir.
  final bool kayitAcik;
  final VoidCallback? girisSonrasi;
  const GirisView({super.key, this.kayitAcik = false, this.girisSonrasi});

  @override
  State<GirisView> createState() => _GirisViewState();
}

class _GirisViewState extends State<GirisView> {
  final _form = GlobalKey<FormState>();
  final _eposta = TextEditingController();
  final _sifre = TextEditingController();
  bool _kayit = false;
  bool _bekliyor = false;

  @override
  void dispose() {
    _eposta.dispose();
    _sifre.dispose();
    super.dispose();
  }

  Future<void> _gonder() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _bekliyor = true);
    var onayGerek = false;
    final oldu = await calistir(context, () async {
      final eposta = _eposta.text.trim();
      if (_kayit) {
        onayGerek = !await sunucu.kayitOl(eposta, _sifre.text);
      } else {
        await sunucu.girisYap(eposta, _sifre.text);
      }
      await oturumDeposu.yenile();
    });
    if (!mounted) return;
    setState(() {
      _bekliyor = false;
      if (onayGerek) _kayit = false;
    });
    if (onayGerek) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('E-postanıza gelen bağlantıyı onaylayıp giriş yapın'),
        ),
      );
    } else if (oldu) {
      widget.girisSonrasi?.call();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(_kayit ? 'Üye ol' : 'Giriş yap')),
    body: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: AutofillGroup(
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _eposta,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    decoration: const InputDecoration(labelText: 'E-posta'),
                    validator: (v) => v != null && v.contains('@')
                        ? null
                        : 'Geçerli bir e-posta girin',
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _sifre,
                    obscureText: true,
                    autofillHints: [
                      _kayit
                          ? AutofillHints.newPassword
                          : AutofillHints.password,
                    ],
                    decoration: const InputDecoration(labelText: 'Şifre'),
                    validator: (v) => v != null && v.length >= 6
                        ? null
                        : 'Şifre en az 6 karakter olmalı',
                    onFieldSubmitted: (_) => _gonder(),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _bekliyor ? null : _gonder,
                    child: Text(_kayit ? 'Hesap oluştur' : 'Giriş'),
                  ),
                  if (widget.kayitAcik)
                    TextButton(
                      onPressed: () => setState(() => _kayit = !_kayit),
                      child: Text(
                        _kayit ? 'Zaten hesabım var' : 'Hesabım yok, üye ol',
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Admin ve kurye uygulamalarının girişi: doğru rol yoksa içeri almaz.
/// Asıl koruma veritabanındadır; burası yalnızca doğru ekranı gösterir.
class RolKapisi extends StatelessWidget {
  final Rol gereken;
  final Widget child;
  const RolKapisi({super.key, required this.gereken, required this.child});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: oturumDeposu,
    builder: (context, _) {
      if (!oturumDeposu.girisYapildi) return const GirisView();
      if (oturumDeposu.rol == gereken) return child;
      return Scaffold(
        appBar: AppBar(actions: const [CikisButonu()]),
        body: oturumDeposu.rol == null
            ? Yukleniyor(hata: oturumDeposu.hata, tekrar: oturumDeposu.yenile)
            : const BosDurum(
                ikon: Icons.lock_outline,
                mesaj: 'Bu hesabın buraya giriş yetkisi yok',
              ),
      );
    },
  );
}

class CikisButonu extends StatelessWidget {
  const CikisButonu({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: oturumDeposu,
    builder: (context, _) => oturumDeposu.girisYapildi
        ? IconButton(
            tooltip: 'Çıkış yap',
            icon: const Icon(Icons.logout),
            onPressed: () => calistir(context, () async {
              await sunucu.cikisYap();
              await oturumDeposu.yenile();
            }),
          )
        : const SizedBox.shrink(),
  );
}
