import 'package:flutter/material.dart';

import '../../data/photo_store.dart';
import '../../theme/app_theme.dart';
import 'widgets.dart';
import '../../l10n/l10n.dart';

/// 單張縮圖；檔案不存在（例如從其他裝置匯入的紀錄）時顯示佔位圖示。
class PhotoThumb extends StatelessWidget {
  const PhotoThumb(this.name, {super.key, this.size = 64, this.onTap, this.onRemove});
  final String name;
  final double size;
  final VoidCallback? onTap;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final f = PhotoStore.file(name);
    final placeholder = Container(
      color: p.soft,
      alignment: Alignment.center,
      child: Icon(Icons.image_not_supported_outlined, color: p.mute, size: size * .35),
    );
    return SizedBox(
      width: size,
      height: size,
      child: Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: onTap,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: f == null
                  ? placeholder
                  : Image.file(f, fit: BoxFit.cover, cacheWidth: (size * 3).round(), errorBuilder: (_, __, ___) => placeholder),
            ),
          ),
        ),
        if (onRemove != null)
          Positioned(
            right: -6,
            top: -6,
            child: GestureDetector(
              onTap: onRemove,
              child: Container(
                width: 22,
                height: 22,
                decoration: const BoxDecoration(color: Color(0xCC1E2A32), shape: BoxShape.circle),
                child: const Icon(Icons.close, size: 14, color: Colors.white),
              ),
            ),
          ),
      ]),
    );
  }
}

/// 橫向圖片列；[onRemove] 不為 null 時可刪除。點縮圖開啟全螢幕檢視。
class PhotoStrip extends StatelessWidget {
  const PhotoStrip({super.key, required this.photos, this.onRemove, this.size = 64});
  final List<String> photos;
  final ValueChanged<String>? onRemove;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (photos.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: size + 8,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(top: 6, right: 8),
        itemCount: photos.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) => PhotoThumb(
          photos[i],
          size: size,
          onTap: () => openPhotoViewer(context, photos, i),
          onRemove: onRemove == null ? null : () => onRemove!(photos[i]),
        ),
      ),
    );
  }
}

/// 拍照／相簿按鈕；回傳新增的檔名。
Future<List<String>> pickPhotos(BuildContext context, {required bool camera}) async {
  if (!PhotoStore.ready) {
    showToast(context, tr.photosUnavailable);
    return [];
  }
  try {
    return await PhotoStore.pick(camera: camera);
  } catch (e) {
    if (context.mounted) showToast(context, camera ? tr.cameraDenied : tr.galleryDenied);
    return [];
  }
}

void openPhotoViewer(BuildContext context, List<String> photos, int index) {
  Navigator.of(context).push(MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => _PhotoViewer(photos: photos, index: index),
  ));
}

class _PhotoViewer extends StatefulWidget {
  const _PhotoViewer({required this.photos, required this.index});
  final List<String> photos;
  final int index;
  @override
  State<_PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends State<_PhotoViewer> {
  late final PageController ctl = PageController(initialPage: widget.index);
  late int current = widget.index;

  @override
  void dispose() {
    ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text('${current + 1} / ${widget.photos.length}', style: const TextStyle(color: Colors.white)),
      ),
      body: PageView.builder(
        controller: ctl,
        itemCount: widget.photos.length,
        onPageChanged: (i) => setState(() => current = i),
        itemBuilder: (_, i) {
          final f = PhotoStore.file(widget.photos[i]);
          return InteractiveViewer(
            maxScale: 5,
            child: Center(
              child: f == null
                  ? const Icon(Icons.image_not_supported_outlined, color: Colors.white54, size: 48)
                  : Image.file(f, errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported_outlined, color: Colors.white54, size: 48)),
            ),
          );
        },
      ),
    );
  }
}
