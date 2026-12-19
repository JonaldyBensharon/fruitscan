import 'dart:typed_data';
import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;

class DriveService {
  final _signIn = GoogleSignIn(scopes: [drive.DriveApi.driveReadonlyScope]);

  Future<drive.DriveApi> _api() async {
    final account = await _signIn.signInSilently() ?? await _signIn.signIn();
    if (account == null) throw Exception('Login Google dibatalkan');
    final client = await _signIn.authenticatedClient();
    return drive.DriveApi(client!);
  }

  Future<List<drive.File>> listImages() async {
    final api = await _api();
    final r = await api.files.list(
      q: "mimeType contains 'image/' and trashed=false",
      $fields: 'files(id,name,thumbnailLink)',
      pageSize: 40,
    );
    return r.files ?? [];
  }

  Future<Uint8List> download(String fileId) async {
    final api = await _api();
    final media = await api.files.get(fileId,
        downloadOptions: drive.DownloadOptions.fullMedia) as drive.Media;
    final data = <int>[];
    await for (final chunk in media.stream) {
      data.addAll(chunk);
    }
    return Uint8List.fromList(data);
  }
}
