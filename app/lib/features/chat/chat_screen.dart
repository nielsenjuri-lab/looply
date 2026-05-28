import 'package:flutter/material.dart';
import '../../core/theme.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Чаты'),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          _buildTabs(),
          Expanded(child: _buildChatList()),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () {},
      ),
    );
  }

  Widget _buildTabs() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          _tab('Все', selected: true),
          const SizedBox(width: 8),
          _tab('Активные'),
          const SizedBox(width: 8),
          _tab('Завершённые'),
        ],
      ),
    );
  }

  Widget _tab(String label, {bool selected = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: selected ? AppColors.primary : AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: selected ? Colors.white : AppColors.textSecondary,
          fontSize: 13,
          fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
    );
  }

  Widget _buildChatList() {
    final chats = [
      {'name': 'Александр', 'item': 'Sony A7S III', 'dates': '6–10 июня', 'msg': 'Отлично, договорились!', 'time': '12:30', 'unread': 2},
      {'name': 'Мария', 'item': 'Projector BenQ', 'dates': '10–12 июня', 'msg': 'Спасибо, жду!', 'time': '11:20', 'unread': 0},
      {'name': 'Дмитрий', 'item': 'DJ Pioneer XDJ-RX3', 'dates': '7–9 июня', 'msg': 'Супер, спасибо!', 'time': '10:15', 'unread': 0},
      {'name': 'Кирилл', 'item': 'PS5', 'dates': '5–8 июня', 'msg': 'Когда можно забрать?', 'time': 'Вчера', 'unread': 0},
      {'name': 'Ольга', 'item': 'Canon R5', 'dates': '12–14 июня', 'msg': 'Окей, до встречи!', 'time': '01:05', 'unread': 0},
    ];

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: chats.length,
      separatorBuilder: (_, __) => const Divider(color: AppColors.divider, height: 1),
      itemBuilder: (context, index) {
        final chat = chats[index];
        final unread = chat['unread'] as int;
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(vertical: 8),
          leading: CircleAvatar(
            radius: 24,
            backgroundColor: AppColors.surfaceVariant,
            child: Text(
              (chat['name'] as String)[0],
              style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold),
            ),
          ),
          title: Text(
            chat['name'] as String,
            style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${chat['item']} • ${chat['dates']}',
                style: const TextStyle(color: AppColors.primary, fontSize: 12),
              ),
              Text(
                chat['msg'] as String,
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                chat['time'] as String,
                style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
              if (unread > 0) ...[
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$unread',
                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
