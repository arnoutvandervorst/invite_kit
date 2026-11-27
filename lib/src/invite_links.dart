/// What one of the app's own links points at.
sealed class InviteTarget {
  const InviteTarget();
}

/// `https://<domain>/<shortPath>/<shortId>`: a chat or group invite by its
/// short id (the backend redirect resolves which).
final class ShortInviteTarget extends InviteTarget {
  final String shortId;
  const ShortInviteTarget(this.shortId);

  @override
  bool operator ==(Object other) => other is ShortInviteTarget && other.shortId == shortId;

  @override
  int get hashCode => shortId.hashCode;
}

/// `https://<domain>/<connectPath>/<code>`: a person by their connect code.
final class ConnectTarget extends InviteTarget {
  /// Normalized ([InviteLinks.normalizeConnectCode]).
  final String code;
  const ConnectTarget(this.code);

  @override
  bool operator ==(Object other) => other is ConnectTarget && other.code == code;

  @override
  int get hashCode => code.hashCode;
}

/// The app's invite and connect links: building them and reading them back
/// from a scanned QR or a pasted message.
///
/// The paths are settings because links that are already out there must
/// keep working: each app keeps the paths it shipped with.
class InviteLinks {
  /// The host, without scheme (`example.com`). `www.` is accepted too.
  final String domain;
  final String shortPath;
  final String connectPath;
  final String chatPath;
  final String groupPath;

  const InviteLinks({
    required this.domain,
    required this.chatPath,
    required this.groupPath,
    this.shortPath = 'i',
    this.connectPath = 'connect',
  });

  /// A short id or invite code as typed: letters and digits.
  static final RegExp _code = RegExp(r'^[A-Za-z0-9]{4,16}$');

  /// A connect code as typed: spaces and dashes dropped, upper case.
  static String normalizeConnectCode(String input) => input.replaceAll(RegExp(r'[\s-]'), '').toUpperCase();

  String _link(String path, String id) => 'https://$domain/$path/$id';

  String short(String shortId) => _link(shortPath, shortId);
  String connect(String connectCode) => _link(connectPath, connectCode);
  String chat(String inviteId) => _link(chatPath, inviteId);
  String group(String inviteId) => _link(groupPath, inviteId);

  /// The short link when there is a short id, else the long one.
  String chatInvite({required String id, String shortId = ''}) => shortId.isEmpty ? chat(id) : short(shortId);
  String groupInvite({required String id, String shortId = ''}) => shortId.isEmpty ? group(id) : short(shortId);

  List<String>? _ownSegments(String raw) {
    final uri = Uri.tryParse(raw.trim());
    if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http')) return null;
    if (uri.host != domain && uri.host != 'www.$domain') return null;
    return uri.pathSegments.where((s) => s.isNotEmpty).toList();
  }

  /// What a scanned [raw] value points at; null for anything that is not
  /// one of this app's short or connect links (another app's QR, a web page).
  InviteTarget? target(String raw) {
    final segments = _ownSegments(raw);
    if (segments == null || segments.length != 2) return null;
    final [path, value] = segments;
    if (path == shortPath && _code.hasMatch(value)) return ShortInviteTarget(value);
    if (path == connectPath) {
      final code = normalizeConnectCode(value);
      //* Letters and digits only: a scanned value must not reach a lookup as a path.
      if (_code.hasMatch(code)) return ConnectTarget(code);
    }
    return null;
  }

  /// The short id in what someone typed or pasted: the bare code ("Ab12Cd"),
  /// a short link (".../i/Ab12Cd"), or a landing URL with `?code=Ab12Cd`. A
  /// pasted share message is searched for its link. Null when there is none.
  String? inviteCode(String input) {
    final text = input.trim();
    if (text.isEmpty) return null;
    if (_code.hasMatch(text)) return text;
    for (final token in text.split(RegExp(r'\s+'))) {
      if (!token.contains('/')) continue;
      final uri = Uri.tryParse(token);
      if (uri == null) continue;
      final code = uri.queryParameters['code'];
      if (code != null && _code.hasMatch(code)) return code;
      final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
      final index = segments.indexOf(shortPath);
      if (index >= 0 && index + 1 < segments.length && _code.hasMatch(segments[index + 1])) return segments[index + 1];
    }
    return null;
  }
}
