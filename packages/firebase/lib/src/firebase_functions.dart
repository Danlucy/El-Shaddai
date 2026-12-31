import 'package:cloud_functions/cloud_functions.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'firebase_functions.g.dart';

@Riverpod(keepAlive: true)
FirebaseFunctions functions(Ref ref) =>
    FirebaseFunctions.instanceFor(region: 'asia-southeast1');
