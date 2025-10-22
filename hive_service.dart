import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import '../models/event_model.dart';

class HiveService {
  static Future<void> init() async {
    final dir = await getApplicationDocumentsDirectory();
    Hive.init(dir.path);
    Hive.registerAdapter(EventAdapter());
    await Hive.openBox<Event>('events');
  }
}
