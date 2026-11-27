import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../core/di/service_locator.dart';
import '../core/errors/config_exception.dart';
import 'app.dart';
import 'boot_failure_app.dart';
import 'router/app_router.dart';

/// Locks landscape, hides system bars, loads config, then starts the app.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  try {
    await configureDependencies();
  } on ConfigException catch (error, stackTrace) {
    debugPrint('$error\n$stackTrace');
    runApp(BootFailureApp(error: error));
    return;
  }
  runApp(ProjectEvolutionApp(router: sl<AppRouter>()));
}
