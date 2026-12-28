import 'ar.dart';
import 'bn.dart';
import 'de.dart';
import 'fa.dart';
import 'fr.dart';
import 'ha.dart';
import 'hi.dart';
import 'id.dart';
import 'ms.dart';
import 'ps.dart';
import 'si.dart';
import 'ta.dart';
import 'tr.dart';
import 'ur.dart';

/// The words of every language except English, by language code.
const Map<String, Map<String, String>> wordsByLanguage = {
  'ar': arWords,
  'bn': bnWords,
  'de': deWords,
  'fa': faWords,
  'fr': frWords,
  'ha': haWords,
  'hi': hiWords,
  'id': idWords,
  'ms': msWords,
  'ps': psWords,
  'si': siWords,
  'ta': taWords,
  'tr': trWords,
  'ur': urWords,
};
