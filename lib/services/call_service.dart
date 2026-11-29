import 'package:flutter/foundation.dart';
import 'package:jitsi_meet_flutter_sdk/jitsi_meet_flutter_sdk.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/api.dart';
import '../models/user.dart';

/// Wraps the Jitsi SDK so the rest of the app does not need to know about it.
class CallService {
  static final CallService instance = CallService._();
  CallService._();

  final _jitsi = JitsiMeet();

  /// Build the room name we use on the Jitsi server.
  /// Two participants of the same conversation always derive the same room.
  String roomFor(int conversationId, {String? salt}) {
    final s = salt == null || salt.isEmpty ? '' : '-$salt';
    return '${JitsiConfig.roomPrefix}-conv-$conversationId$s';
  }

  /// Direct 1-on-1 call: sort the two user ids so each side computes the same
  /// room name regardless of who initiates.
  String roomForDirect(int userIdA, int userIdB) {
    final ids = [userIdA, userIdB]..sort();
    return '${JitsiConfig.roomPrefix}-direct-${ids[0]}-${ids[1]}';
  }

  /// Start (or join) a call. On web we currently fall back to opening Jitsi
  /// in a new tab — the SDK on web is iframe-based and conflicts with our
  /// existing UI; this is a deliberate simplification.
  Future<void> joinCall({
    required String roomName,
    required String displayName,
    String? subject,
    String? email,
    String? avatarUrl,
    bool video = true,
  }) async {
    if (kIsWeb) {
      final url = Uri.parse('https://${JitsiConfig.domain}/$roomName');
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      }
      return;
    }

    final options = JitsiMeetConferenceOptions(
      serverURL: 'https://${JitsiConfig.domain}',
      room: roomName,
      configOverrides: {
        'startWithAudioMuted': false,
        'startWithVideoMuted': !video,
        'subject': subject ?? 'Anvil HR Call',
      },
      featureFlags: {
        'unsaferoomwarning.enabled': false,
        'invite.enabled': false,
        'live-streaming.enabled': false,
        'meeting-name.enabled': true,
        'meeting-password.enabled': false,
        'pip.enabled': true,
        'recording.enabled': false,
        'security-options.enabled': false,
      },
      userInfo: JitsiMeetUserInfo(
        displayName: displayName,
        email: email ?? '',
        avatar: avatarUrl ?? '',
      ),
    );

    await _jitsi.join(options);
  }

  /// Helper that pulls the display name from an [AppUser] before joining.
  Future<void> joinAs({
    required String roomName,
    required AppUser user,
    String? subject,
    bool video = true,
  }) {
    return joinCall(
      roomName: roomName,
      displayName: user.fullName,
      email: user.email,
      avatarUrl: user.avatarUrl,
      subject: subject,
      video: video,
    );
  }
}
