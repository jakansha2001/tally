import 'package:flutter/material.dart';
import 'package:flutter_edge_ai/flutter_edge_ai.dart';
import 'package:flutter_edge_ai_litertlm/flutter_edge_ai_litertlm.dart';
import 'package:tally/screens/expense_screen.dart';
import 'package:tally/screens/model_download_screen.dart';
import 'package:tally/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // The one thing to know about flutter_edge_ai: the core package registers
  // no inference engine at all. Whatever you added to pubspec.yaml you hand
  // to initialize() here, or getActiveModel() throws "no engine registered"
  // at runtime rather than failing to compile.
  await FlutterEdgeAi.initialize(
    inferenceEngines: const [LiteRtLmEngine()],
    maxDownloadRetries: 10,
    // No huggingFaceToken: the model lives in a public repo.
  );

  // Set to verbose to watch prompts and generated tokens in the console.
  // Release builds stay silent whatever this says.
  FlutterEdgeAi.logLevel = EdgeAiLogLevel.info;

  runApp(const TallyApp());
}

class TallyApp extends StatelessWidget {
  const TallyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tally',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      builder: (context, child) => AppBackground(child: child!),
      // One screen, so the download leads straight into it.
      home: const ModelDownloadScreen(next: ExpenseScreen()),
    );
  }
}
