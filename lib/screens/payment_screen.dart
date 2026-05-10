// lib/screens/payment_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../data/app_data.dart';
import '../models/models.dart';
import '../widgets/shared_widgets.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});
  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _data = AppData();
  String? _selectedId;
  bool _loading = false;

  final _cardCtrl   = TextEditingController();
  final _expiryCtrl = TextEditingController();
  final _cvvCtrl    = TextEditingController();
  final _nameCtrl   = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedId = _data.currentUser?.planId ?? 'pro';
  }

  @override
  void dispose() {
    _cardCtrl.dispose(); _expiryCtrl.dispose();
    _cvvCtrl.dispose();  _nameCtrl.dispose();
    super.dispose();
  }

  Plan? get _selected => _selectedId != null ? _data.planById(_selectedId!) : null;

  Future<void> _pay() async {
    if (_selectedId == null) { showSnack(context, 'Choisissez un abonnement', error: true); return; }
    final card = _cardCtrl.text.replaceAll(' ', '');
    if (card.length < 16 || _expiryCtrl.text.length < 5 || _cvvCtrl.text.length < 3 || _nameCtrl.text.isEmpty) {
      showSnack(context, 'Informations de carte incomplètes', error: true); return;
    }
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 1800));
    _data.subscribePlan(_selectedId!);
    setState(() => _loading = false);
    _showSuccess();
  }

  void _showSuccess() {
    final plan = _selected!;
    showDialog(
      context: context, barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        contentPadding: const EdgeInsets.all(28),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 72, height: 72,
              decoration: BoxDecoration(color: AppColors.success.withOpacity(0.1), shape: BoxShape.circle),
              child: const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 44)),
          const SizedBox(height: 16),
          const Text('Paiement réussi ! 🎉',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20, color: AppColors.textMain),
              textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text('Plan ${plan.name} activé',
              style: const TextStyle(color: AppColors.textSub, fontSize: 14), textAlign: TextAlign.center),
          Text('${plan.price.toStringAsFixed(2)} TND',
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: AppColors.primary)),
          const SizedBox(height: 12),
          // Receipt
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(12)),
            child: Column(children: [
              _receiptRow('Référence', '#SM${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}'),
              _receiptRow('Date', '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}'),
              _receiptRow('Plan', plan.name),
              _receiptRow('Durée', '30 jours'),
              _receiptRow('Statut', '✅ Validé'),
            ]),
          ),
          const SizedBox(height: 20),
          GradientButton(label: 'Continuer', onTap: () {
            Navigator.pop(context);          // ferme le dialog
            Navigator.pop(context, true);    // retourne à l'écran précédent avec refresh
          }),
        ]),
      ),
    );
  }

  Widget _receiptRow(String k, String v) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(k, style: const TextStyle(fontSize: 12, color: AppColors.textSub)),
      Text(v, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMain)),
    ]),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Abonnement'),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          const Text('Choisissez votre formule',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.textMain)),
          const SizedBox(height: 12),

          ..._data.plans.map((p) => _PlanTile(
            plan: p,
            isSelected: _selectedId == p.id,
            onTap: () => setState(() => _selectedId = p.id),
          )),
          const SizedBox(height: 24),

          const Text('Informations de paiement',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.textMain)),
          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border)),
            child: Column(children: [
              _field('Numéro de carte', _cardCtrl, Icons.credit_card,
                  hint: '•••• •••• •••• ••••', type: TextInputType.number,
                  formatters: [FilteringTextInputFormatter.digitsOnly, _CardFmt()], max: 19),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: _field('Expiration', _expiryCtrl, Icons.date_range,
                    hint: 'MM/AA', type: TextInputType.number,
                    formatters: [_ExpiryFmt()], max: 5)),
                const SizedBox(width: 12),
                Expanded(child: _field('CVV', _cvvCtrl, Icons.lock_outline,
                    hint: '•••', type: TextInputType.number,
                    formatters: [FilteringTextInputFormatter.digitsOnly], max: 3, obscure: true)),
              ]),
              const SizedBox(height: 12),
              _field('Nom sur la carte', _nameCtrl, Icons.person_outline, hint: 'Prénom Nom'),
            ]),
          ),
          const SizedBox(height: 8),
          const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.lock_outline, size: 13, color: AppColors.textSub),
            SizedBox(width: 5),
            Text('Simulation locale — aucune donnée réelle envoyée',
                style: TextStyle(fontSize: 11, color: AppColors.textSub)),
          ]),
          const SizedBox(height: 22),

          GradientButton(
            label: _selected != null ? 'Payer ${_selected!.price.toStringAsFixed(2)} TND' : 'Payer',
            onTap: _pay,
            loading: _loading,
            icon: Icons.security,
          ),
          const SizedBox(height: 30),
        ]),
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, IconData icon, {
    required String hint, TextInputType? type, List<TextInputFormatter>? formatters,
    int? max, bool obscure = false,
  }) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMain)),
    const SizedBox(height: 5),
    TextField(
      controller: ctrl, obscureText: obscure,
      keyboardType: type, inputFormatters: formatters, maxLength: max,
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        hintText: hint, counterText: '',
        prefixIcon: Icon(icon, size: 17, color: AppColors.primary),
      ),
    ),
  ]);
}

// ── Plan tile ─────────────────────────────────

class _PlanTile extends StatelessWidget {
  final Plan plan;
  final bool isSelected;
  final VoidCallback onTap;
  const _PlanTile({required this.plan, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withOpacity(0.05) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.border,
              width: isSelected ? 2 : 1),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6, offset: const Offset(0, 2))],
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text(plan.name,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.textMain)),
              if (plan.badge.isNotEmpty) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                      color: plan.isPopular ? AppColors.accent : AppColors.secondary,
                      borderRadius: BorderRadius.circular(6)),
                  child: Text(plan.badge,
                      style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800)),
                ),
              ],
            ]),
            const SizedBox(height: 4),
            RichText(text: TextSpan(children: [
              TextSpan(text: '${plan.price.toStringAsFixed(2)} TND',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.primary)),
              TextSpan(text: ' / ${plan.period}',
                  style: const TextStyle(fontSize: 13, color: AppColors.textSub)),
            ])),
            const SizedBox(height: 8),
            ...plan.features.map((f) => Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Row(children: [
                Icon(Icons.check_circle, size: 14, color: AppColors.success),
                const SizedBox(width: 6),
                Text(f, style: const TextStyle(fontSize: 12, color: AppColors.textSub)),
              ]),
            )),
          ])),
          const SizedBox(width: 12),
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 26, height: 26,
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primary : Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(color: isSelected ? AppColors.primary : AppColors.border, width: 2),
            ),
            child: isSelected ? const Icon(Icons.check, color: Colors.white, size: 14) : null,
          ),
        ]),
      ),
    );
  }
}

// ── Formatters ─────────────────────────────────

class _CardFmt extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue o, TextEditingValue n) {
    final d = n.text.replaceAll(' ', '');
    final buf = StringBuffer();
    for (int i = 0; i < d.length && i < 16; i++) {
      if (i > 0 && i % 4 == 0) buf.write(' ');
      buf.write(d[i]);
    }
    final t = buf.toString();
    return n.copyWith(text: t, selection: TextSelection.collapsed(offset: t.length));
  }
}

class _ExpiryFmt extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue o, TextEditingValue n) {
    final d = n.text.replaceAll('/', '');
    final t = d.length >= 2 ? '${d.substring(0, 2)}/${d.substring(2)}' : d;
    return n.copyWith(text: t, selection: TextSelection.collapsed(offset: t.length));
  }
}
