import 'package:flutter/material.dart';
import 'package:project_management/app/constans/app_constants.dart';

class ListProfilImage extends StatelessWidget {
  const ListProfilImage({
    required this.images,
    this.onPressed,
    this.maxImages = 3,
    super.key,
  });

  final List<ImageProvider> images;
  final Function()? onPressed;
  final int maxImages;

  @override
  Widget build(BuildContext context) {
    final limited = _getLimitImage(images, maxImages);
    return Stack(
      alignment: Alignment.centerRight,
      children: limited
          .asMap()
          .entries
          .map(
            (e) => Padding(
              padding: EdgeInsets.only(right: (e.key * 22.0)),
              child: _image(onPressed: onPressed),
            ),
          )
          .toList(),
    );
  }

  List<ImageProvider> _getLimitImage(List<ImageProvider> images, int limit) {
    if (images.length <= limit) {
      return images;
    } else {
      return images.sublist(0, limit);
    }
  }

  Widget _image({Function()? onPressed}) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: kBgRaised,
          shape: BoxShape.circle,
          border: Border.all(color: kBorder, width: 1),
        ),
        child: const Icon(
          Icons.person,
          color: kTextLo,
          size: 14,
        ),
      ),
    );
  }
}
