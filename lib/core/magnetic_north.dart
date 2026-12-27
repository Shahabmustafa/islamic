import 'package:flutter/foundation.dart';
import 'package:geomag/geomag.dart';

/// Degrees to add to the phone's compass heading to get a heading from true
/// north, which the Qibla bearing is measured from.
///
/// Android reports magnetic north. iOS already reports true north, so its
/// correction is 0. Works offline with the World Magnetic Model 2025, which
/// is valid until the end of 2029: update the geomag package by then.
double compassCorrection(double lat, double lon, {DateTime? date}) =>
    defaultTargetPlatform == TargetPlatform.android
    ? GeoMag().calculate(lat, lon, 0, date).dec
    : 0;
