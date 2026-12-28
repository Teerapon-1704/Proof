import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/illustration_view.dart';
import '../../core/widgets/tier_badge.dart';
import '../../data/models/task_models.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';

class GalleryScreen extends ConsumerWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tt = Theme.of(context).textTheme;
    final galleryAsync = ref.watch(galleryProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            ref.invalidate(galleryProvider);
            await ref.read(galleryProvider.future);
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                sliver: SliverToBoxAdapter(
                  child: Text(l10n.galleryTitle, style: tt.headlineMedium),
                ),
              ),
              galleryAsync.when(
                loading: () => const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (_, _) => SliverFillRemaining(
                  child: Center(
                    child: OutlinedButton(
                      onPressed: () => ref.invalidate(galleryProvider),
                      child: Text(l10n.retry),
                    ),
                  ),
                ),
                data: (data) {
                  if (data.proofs.isEmpty) {
                    return SliverFillRemaining(
                      hasScrollBody: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 16, 24, 96),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const IllustrationView(name: 'empty_gallery', size: 160),
                            const SizedBox(height: 12),
                            Text(l10n.emptyGalleryTitle, style: tt.titleMedium),
                            const SizedBox(height: 4),
                            Text(
                              l10n.emptyGallerySubtitle,
                              textAlign: TextAlign.center,
                              style: tt.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                    sliver: SliverGrid.builder(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.88,
                      ),
                      itemCount: data.proofs.length,
                      itemBuilder: (ctx, idx) {
                        final proof = data.proofs[idx];
                        final url = data.signedUrls[proof.photoPath];
                        return _GalleryTile(
                          proof: proof,
                          imageUrl: url,
                          onTap: () => _showDetail(ctx, proof, url, l10n),
                        );
                      },
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDetail(
    BuildContext context,
    ProofRecord proof,
    String? url,
    AppLocalizations l10n,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (url != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Image.network(url, fit: BoxFit.cover),
                ),
              ),
            const SizedBox(height: 14),
            Row(
              children: [
                TierBadge(tier: proof.tier),
                const SizedBox(width: 8),
                Text(
                  l10n.xpGain(proof.xpAwarded),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                Text(
                  DateFormat.yMMMd().format(proof.createdAt.toLocal()),
                  style: const TextStyle(color: AppColors.muted, fontSize: 12.5),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              proof.taskTitle ?? l10n.appName,
              style: Theme.of(ctx).textTheme.titleLarge,
            ),
            if (proof.aiReason != null && proof.aiReason!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                proof.aiReason!,
                style: const TextStyle(color: AppColors.muted),
              ),
            ],
            if (proof.distanceM != null) ...[
              const SizedBox(height: 6),
              Text(
                l10n.distanceTag(proof.distanceM!.round()),
                style: const TextStyle(color: AppColors.muted, fontSize: 12.5),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _GalleryTile extends StatelessWidget {
  const _GalleryTile({
    required this.proof,
    required this.imageUrl,
    required this.onTap,
  });

  final ProofRecord proof;
  final String? imageUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (imageUrl != null)
              Image.network(
                imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(color: AppColors.surfaceMuted),
              )
            else
              Container(color: AppColors.surfaceMuted),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(10, 22, 10, 10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.65),
                    ],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TierBadge(tier: proof.tier, compact: true),
                    const SizedBox(height: 4),
                    Text(
                      proof.taskTitle ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
