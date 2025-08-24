import 'package:flutter/material.dart';
import 'package:grupo_casadecor/web/models/user_report.dart';
import 'package:grupo_casadecor/web/widgets/responsive_layout.dart';

class UserReportsScreen extends StatefulWidget {
  const UserReportsScreen({super.key});

  @override
  State<UserReportsScreen> createState() => _UserReportsScreenState();
}

class _UserReportsScreenState extends State<UserReportsScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late List<AnimationController> _cardAnimationControllers;
  late List<Animation<double>> _cardAnimations;

  final List<UserReport> _userReports = [];
  String _selectedFilter = 'Todos';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  final List<String> _filterOptions = [
    'Todos',
    'Mais Ativos',
    'Mais Pontos',
    'Novos Usuários',
  ];

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _loadSampleData();
  }

  void _initializeAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));

    _animationController.forward();
  }

  void _initializeCardAnimations() {
    _cardAnimationControllers = List.generate(
      _userReports.length,
      (index) => AnimationController(
        duration: Duration(milliseconds: 400 + (index * 50)),
        vsync: this,
      ),
    );

    _cardAnimations = _cardAnimationControllers
        .map((controller) => Tween<double>(
              begin: 0.0,
              end: 1.0,
            ).animate(CurvedAnimation(
              parent: controller,
              curve: Curves.easeOutBack,
            )))
        .toList();

    for (int i = 0; i < _cardAnimationControllers.length; i++) {
      Future.delayed(Duration(milliseconds: i * 100), () {
        if (mounted) _cardAnimationControllers[i].forward();
      });
    }
  }

  void _loadSampleData() {
    _userReports.addAll([
      UserReport(
        id: '1',
        userId: 'user_001',
        userName: 'João Silva',
        userEmail: 'joao.silva@email.com',
        totalPoints: 3450,
        usedPoints: 1200,
        totalPurchases: 15,
        totalSpent: 12500.50,
        favoriteStores: ['Casa & Decoração', 'DecorMax'],
        lastActivity: DateTime.now().subtract(const Duration(hours: 2)),
        joinDate: DateTime.now().subtract(const Duration(days: 120)),
      ),
      UserReport(
        id: '2',
        userId: 'user_002',
        userName: 'Maria Santos',
        userEmail: 'maria.santos@email.com',
        totalPoints: 5680,
        usedPoints: 2800,
        totalPurchases: 28,
        totalSpent: 23400.75,
        favoriteStores: ['Construmax', 'Casa & Decoração', 'LuzMax'],
        lastActivity: DateTime.now().subtract(const Duration(days: 1)),
        joinDate: DateTime.now().subtract(const Duration(days: 200)),
      ),
      UserReport(
        id: '3',
        userId: 'user_003',
        userName: 'Carlos Oliveira',
        userEmail: 'carlos.oliveira@email.com',
        totalPoints: 2150,
        usedPoints: 500,
        totalPurchases: 8,
        totalSpent: 8900.00,
        favoriteStores: ['DecorMax'],
        lastActivity: DateTime.now().subtract(const Duration(days: 5)),
        joinDate: DateTime.now().subtract(const Duration(days: 60)),
      ),
      UserReport(
        id: '4',
        userId: 'user_004',
        userName: 'Ana Costa',
        userEmail: 'ana.costa@email.com',
        totalPoints: 4200,
        usedPoints: 3100,
        totalPurchases: 22,
        totalSpent: 18750.25,
        favoriteStores: ['Casa & Decoração', 'Construmax'],
        lastActivity: DateTime.now().subtract(const Duration(hours: 6)),
        joinDate: DateTime.now().subtract(const Duration(days: 150)),
      ),
      UserReport(
        id: '5',
        userId: 'user_005',
        userName: 'Roberto Lima',
        userEmail: 'roberto.lima@email.com',
        totalPoints: 1850,
        usedPoints: 0,
        totalPurchases: 5,
        totalSpent: 5200.00,
        favoriteStores: ['LuzMax'],
        lastActivity: DateTime.now().subtract(const Duration(days: 3)),
        joinDate: DateTime.now().subtract(const Duration(days: 30)),
      ),
    ]);

    _initializeCardAnimations();
  }

  @override
  void dispose() {
    _animationController.dispose();
    for (var controller in _cardAnimationControllers) {
      controller.dispose();
    }
    _searchController.dispose();
    super.dispose();
  }

  List<UserReport> get _filteredReports {
    var filtered = _userReports.where((report) {
      final nameMatch = report.userName.toLowerCase().contains(_searchQuery.toLowerCase());
      final emailMatch = report.userEmail.toLowerCase().contains(_searchQuery.toLowerCase());
      return nameMatch || emailMatch;
    }).toList();

    switch (_selectedFilter) {
      case 'Mais Ativos':
        filtered.sort((a, b) => b.lastActivity.compareTo(a.lastActivity));
        break;
      case 'Mais Pontos':
        filtered.sort((a, b) => b.totalPoints.compareTo(a.totalPoints));
        break;
      case 'Novos Usuários':
        filtered.sort((a, b) => b.joinDate.compareTo(a.joinDate));
        break;
      default:
        filtered.sort((a, b) => b.totalPoints.compareTo(a.totalPoints));
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: AnimatedBuilder(
        animation: _fadeAnimation,
        builder: (context, child) {
          return FadeTransition(
            opacity: _fadeAnimation,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 32),
                  _buildStatsOverview(),
                  const SizedBox(height: 32),
                  _buildFiltersAndSearch(),
                  const SizedBox(height: 24),
                  _buildUserReportsList(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Relatórios de Usuários',
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          'Acompanhe a atividade e desempenho dos arquitetos no programa',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
              ),
        ),
      ],
    );
  }

  Widget _buildStatsOverview() {
    final totalUsers = _userReports.length;
    final totalPoints = _userReports.fold<int>(0, (sum, report) => sum + report.totalPoints);
    final totalSpent = _userReports.fold<double>(0, (sum, report) => sum + report.totalSpent);
    final activeUsers = _userReports
        .where((report) =>
            report.lastActivity.isAfter(DateTime.now().subtract(const Duration(days: 7))))
        .length;

    final stats = [
      ReportStat(
        title: 'Total de Usuários',
        value: totalUsers.toString(),
        icon: Icons.people_rounded,
        color: Colors.blue,
      ),
      ReportStat(
        title: 'Pontos Totais',
        value: '${(totalPoints / 1000).toStringAsFixed(1)}k',
        icon: Icons.star_rounded,
        color: Colors.orange,
      ),
      ReportStat(
        title: 'Volume de Vendas',
        value: 'R\$ ${(totalSpent / 1000).toStringAsFixed(0)}k',
        icon: Icons.trending_up_rounded,
        color: Colors.green,
      ),
      ReportStat(
        title: 'Usuários Ativos',
        value: activeUsers.toString(),
        icon: Icons.person_outline_rounded,
        color: Colors.purple,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isSmallScreen = context.isTablet;
        final crossAxisCount = isSmallScreen ? 2 : 4;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: isSmallScreen ? 1.3 : 1.5,
          ),
          itemCount: stats.length,
          itemBuilder: (context, index) => _buildStatCard(stats[index]),
        );
      },
    );
  }

  Widget _buildStatCard(ReportStat stat) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.shadow.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: stat.color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              stat.icon,
              color: stat.color,
              size: 24,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            stat.value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
          ),
          Text(
            stat.title,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildFiltersAndSearch() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.shadow.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Buscar por nome ou email...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Theme.of(context).colorScheme.surface,
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                ),
              ),
              const SizedBox(width: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  color: Theme.of(context).colorScheme.surface,
                ),
                child: DropdownButton<String>(
                  value: _selectedFilter,
                  underline: const SizedBox(),
                  items: _filterOptions.map((filter) {
                    return DropdownMenuItem(
                      value: filter,
                      child: Text(filter),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedFilter = value!;
                    });
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUserReportsList() {
    final filteredReports = _filteredReports;

    if (filteredReports.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(48),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.search_off_rounded,
                size: 64,
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
              ),
              const SizedBox(height: 16),
              Text(
                'Nenhum usuário encontrado',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.shadow.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Lista de Usuários',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${filteredReports.length}',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (context.isMobile)
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filteredReports.length,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final report = filteredReports[index];
                return AnimatedBuilder(
                  animation: index < _cardAnimations.length
                      ? _cardAnimations[index]
                      : const AlwaysStoppedAnimation(1.0),
                  builder: (context, child) {
                    return Transform.scale(
                      scale: index < _cardAnimations.length ? _cardAnimations[index].value : 1.0,
                      child: _buildUserReportCard(report),
                    );
                  },
                );
              },
            )
          else
            _buildUserReportsTable(filteredReports),
        ],
      ),
    );
  }

  Widget _buildUserReportCard(UserReport report) {
    final hoursSinceLastActivity = DateTime.now().difference(report.lastActivity).inHours;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                  child: Text(
                    report.userName.substring(0, 1).toUpperCase(),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        report.userName,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      Text(
                        report.userEmail,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildInfoItem(
                    'Pontos',
                    '${report.availablePoints}/${report.totalPoints}',
                    Icons.star_rounded,
                  ),
                ),
                Expanded(
                  child: _buildInfoItem(
                    'Compras',
                    '${report.totalPurchases}',
                    Icons.shopping_bag_rounded,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildInfoItem(
                    'Total Gasto',
                    'R\$ ${report.totalSpent.toStringAsFixed(2)}',
                    Icons.attach_money_rounded,
                  ),
                ),
                Expanded(
                  child: _buildInfoItem(
                    'Última Atividade',
                    hoursSinceLastActivity < 24
                        ? '${hoursSinceLastActivity}h atrás'
                        : '${(hoursSinceLastActivity / 24).floor()}d atrás',
                    Icons.access_time_rounded,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
            ),
            Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildUserReportsTable(List<UserReport> reports) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: const [
          DataColumn(label: Text('Nome')),
          DataColumn(label: Text('Email')),
          DataColumn(label: Text('Pontos Totais')),
          DataColumn(label: Text('Pontos Disponíveis')),
          DataColumn(label: Text('Compras')),
          DataColumn(label: Text('Total Gasto')),
          DataColumn(label: Text('Última Atividade')),
        ],
        rows: reports.map((report) {
          final hoursSinceLastActivity = DateTime.now().difference(report.lastActivity).inHours;
          return DataRow(
            cells: [
              DataCell(Text(report.userName)),
              DataCell(Text(report.userEmail)),
              DataCell(Text('${report.totalPoints}')),
              DataCell(Text('${report.availablePoints}')),
              DataCell(Text('${report.totalPurchases}')),
              DataCell(Text('R\$ ${report.totalSpent.toStringAsFixed(2)}')),
              DataCell(Text(
                hoursSinceLastActivity < 24
                    ? '${hoursSinceLastActivity}h'
                    : '${(hoursSinceLastActivity / 24).floor()}d',
              )),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class ReportStat {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  ReportStat({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });
}
