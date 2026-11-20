import 'package:flutter/material.dart';

import '../../legal.dart';
import '../../theme/app_theme.dart';
import '../common/widgets.dart';
import '../../l10n/l10n.dart';

/// App 標誌：倉鼠抱著一顆堅果（assets/brand/logo.png，原檔 logo.svg）。
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 88, this.shadow = true});
  final double size;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * .24),
        boxShadow: shadow
            ? [BoxShadow(color: p.accent.withValues(alpha: .3), blurRadius: size * .27, offset: Offset(0, size * .11))]
            : null,
      ),
      child: Image.asset(
        'assets/brand/logo.png',
        width: size,
        height: size,
        filterQuality: FilterQuality.medium,
        semanticLabel: tr.logoLabel(appName),
        // 圖檔讀取失敗時（例如資產未打包）仍顯示主色方塊，不讓畫面壞掉
        errorBuilder: (_, __, ___) => DecoratedBox(
          decoration: BoxDecoration(color: p.accent, borderRadius: BorderRadius.circular(size * .24)),
        ),
      ),
    );
  }
}

/// 載入頁：讀取資料與偏好設定時顯示。
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Scaffold(
      // Scaffold 給 body 的寬度是鬆的；不指定寬高時漸層只會跟最寬的文字一樣寬
      body: Container(
        key: const ValueKey('splash-bg'),
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(gradient: p.heroGradient),
        child: SafeArea(
          child: Column(children: [
            const Spacer(flex: 3),
            const AppLogo(),
            const SizedBox(height: 22),
            Text(appName, style: TextStyle(fontSize: 26, fontWeight: FontWeight.w600, color: p.ink, letterSpacing: 2)),
            const SizedBox(height: 6),
            Text(appTagline, style: TextStyle(fontSize: 14, color: p.mute, letterSpacing: 1)),
            const Spacer(flex: 2),
            SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2.4, color: p.accent),
            ),
            const SizedBox(height: 10),
            MuteText(tr.loading),
            const Spacer(),
            const MuteText('v$appVersion', size: 11),
            const SizedBox(height: 16),
          ]),
        ),
      ),
    );
  }
}

/// 免責聲明。[onAccept] 不為 null 時是首次開啟的同意頁（必須勾選同意才能開始）；
/// 否則是從「設定 › 關於」進入的唯讀頁。
class DisclaimerPage extends StatefulWidget {
  const DisclaimerPage({super.key, this.onAccept});
  final VoidCallback? onAccept;

  @override
  State<DisclaimerPage> createState() => _DisclaimerPageState();
}

class _DisclaimerPageState extends State<DisclaimerPage> {
  bool agreed = false;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final firstRun = widget.onAccept != null;
    final content = ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        if (firstRun) ...[
          const SizedBox(height: 16),
          const Center(child: AppLogo(size: 64)),
          const SizedBox(height: 14),
          Center(child: Text(tr.welcome(appName), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600))),
          const SizedBox(height: 4),
          Center(child: MuteText(tr.readBelowFirst)),
          const SizedBox(height: 18),
        ],
        for (final (i, item) in disclaimerItems.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: p.hero1, shape: BoxShape.circle),
                  child: Text('${i + 1}', style: TextStyle(fontSize: 12, color: p.accentDeep, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(item.$1, style: const TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(item.$2, style: TextStyle(fontSize: 13, color: p.ink, height: 1.55)),
                  ]),
                ),
              ]),
            ),
          ),
        const SizedBox(height: 4),
        MuteText(tr.mitNotice, size: 12),
      ],
    );

    if (!firstRun) {
      return Scaffold(appBar: AppBar(title: Text(tr.disclaimer)), body: content);
    }

    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Expanded(child: content),
          // 底色用 Material，CheckboxListTile 的點擊效果才不會被蓋住
          Material(
            color: p.card,
            child: Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 20, 16),
            decoration: BoxDecoration(border: Border(top: BorderSide(color: p.line))),
            child: Column(children: [
              CheckboxListTile(
                value: agreed,
                onChanged: (v) => setState(() => agreed = v ?? false),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                title: Text(tr.agreeCheck, style: const TextStyle(fontSize: 14)),
              ),
              const SizedBox(height: 4),
              SizedBox(
                width: double.infinity,
                child: Opacity(
                  opacity: agreed ? 1 : .4,
                  child: IgnorePointer(
                    ignoring: !agreed,
                    child: GradientButton(label: tr.getStarted, onTap: widget.onAccept!),
                  ),
                ),
              ),
            ]),
          ),
          ),
        ]),
      ),
    );
  }
}

/// MIT 授權全文 + 中文摘要 + 第三方開放原始碼授權入口。
class LicensePageZh extends StatelessWidget {
  const LicensePageZh({super.key});

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(tr.license)),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 32), children: [
        AppCard(
          color: p.hero1,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tr.mitSummaryTitle, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text(mitSummary, style: TextStyle(fontSize: 13, height: 1.6, color: p.ink)),
          ]),
        ),
        const SizedBox(height: 12),
        AppCard(
          child: SelectableText(
            mitLicense,
            style: TextStyle(fontSize: 12, height: 1.5, fontFamily: 'monospace', color: p.ink),
          ),
        ),
        const SizedBox(height: 16),
        Text(tr.openSourceTitle, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Column(children: [
            for (final c in openSourceComponents)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(c.$1, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                      SelectableText(c.$3, style: TextStyle(fontSize: 11, color: p.mute)),
                    ]),
                  ),
                  Text(c.$2, style: TextStyle(fontSize: 12, color: p.accentDeep)),
                ]),
              ),
          ]),
        ),
        const SizedBox(height: 6),
        MuteText(tr.openSourceNote, size: 12),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => showLicensePage(
            context: context,
            applicationName: appName,
            applicationVersion: 'v$appVersion',
            applicationLegalese: 'Copyright (c) 2026 kikulu · MIT License',
          ),
          icon: const Icon(Icons.inventory_2_outlined),
          label: Text(tr.thirdPartyLicenses),
        ),
      ]),
    );
  }
}

/// 關於：版本、免責聲明、授權條款。
class AboutPageZh extends StatelessWidget {
  const AboutPageZh({super.key});

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    void go(Widget page) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
    return Scaffold(
      appBar: AppBar(title: Text(tr.about)),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 32), children: [
        const SizedBox(height: 12),
        const Center(child: AppLogo(size: 72)),
        const SizedBox(height: 12),
        const Center(child: Text(appName, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600))),
        Center(child: MuteText('v$appVersion · $appTagline')),
        const SizedBox(height: 20),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(children: [
            ListTile(
              leading: Icon(Icons.info_outline, color: p.accentDeep),
              title: Text(tr.disclaimer),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => go(const DisclaimerPage()),
            ),
            Divider(height: 1, indent: 52, color: p.line),
            ListTile(
              leading: Icon(Icons.gavel_outlined, color: p.accentDeep),
              title: Text(tr.license),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                Text('MIT', style: TextStyle(color: p.mute, fontSize: 13)),
                const Icon(Icons.chevron_right),
              ]),
              onTap: () => go(const LicensePageZh()),
            ),
          ]),
        ),
        const SizedBox(height: 20),
        const Center(child: MuteText('Copyright (c) 2026 kikulu', size: 11)),
      ]),
    );
  }
}
