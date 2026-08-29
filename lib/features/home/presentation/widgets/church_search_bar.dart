import 'dart:async';
import 'package:flutter/material.dart';
import 'package:kanisati/core/constants/app_colors.dart';

class ChurchSearchBar extends StatefulWidget {
  final String hintText;
  final ValueChanged<String> onChanged;

  const ChurchSearchBar({
    super.key,
    required this.hintText,
    required this.onChanged,
  });

  @override
  State<ChurchSearchBar> createState() => _ChurchSearchBarState();
}

class _ChurchSearchBarState extends State<ChurchSearchBar> {
  final _controller = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onTextChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      widget.onChanged(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: TextField(
          controller: _controller,
          onChanged: _onTextChanged,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: widget.hintText,
            hintStyle: const TextStyle(color: AppColors.textGrey, fontSize: 13),
            prefixIcon: const Icon(Icons.search, size: 20),
            suffixIcon: _controller.text.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.clear, size: 18),
                    onPressed: () {
                      _controller.clear();
                      _debounce?.cancel();
                      widget.onChanged('');
                      setState(() {});
                    },
                  ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 10),
          ),
          onSubmitted: (v) {
            _debounce?.cancel();
            widget.onChanged(v);
          },
        ),
      ),
    );
  }
}
