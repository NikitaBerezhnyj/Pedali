import 'package:kolo_app/kolo_app.dart';
import 'package:flutter/material.dart';
import 'package:pedali/features/share/domain/share_service.dart';
import 'package:pedali/l10n/app_localizations.dart';

class ShareCardScreen extends StatefulWidget {
  const ShareCardScreen({super.key, required this.title, required this.card});

  final String title;
  final Widget card;

  static Route<void> route({required String title, required Widget card}) =>
      MaterialPageRoute(
        builder: (_) => ShareCardScreen(title: title, card: card),
      );

  @override
  State<ShareCardScreen> createState() => _ShareCardScreenState();
}

class _ShareCardScreenState extends State<ShareCardScreen> {
  final _boundaryKey = GlobalKey();
  final _service = const ShareService();

  var _busy = false;

  Future<void> _share() async {
    if (_busy) return;

    setState(() => _busy = true);

    try {
      final box = context.findRenderObject() as RenderBox?;
      final origin = box == null
          ? null
          : box.localToGlobal(Offset.zero) & box.size;

      final png = await _service.capture(_boundaryKey);
      await _service.share(png, sharePositionOrigin: origin);
    } catch (e) {
      if (!mounted) return;

      final t = AppLocalizations.of(context)!;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(t.shareImageError)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: KoloAppBar(title: widget.title),
      bottomNavigationBar: KoloBottomAction(
        icon: Icons.ios_share_rounded,
        label: KoloLocalizations.of(context).share,
        onPressed: _busy ? null : _share,
      ),
      body: Padding(
        padding: const EdgeInsets.all(KoloSpace.md),
        child: Center(
          child: ClipRRect(
            borderRadius: KoloRadius.container,
            child: FittedBox(
              child: RepaintBoundary(key: _boundaryKey, child: widget.card),
            ),
          ),
        ),
      ),
    );
  }
}
