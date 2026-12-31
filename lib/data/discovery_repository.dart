import 'models.dart';
import 'sample_data.dart';

/// Everything a guest can read. Swap the sample implementation for a backend
/// one without touching any screen.
abstract interface class DiscoveryRepository {
  Future<List<Destination>> destinations();
  Future<List<Discovery>> discoveries();
}

class SampleDiscoveryRepository implements DiscoveryRepository {
  SampleDiscoveryRepository({DateTime? now}) : _now = now ?? DateTime.now();

  final DateTime _now;

  @override
  Future<List<Destination>> destinations() async => sampleDestinations;

  @override
  Future<List<Discovery>> discoveries() async => sampleDiscoveries(_now);
}
