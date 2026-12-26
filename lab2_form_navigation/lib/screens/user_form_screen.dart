import 'package:flutter/material.dart';

import '../models/user_info.dart';

/// Validated user registration form screen using GlobalKey<FormState>,
/// Row + Expanded for Last/First name, Radio, Slider (0-100), showDatePicker(),
/// AlertDialog summary, and automatic form reset after submission.
class UserFormScreen extends StatefulWidget {
  const UserFormScreen({super.key});

  @override
  State<UserFormScreen> createState() => _UserFormScreenState();
}

class _UserFormScreenState extends State<UserFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _lastNameController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _birthDateController = TextEditingController();

  Gender _selectedGender = Gender.male;
  double _age = 20;
  DateTime? _selectedDate;

  @override
  void dispose() {
    _lastNameController.dispose();
    _firstNameController.dispose();
    _birthDateController.dispose();
    super.dispose();
  }

  String? _validateNameField(String? value, String fieldLabel) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Vui lòng nhập $fieldLabel';
    }
    if (text.length <= 3) {
      return '$fieldLabel phải trên 3 ký tự';
    }
    return null;
  }

  Future<void> _selectBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime(now.year - 20, now.month, now.day),
      firstDate: DateTime(1900),
      lastDate: now,
      helpText: 'Chọn ngày sinh',
      cancelText: 'Hủy',
      confirmText: 'Chọn',
    );
    if (picked == null) return;

    setState(() {
      _selectedDate = picked;
      final day = picked.day.toString().padLeft(2, '0');
      final month = picked.month.toString().padLeft(2, '0');
      _birthDateController.text = '$day/$month/${picked.year}';
    });
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate() || _selectedDate == null) {
      return;
    }

    final userInfo = UserInfo(
      lastName: _lastNameController.text.trim(),
      firstName: _firstNameController.text.trim(),
      gender: _selectedGender,
      age: _age.round(),
      birthDate: _selectedDate!,
    );

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(
          Icons.celebration_rounded,
          color: Color(0xFF00796B),
          size: 42,
        ),
        title: const Text('Chúc mừng!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Bạn đã gửi thông tin thành công:'),
            const SizedBox(height: 12),
            _DialogInfoLine(label: 'Họ và tên', value: userInfo.fullName),
            _DialogInfoLine(label: 'Giới tính', value: userInfo.gender.label),
            _DialogInfoLine(label: 'Tuổi', value: '${userInfo.age} tuổi'),
            _DialogInfoLine(
              label: 'Ngày sinh',
              value: userInfo.formattedBirthDate,
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );

    if (!mounted) return;
    _resetForm();
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _lastNameController.clear();
    _firstNameController.clear();
    _birthDateController.clear();
    setState(() {
      _selectedGender = Gender.male;
      _age = 20;
      _selectedDate = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
              side: BorderSide(color: colorScheme.outlineVariant),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            Icons.assignment_ind_rounded,
                            color: colorScheme.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Đăng ký thông tin du khách',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                'Vui lòng điền đầy đủ các trường bắt buộc',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                        color: colorScheme.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _lastNameController,
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(
                              labelText: 'Họ',
                              hintText: 'VD: Nguyễn',
                              border: OutlineInputBorder(),
                            ),
                            validator: (value) =>
                                _validateNameField(value, 'Họ'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _firstNameController,
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(
                              labelText: 'Tên',
                              hintText: 'VD: Trung Kiên',
                              border: OutlineInputBorder(),
                            ),
                            validator: (value) =>
                                _validateNameField(value, 'Tên'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Giới tính',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: colorScheme.outlineVariant),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: RadioListTile<Gender>(
                              contentPadding:
                                  const EdgeInsets.symmetric(horizontal: 6),
                              title: const Text('Nam'),
                              value: Gender.male,
                              groupValue: _selectedGender,
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => _selectedGender = value);
                                }
                              },
                            ),
                          ),
                          Expanded(
                            child: RadioListTile<Gender>(
                              contentPadding:
                                  const EdgeInsets.symmetric(horizontal: 6),
                              title: const Text('Nữ'),
                              value: Gender.female,
                              groupValue: _selectedGender,
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => _selectedGender = value);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Tuổi',
                          style:
                              Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${_age.round()} tuổi',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: colorScheme.onPrimaryContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: _age,
                      min: 0,
                      max: 100,
                      divisions: 100,
                      label: _age.round().toString(),
                      onChanged: (value) => setState(() => _age = value),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _birthDateController,
                      readOnly: true,
                      onTap: _selectBirthDate,
                      decoration: InputDecoration(
                        labelText: 'Ngày sinh',
                        hintText: 'Chọn ngày sinh (dd/mm/yyyy)',
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.cake_outlined),
                        suffixIcon: IconButton(
                          tooltip: 'Chọn ngày sinh',
                          icon: const Icon(Icons.calendar_month_rounded),
                          onPressed: _selectBirthDate,
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Vui lòng chọn ngày sinh';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: _submitForm,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        backgroundColor: colorScheme.primary,
                        foregroundColor: colorScheme.onPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.send_rounded),
                      label: const Text(
                        'Gửi thông tin',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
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
}

class _DialogInfoLine extends StatelessWidget {
  final String label;
  final String value;

  const _DialogInfoLine({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 84,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
