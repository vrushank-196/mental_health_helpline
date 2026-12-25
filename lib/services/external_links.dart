import 'package:url_launcher/url_launcher.dart';

/// Opens a link in another app (dialer, SMS app, browser).
///
/// Returns true when the other app accepted the link. This is a typedef so
/// tests can pass in a fake instead of opening real apps.
typedef ExternalOpener = Future<bool> Function(Uri uri);

/// The real opener used by the app. Accounts and system apps are opened
/// outside our app, and we never see or store what happens there.
Future<bool> launchExternally(Uri uri) {
  return launchUrl(uri, mode: LaunchMode.externalApplication);
}

/// A `tel:` link that opens the phone's dialer with [number] filled in.
///
/// It never starts a call by itself and needs no call permission.
Uri dialerUri(String number) {
  final String digits = number.replaceAll(RegExp(r'[^0-9+]'), '');
  return Uri(scheme: 'tel', path: digits);
}

/// An `sms:` link that opens the SMS app with the recipients and message
/// filled in. It never sends the message and needs no SMS permission.
Uri smsUri({required List<String> recipients, required String body}) {
  // Do NOT use `queryParameters`: it encodes spaces as '+', and some SMS apps
  // show that '+' literally instead of a space. Encoding the body ourselves
  // turns spaces into '%20' (and a literal '+' into '%2B').
  return Uri(
    scheme: 'sms',
    path: recipients.join(','),
    query: 'body=${Uri.encodeComponent(body)}',
  );
}

/// A `https://wa.me/NUMBER?text=ENCODED_MESSAGE` link for one contact.
///
/// WhatsApp opens with the message ready; nothing is sent automatically.
/// Adds +91 to 10-digit Indian numbers, and keeps only digits in the link
/// (so "+" and spaces are stripped).
Uri whatsAppUri({required String phone, required String body}) {
  String digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.length == 10) {
    digits = '91$digits';
  }
  return Uri.parse('https://wa.me/$digits?text=${Uri.encodeComponent(body)}');
}
