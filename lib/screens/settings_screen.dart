// lib/screens/settings_screen.dart

import 'package:flutter/material.dart';

import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../providers/download_provider.dart';
import '../theme/app_colors.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Path watching is now handled directly in build via context.watch
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // ── Header ──────────────────────────────────────────────────────
          Container(
            color: AppColors.primary,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 10,
              left: 4,
              right: 16,
              bottom: 10,
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                const Text(
                  'Settings',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // ── Body ────────────────────────────────────────────────────────
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 448), // max-w-[28rem]
                  child: Column(
                    children: [
                      // Download path card
                      _Card(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Download Path',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Consumer<DownloadProvider>(
                              builder: (context, dl, child) {
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Path Display (Replaces TextField)
                                    InkWell(
                                      onTap: dl.pickDownloadPath,
                                      borderRadius: BorderRadius.circular(12),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 16, vertical: 14),
                                        decoration: BoxDecoration(
                                          color: Colors.grey[100],
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(
                                              color: AppColors.primary, width: 1.5),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(Icons.folder_open, color: AppColors.primary),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Text(
                                                dl.downloadPath.isEmpty
                                                    ? 'Tap to select download folder...'
                                                    : dl.downloadPath,
                                                style: TextStyle(
                                                  color: dl.downloadPath.isEmpty
                                                      ? Colors.grey[500]
                                                      : Colors.black87,
                                                  fontSize: 15,
                                                ),
                                              ),
                                            ),
                                            const Icon(Icons.edit_note, color: AppColors.primary),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 16),

                                    // Select Folder Button (Replaces SAVE button)
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton.icon(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.primary,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(vertical: 14),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          elevation: 3,
                                          shadowColor: AppColors.shadowElevated[0].color,
                                        ),
                                        onPressed: dl.pickDownloadPath,
                                        icon: const Icon(Icons.folder, size: 18),
                                        label: const Text(
                                          'SELECT FOLDER',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 1,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Library status card
                      _Card(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Download Engine',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _StatusRow(
                              icon: Icons.check_circle_outline,
                              color: AppColors.success,
                              label: 'youtube_explode_dart',
                              trailing: _DotIndicator(color: AppColors.success),
                            ),
                            const SizedBox(height: 10),
                            _StatusRow(
                              icon: Icons.check_circle_outline,
                              color: AppColors.success,
                              label: 'Dio HTTP downloader',
                              trailing: _DotIndicator(color: AppColors.success),
                            ),
                            const SizedBox(height: 10),
                            _StatusRow(
                              icon: Icons.info_outline,
                              color: AppColors.warning,
                              label: 'Muxed streams (up to 720p+audio)',
                              trailing: _DotIndicator(color: AppColors.warning),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // About card
                      _Card(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'About',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 10),
                            _DetailRow(
                              label: 'About YoDow',
                              value: 'v1.0 — Flutter Edition',
                            ),
                            const SizedBox(height: 8),
                            _DetailRow(
                              label: 'Created by',
                              value: 'Adel Mouali',
                            ),
                            const SizedBox(height: 8),
                            _DetailRow(
                              label: 'Completely free',
                              value: 'no permissions, no personal data collection, and no hidden costs.',
                            ),
                            const SizedBox(height: 8),
                            _DetailRow(
                              label: 'This app is',
                              value: 'open source.',
                            ),
                            const SizedBox(height: 8),
                            _DetailRow(
                              label: 'Source code at',
                              value: 'GitHub',
                              onTap: () => launchUrl(
                                Uri.parse('https://github.com/ADELAITMOUALI'),
                                mode: LaunchMode.externalApplication,
                              ),
                              icon: const Icon(Icons.open_in_new, size: 18, color: Colors.black54),
                            ),
                            const SizedBox(height: 8),
                            _DetailRow(
                              label: 'Feel free to',
                              value: 'adapt it as you wish.',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  final IconData icon;
  final Color    color;
  final String   label;
  final Widget?  trailing;

  const _StatusRow({
    required this.icon,
    required this.color,
    required this.label,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: const TextStyle(fontSize: 14))),
          if (trailing != null) trailing!,
        ],
      );
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final Widget? icon;
  final VoidCallback? onTap;

  const _DetailRow({
    required this.label,
    required this.value,
    this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        hoverColor: Colors.grey[100],
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          child: Row(
            children: [
              SizedBox(
                width: 80,
                child: Text(
                  label,
                  style: TextStyle(color: Colors.grey[600], fontSize: 13),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  value,
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500),
                ),
              ),
              if (icon != null) ...[
                const SizedBox(width: 8),
                icon!,
              ],
            ],
          ),
        ),
      );
}

class _DotIndicator extends StatelessWidget {
  final Color color;

  const _DotIndicator({required this.color});

  @override
  Widget build(BuildContext context) => Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}

// ── Shared card wrapper (duplicate from home_screen.dart) ──────────────────

class _Card extends StatelessWidget {
  final Widget child;
  final Color? color;
  final Color? borderColor;
  final EdgeInsetsGeometry? padding;
  final Clip? clipBehavior;

  const _Card({
    required this.child,
    this.color,
    this.borderColor,
    this.padding,
    this.clipBehavior,
  });

  @override
  Widget build(BuildContext context) => Container(
        clipBehavior: clipBehavior ?? Clip.none,
        decoration: BoxDecoration(
          color: color ?? AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppColors.shadowCard,
          border: borderColor != null
              ? Border.all(color: borderColor!, width: 1)
              : null,
        ),
        child: Padding(
          padding: padding ?? const EdgeInsets.all(0),
          child: child,
        ),
      );
}
