import 'package:flutter/material.dart';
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
    return Container(
        width: 200,
        child: Card(
          clipBehavior: Clip.hardEdge,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          elevation: 0,
          margin: EdgeInsets.all(10),
          child: InkWell(
            onTap: onPressed,
            child: Padding(
              padding: EdgeInsets.all(15),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon),
                  SizedBox(height: 30),
                  Text(
                    title,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  Text(subTitle, style: TextStyle(fontSize: 14)),
                ],
              ),
            ),
          )
        ),
    );
  }
}