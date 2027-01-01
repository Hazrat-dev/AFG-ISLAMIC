import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/localization/strings.dart';
import '../../shared/widgets/logo.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});
  static const phone = '0790510608';

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(context.tr('about'))),
        body: ListView(padding: const EdgeInsets.all(24), children: [
          const Center(child: Logo(size: 200)),
          for (final line in const [
            'سازنده و توسعه‌دهنده: حضرت الله حکیمی',
            'جوړونکی او پراختیا ورکوونکی: حضرت الله حکیمي',
            'Creator and developer: Hazratullah Hakimi',
          ])
            Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text(line, textAlign: TextAlign.center)),
          const SizedBox(height: 24),
          ListTile(
            leading: const Icon(Icons.phone),
            title: Text(context.tr('phone')),
            subtitle: const Text(phone, textDirection: TextDirection.ltr),
            trailing: IconButton(
              icon: const Icon(Icons.copy),
              tooltip: context.tr('copy'),
              onPressed: () {
                Clipboard.setData(const ClipboardData(text: phone));
                ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(context.tr('copied'))));
              },
            ),
          ),
        ]),
      );
}
