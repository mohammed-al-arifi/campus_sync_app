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
                'View profile',
              ),
            ),
          ),
          ListTile(
            leading: Icon(
              Icons.person_add,
            ),
            onTap: () {},
            title: Text('New group'),
          ),
          ListTile(
            leading: Icon(Icons.lock),
            onTap: () {},
            title: Text(
              'New Secret Chat',
            ),
          ),
          ListTile(
            leading: Icon(
              Icons.campaign_outlined,
            ),
            onTap: () {},
            title: Text('New Channel'),
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.person),
            onTap: () {},
            title: Text('Contacts'),
          ),
          ListTile(
            leading: Icon(
              Icons.bookmark,
            ),
            onTap: () {},
            title: Text(
              'Saved Massage',
            ),
          ),
          ListTile(
            leading: Icon(
              Icons.settings_outlined,
            ),
            onTap: () {},
            title: Text('Settings'),
          ),
          Divider(),
          ListTile(
            leading: Icon(
              Icons.help_outline,
            ),
            onTap: () {},
            title: Text('App FAQ'),
          ),
        ],
      ),
    );
  }
}
