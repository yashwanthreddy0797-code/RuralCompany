import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/address.dart';
import '../models/enums.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../util/context_ext.dart';
import '../widgets/app_screen.dart';
import '../widgets/bottom_cta_bar.dart';
import '../widgets/feedback.dart';
import '../widgets/primary_button.dart';

class AddressFormScreen extends StatefulWidget {
  const AddressFormScreen({super.key, this.existing});
  final Address? existing;

  @override
  State<AddressFormScreen> createState() => _AddressFormScreenState();
}

class _AddressFormScreenState extends State<AddressFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final Map<String, TextEditingController> _c;
  SaveAsLabel _saveAs = SaveAsLabel.home;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _c = {
      'name': TextEditingController(text: e?.fullName ?? ''),
      'phone': TextEditingController(text: e?.phone ?? ''),
      'house': TextEditingController(text: e?.house ?? ''),
      'street': TextEditingController(text: e?.street ?? ''),
      'village': TextEditingController(text: e?.village ?? ''),
      'mandal': TextEditingController(text: e?.mandal ?? ''),
      'district': TextEditingController(text: e?.district ?? ''),
      'state': TextEditingController(text: e?.state ?? ''),
      'pincode': TextEditingController(text: e?.pincode ?? ''),
      'landmark': TextEditingController(text: e?.landmark ?? ''),
    };
    if (e != null) _saveAs = e.saveAs;
  }

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return AppScreen(
      title: context.t(isEdit ? 'address_edit_title' : 'address_title'),
      bottomBar: BottomCtaBar(
        child: PrimaryButton(label: context.t('address_save'), onPressed: _save),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            OutlinedButton.icon(
              onPressed: _useCurrent,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              icon: const Icon(Icons.my_location_rounded, size: 18),
              label: Text(context.t('address_use_current'),
                  style: AppText.title.copyWith(color: AppColors.primary)),
            ),
            const SizedBox(height: AppSpacing.xl),
            _field('name', 'address_full_name', required: true),
            _field('phone', 'address_phone',
                keyboard: TextInputType.phone, required: true),
            Row(
              children: [
                Expanded(child: _field('house', 'address_house')),
                const SizedBox(width: 12),
                Expanded(child: _field('street', 'address_street')),
              ],
            ),
            _field('village', 'address_village', required: true),
            Row(
              children: [
                Expanded(child: _field('mandal', 'address_mandal')),
                const SizedBox(width: 12),
                Expanded(child: _field('district', 'address_district', required: true)),
              ],
            ),
            Row(
              children: [
                Expanded(child: _field('state', 'address_state', required: true)),
                const SizedBox(width: 12),
                Expanded(child: _field('pincode', 'address_pincode',
                    keyboard: TextInputType.number)),
              ],
            ),
            _field('landmark', 'address_landmark'),
            const SizedBox(height: AppSpacing.sm),
            Text(context.t('address_save_as'), style: AppText.label),
            const SizedBox(height: 10),
            Row(
              children: [
                for (final label in SaveAsLabel.values) ...[
                  _saveAsChip(label),
                  const SizedBox(width: 10),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(String key, String labelKey,
      {TextInputType? keyboard, bool required = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FieldLabel(context.t(labelKey)),
          TextFormField(
            controller: _c[key],
            keyboardType: keyboard,
            style: AppText.body.copyWith(color: AppColors.ink),
            validator: required
                ? (v) => (v == null || v.trim().isEmpty)
                    ? context.tr('field_required')
                    : null
                : null,
            decoration: _decoration(),
          ),
        ],
      ),
    );
  }

  InputDecoration _decoration() => InputDecoration(
        filled: true,
        fillColor: AppColors.surface,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
      );

  Widget _saveAsChip(SaveAsLabel label) {
    final selected = _saveAs == label;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _saveAs = label),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.primarySoft : AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Text(context.t(label.labelKey),
              style: AppText.title.copyWith(
                  color: selected ? AppColors.primaryDark : AppColors.inkSecondary)),
        ),
      ),
    );
  }

  void _useCurrent() {
    final place = context.store.place;
    _c['district']!.text = place.name;
    _c['state']!.text = place.region.split(',').last.trim();
    setState(() {});
    showToast(context, place.name, icon: Icons.my_location_rounded);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final store = context.store;
    final existing = widget.existing;
    final address = Address(
      id: existing?.id ??
          'addr_${DateTime.now().millisecondsSinceEpoch}',
      fullName: _c['name']!.text.trim(),
      phone: _c['phone']!.text.trim(),
      house: _c['house']!.text.trim(),
      street: _c['street']!.text.trim(),
      village: _c['village']!.text.trim(),
      mandal: _c['mandal']!.text.trim(),
      district: _c['district']!.text.trim(),
      state: _c['state']!.text.trim(),
      pincode: _c['pincode']!.text.trim(),
      landmark: _c['landmark']!.text.trim(),
      saveAs: _saveAs,
      tier: store.place.tier,
    );
    if (existing != null) {
      store.updateAddress(address);
    } else {
      store.addAddress(address);
    }
    showToast(context, context.tr('toast_address_saved'),
        icon: Icons.check_circle_rounded);
    context.pop();
  }
}
