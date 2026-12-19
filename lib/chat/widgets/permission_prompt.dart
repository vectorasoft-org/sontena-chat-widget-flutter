import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/chat_localizations.dart';

/// The device permissions the chat asks for, one popup copy each.
enum ChatPermission { microphone, camera, location }

/// One place that asks for a device permission the same way for every feature.
///
/// Before the system prompt, and again after a refusal, the user gets a plain
/// popup: **Allow** (asks the system, or opens Settings when the system will
/// not ask again) or **Not now**. A feature calls [ensure] and only proceeds
/// when it returns true.
class PermissionPrompt {
  PermissionPrompt._();

  static Permission _permission(ChatPermission kind) {
    switch (kind) {
      case ChatPermission.microphone:
        return Permission.microphone;
      case ChatPermission.camera:
        return Permission.camera;
      case ChatPermission.location:
        return Permission.locationWhenInUse;
    }
  }

  static String _message(BuildContext context, ChatPermission kind) {
    switch (kind) {
      case ChatPermission.microphone:
        return ChatLocalizations.permMicMessage(context);
      case ChatPermission.camera:
        return ChatLocalizations.permCameraMessage(context);
      case ChatPermission.location:
        return ChatLocalizations.permLocationMessage(context);
    }
  }

  static bool _ok(PermissionStatus s) => s.isGranted || s.isLimited;

  /// Silent check, no popup.
  static Future<bool> isGranted(ChatPermission kind) async =>
      _ok(await _permission(kind).status);

  /// True when the feature may proceed. Shows the popup when it must.
  static Future<bool> ensure(BuildContext context, ChatPermission kind) async {
    final permission = _permission(kind);
    var status = await permission.status;
    debugPrint('[PermissionPrompt] $kind initial status: $status');
    if (_ok(status)) return true;
    if (!context.mounted) return false;

    if (status.isRestricted) {
      // Parental controls or a device policy: nothing the user can allow here.
      await _show(context, _message(context, kind), restricted: true);
      return false;
    }

    if (status.isPermanentlyDenied) {
      final open = await _show(
        context,
        '${_message(context, kind)}\n\n${ChatLocalizations.permSettingsHint(context)}',
        settings: true,
      );
      if (open) await openAppSettings();
      return false;
    }

    // Not asked yet, or refused once and still askable.
    final allow = await _show(context, _message(context, kind));
    if (!allow) return false;
    status = await permission.request();
    debugPrint('[PermissionPrompt] $kind status after request(): $status');
    if (_ok(status)) return true;

    if (status.isPermanentlyDenied && context.mounted) {
      final open = await _show(
        context,
        '${_message(context, kind)}\n\n${ChatLocalizations.permSettingsHint(context)}',
        settings: true,
      );
      if (open) await openAppSettings();
    }
    return false;
  }

  /// The popup. Returns true when the user confirms (Allow / Open Settings).
  static Future<bool> _show(
    BuildContext context,
    String message, {
    bool settings = false,
    bool restricted = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ChatLocalizations.permTitle(ctx)),
        content: Text(message),
        actions: restricted
            ? [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  child: Text(ChatLocalizations.permOk(ctx)),
                ),
              ]
            : [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  child: Text(ChatLocalizations.permNotNow(ctx)),
                ),
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(true),
                  child: Text(
                    settings
                        ? ChatLocalizations.permOpenSettings(ctx)
                        : ChatLocalizations.permAllow(ctx),
                  ),
                ),
              ],
      ),
    );
    return result ?? false;
  }
}
