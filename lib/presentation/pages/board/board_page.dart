import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../domain/models/board_member.dart';
import '../../../domain/repositories/repositories.dart';
import '../../widgets/state_views.dart';
import 'widgets/board_member_card.dart';

/// Yönetim kurulu sayfası. Veri kulüp sitesindeki "Yönetim" sayfasından gelir.
class BoardPage extends StatefulWidget {
  final IClubRepository clubRepository;

  const BoardPage({super.key, required this.clubRepository});

  @override
  State<BoardPage> createState() => _BoardPageState();
}

class _BoardPageState extends State<BoardPage> {
  late Future<List<BoardMember>> _membersFuture = widget.clubRepository.getBoardMembers();

  void _reload() {
    setState(() {
      _membersFuture = widget.clubRepository.getBoardMembers();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Yönetim Kurulu', style: AppTextStyles.headlineMd),
        centerTitle: true,
      ),
      body: FutureBuilder<List<BoardMember>>(
        future: _membersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) return const LoadingView();

          final members = snapshot.data ?? const [];
          if (members.isEmpty) {
            return MessageView(
              icon: Icons.groups_outlined,
              message: 'Yönetim kurulu bilgisi şu an alınamadı.',
              onRetry: _reload,
            );
          }

          final president = members.where((m) => m.isPresident).firstOrNull;
          final others = members.where((m) => m != president).toList();

          return RefreshIndicator(
            onRefresh: () async => _reload(),
            child: CustomScrollView(
              slivers: [
                if (president != null)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.md,
                      0,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: BoardMemberCard(member: president, highlighted: true),
                    ),
                  ),
                SliverPadding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  sliver: SliverGrid.builder(
                    itemCount: others.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: AppSpacing.md,
                      crossAxisSpacing: AppSpacing.md,
                      mainAxisExtent: 210,
                    ),
                    itemBuilder: (_, index) => BoardMemberCard(member: others[index]),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
