class SearchResult {
  final String id;
  final String label;
  final String description;
  final String type;

  const SearchResult({
    required this.id,
    required this.label,
    required this.description,
    required this.type,
  });

  factory SearchResult.fromJson(Map<String, dynamic> json) {
    return SearchResult(
      id: (json['id'] as String?) ?? '',
      label: (json['label'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      type: (json['type'] as String?) ?? '',
    );
  }
}
