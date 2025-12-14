import 'package:flutter/material.dart';
import '../volunteer_data.dart';

class ProfilePage extends StatefulWidget {
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final data = VolunteerData();

  void _clearHistory() async {
    await data.clearAll();
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('История очищена')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Мой профиль')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatBox('Всего часов волонтерства', '${data.totalHours} ч.'),
            SizedBox(height: 16),
            _buildStatBox('Проектов поддержано', '${data.totalProjects}'),
            SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'История участия',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: _clearHistory,
                  child: Text('Очистить'),
                ),
              ],
            ),
            Divider(),
            Expanded(
              child: data.respondedProjects.isEmpty
                  ? Center(child: Text('Вы ещё не откликнулись ни на один проект'))
                  : ListView.builder(
                      itemCount: data.respondedProjects.length,
                      itemBuilder: (context, index) {
                        return ListTile(
                          leading: Icon(Icons.favorite, color: Colors.green),
                          title: Text(data.respondedProjects[index]),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatBox(String title, String value) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle, color: Colors.green),
          SizedBox(width: 12),
          Expanded(child: Text(title, style: TextStyle(fontSize: 16))),
          Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
