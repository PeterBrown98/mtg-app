import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../core/l10n/l10n.dart';
import '../../core/router/app_router.dart';

/// Browser integrato minimale: indietro, copia URL, apri nel browser di sistema, chiudi.
/// "Apri nel browser" è il ripiego per i siti che bloccano le WebView (es. Cloudflare).
class BrowserScreen extends StatefulWidget {
  const BrowserScreen({super.key, required this.initialUri});
  final Uri initialUri;

  @override
  State<BrowserScreen> createState() => _BrowserScreenState();
}

class _BrowserScreenState extends State<BrowserScreen> {
  late final WebViewController _controller;
  double _progress = 0;
  String _title = '';
  late Uri _current = widget.initialUri;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onProgress: (p) => mounted ? setState(() => _progress = p / 100) : null,
        onUrlChange: (change) {
          final url = change.url;
          if (url != null && mounted) setState(() => _current = Uri.parse(url));
        },
        onPageFinished: (_) async {
          final title = await _controller.getTitle();
          if (mounted) setState(() => _title = title ?? '');
        },
      ))
      ..loadRequest(widget.initialUri);
  }

  @override
  void didUpdateWidget(BrowserScreen old) {
    super.didUpdateWidget(old);
    // Nuovo link aperto mentre il browser era già aperto: si carica nella stessa pagina.
    if (widget.initialUri != old.initialUri) {
      _current = widget.initialUri;
      _title = '';
      _controller.loadRequest(widget.initialUri);
    }
  }

  void _close() => context.canPop() ? context.pop() : context.go(Routes.webHub);

  Future<void> _back() async {
    if (await _controller.canGoBack()) {
      await _controller.goBack();
    } else if (mounted) {
      _close();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: _back),
          titleSpacing: 0,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_title.isEmpty ? _current.host : _title,
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              Text(_current.host, maxLines: 1, style: TextStyle(fontSize: 12, color: muted)),
            ],
          ),
          actions: [
            IconButton(
              tooltip: l10n.copyUrl,
              icon: const Icon(Icons.link_rounded),
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: _current.toString()));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.urlCopied)));
                }
              },
            ),
            IconButton(
              tooltip: l10n.openInBrowser,
              icon: const Icon(Icons.open_in_browser_rounded),
              onPressed: () => launchUrl(_current, mode: LaunchMode.externalApplication),
            ),
            IconButton(
              tooltip: l10n.close,
              icon: const Icon(Icons.close_rounded),
              onPressed: _close,
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(2),
            child: AnimatedOpacity(
              opacity: _progress < 1 ? 1 : 0,
              duration: const Duration(milliseconds: 300),
              child: LinearProgressIndicator(value: _progress, minHeight: 2),
            ),
          ),
        ),
        body: WebViewWidget(controller: _controller),
      ),
    );
  }
}
