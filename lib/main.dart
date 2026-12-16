import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import 'package:window_size/window_size.dart';

import 'blocs/blocs.dart';
import 'navigator.dart';
import 'palette_link.dart';
import 'studio/palette.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb) {
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      setWindowTitle('Color Press');
      setWindowMinSize(const Size(350, 440));
    }
    Hive.init((await getApplicationDocumentsDirectory()).path);
  }
  final box = await Hive.openBox<dynamic>('settings');
  final saved = box.get('palette') as List?;
  Palette? preview;
  final messenger = GlobalKey<ScaffoldMessengerState>();
  if (kIsWeb && Uri.base.hasQuery) {
    try {
      preview = palette(importRecipe(Uri.base.toString()).colors);
    } on FormatException catch (e) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        messenger.currentState?.showSnackBar(
          SnackBar(content: Text('Could not open palette. ${e.message}', maxLines: 3, overflow: TextOverflow.ellipsis)),
        );
      });
    }
  }
  runApp(
    BoxedApp(
      palette(saved?.cast<int>() ?? editions.first),
      preview: preview,
      messenger: messenger,
      onSave: (colors) => box.put('palette', valuesOf(colors)),
    ),
  );
}

class const BoxedApp(
  final Palette initial, {
  final Palette? preview,
  final GlobalKey<ScaffoldMessengerState>? messenger,
  final ValueChanged<Palette>? onSave,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => ColorBlindnessCubit()),
      BlocProvider(
        create: (context) {
          final cubit = ColorsCubit(context.read<ColorBlindnessCubit>(), ColorsCubit.initialState(initial));
          if (preview case final colors?) cubit.updateAllColors(ignoreLock: true, colors: colors);
          return cubit;
        },
      ),
      BlocProvider(create: (context) => ContrastRatioCubit(context.read<ColorsCubit>())),
    ],
    child: BlocListener<ColorsCubit, ColorsState>(
      listenWhen: (a, b) => !mapEquals(a.rgbColors, b.rgbColors),
      listener: (_, state) => onSave?.call(state.rgbColors),
      child: ColorPressApp(messenger: messenger),
    ),
  );
}
