import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final supabase = Supabase.instance.client;
  final username = TextEditingController();

  final avatars = [
    'assets/1.png',
    'assets/2.png',
    'assets/3.png',
    'assets/4.png',
    'assets/5.png',
    'assets/6.png',
    'assets/7.png',
  ];

  String get myId => supabase.auth.currentUser!.id;

  Future saveUsername() async {
    await supabase.from('User').update({'username': username.text}).eq(
        'user_id', myId);
  }

  Future setAvatar(String path) async {
    await supabase.from('User').update({'avatar_url': path}).eq('user_id', myId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Account")),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              controller: username,
              decoration: const InputDecoration(labelText: "Username"),
            ),
            ElevatedButton(onPressed: saveUsername, child: const Text("Save")),

            const SizedBox(height: 20),

            Expanded(
              child: GridView.builder(
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3),
                itemCount: avatars.length,
                itemBuilder: (_, i) => GestureDetector(
                  onTap: () => setAvatar(avatars[i]),
                  child: Image.asset(avatars[i]),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
