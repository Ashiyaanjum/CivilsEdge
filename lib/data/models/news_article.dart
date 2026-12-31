class NewsArticle {
  const NewsArticle(
      {required this.title,
      required this.summary,
      required this.url,
      required this.source,
      required this.publishedAt,
      required this.category,
      required this.relevanceReason});
  final String title, summary, url, source, category, relevanceReason;
  final DateTime? publishedAt;
}
