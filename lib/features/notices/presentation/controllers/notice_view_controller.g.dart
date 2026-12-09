// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_view_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(NoticeViewController)
final noticeViewControllerProvider = NoticeViewControllerProvider._();

final class NoticeViewControllerProvider
    extends $NotifierProvider<NoticeViewController, NoticeViewState> {
  NoticeViewControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeViewControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeViewControllerHash();

  @$internal
  @override
  NoticeViewController create() => NoticeViewController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticeViewState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticeViewState>(value),
    );
  }
}

String _$noticeViewControllerHash() =>
    r'3c4a11cceb385caee5bb79eb6a40943eede542cc';

abstract class _$NoticeViewController extends $Notifier<NoticeViewState> {
  NoticeViewState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<NoticeViewState, NoticeViewState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<NoticeViewState, NoticeViewState>,
              NoticeViewState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(visibleNotices)
final visibleNoticesProvider = VisibleNoticesProvider._();

final class VisibleNoticesProvider
    extends $FunctionalProvider<List<Notice>, List<Notice>, List<Notice>>
    with $Provider<List<Notice>> {
  VisibleNoticesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'visibleNoticesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$visibleNoticesHash();

  @$internal
  @override
  $ProviderElement<List<Notice>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<Notice> create(Ref ref) {
    return visibleNotices(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<Notice> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<Notice>>(value),
    );
  }
}

String _$visibleNoticesHash() => r'3f8aa9a5686e7e811860a5ad649bfc3b6a5fde22';

@ProviderFor(unreadCount)
final unreadCountProvider = UnreadCountProvider._();

final class UnreadCountProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  UnreadCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'unreadCountProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$unreadCountHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return unreadCount(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$unreadCountHash() => r'b152bed8709fc88d6f615a6a51479a5297492cfa';
