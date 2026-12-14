import 'dart:math' as math;

/// إحداثيات الكعبة المشرفة.
const double kaabaLat = 21.4224779;
const double kaabaLon = 39.8251832;

/// اتجاه القبلة بالدرجات من الشمال الحقيقي (في اتجاه عقارب الساعة).
double qiblaBearing(double lat, double lon) {
  final phiK = kaabaLat * math.pi / 180.0;
  final lambdaK = kaabaLon * math.pi / 180.0;
  final phi = lat * math.pi / 180.0;
  final lambda = lon * math.pi / 180.0;
  final dLambda = lambdaK - lambda;
  final y = math.sin(dLambda);
  final x = math.cos(phi) * math.tan(phiK) - math.sin(phi) * math.cos(dLambda);
  final deg = math.atan2(y, x) * 180.0 / math.pi;
  return (deg + 360.0) % 360.0;
}

/// وصف عربي تقريبي للاتجاه.
String bearingLabel(double bearing) {
  const names = [
    'شمال', 'شمال شرق', 'شرق', 'جنوب شرق',
    'جنوب', 'جنوب غرب', 'غرب', 'شمال غرب',
  ];
  final idx = ((bearing + 22.5) ~/ 45) % 8;
  return names[idx];
}
