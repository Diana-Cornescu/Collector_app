// Creates the key that signs the real version of Collector.
// Run once: dart run tool/create_signing_key.dart
import 'dart:io';
import 'dart:math';

Future<void> main() async {
  final home =
      Platform.environment[Platform.isWindows ? 'USERPROFILE' : 'HOME']!;
  final folder = Directory('$home/.collector-signing');
  final store = File('${folder.path}/collector.jks');
  final properties = File('${folder.path}/key.properties');

  // Replacing the key would stop updates from installing over the app.
  if (store.existsSync() || properties.existsSync()) {
    stderr.writeln('A key already exists in ${folder.path}. Nothing changed.');
    exit(1);
  }

  final keytool = _findKeytool();
  if (keytool == null) {
    stderr.writeln(
      'Could not find keytool, which comes with Android Studio. '
      'Run "flutter doctor -v", find the "Java binary at" line, then set '
      'JAVA_HOME to the folder above its "bin" folder and try again.',
    );
    exit(1);
  }

  folder.createSync();
  const letters = 'abcdefghijkmnpqrstuvwxyz23456789';
  final random = Random.secure();
  final password = [
    for (var i = 0; i < 32; i++) letters[random.nextInt(letters.length)],
  ].join();

  final result = await Process.run(
    keytool,
    [
      '-genkeypair',
      '-keystore',
      store.path,
      '-storetype',
      'PKCS12',
      '-alias',
      'collector',
      '-keyalg',
      'RSA',
      '-keysize',
      '4096',
      '-validity',
      '36500',
      '-dname',
      'CN=Collector',
      '-storepass:env',
      'COLLECTOR_KEY_PASSWORD',
    ],
    environment: {'COLLECTOR_KEY_PASSWORD': password},
  );
  if (result.exitCode != 0) {
    stderr.writeln('keytool failed:\n${result.stdout}${result.stderr}');
    exit(1);
  }

  properties.writeAsStringSync(
    'storeFile=collector.jks\nkeyAlias=collector\npassword=$password\n',
  );
  stdout.writeln(
    'Key created. Copy this whole folder somewhere safe, such as a password '
    'manager or a USB stick:\n  ${folder.absolute.path}\n'
    'If you lose it, updates will not install over the app.',
  );
}

String? _findKeytool() {
  final env = Platform.environment;
  final name = Platform.isWindows ? 'keytool.exe' : 'keytool';
  final candidates = [
    if (env['JAVA_HOME'] case final java?) '$java/bin/$name',
    if (env['ProgramFiles'] case final programs?)
      '$programs/Android/Android Studio/jbr/bin/$name',
    '/Applications/Android Studio.app/Contents/jbr/Contents/Home/bin/$name',
    for (final folder in (env['PATH'] ?? '').split(
      Platform.isWindows ? ';' : ':',
    ))
      '$folder/$name',
  ];
  for (final path in candidates) {
    if (File(path).existsSync()) return path;
  }
  return null;
}
