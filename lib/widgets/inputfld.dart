import 'package:flutter/material.dart';

class Inputfield extends StatefulWidget {
  // const Inputfield({super.key});
  final String hint;
  final IconData icon;
  final bool ispassword;
  final TextEditingController? controller;
  final TextInputType keyboard;

  const Inputfield({
    super.key,
    required this.hint,
    required this.icon,
    this.ispassword = false,
    this.controller,
    this.keyboard = TextInputType.text,
  });

  @override
  State<Inputfield> createState() => _InputfieldState();
}

class _InputfieldState extends State<Inputfield> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      obscureText: widget.ispassword ? _obscure : false,
      keyboardType: widget.keyboard,
      decoration: InputDecoration(
        hintText: widget.hint,
        prefixIcon: Icon(widget.icon),

        suffixIcon:
            widget.ispassword
                ? IconButton(
                  onPressed: () {
                    setState(() {
                      _obscure = !_obscure;
                    });
                  },
                  icon: Icon(
                    _obscure ? Icons.visibility_off : Icons.visibility,
                  ),
                )
                : null,
        filled: true,
        fillColor: const Color(0xFFF2F4F7),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
