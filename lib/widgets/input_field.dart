import 'package:flutter/material.dart';

class Inputfield extends StatelessWidget {
  final controller, keyboardtype, hint, label, icon, errorText;
  const Inputfield({
    super.key,
    required this.controller,
    required this.keyboardtype,
    required this.hint,
    required this.label,
    required this.icon,
    required this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardtype,
      obscureText: keyboardtype == TextInputType.visiblePassword ? true : false,
      decoration: InputDecoration(
        prefixIcon: Icon(icon),
        hintText: hint,
        labelText: label,
        border: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.grey),
          borderRadius: BorderRadius.all(Radius.circular(50)),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return errorText;
        }
        return null;
      },
    );
  }
}
