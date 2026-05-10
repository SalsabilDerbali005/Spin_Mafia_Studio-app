// lib/screens/login_screen.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../theme/app_theme.dart';
import '../data/app_data.dart';
import '../widgets/shared_widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isLogin = true;
  bool _loading = false;
  bool _obscure = true;

  final _emailCtrl    = TextEditingController(text: 'sara@spinmafia.com');
  final _passCtrl     = TextEditingController(text: '1234');
  final _nameCtrl     = TextEditingController();
  final _regEmailCtrl = TextEditingController();
  final _regPassCtrl  = TextEditingController();
  final _regPassCtrl2 = TextEditingController();
  String _level = 'Débutant';

  @override
  void dispose() {
    _emailCtrl.dispose(); _passCtrl.dispose();
    _nameCtrl.dispose(); _regEmailCtrl.dispose();
    _regPassCtrl.dispose(); _regPassCtrl2.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 900));

    if (_isLogin) {
      final u = AppData().login(_emailCtrl.text.trim(), _passCtrl.text.trim());
      if (u != null) {
        Navigator.pushReplacementNamed(context, '/main');
      } else {
        showSnack(context, 'Email ou mot de passe incorrect', error: true);
        setState(() => _loading = false);
      }
    } else {
      if (_nameCtrl.text.isEmpty || _regEmailCtrl.text.isEmpty || _regPassCtrl.text.isEmpty) {
        showSnack(context, 'Veuillez remplir tous les champs', error: true);
        setState(() => _loading = false); return;
      }
      if (_regPassCtrl.text != _regPassCtrl2.text) {
        showSnack(context, 'Les mots de passe ne correspondent pas', error: true);
        setState(() => _loading = false); return;
      }
      if (_regPassCtrl.text.length < 4) {
        showSnack(context, 'Mot de passe trop court (min. 4 caractères)', error: true);
        setState(() => _loading = false); return;
      }
      final ok = AppData().register(
          _nameCtrl.text.trim(), _regEmailCtrl.text.trim(), _regPassCtrl.text.trim(), _level);
      if (ok) {
        Navigator.pushReplacementNamed(context, '/main');
      } else {
        showSnack(context, 'Email déjà utilisé', error: true);
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(children: [
          // ── Hero image ─────────────────────────
          SizedBox(
            height: 270,
            child: Stack(fit: StackFit.expand, children: [
              CachedNetworkImage(
                imageUrl: 'https://res.cloudinary.com/dzdzcchas/image/upload/v1778075142/WhatsApp_Image_2026-05-03_at_13.41.24_ovlcwp.jpg',
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(
                  decoration: const BoxDecoration(gradient: AppColors.primaryGrad)),
                errorWidget: (_, __, ___) => Container(
                  decoration: const BoxDecoration(gradient: AppColors.primaryGrad)),
              ),
              Container(decoration: BoxDecoration(gradient: LinearGradient(
                  begin: Alignment.topCenter, end: Alignment.bottomCenter,
                  colors: [Colors.black.withOpacity(0.2), AppColors.bg]))),
              Positioned(
                top: 60, left: 0, right: 0,
                child: Column(children: [
                  Container(
                    width: 68, height: 68,
                    decoration: BoxDecoration(color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.35),
                            blurRadius: 20, offset: const Offset(0, 6))]),
                    child: const Center(child: Text('SM',
                        style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: AppColors.primary))),
                  ),
                  const SizedBox(height: 10),
                  const Text('Spin Mafia Studio',
                      style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800,
                          shadows: [Shadow(color: Colors.black54, blurRadius: 8)])),
                  const Text('Ride. Progress. Excel.',
                      style: TextStyle(color: Colors.white70, fontSize: 12, letterSpacing: 1.5)),
                ]),
              ),
            ]),
          ),

          // ── Form ───────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

              // Tab switcher
              Container(
                decoration: BoxDecoration(color: AppColors.border.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(14)),
                padding: const EdgeInsets.all(4),
                child: Row(children: [
                  _tab('Connexion', true),
                  _tab('Inscription', false),
                ]),
              ),
              const SizedBox(height: 22),

              // Fields
              if (_isLogin) ...[
                _label('Adresse email'),
                _field(_emailCtrl, hint: 'votre@email.com',
                    icon: Icons.email_outlined, type: TextInputType.emailAddress),
                const SizedBox(height: 14),
                _label('Mot de passe'),
                TextField(
                  controller: _passCtrl, obscureText: _obscure,
                  decoration: InputDecoration(
                    hintText: '••••••••',
                    prefixIcon: const Icon(Icons.lock_outline, color: AppColors.primary, size: 20),
                    suffixIcon: IconButton(
                      icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                          color: AppColors.textSub, size: 18),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                ),
              ] else ...[
                _label('Prénom & Nom'),
                _field(_nameCtrl, hint: 'Sara Martin', icon: Icons.person_outline),
                const SizedBox(height: 12),
                _label('Adresse email'),
                _field(_regEmailCtrl, hint: 'votre@email.com',
                    icon: Icons.email_outlined, type: TextInputType.emailAddress),
                const SizedBox(height: 12),
                _label('Mot de passe'),
                _field(_regPassCtrl, hint: '••••••••', icon: Icons.lock_outline, obscure: true),
                const SizedBox(height: 12),
                _label('Confirmer le mot de passe'),
                _field(_regPassCtrl2, hint: '••••••••', icon: Icons.lock_outline, obscure: true),
                const SizedBox(height: 14),
                _label('Votre niveau'),
                const SizedBox(height: 8),
                Row(children: ['Débutant', 'Intermédiaire', 'Avancé'].map((l) {
                  final sel = _level == l;
                  return Expanded(child: GestureDetector(
                    onTap: () => setState(() => _level = l),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      margin: EdgeInsets.only(right: l != 'Avancé' ? 8 : 0),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: sel ? AppColors.primary : Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: sel ? AppColors.primary : AppColors.border),
                      ),
                      child: Text(l, textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
                              color: sel ? Colors.white : AppColors.textSub)),
                    ),
                  ));
                }).toList()),
              ],

              const SizedBox(height: 22),
              GradientButton(
                label: _isLogin ? 'Se connecter' : 'Créer mon compte',
                onTap: _submit,
                loading: _loading,
              ),

              if (_isLogin) ...[
                const SizedBox(height: 12),
                Center(child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.primary.withOpacity(0.2))),
                  child: const Text('Demo : sara@spinmafia.com  /  1234',
                      style: TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.w500)),
                )),
              ],
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _tab(String label, bool loginTab) {
    final active = _isLogin == loginTab;
    return Expanded(child: GestureDetector(
      onTap: () => setState(() => _isLogin = loginTab),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: active ? [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8)] : [],
        ),
        child: Text(label, textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14,
                color: active ? AppColors.primary : AppColors.textSub)),
      ),
    ));
  }

  Widget _label(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(t, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.textMain)),
  );

  Widget _field(TextEditingController ctrl, {
    required String hint, required IconData icon,
    TextInputType? type, bool obscure = false,
  }) => TextField(
    controller: ctrl, obscureText: obscure, keyboardType: type,
    decoration: InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: AppColors.primary, size: 18),
    ),
  );
}
