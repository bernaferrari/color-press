import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import 'package:window_size/window_size.dart';

import 'blocs/blocs.dart';
import 'navigator.dart';
import 'studio/palette.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb) {
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      setWindowTitle('Color Studio');
      setWindowMinSize(const Size(350, 440));
    }
    Hive.init((await getApplicationDocumentsDirectory()).path);
  }
  final box = await Hive.openBox<dynamic>('settings');
  final saved = box.get('palette') as List?;
  runApp(
    BoxedApp(palette(saved?.cast<int>() ?? editions.first), onSave: (colors) => box.put('palette', valuesOf(colors))),
  );
}

class const BoxedApp(final Palette initial, {final ValueChanged<Palette>? onSave, super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => ColorBlindnessCubit()),
      BlocProvider(
        create: (context) => ColorsCubit(context.read<ColorBlindnessCubit>(), ColorsCubit.initialState(initial)),
      ),
      BlocProvider(create: (context) => ContrastRatioCubit(context.read<ColorsCubit>())),
    ],
    child: BlocListener<ColorsCubit, ColorsState>(
      listenWhen: (a, b) => !mapEquals(a.rgbColors, b.rgbColors),
      listener: (_, state) => onSave?.call(state.rgbColors),
      child: const ColorStudioApp(),
    ),
  );
}
