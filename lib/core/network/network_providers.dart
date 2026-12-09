import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'api_client.dart';
import 'connectivity_interceptor.dart';

part 'network_providers.g.dart';

/// Where HTTP requests go. `null` means the real network; the composition
/// root overrides it with the mock backend.
@Riverpod(keepAlive: true)
HttpClientAdapter? httpClientAdapter(Ref ref) => null;

@Riverpod(keepAlive: true)
Connectivity connectivity(Ref ref) => Connectivity();

@Riverpod(keepAlive: true)
ApiClient apiClient(Ref ref) {
  final connectivity = ref.watch(connectivityProvider);

  return ApiClient(
    adapter: ref.watch(httpClientAdapterProvider),
    interceptors: [
      ConnectivityInterceptor(
        isOnline: () async {
          final results = await connectivity.checkConnectivity();
          return results.any((result) => result != ConnectivityResult.none);
        },
      ),
    ],
  );
}
