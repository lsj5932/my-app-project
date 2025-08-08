import 'package:flutter/material.dart';
import '../services/storage_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final StorageService _storageService = StorageService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.only(top: 10.0),
          child: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              _buildSection('앱 정보', [
                _buildInfoTile('앱 이름', 'WinDay', Icons.apps),
                _buildInfoTile('버전', '1.0.0', Icons.info),
                _buildInfoTile('개발자', 'WinDay Team', Icons.person),
              ]),
              const SizedBox(height: 24),
              _buildSection('데이터 관리', [
                _buildActionTile(
                  '모든 데이터 삭제',
                  '저장된 모든 기록을 영구적으로 삭제합니다',
                  Icons.delete_forever,
                  Colors.red,
                  () async {
                    await _storageService.clearAllData();
                    if (mounted) {
                      _showSuccessDialog('모든 데이터가 삭제되었습니다.');
                    }
                  },
                ),
              ]),
              const SizedBox(height: 24),
              _buildSection('앱 정보', [
                _buildActionTile(
                  '개발자에게 문의',
                  '버그 리포트 및 기능 제안',
                  Icons.email,
                  Colors.black,
                  () => _showContactDialog(),
                ),
                _buildActionTile(
                  '개인정보 처리방침',
                  '개인정보 수집 및 이용에 대한 안내',
                  Icons.privacy_tip,
                  Colors.black,
                  () => _showPrivacyDialog(),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ),
        Card(
          elevation: 2,
          color: Colors.white,
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildInfoTile(String title, String subtitle, IconData icon) {
    return ListTile(
      leading: Icon(icon, color: Colors.black),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
    );
  }

  Widget _buildActionTile(
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
    );
  }

  void _showDeleteConfirmDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning, color: Colors.red),
            SizedBox(width: 8),
            Text('데이터 삭제'),
          ],
        ),
        content: const Text(
          '모든 승리 기록이 영구적으로 삭제됩니다.\n이 작업은 되돌릴 수 없습니다.\n\n정말 삭제하시겠습니까?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () async {
              await _storageService.clearAllData();
              Navigator.of(context).pop();
              _showSuccessDialog('모든 데이터가 삭제되었습니다.');
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('삭제'),
          ),
        ],
      ),
    );
  }

  void _showContactDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.email, color: Colors.black),
            SizedBox(width: 8),
            Text('개발자 문의'),
          ],
        ),
        content: const Text(
          '버그 리포트나 기능 제안이 있으시면\n아래 이메일로 연락해주세요.\n\ncontact@winday.app',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('확인'),
          ),
        ],
      ),
    );
  }

  void _showPrivacyDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.privacy_tip, color: Colors.green),
            SizedBox(width: 8),
            Text('개인정보 처리방침'),
          ],
        ),
        content: const Text(
          'WinDay는 사용자의 개인정보를 수집하지 않습니다.\n\n모든 데이터는 기기 내부에만 저장되며,\n외부 서버로 전송되지 않습니다.\n\n데이터는 앱 삭제 시 함께 삭제됩니다.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('확인'),
          ),
        ],
      ),
    );
  }

  void _showSuccessDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 8),
            Text('완료'),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('확인'),
          ),
        ],
      ),
    );
  }
}
