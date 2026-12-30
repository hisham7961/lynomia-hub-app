/// المحادثات الجماعية: الشريط، الدليل، القناة ورسائلها، الأعضاء، والمحفوظات.
library;

import '../../core/api/feature_api.dart';
import '../../core/api/json.dart';

class ChannelRepository extends FeatureApi {
  ChannelRepository(super.api);

  Future<J> rail() => read('conversations');
  Future<J> directory() => read('conversations/directory');
  Future<J> since(String id, [String? cursor]) =>
      read('conversations/$id/since', {'cursor': cursor});
  Future<J> members(String id) => read('conversations/$id/members');
  Future<J> searchMessages(String q) => read('search/messages', {'q': q});

  Future<J> send(String id, String body) => write('POST', 'comments', {
    'module': 'channel',
    'record': id,
    'body': body,
  });
  Future<J> create(String title, {required bool private}) =>
      write('POST', 'conversations', {
        'title': title,
        'audience': 'internal',
        'visibility': private ? 'private' : 'public',
      });
  Future<J> createGroup(List<String> people, String title, String body) =>
      write('POST', 'groups', {
        'participants': people,
        'title': title,
        'body': body,
      });

  /// الإضافة إلى مجموعة تنشئ مجموعة جديدة بلا سجل سابق (أمن الجمهور).
  Future<J> fork(String id, List<String> people) =>
      write('POST', 'groups/$id/participants', {'participants': people});
  Future<J> join(String id) => write('POST', 'conversations/$id/join');
  Future<J> favorite(String id) => write('POST', 'conversations/$id/favorite');
  Future<J> archive(String id) => write('POST', 'conversations/$id/archive');
  Future<J> notify(String id, String mode) =>
      write('PUT', 'conversations/$id/notify', {'pref': mode});
  Future<J> addMember(String id, String user) =>
      write('POST', 'conversations/$id/members', {'user_id': user});
  Future<J> setRole(String id, String user, String role) =>
      write('PUT', 'conversations/$id/members/$user', {'role': role});
  Future<J> removeMember(String id, String user) =>
      write('DELETE', 'conversations/$id/members/$user');
  Future<J> leaveGroup(String id) => write('POST', 'groups/$id/leave');

  Future<J> saved() => read('saved');
  Future<J> save(String type, String id) =>
      write('POST', 'saved', {'target_type': type, 'target_id': id});
  Future<J> unsave(String id) => write('DELETE', 'saved/$id');
}
