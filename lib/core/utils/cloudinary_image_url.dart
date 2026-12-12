/// يضيف تحويل Cloudinary (WebP تلقائي + جودة مناسبة + العرض المطلوب)
/// لرابط الصور المرفوعة على Cloudinary، ويترك أي رابط آخر كما هو.
String optimizedCloudinaryImageUrl(String url, int? displayWidth) {
  final uri = Uri.tryParse(url);
  if (uri == null || !uri.host.contains('res.cloudinary.com')) return url;
  const marker = '/image/upload/';
  final index = url.indexOf(marker);
  if (index < 0) return url;

  final width = displayWidth == null
      ? null
      : ((displayWidth / 100).ceil() * 100).clamp(100, 1600);
  final transform = [
    'f_auto',
    'q_auto',
    if (width != null) 'w_$width',
    if (width != null) 'c_limit',
  ].join(',');

  return url.replaceRange(
    index + marker.length,
    index + marker.length,
    '$transform/',
  );
}
