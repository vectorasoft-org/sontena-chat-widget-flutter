import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// The folder chat attachments are saved to before they are opened, edited
/// or shared.
///
/// On a phone this is the temp directory. `getDownloadsDirectory()` is not
/// usable there: on iOS it answers `<container>/Downloads`, a folder the
/// sandbox refuses to create ("Operation not permitted"), and it neither
/// throws nor returns null, so a null check never catches it. Desktop keeps
/// the real Downloads folder, falling back to temp when there is none.
Future<Directory> chatDownloadDirectory() async {
  Directory? dir;
  if (!Platform.isIOS && !Platform.isAndroid) {
    try {
      dir = await getDownloadsDirectory();
    } catch (_) {
      // No Downloads folder on this platform: use temp.
    }
  }
  dir ??= await getTemporaryDirectory();
  await dir.create(recursive: true);
  return dir;
}
