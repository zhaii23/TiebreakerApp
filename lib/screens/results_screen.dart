import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import '../services/decision_service.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context) {

    final result = Provider.of<DecisionService>(context).currentResult;


    if (result == null) {
      return const Scaffold(
        body: Center(child: Text('No analysis found.')),
      );
    }

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(result.decision),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Pros/Cons'),
              Tab(text: 'Comparison'),
              Tab(text: 'SWOT'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildMarkdownTab(result.prosAndCons),
            _buildMarkdownTab(result.comparisonTable),
            _buildMarkdownTab(result.swotAnalysis),
          ],
        ),
      ),
    );
  }


  Widget _buildMarkdownTab(String content) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Markdown(
        data: content,
        selectable: true,
      ),
    );
  }
}