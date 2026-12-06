import 'package:share_plus/share_plus.dart';
import 'package:solo_traveller_planner/core/error/failures.dart';
import 'package:solo_traveller_planner/core/result.dart';
import 'package:url_launcher/url_launcher.dart';

class ExternalLauncher {
  Future<Result<void>> open(Uri uri) async {
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      return ok ? const Ok<void>(null) : const Err<void>(LaunchFailure());
    } catch (_) {
      return const Err<void>(LaunchFailure());
    }
  }

  Future<Result<void>> share(String text) async {
    try {
      await SharePlus.instance.share(ShareParams(text: text));
      return const Ok<void>(null);
    } catch (_) {
      return const Err<void>(LaunchFailure());
    }
  }
}
