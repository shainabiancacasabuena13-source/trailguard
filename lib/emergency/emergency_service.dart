import 'package:url_launcher/url_launcher.dart';
import '../utils/constants.dart';
import '../models/trail_data.dart';

class EmergencyService {
  // Make phone call
  Future<void> callEmergency() async {
    final uri = Uri(scheme: 'tel', path: AppConstants.emergencyContact);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      throw "Could not make call";
    }
  }

  // Send SMS with location
  Future<void> sendEmergencySMS(TrailData trail) async {
    final message = Uri.encodeComponent(
      "⚠️ EMERGENCY ALERT ⚠️\n"
      "I need help at ${trail.name}.\n"
      "Location: https://www.google.com/maps?q=${trail.latitude},${trail.longitude}\n"
      "Elevation: ${trail.elevation.toStringAsFixed(1)}m",
    );
    final uri = Uri(scheme: 'sms', path: AppConstants.emergencyContact, query: 'body=$message');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      throw "Could not send SMS";
    }
  }
}