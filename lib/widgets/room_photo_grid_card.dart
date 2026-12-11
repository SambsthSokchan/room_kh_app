import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../config/theme_config.dart';
import '../providers/language_provider.dart';

/// Shared 3-column Room Photos card (up to 6 photos) matching Stitch `Post New Room` / `Edit Room`.
class RoomPhotoGridCard extends StatelessWidget {
  final List<String> photoItems;
  final void Function(int index) onRemove;
  final void Function(List<String> added) onAdd;
  final int maxPhotos;

  const RoomPhotoGridCard({
    super.key,
    required this.photoItems,
    required this.onRemove,
    required this.onAdd,
    this.maxPhotos = 6,
  });

  Future<void> _showAddOptions(BuildContext context) async {
    if (photoItems.length >= maxPhotos) return;
    final lang = context.read<LanguageProvider>();

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: ThemeConfig.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(
                  Icons.photo_library_outlined,
                  color: ThemeConfig.primaryEmerald,
                ),
                title: Text(lang.t('choose_from_gallery')),
                onTap: () async {
                  Navigator.of(ctx).pop();
                  final picker = ImagePicker();
                  final files = await picker.pickMultiImage(imageQuality: 80);
                  if (files.isNotEmpty) {
                    final remaining = maxPhotos - photoItems.length;
                    onAdd(files.take(remaining).map((f) => f.path).toList());
                  }
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.link_rounded,
                  color: ThemeConfig.primaryEmerald,
                ),
                title: Text(lang.t('paste_image_url')),
                onTap: () async {
                  Navigator.of(ctx).pop();
                  await _promptUrlDialog(context, lang);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _promptUrlDialog(
    BuildContext context,
    LanguageProvider lang,
  ) async {
    final controller = TextEditingController();
    final url = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(lang.t('add_photo_url')),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(hintText: 'https://...'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(lang.t('close')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: Text(lang.t('add_photo')),
          ),
        ],
      ),
    );
    if (url != null && url.isNotEmpty) {
      onAdd([url]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final canAddMore = photoItems.length < maxPhotos;
    final countText = photoItems.isEmpty
        ? lang.t('up_to_6_photos')
        : '${photoItems.length} ${lang.t('of_6_used')}';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    lang.t('room_photos'),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: ThemeConfig.textDark,
                    ),
                  ),
                ),
                Text(
                  countText,
                  style: const TextStyle(
                    fontSize: 12,
                    color: ThemeConfig.textMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1,
              ),
              itemCount: photoItems.length + (canAddMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == photoItems.length) {
                  return InkWell(
                    onTap: () => _showAddOptions(context),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      decoration: BoxDecoration(
                        color: ThemeConfig.background,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: ThemeConfig.border,
                          width: 1.4,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.add_a_photo_outlined,
                            color: ThemeConfig.primaryEmerald,
                            size: 24,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            lang.t('add_photo'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: ThemeConfig.primaryEmerald,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final pathOrUrl = photoItems[index];
                final isRemote = pathOrUrl.startsWith('http://') ||
                    pathOrUrl.startsWith('https://');

                return Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: isRemote
                          ? CachedNetworkImage(
                              imageUrl: pathOrUrl,
                              fit: BoxFit.cover,
                              errorWidget: (_, _, _) => Container(
                                color: ThemeConfig.surfaceContainer,
                                child: const Icon(Icons.broken_image_outlined),
                              ),
                            )
                          : Image.file(
                              File(pathOrUrl),
                              fit: BoxFit.cover,
                            ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: GestureDetector(
                        onTap: () => onRemove(index),
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: const BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close,
                            size: 14,
                            color: Colors.white,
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
    );
  }
}
