import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  final supabase = Supabase.instance.client;
  final search = TextEditingController();

  String get myId => supabase.auth.currentUser!.id;

  Future<List> _friends() async {
    final a = await supabase
        .from('friendship')
        .select('friendship_id,receiver_id,User!receiver_id(username,avatar_url)')
        .eq('sender_id', myId)
        .eq('status', 'accepted');

    final b = await supabase
        .from('friendship')
        .select('friendship_id,sender_id,User!sender_id(username,avatar_url)')
        .eq('receiver_id', myId)
        .eq('status', 'accepted');

    return [...a, ...b];
  }

  Future<List> _pending() async {
    return supabase
        .from('friendship')
        .select('friendship_id,sender_id,User!sender_id(username,avatar_url)')
        .eq('receiver_id', myId)
        .eq('status', 'pending');
  }

  Future sendRequest() async {
    final user = await supabase
        .from('User')
        .select('user_id')
        .eq('username', search.text)
        .single();

    await supabase.from('friendship').insert({
      'sender_id': myId,
      'receiver_id': user['user_id'],
      'status': 'pending'
    });

    search.clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Friends")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: search,
                    decoration:
                        const InputDecoration(hintText: "Search username"),
                  ),
                ),
                IconButton(icon: const Icon(Icons.send), onPressed: sendRequest)
              ],
            ),
          ),

          FutureBuilder(
            future: _pending(),
            builder: (_, s) {
              if (!s.hasData) return const SizedBox();
              return Column(
                children: (s.data as List)
                    .map((e) => ListTile(
                          leading: CircleAvatar(
                              backgroundImage:
                                  NetworkImage(e['User']['avatar_url'])),
                          title: Text(e['User']['username']),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                  icon: const Icon(Icons.check),
                                  onPressed: () async {
                                    await supabase
                                        .from('friendship')
                                        .update({'status': 'accepted'})
                                        .eq('friendship_id',
                                            e['friendship_id']);
                                    setState(() {});
                                  }),
                              IconButton(
                                  icon: const Icon(Icons.close),
                                  onPressed: () async {
                                    await supabase
                                        .from('friendship')
                                        .delete()
                                        .eq('friendship_id',
                                            e['friendship_id']);
                                    setState(() {});
                                  })
                            ],
                          ),
                        ))
                    .toList(),
              );
            },
          ),

          Expanded(
            child: FutureBuilder(
              future: _friends(),
              builder: (_, s) {
                if (!s.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                return ListView(
                  children: (s.data as List)
                      .map((e) => ListTile(
                            leading: CircleAvatar(
                                backgroundImage:
                                    NetworkImage(e['User']['avatar_url'])),
                            title: Text(e['User']['username']),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () async {
                                await supabase
                                    .from('friendship')
                                    .delete()
                                    .eq('friendship_id', e['friendship_id']);
                                setState(() {});
                              },
                            ),
                          ))
                      .toList(),
                );
              },
            ),
          )
        ],
      ),
    );
  }
}
