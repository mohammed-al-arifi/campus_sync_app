import 'package:flutter/material.dart';

class DrawerUi extends StatelessWidget {
  final username;
  const DrawerUi({required this.username, super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          Container(
            color: const Color.fromARGB(255, 122, 170, 241),

            padding: EdgeInsets.only(
              top: 30,
              bottom: 20,
            ),

            // fromLTRB(
            //   20,
            //   30,
            //   20,
            //   20,
            // ),
            child: ListTile(
              // leading: CircleAvatar(
              //   radius: 30,
              //   backgroundImage: AssetImage(
              //     'assets/images/logo.jpg',
              //   ),
              // ),
              title: Text(
                username,
              ),
              subtitle: Text(
                'عرض الملف الشخصي',
              ),
            ),
          ),
          ListTile(
            leading: Icon(
              Icons.person_add,
            ),
            onTap: () {},
            title: Text('مجموعة جدبدة'),
          ),
          ListTile(
            leading: Icon(Icons.lock),
            onTap: () {},
            title: Text(
              'شاشة سرية جديدة',
            ),
          ),
          ListTile(
            leading: Icon(
              Icons.campaign_outlined,
            ),
            onTap: () {},
            title: Text('قناة جديدة'),
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.person),
            onTap: () {},
            title: Text('جهات الاتصال'),
          ),
          ListTile(
            leading: Icon(
              Icons.bookmark,
            ),
            onTap: () {},
            title: Text(
              'الرسائل المحفوظة',
            ),
          ),
          ListTile(
            leading: Icon(
              Icons.settings_outlined,
            ),
            onTap: () {},
            title: Text('الإعدادات'),
          ),
          Divider(),
          ListTile(
            leading: Icon(
              Icons.help_outline,
            ),
            onTap: () {},
            title: Text('الأسئلة المتكررة'),
          ),
        ],
      ),
    );
  }
}
