import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grupo_casadecor/web/models/client.dart';
import 'package:grupo_casadecor/web/services/client_provider.dart';
import 'package:grupo_casadecor/web/widgets/animated_card.dart';

class DashboardCompany extends ConsumerWidget {
  const DashboardCompany({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clients = ref.watch(clientProvider);
    final theme = Theme.of(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 1024;
    final isTablet = screenWidth > 768 && screenWidth <= 1024;

    return SingleChildScrollView(
      padding: EdgeInsets.all(isDesktop ? 32 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildWelcomeSection(theme, isDesktop),
          const SizedBox(height: 32),
          _buildStatsGrid(clients, theme, isDesktop, isTablet),
          const SizedBox(height: 32),
          _buildRecentTransactions(clients, theme, isDesktop),
          const SizedBox(height: 32),
          _buildTopClients(clients, theme, isDesktop),
        ],
      ),
    );
  }

  Widget _buildWelcomeSection(ThemeData theme, bool isDesktop) {
    return GradientCard(
      gradientColors: [
        theme.colorScheme.primary,
        theme.colorScheme.primary.withValues(alpha: 0.8),
      ],
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '🏆 Bem-vindo ao Grupo Casa Decor',
                  style: (isDesktop ? theme.textTheme.headlineMedium : theme.textTheme.titleLarge)
                      ?.copyWith(
                    color: theme.colorScheme.onPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Sistema de pontos para arquitetos e designers',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onPrimary.withValues(alpha: 0.9),
                  ),
                ),
                if (isDesktop) ...[
                  const SizedBox(height: 16),
                  Text(
                    '✨ Acumule pontos a cada compra e troque por prêmios incríveis',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onPrimary.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.onPrimary.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.auto_awesome_rounded,
              size: isDesktop ? 48 : 32,
              color: theme.colorScheme.onPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(List<Client> clients, ThemeData theme, bool isDesktop, bool isTablet) {
    final totalClients = clients.length;
    final totalPoints = clients.fold<double>(0, (sum, client) => sum + client.totalPoints);
    final totalTransactions =
        clients.fold<int>(0, (sum, client) => sum + client.transactions.length);
    final totalAmount = clients.fold<double>(
        0,
        (sum, client) =>
            sum + client.transactions.fold<double>(0, (txSum, tx) => txSum + tx.amount));

    final stats = [
      _StatItem(
        title: 'Total de Clientes',
        value: totalClients.toString(),
        icon: Icons.people_rounded,
        color: theme.colorScheme.primary,
        subtitle: 'Arquitetos cadastrados',
      ),
      _StatItem(
        title: 'Pontos Acumulados',
        value: totalPoints.toStringAsFixed(1),
        icon: Icons.stars_rounded,
        color: theme.colorScheme.tertiary,
        subtitle: 'Pontos totais',
      ),
      _StatItem(
        title: 'Transações',
        value: totalTransactions.toString(),
        icon: Icons.receipt_rounded,
        color: theme.colorScheme.secondary,
        subtitle: 'Este mês',
      ),
      _StatItem(
        title: 'Volume Total',
        value: 'R\$ ${(totalAmount / 1000).toStringAsFixed(0)}k',
        icon: Icons.trending_up_rounded,
        color: Colors.green,
        subtitle: 'Em vendas',
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isDesktop ? 4 : (isTablet ? 2 : 1),
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: isDesktop ? 1.2 : (isTablet ? 1.5 : 3),
      ),
      itemCount: stats.length,
      itemBuilder: (context, index) {
        final stat = stats[index];
        return TweenAnimationBuilder<double>(
          duration: Duration(milliseconds: 300 + (index * 100)),
          tween: Tween(begin: 0.0, end: 1.0),
          builder: (context, value, child) {
            return Transform.scale(
              scale: value,
              child: AnimatedCard(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: stat.color.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        stat.icon,
                        size: isDesktop ? 32 : 24,
                        color: stat.color,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      stat.value,
                      style: (isDesktop
                              ? theme.textTheme.headlineMedium
                              : theme.textTheme.headlineSmall)
                          ?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      stat.title,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      stat.subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildRecentTransactions(List<Client> clients, ThemeData theme, bool isDesktop) {
    final allTransactions = <Transaction>[];
    for (final client in clients) {
      allTransactions.addAll(client.transactions);
    }
    allTransactions.sort((a, b) => b.date.compareTo(a.date));
    final recentTransactions = allTransactions.take(5).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '📊 Transações Recentes',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 16),
        AnimatedCard(
          child: Column(
            children: recentTransactions.asMap().entries.map((entry) {
              final index = entry.key;
              final transaction = entry.value;
              final client = clients.firstWhere(
                (c) => c.transactions.contains(transaction),
              );

              return TweenAnimationBuilder<double>(
                duration: Duration(milliseconds: 200 + (index * 100)),
                tween: Tween(begin: 0.0, end: 1.0),
                builder: (context, value, child) {
                  return Transform.translate(
                    offset: Offset(20 * (1 - value), 0),
                    child: Opacity(opacity: value, child: child),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    border: index != recentTransactions.length - 1
                        ? Border(
                            bottom: BorderSide(
                              color: theme.colorScheme.outline.withValues(alpha: 0.2),
                            ),
                          )
                        : null,
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.shopping_cart_rounded,
                          size: 20,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              client.name,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w500,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                            Text(
                              transaction.description,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '+${transaction.pointsEarned.toStringAsFixed(1)} pts',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                          Text(
                            'R\$ ${transaction.amount.toStringAsFixed(2)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildTopClients(List<Client> clients, ThemeData theme, bool isDesktop) {
    final sortedClients = [...clients]..sort((a, b) => b.totalPoints.compareTo(a.totalPoints));
    final topClients = sortedClients.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '🏅 Top Clientes',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 16),
        ...topClients.asMap().entries.map((entry) {
          final index = entry.key;
          final client = entry.value;
          final colors = [Colors.amber, Colors.grey, Colors.orange];
          final icons = [Icons.emoji_events, Icons.star, Icons.workspace_premium];

          return TweenAnimationBuilder<double>(
            duration: Duration(milliseconds: 300 + (index * 150)),
            tween: Tween(begin: 0.0, end: 1.0),
            builder: (context, value, child) {
              return Transform.translate(
                offset: Offset(30 * (1 - value), 0),
                child: Opacity(opacity: value, child: child),
              );
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              child: AnimatedCard(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colors[index].withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        icons[index],
                        color: colors[index],
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            client.name,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          Text(
                            '${client.transactions.length} transações',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${client.totalPoints.toStringAsFixed(1)} pts',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _StatItem {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String subtitle;

  const _StatItem({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.subtitle,
  });
}
