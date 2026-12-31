import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/models/news_article.dart';
import '../../data/services/upsc_news_service.dart';

class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});
  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  final _service = UpscNewsService();
  List<NewsArticle> _articles = const [];
  bool _loading = false;
  String? _error;
  String _filter = 'All topics';
  DateTime? _updated;
  static const _topics = [
    'All topics',
    'Polity & Governance',
    'Economy',
    'Environment',
    'Science & Technology',
    'International Relations',
    'Social Issues',
    'Internal Security',
    'Agriculture',
    'History & Culture'
  ];

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final articles = await _service.fetchLatest();
    if (!mounted) return;
    setState(() {
      _articles = articles;
      _loading = false;
      _updated = DateTime.now();
      if (articles.isEmpty)
        _error =
            'No headlines could be loaded. Check your connection and retry.';
    });
  }

  Future<void> _open(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null ||
        !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not open publisher page.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final articles = _filter == 'All topics'
        ? _articles
        : _articles.where((a) => a.category == _filter).toList();
    return RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Row(children: [
            const Expanded(
                child: Text('Current Affairs & News',
                    style:
                        TextStyle(fontSize: 22, fontWeight: FontWeight.bold))),
            IconButton(
                onPressed: _loading ? null : _refresh,
                icon: const Icon(Icons.refresh)),
          ]),
          const Text(
              'UPSC-focused headlines with syllabus mapping. Verify details in the original reporting.'),
          if (_updated != null)
            Text('Updated: $_updated',
                style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 12),
          Card(
              child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Required publishers',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        Wrap(spacing: 8, children: [
                          ActionChip(
                              label: const Text('The Hindu'),
                              onPressed: () =>
                                  _open('https://www.thehindu.com/')),
                          ActionChip(
                              label: const Text('The Times of India'),
                              onPressed: () =>
                                  _open(UpscNewsService.timesOfIndiaRssPage)),
                        ]),
                        const Text(
                            'The Hindu RSS headlines are displayed with attribution. TOI RSS terms restrict feed use to personal use and prohibit third-party aggregation/display; TOI is linked directly until written permission is obtained.',
                            style: TextStyle(fontSize: 12, color: Colors.grey)),
                        TextButton(
                            onPressed: () =>
                                _open(UpscNewsService.timesOfIndiaIndia),
                            child:
                                const Text('Open Times of India — India news')),
                      ]))),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
              value: _filter,
              decoration: const InputDecoration(
                  labelText: 'UPSC syllabus topic',
                  border: OutlineInputBorder()),
              items: _topics
                  .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                  .toList(),
              onChanged: (value) =>
                  setState(() => _filter = value ?? 'All topics')),
          const SizedBox(height: 12),
          if (_loading && _articles.isEmpty)
            const Center(
                child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator())),
          if (_error != null)
            Card(
                child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(children: [
                      Text(_error!),
                      TextButton(
                          onPressed: _refresh, child: const Text('Retry'))
                    ]))),
          if (!_loading && articles.isEmpty && _articles.isNotEmpty)
            const Text('No headlines for this topic yet.'),
          ...articles.map(_articleCard),
          const SizedBox(height: 12),
          const Text(
              'Syllabus tags are automated suggestions, not official UPSC classifications. The feed provides headlines and excerpts, not full article republication.',
              style: TextStyle(fontSize: 12, color: Colors.grey)),
        ]));
  }

  Widget _articleCard(NewsArticle a) => Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
          padding: const EdgeInsets.all(14),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Wrap(spacing: 6, children: [
              Chip(label: Text(a.source)),
              Chip(label: Text(a.category)),
            ]),
            Text(a.title,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            if (a.summary.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(a.summary, maxLines: 4, overflow: TextOverflow.ellipsis),
            ],
            const SizedBox(height: 6),
            Text(a.relevanceReason,
                style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontSize: 12)),
            if (a.publishedAt != null)
              Text(a.publishedAt!.toLocal().toString(),
                  style: Theme.of(context).textTheme.bodySmall),
            Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                    onPressed: () => _open(a.url),
                    icon: const Icon(Icons.open_in_new),
                    label: const Text('Read original article'))),
          ])));
}
