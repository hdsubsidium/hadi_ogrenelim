import 'package:material_ui/material_ui.dart';

/// Sürekli dönen (bitmeyen) animasyonları açıp kapatır.
///
/// Testlerde `pumpAndSettle` bitmeyen animasyonlarla takılır; testler bunu
/// `false` yapar. Cihazda "hareketi azalt" ayarı açıksa da kapalı sayılır.
abstract final class Motion {
  static bool ambient = true;

  static bool ambientOf(BuildContext context) =>
      ambient && !MediaQuery.disableAnimationsOf(context);

  static bool reduced(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);
}
