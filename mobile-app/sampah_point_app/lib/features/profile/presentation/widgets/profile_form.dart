import 'package:flutter/material.dart';
import 'package:sampah_point_app/core/utils/validators.dart';
import 'package:sampah_point_app/features/auth/models/user_model.dart';
import 'package:sampah_point_app/shared/widgets/custom_button.dart';

class ProfileForm extends StatefulWidget {
  final User profile;
  final bool isLoading;
  final Function(User updatedUser, String password) onSubmit;

  const ProfileForm({
    Key? key,
    required this.profile,
    required this.onSubmit,
    this.isLoading = false,
  }) : super(key: key);

  @override
  _ProfileFormState createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  late final TextEditingController _namaController;
  late final TextEditingController _alamatController;
  final TextEditingController _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  final Color iosGreen = const Color(0xFF34C759);

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(text: widget.profile.name);
    _alamatController = TextEditingController(text: widget.profile.address);
  }

  @override
  void dispose() {
    _namaController.dispose();
    _alamatController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(
        color: Colors.grey[700],
        fontWeight: FontWeight.w500,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: iosGreen, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Input Nama
          TextFormField(
            controller: _namaController,
            decoration: _inputDecoration('Nama Lengkap'),
            validator: (value) =>
                Validators.validateRequired(value, 'Nama Lengkap'),
          ),
          const SizedBox(height: 18),

          // Input Alamat
          TextFormField(
            controller: _alamatController,
            decoration: _inputDecoration('Alamat'),
            maxLines: 3,
            validator: (value) => Validators.validateRequired(value, 'Alamat'),
          ),
          const SizedBox(height: 18),

          // Input Password Baru (opsional)
          TextFormField(
            controller: _passwordController,
            obscureText: true,
            decoration: _inputDecoration('Password Baru (Opsional)'),
          ),
          const SizedBox(height: 32),

          // Tombol Simpan
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: widget.isLoading
                  ? null
                  : () {
                      if (_formKey.currentState!.validate()) {
                        final updatedUser = widget.profile.copyWith(
                          name: _namaController.text,
                          address: _alamatController.text,
                        );
                        widget.onSubmit(
                            updatedUser, _passwordController.text.trim());
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: iosGreen,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 3,
              ),
              child: widget.isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Simpan Perubahan',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.3,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
