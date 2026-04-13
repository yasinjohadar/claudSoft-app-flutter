import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:claudsoft_app/core/constants/app_constants.dart';
import 'package:claudsoft_app/core/network/api_client.dart';
import 'package:claudsoft_app/core/theme/app_colors.dart';
import 'package:claudsoft_app/domain/repositories/repositories.dart';
import 'package:claudsoft_app/shared/screens/simple_webview_screen.dart';
import 'package:claudsoft_app/shared/widgets/state_widgets.dart';

/// مكتبة الموارد الخارجية (مثل لوحة الويب)
class ExternalResourcesScreen extends StatefulWidget {
  const ExternalResourcesScreen({super.key});

  @override
  State<ExternalResourcesScreen> createState() =>
      _ExternalResourcesScreenState();
}

class _ExternalResourcesScreenState extends State<ExternalResourcesScreen> {
  Future<List<ExternalResourceItem>> _future = Future.value([]);
  bool _depsReady = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_depsReady) {
      _depsReady = true;
      _future = _load();
    }
  }

  Future<List<ExternalResourceItem>> _load() async {
    final repo = context.read<ExternalResourcesRepository>();
    final r = await repo.getResources(page: 1);
    return r.when(
      success: (list) => list,
      error: (e) => throw Exception(e),
    );
  }

  void _open(ExternalResourceItem item) {
    final token = ApiClient.instance.authToken;
    if (token == null || token.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يجب تسجيل الدخول لفتح المورد')),
      );
      return;
    }
    final open = item.openUrl;
    if (open == null || open.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لا يوجد رابط للمورد')),
      );
      return;
    }
    final url = AppConstants.urlWithQueryToken(open, token);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SimpleWebViewScreen(
          title: item.title,
          url: url,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مكتبة الموارد'),
        centerTitle: true,
      ),
      body: FutureBuilder<List<ExternalResourceItem>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingIndicator(message: 'جاري التحميل...');
          }
          if (snapshot.hasError || snapshot.data == null) {
            return ErrorState(
              message: 'تعذر تحميل الموارد',
              onRetry: () => setState(() => _future = _load()),
            );
          }
          final items = snapshot.data!;
          if (items.isEmpty) {
            return const EmptyState(
              message: 'لا توجد موارد حالياً',
              icon: Icons.folder_open_outlined,
            );
          }
          return RefreshIndicator(
            onRefresh: () async {
              setState(() => _future = _load());
              await _future;
            },
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final item = items[index];
                return Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5),
                    side: BorderSide(
                      color: Theme.of(context)
                          .colorScheme
                          .outlineVariant
                          .withValues(alpha: 0.35),
                    ),
                  ),
                  child: ListTile(
                    title: Text(
                      item.title,
                      textAlign: TextAlign.right,
                    ),
                    subtitle: item.description != null &&
                            item.description!.isNotEmpty
                        ? Text(
                            item.description!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.right,
                          )
                        : Text(
                            item.resourceType,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textHint,
                            ),
                            textAlign: TextAlign.right,
                          ),
                    trailing: const Icon(Icons.open_in_new),
                    onTap: () => _open(item),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
