import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/address_model.dart';
import '../providers/address_provider.dart';
import '../utils/app_theme.dart';

class SavedAddressesScreen extends StatelessWidget {
  const SavedAddressesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Saved Addresses'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => _openForm(context, null),
            icon:
                const Icon(Icons.add, size: 18, color: AppColors.accentBright),
            label: const Text('Add',
                style: TextStyle(color: AppColors.accentBright)),
          ),
        ],
      ),
      body: Consumer<AddressProvider>(
        builder: (context, provider, _) {
          if (provider.addresses.isEmpty) {
            return _buildEmpty(context);
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: provider.addresses.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) => _AddressCard(
              address: provider.addresses[i],
              onEdit: () => _openForm(context, provider.addresses[i]),
              onDelete: () =>
                  _confirmDelete(context, provider, provider.addresses[i]),
              onSetDefault: () => provider.setDefault(provider.addresses[i].id),
            ),
          );
        },
      ),
      floatingActionButton: Consumer<AddressProvider>(
        builder: (context, provider, _) => provider.addresses.isEmpty
            ? const SizedBox.shrink()
            : FloatingActionButton.extended(
                onPressed: () => _openForm(context, null),
                backgroundColor: AppColors.accentBright,
                foregroundColor: AppColors.background,
                icon: const Icon(Icons.add),
                label: const Text('Add Address',
                    style: TextStyle(fontWeight: FontWeight.w600)),
              ),
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border),
            ),
            child: const Icon(Icons.location_on_outlined,
                size: 40, color: AppColors.muted),
          ),
          const SizedBox(height: 20),
          Text('No saved addresses',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text('Add an address for faster checkout.',
              style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 28),
          SizedBox(
            width: 200,
            child: ElevatedButton(
              onPressed: () => _openForm(context, null),
              child: const Text('Add Address'),
            ),
          ),
        ],
      ),
    );
  }

  void _openForm(BuildContext context, AddressModel? existing) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _AddressForm(existing: existing),
    );
  }

  void _confirmDelete(
      BuildContext context, AddressProvider provider, AddressModel address) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surfaceElevated,
        title: const Text('Delete address?',
            style: TextStyle(color: AppColors.accentBright)),
        content: Text(
          'Remove "${address.label}" from your saved addresses?',
          style: const TextStyle(color: AppColors.muted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child:
                const Text('Cancel', style: TextStyle(color: AppColors.muted)),
          ),
          TextButton(
            onPressed: () {
              provider.deleteAddress(address.id);
              Navigator.pop(context);
            },
            child:
                const Text('Delete', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

// ── Address card ──────────────────────────────────────────────────────────────

class _AddressCard extends StatelessWidget {
  final AddressModel address;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onSetDefault;

  const _AddressCard({
    required this.address,
    required this.onEdit,
    required this.onDelete,
    required this.onSetDefault,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: address.isDefault ? AppColors.accentBright : AppColors.border,
          width: address.isDefault ? 1.5 : 1,
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label row
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(_labelIcon(address.label),
                        size: 13, color: AppColors.muted),
                    const SizedBox(width: 5),
                    Text(
                      address.label,
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.accent),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (address.isDefault)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.accentBright.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: AppColors.accentBright.withValues(alpha: 0.3)),
                  ),
                  child: const Text(
                    'Default',
                    style: TextStyle(
                        fontSize: 10,
                        color: AppColors.accentBright,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              const Spacer(),
              // Actions menu
              PopupMenuButton<String>(
                color: AppColors.surfaceElevated,
                icon: const Icon(Icons.more_vert,
                    color: AppColors.muted, size: 20),
                onSelected: (val) {
                  if (val == 'edit') onEdit();
                  if (val == 'delete') onDelete();
                  if (val == 'default') onSetDefault();
                },
                itemBuilder: (_) => [
                  if (!address.isDefault)
                    const PopupMenuItem(
                      value: 'default',
                      child: Row(children: [
                        Icon(Icons.check_circle_outline,
                            size: 16, color: AppColors.accentBright),
                        SizedBox(width: 8),
                        Text('Set as Default',
                            style: TextStyle(color: AppColors.accentBright)),
                      ]),
                    ),
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(children: [
                      Icon(Icons.edit_outlined,
                          size: 16, color: AppColors.accentBright),
                      SizedBox(width: 8),
                      Text('Edit',
                          style: TextStyle(color: AppColors.accentBright)),
                    ]),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(children: [
                      Icon(Icons.delete_outline,
                          size: 16, color: AppColors.error),
                      SizedBox(width: 8),
                      Text('Delete', style: TextStyle(color: AppColors.error)),
                    ]),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Name & phone
          Text(
            address.fullName,
            style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.accentBright),
          ),
          const SizedBox(height: 2),
          Text(address.phone,
              style: const TextStyle(fontSize: 12, color: AppColors.muted)),
          const SizedBox(height: 8),

          // Full address
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.location_on_outlined,
                  color: AppColors.muted, size: 15),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  address.fullAddress,
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.accent, height: 1.5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  IconData _labelIcon(String label) {
    switch (label.toLowerCase()) {
      case 'home':
        return Icons.home_outlined;
      case 'work':
        return Icons.work_outline;
      default:
        return Icons.location_on_outlined;
    }
  }
}

// ── Add / Edit form (bottom sheet) ────────────────────────────────────────────

class _AddressForm extends StatefulWidget {
  final AddressModel? existing;
  const _AddressForm({this.existing});

  @override
  State<_AddressForm> createState() => _AddressFormState();
}

class _AddressFormState extends State<_AddressForm> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _labelCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _streetCtrl;
  late final TextEditingController _cityCtrl;
  late final TextEditingController _stateCtrl;
  late final TextEditingController _zipCtrl;
  late final TextEditingController _countryCtrl;

  bool _isSaving = false;
  String _selectedLabel = 'Home';
  final List<String> _labelOptions = ['Home', 'Work', 'Other'];

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _selectedLabel = e?.label ?? 'Home';
    _labelCtrl = TextEditingController(text: e?.label ?? '');
    _nameCtrl = TextEditingController(text: e?.fullName ?? '');
    _phoneCtrl = TextEditingController(text: e?.phone ?? '');
    _streetCtrl = TextEditingController(text: e?.street ?? '');
    _cityCtrl = TextEditingController(text: e?.city ?? '');
    _stateCtrl = TextEditingController(text: e?.state ?? '');
    _zipCtrl = TextEditingController(text: e?.zipCode ?? '');
    _countryCtrl = TextEditingController(text: e?.country ?? '');
  }

  @override
  void dispose() {
    _labelCtrl.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _streetCtrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    _zipCtrl.dispose();
    _countryCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final provider = context.read<AddressProvider>();
    final address = AddressModel(
      id: widget.existing?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      label: _selectedLabel,
      fullName: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      street: _streetCtrl.text.trim(),
      city: _cityCtrl.text.trim(),
      state: _stateCtrl.text.trim(),
      zipCode: _zipCtrl.text.trim(),
      country: _countryCtrl.text.trim(),
      isDefault: widget.existing?.isDefault ?? false,
    );

    if (widget.existing != null) {
      provider.updateAddress(address);
    } else {
      provider.addAddress(address);
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existing != null;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              Text(
                isEditing ? 'Edit Address' : 'New Address',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.accentBright,
                ),
              ),
              const SizedBox(height: 20),

              // Label chips
              const Text('Label',
                  style: TextStyle(fontSize: 13, color: AppColors.muted)),
              const SizedBox(height: 8),
              Row(
                children: _labelOptions.map((opt) {
                  final selected = _selectedLabel == opt;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedLabel = opt),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.accentBright
                              : AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: selected
                                ? AppColors.accentBright
                                : AppColors.border,
                          ),
                        ),
                        child: Text(
                          opt,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: selected
                                ? AppColors.background
                                : AppColors.accent,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),

              _field(_nameCtrl, 'Full Name', Icons.person_outline,
                  required: true),
              const SizedBox(height: 14),
              _field(_phoneCtrl, 'Phone Number', Icons.phone_outlined,
                  keyboard: TextInputType.phone, required: true),
              const SizedBox(height: 14),
              _field(_streetCtrl, 'Street Address', Icons.location_on_outlined,
                  required: true),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: _field(
                        _cityCtrl, 'City', Icons.location_city_outlined,
                        required: true),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _field(_stateCtrl, 'State', Icons.map_outlined,
                        required: true),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _field(_zipCtrl, 'ZIP Code', Icons.pin_outlined,
                        keyboard: TextInputType.number, required: true),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: _field(_countryCtrl, 'Country', Icons.flag_outlined,
                        required: true),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              ElevatedButton(
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.background,
                        ),
                      )
                    : Text(isEditing ? 'Save Changes' : 'Add Address'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController ctrl,
    String hint,
    IconData icon, {
    TextInputType? keyboard,
    bool required = false,
  }) {
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboard,
      style: const TextStyle(color: AppColors.accentBright),
      validator: required
          ? (v) => (v == null || v.trim().isEmpty) ? 'Required' : null
          : null,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: AppColors.muted, size: 18),
      ),
    );
  }
}
