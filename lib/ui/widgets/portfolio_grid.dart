import 'package:flutter/material.dart';

class PortfolioGrid extends StatelessWidget {
  final List<String> items;

  const PortfolioGrid({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return SliverGrid(
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 300.0,
        mainAxisSpacing: 16.0,
        crossAxisSpacing: 16.0,
        childAspectRatio: 1.0,
      ),
      delegate: SliverChildBuilderDelegate(
        (BuildContext context, int index) {
          return _PortfolioItem(title: items[index]);
        },
        childCount: items.length,
      ),
    );
  }
}

class _PortfolioItem extends StatefulWidget {
  final String title;

  const _PortfolioItem({required this.title});

  @override
  State<_PortfolioItem> createState() => _PortfolioItemState();
}

class _PortfolioItemState extends State<_PortfolioItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: _isHovered ? (Matrix4.identity()..scale(1.05)) : Matrix4.identity(),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: _isHovered
              ? [BoxShadow(color: Colors.black12, blurRadius: 15, offset: const Offset(0, 10))]
              : [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5, offset: const Offset(0, 2))],
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.folder_open, size: 48, color: _isHovered ? Theme.of(context).primaryColor : Colors.grey),
              const SizedBox(height: 8),
              Text(widget.title, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}