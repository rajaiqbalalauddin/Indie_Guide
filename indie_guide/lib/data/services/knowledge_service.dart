import 'dart:convert';
import 'package:flutter/services.dart';

/// Stateless service that loads and parses the raw JSON knowledge base asset.
class KnowledgeService {
  static const _assetPath = 'assets/knowledge_base.json';

  /// Load the raw JSON map from the bundled asset.
  Future<Map<String, dynamic>> loadKnowledgeBase() async {
    final jsonString = await rootBundle.loadString(_assetPath);
    return json.decode(jsonString) as Map<String, dynamic>;
  }
}
