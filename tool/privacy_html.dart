import 'dart:convert';
import 'dart:io';

import 'package:testing_project/core/format.dart';
import 'package:testing_project/data/privacy_policy.dart';

/// Rebuilds docs/privacy-policy.html from the text shown in the app.
/// Run with: dart run tool/privacy_html.dart
void main() => File('docs/privacy-policy.html').writeAsStringSync(privacyHtml());

String privacyHtml({String contact = privacyContact}) {
  const escape = HtmlEscape(HtmlEscapeMode.element);
  final date = fmtDate(privacyUpdated);
  final mail = escape.convert(contact);
  String paragraph(String p) {
    final text = escape.convert(p);
    return contact.isEmpty
        ? text
        : text.replaceAll(mail, '<a href="mailto:$mail" dir="ltr">$mail</a>');
  }

  String sections({required bool urdu}) {
    final deletion = contact.isEmpty
        ? null
        : privacyContactSection(urdu: urdu, contact: contact).title;
    return [
      for (final s in privacyPolicy(urdu: urdu, contact: contact)) ...[
        if (s.title == deletion)
          '<h2 id="delete-account${urdu ? '-ur' : ''}">${escape.convert(s.title)}</h2>'
        else
          '<h2>${escape.convert(s.title)}</h2>',
        for (final p in s.body) '<p>${paragraph(p)}</p>',
      ],
    ].join('\n');
  }

  String deletionLink({required bool urdu}) => contact.isEmpty
      ? ''
      : '\n<p><a href="#delete-account${urdu ? '-ur' : ''}">'
            '${urdu ? 'اپنا اکاؤنٹ مٹائیں' : 'Delete your account'}</a></p>';

  return '''
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Noorvia privacy policy</title>
<style>
:root { color-scheme: light dark; --page: #F5F1E6; --ink: #1D1B16; --muted: #5F5B4E; --brand: #1F5A46; --line: #DDD5C4; }
@media (prefers-color-scheme: dark) { :root { --page: #131714; --ink: #ECE8DC; --muted: #ABA899; --brand: #8CC7AE; --line: #30362F; } }
body { margin: 0; background: var(--page); color: var(--ink); font: 16px/1.6 Roboto, system-ui, sans-serif; }
main { max-width: 40rem; margin: 0 auto; padding: 24px 20px 48px; }
h1 { font: 700 28px/1.3 Amiri, Georgia, serif; margin: 0 0 4px; }
h2 { font-size: 17px; margin: 24px 0 8px; }
p { margin: 0 0 8px; overflow-wrap: anywhere; }
.muted { color: var(--muted); }
a { color: var(--brand); }
[lang=ur] { border-top: 1px solid var(--line); margin-top: 40px; padding-top: 32px; line-height: 2; }
</style>
</head>
<body>
<main>
<p><a href="#urdu" lang="ur" dir="rtl">اردو میں پڑھیں</a></p>
<h1>Noorvia privacy policy</h1>
<p class="muted">Last updated $date</p>${deletionLink(urdu: false)}
${sections(urdu: false)}
<section id="urdu" lang="ur" dir="rtl">
<h1>نورویا کی پرائیویسی پالیسی</h1>
<p class="muted">آخری تبدیلی: <span dir="ltr">$date</span></p>${deletionLink(urdu: true)}
${sections(urdu: true)}
</section>
</main>
</body>
</html>
''';
}
