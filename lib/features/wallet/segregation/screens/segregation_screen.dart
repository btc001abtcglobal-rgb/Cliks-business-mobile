import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/segregation_bloc.dart';
import '../bloc/segregation_event.dart';
import '../bloc/segregation_state.dart';
import '../widgets/automated_splitting_header.dart';
import '../widgets/split_strategy_card.dart';
import '../widgets/create_strategy_sheet.dart';

class SegregationScreen extends StatelessWidget {
  const SegregationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SegregationBloc()..add(LoadSegregationStrategies()),
      child: const SegregationContent(),
    );
  }
}

class SegregationContent extends StatefulWidget {
  const SegregationContent({super.key});

  @override
  State<SegregationContent> createState() => _SegregationContentState();
}

class _SegregationContentState extends State<SegregationContent> {
  static const Color primaryColor = Color(0xFF1B6B3A);
  static const Color secondaryColor = Color(0xFF10B981);
  static const Color cardBg = Colors.white;
  static const Color scaffoldBg = Color(0xFFF8FAFC);
  static const Color textMain = Color(0xFF0F172A);
  static const Color textSub = Color(0xFF64748B);

  void _openCreateStrategySheet(BuildContext parentContext) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => BlocProvider.value(
        value: parentContext.read<SegregationBloc>(),
        child: const CreateStrategySheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        title: const Text(
          "Revenue Segregation",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 22,
            letterSpacing: 0.3,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [primaryColor, Color(0xFF14532D)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              context.read<SegregationBloc>().add(LoadSegregationStrategies());
            },
          ),
        ],
      ),
      body: BlocBuilder<SegregationBloc, SegregationState>(
        builder: (context, state) {
          if (state is SegregationLoading) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(secondaryColor),
              ),
            );
          } else if (state is SegregationError) {
            return _buildErrorWidget(context, state.message);
          } else if (state is SegregationLoaded) {
            final strategies = state.strategies;
            return RefreshIndicator(
              onRefresh: () async {
                context.read<SegregationBloc>().add(LoadSegregationStrategies());
              },
              color: secondaryColor,
              child: ListView(
                padding: const EdgeInsets.all(16),
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  AutomatedSplittingHeader(activeRulesCount: strategies.length),
                  const SizedBox(height: 24),
                  const Text(
                    "Active Split Strategies",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: textMain,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (strategies.isEmpty)
                    _buildEmptyState(context)
                  else
                    ...strategies.map((strat) => SplitStrategyCard(
                          strategy: strat,
                          onDelete: () {
                            context.read<SegregationBloc>().add(DeleteSegregationStrategy(strat.id));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Strategy deleted successfully'),
                                backgroundColor: Colors.redAccent,
                              ),
                            );
                          },
                        )),
                  const SizedBox(height: 80),
                ],
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCreateStrategySheet(context),
        backgroundColor: secondaryColor,
        icon: const Icon(Icons.add, color: Colors.white, size: 24),
        label: const Text(
          "New Strategy",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ),
        elevation: 4,
      ),
    );
  }

  Widget _buildErrorWidget(BuildContext context, String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off, size: 64, color: Colors.redAccent),
            const SizedBox(height: 16),
            const Text(
              "Connection Error",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: textMain),
            ),
            const SizedBox(height: 8),
            Text(
              error.isEmpty ? "Could not communicate with Books & Finance backend." : error,
              textAlign: TextAlign.center,
              style: const TextStyle(color: textSub, fontSize: 14),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                context.read<SegregationBloc>().add(LoadSegregationStrategies());
              },
              icon: const Icon(Icons.refresh, color: Colors.white),
              label: const Text("Retry Connection", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Icon(Icons.layers_clear, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          const Text(
            "No Split Strategies Found",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: textMain),
          ),
          const SizedBox(height: 8),
          const Text(
            "Establish your first automated splitting policy to direct incoming capital seamlessly.",
            textAlign: TextAlign.center,
            style: TextStyle(color: textSub, fontSize: 13, height: 1.4),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => _openCreateStrategySheet(context),
            icon: const Icon(Icons.add, color: Colors.white),
            label: const Text("Create Strategy", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: secondaryColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
          ),
        ],
      ),
    );
  }
}
