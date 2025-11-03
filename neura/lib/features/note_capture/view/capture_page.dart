// import 'package:dio/dio.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// import '../../../data/datasources/local/database_helper.dart';
// import '../../../data/repositories/capture_repository_impl.dart';
// import '../../../data/repositories/note_repository_impl.dart';
// import '../../../domain/repositories/capture_repository.dart';
// import '../../../domain/repositories/note_repository.dart';
// import '../bloc/capture_bloc.dart';
// import 'capture_view.dart';

// class CapturePage extends StatelessWidget {
//   const CapturePage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     // MultiRepositoryProvider is used to provide multiple repositories.
//     return MultiRepositoryProvider(
//       providers: [
//         RepositoryProvider<CaptureRepository>(
//           create: (context) =>
//               CaptureRepositoryImpl(dbHelper: DatabaseHelper()),
//         ),
//         RepositoryProvider<NoteRepository>(
//           create: (context) => NoteRepositoryImpl(
//             dio: Dio(),
//             secureStorage: const FlutterSecureStorage(),
//           ),
//         ),
//       ],
//       child: BlocProvider(
//         create: (context) => CaptureBloc(
//           captureRepository: context.read<CaptureRepository>(),
//           noteRepository: context.read<NoteRepository>(),
//         )..add(CaptureRecentRecordingsFetched()),
//         child: const CaptureView(),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/repositories/capture_repository.dart';
import '../../../domain/repositories/note_repository.dart';
import '../bloc/capture_bloc.dart';
import 'capture_view.dart';

class CapturePage extends StatelessWidget {
  const CapturePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CaptureBloc(
        // It correctly reads the repositories provided by main.dart
        captureRepository: context.read<CaptureRepository>(),
        noteRepository: context.read<NoteRepository>(),
      )..add(CaptureRecentRecordingsFetched()),
      child: const CaptureView(),
    );
  }
}
