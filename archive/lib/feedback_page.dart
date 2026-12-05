import 'dart:io';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'chara.dart';
import 'l10n/app_localizations.dart';

/// 「ご意見・ご要望」の送信画面。
///
/// 送信内容は Cloud Function `submitFeedback` が Firestore に保存し、
/// 開発者の Slack に通知する。サインインしていなくても送れる。
class FeedbackPage extends StatefulWidget {
  /// 利用中のプラン (free / premium / pro)。返信や不具合調査の手がかりにする
  final String plan;

  const FeedbackPage({super.key, required this.plan});

  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  static const _maxLength = 2000;

  final _messageController = TextEditingController();
  final _contactController = TextEditingController();
  String _category = 'request';
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    // 送信ボタンの有効/無効を入力に追従させる
    _messageController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _messageController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  bool get _canSend =>
      !_sending && _messageController.text.trim().isNotEmpty;

  Future<void> _send() async {
    if (!_canSend) return;
    FocusScope.of(context).unfocus();
    setState(() => _sending = true);
    final l = L10n.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    try {
      final info = await PackageInfo.fromPlatform();
      await FirebaseFunctions.instanceFor(region: 'asia-northeast1')
          .httpsCallable('submitFeedback')
          .call<Map<dynamic, dynamic>>({
        'category': _category,
        'message': _messageController.text.trim(),
        'contact': _contactController.text.trim(),
        'appVersion': '${info.version}+${info.buildNumber}',
        'platform': Platform.isIOS ? 'iOS' : 'Android',
        'osVersion': Platform.operatingSystemVersion,
        'locale': locale,
        'plan': widget.plan,
      });
      if (!mounted) return;
      await _showSentDialog();
      if (!mounted) return;
      Navigator.pop(context);
    } on FirebaseFunctionsException catch (e) {
      if (!mounted) return;
      _showError(e.code == 'resource-exhausted'
          ? l.feedback_too_many
          : l.feedback_failed);
    } catch (_) {
      if (!mounted) return;
      _showError(l.feedback_failed);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _showSentDialog() {
    final l = L10n.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return showDialog<void>(
      context: context,
      builder: (dctx) => AlertDialog(
        backgroundColor: cs.secondary,
        // おじぎの絵柄は「ありがとう」専用
        content: CharaDialogContent(chara: Chara.thanks, message: l.feedback_sent),
        actions: [
          TextButton(
            style: TextButton.styleFrom(
              elevation: 0,
              backgroundColor: cs.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => Navigator.pop(dctx),
            child: Text(l.close),
          ),
        ],
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 3)),
    );
  }

  /// 入力欄の見出し (作品詳細画面の項目名と同じ太字)
  Widget _fieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }

  /// 作品詳細画面の入力欄と同じ見た目:
  /// 角丸 12・枠線なし・グレーのヒント。塗りはグレー
  Widget _filledField({
    required TextEditingController controller,
    required String hintText,
    int minLines = 1,
    int maxLines = 1,
    int? maxLength,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      enabled: !_sending,
      minLines: minLines,
      maxLines: maxLines,
      maxLength: maxLength,
      keyboardType: keyboardType,
      autocorrect: keyboardType != TextInputType.emailAddress,
      style: const TextStyle(fontSize: 14, color: Colors.black),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(color: Colors.grey),
        filled: true,
        fillColor: Colors.grey[300],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.all(12),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final categories = {
      'bug': l.feedback_category_bug,
      'request': l.feedback_category_request,
      'other': l.feedback_category_other,
    };

    return Scaffold(
      appBar: AppBar(title: Text(l.settings_page_feedback)),
      body: GestureDetector(
        // 入力欄の外をタップしたらキーボードを閉じる
        onTap: () => FocusScope.of(context).unfocus(),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              Text(
                l.feedback_page_description,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: cs.onSurface.withValues(alpha: 0.75),
                ),
              ),
              const SizedBox(height: 16),
              // 種類の選択。ダイアログのボタンと同じ角丸・枠線なしで、
              // 未選択はグレー塗り、選択中はプライマリカラー
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final e in categories.entries)
                    TextButton(
                      style: TextButton.styleFrom(
                        elevation: 0,
                        backgroundColor: _category == e.key
                            ? cs.primary
                            : Colors.grey[300],
                        foregroundColor: _category == e.key
                            ? Colors.white
                            : Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _sending
                          ? null
                          : () => setState(() => _category = e.key),
                      child: Text(e.value),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              _fieldLabel(l.feedback_message_label),
              _filledField(
                controller: _messageController,
                hintText: l.feedback_message_hint,
                minLines: 6,
                maxLines: 12,
                maxLength: _maxLength,
              ),
              const SizedBox(height: 12),
              _fieldLabel(l.feedback_contact_label),
              _filledField(
                controller: _contactController,
                hintText: 'mail@example.com',
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 4),
              Text(
                l.feedback_contact_note,
                style: TextStyle(
                  fontSize: 12,
                  color: cs.onSurface.withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l.feedback_info_note,
                style: TextStyle(
                  fontSize: 12,
                  color: cs.onSurface.withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(height: 20),
              // 既存ダイアログの actions と同じく、標準サイズで右寄せ
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  style: TextButton.styleFrom(
                    elevation: 0,
                    backgroundColor: cs.primary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: cs.primary.withValues(alpha: 0.3),
                    disabledForegroundColor:
                        Colors.white.withValues(alpha: 0.7),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _canSend ? _send : null,
                  child: _sending
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(l.feedback_send),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
