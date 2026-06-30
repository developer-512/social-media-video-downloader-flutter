import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tiktok_downloader/core/constants.dart';
import 'package:tiktok_downloader/core/theme.dart';

class UrlInputSection extends StatefulWidget {
  const UrlInputSection({
    super.key,
    required this.controller,
    required this.onSubmit,
    required this.isLoading,
  });

  final TextEditingController controller;
  final VoidCallback onSubmit;
  final bool isLoading;

  @override
  State<UrlInputSection> createState() => _UrlInputSectionState();
}

class _UrlInputSectionState extends State<UrlInputSection> {
  final _focusNode = FocusNode();
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      setState(() => _isFocused = _focusNode.hasFocus);
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('TikTok Link', style: AppTheme.headline),
        const SizedBox(height: 8),
        Text(AppConstants.supportedFormats, style: AppTheme.footnote),
        const SizedBox(height: 16),
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            border: Border.all(
              color: _isFocused ? AppColors.primary : AppColors.separator,
              width: _isFocused ? 1.5 : 1,
            ),
            boxShadow: _isFocused ? [AppTheme.subtleShadow] : null,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: CupertinoTextField(
                  controller: widget.controller,
                  focusNode: _focusNode,
                  onSubmitted: (_) => widget.onSubmit(),
                  enabled: !widget.isLoading,
                  maxLines: 3,
                  minLines: 1,
                  style: AppTheme.body,
                  placeholder: AppConstants.pasteHint,
                  placeholderStyle:
                      AppTheme.body.copyWith(color: AppColors.tertiaryLabel),
                  padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
                  decoration: null,
                  onChanged: (_) => setState(() {}),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 4, right: 4),
                child: Column(
                  children: [
                    CupertinoButton(
                      padding: const EdgeInsets.all(8),
                      onPressed: widget.isLoading ? null : _pasteFromClipboard,
                      child: const Icon(
                        CupertinoIcons.doc_on_clipboard,
                        color: AppColors.primary,
                        size: 22,
                      ),
                    ),
                    if (widget.controller.text.isNotEmpty)
                      CupertinoButton(
                        padding: const EdgeInsets.all(8),
                        onPressed: widget.isLoading
                            ? null
                            : () {
                                widget.controller.clear();
                                setState(() {});
                              },
                        child: const Icon(
                          CupertinoIcons.clear_circled_solid,
                          color: AppColors.tertiaryLabel,
                          size: 20,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: CupertinoButton.filled(
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            padding: EdgeInsets.zero,
            onPressed: widget.isLoading ? null : widget.onSubmit,
            child: widget.isLoading
                ? const CupertinoActivityIndicator(color: Colors.white)
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(CupertinoIcons.search, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Analyze Link',
                        style: AppTheme.headline.copyWith(color: Colors.white),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text;
    if (text != null && text.isNotEmpty) {
      widget.controller.text = text.trim();
      setState(() {});
    }
  }
}
