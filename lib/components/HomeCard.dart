import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class HomeCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subTitle;
  final VoidCallback onPressed;

  const HomeCard(
      {super.key,
      required this.icon,
      required this.title,
      required this.subTitle,
      required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: (MediaQuery.sizeOf(context).width - 32) / 2,
      // height: 150,
      child: Card(
          clipBehavior: Clip.hardEdge,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          elevation: 0,
          margin: const EdgeInsets.only(
            top: 6,
            bottom: 6,
            left: 3,
            right: 3,
          ),
          child: InkWell(
            onTap: () {
              HapticFeedback.mediumImpact();
              onPressed();

            },
            child: Padding(
              padding: const EdgeInsets.only(top: 16, left: 16, bottom: 16, right: 16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon),
                  const SizedBox(height: 30),
                  Text(
                    title,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                  Text(subTitle, style: const TextStyle(fontSize: 14)),
                ],
              ),
            ),
          )),
    );
  }
}
