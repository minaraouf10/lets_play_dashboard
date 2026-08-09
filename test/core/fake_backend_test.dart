import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lets_play_dashboard/core/errors/failures.dart';
import 'package:lets_play_dashboard/core/networking/network_info.dart';
import 'package:lets_play_dashboard/modules/authentication/data/datasources/fake_auth_data_source.dart';
import 'package:lets_play_dashboard/modules/authentication/data/repositories/auth_repository_impl.dart';
import 'package:lets_play_dashboard/modules/authentication/domain/entities/app_user.dart';
import 'package:lets_play_dashboard/modules/authentication/domain/repositories/auth_repository.dart';
import 'package:lets_play_dashboard/modules/authentication/domain/usecases/auth_usecases.dart';
import 'package:lets_play_dashboard/modules/learning/data/datasources/dashboard_local_data_source.dart';
import 'package:lets_play_dashboard/modules/learning/data/datasources/fake_dashboard_data_source.dart';
import 'package:lets_play_dashboard/modules/learning/data/models/dashboard_snapshot_model.dart';
import 'package:lets_play_dashboard/modules/learning/data/repositories/dashboard_repository_impl.dart';
import 'package:lets_play_dashboard/modules/learning/domain/entities/dashboard_snapshot.dart';

/// Stands in for the connectivity probe, which cannot reach the network in a
/// test and would otherwise short-circuit every repository call.
class _OnlineNetworkInfo implements NetworkInfo {
  @override
  Future<bool> get isConnected async => true;

  @override
  Stream<bool> get onStatusChange => Stream<bool>.value(true);
}

class _InMemoryLocalSource implements DashboardLocalDataSource {
  DashboardSnapshotModel? _cached;

  @override
  Future<void> cacheSnapshot(DashboardSnapshotModel snapshot) async =>
      _cached = snapshot;

  @override
  Future<DashboardSnapshotModel> getCachedSnapshot(DateRange range) async {
    final DashboardSnapshotModel? cached = _cached;
    if (cached == null) throw Exception('empty');
    return cached;
  }

  @override
  Future<void> clear() async => _cached = null;
}

void main() {
  group('FakeAuthDataSource', () {
    test('signs in with any credentials', () async {
      final AuthRepository repository =
          AuthRepositoryImpl(FakeAuthDataSource());

      final Either<Failure, AppUser> result = await SignIn(repository)(
        const SignInParams(
          email: 'anything@example.com',
          password: 'whatever',
        ),
      );

      expect(result.isRight(), isTrue);
      result.fold(
        (Failure f) => fail('expected a signed-in user, got $f'),
        (AppUser user) {
          expect(user.email, 'anything@example.com');
          // Administrator so the dashboard stays reachable once the router
          // begins enforcing `canViewDashboard`.
          expect(user.role, UserRole.administrator);
        },
      );
    });

    test('still rejects input the use case validates', () async {
      final AuthRepository repository =
          AuthRepositoryImpl(FakeAuthDataSource());

      final Either<Failure, AppUser> result = await SignIn(repository)(
        const SignInParams(email: 'not-an-email', password: 'whatever'),
      );

      expect(result.isLeft(), isTrue);
    });

    test('emits the user then null across sign-in and sign-out', () async {
      final FakeAuthDataSource source = FakeAuthDataSource();
      final AuthRepository repository = AuthRepositoryImpl(source);

      final Future<List<AppUser?>> emitted =
          repository.authStateChanges().take(3).toList();

      await repository.signIn(email: 'a@b.com', password: 'x');
      await repository.signOut();

      expect(await emitted, <Matcher>[
        isNull,
        isA<AppUser>(),
        isNull,
      ]);
    });
  });

  group('FakeDashboardDataSource', () {
    test('serves the sample snapshot through the real repository', () async {
      final DashboardRepositoryImpl repository = DashboardRepositoryImpl(
        remote: const FakeDashboardDataSource(),
        local: _InMemoryLocalSource(),
        networkInfo: _OnlineNetworkInfo(),
      );

      final Either<Failure, DashboardSnapshot> result =
          await repository.getSnapshot(DateRange.last90Days);

      expect(result.isRight(), isTrue);
      result.fold(
        (Failure f) => fail('expected a snapshot, got $f'),
        (DashboardSnapshot snapshot) {
          expect(snapshot.metrics, hasLength(4));
          expect(snapshot.stages, hasLength(6));
          expect(snapshot.alphabet, hasLength(28));
          expect(snapshot.masteredLetterCount, 5);
          expect(snapshot.isSampleData, isTrue);
          expect(snapshot.pronunciationAccuracy, 87);
        },
      );
    });

    test('scales totals down for a shorter reporting window', () async {
      const FakeDashboardDataSource source = FakeDashboardDataSource();

      final DashboardSnapshotModel ninety =
          await source.fetchSnapshot(DateRange.last90Days);
      final DashboardSnapshotModel thirty =
          await source.fetchSnapshot(DateRange.last30Days);

      expect(
        thirty.metrics.first.value,
        lessThan(ninety.metrics.first.value),
      );
    });
  });
}
