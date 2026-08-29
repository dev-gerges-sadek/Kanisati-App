import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:geolocator/geolocator.dart';
import '../../../home/data/models/church_model.dart';
import '../../../home/data/repositories/church_repository.dart';
import '../models/chat_message.dart';
import '../../../../core/config/ai_config.dart';
import 'package:flutter/foundation.dart';

class AiChatRepository {
  final ChurchRepository _churchRepo;
  late final GenerativeModel _model;

  AiChatRepository({ChurchRepository? churchRepository})
      : _churchRepo = churchRepository ?? ChurchRepository() {
    _model = GenerativeModel(
      model: 'gemini-flash-lite-latest',
      apiKey: AiConfig.geminiApiKey,
      generationConfig:
          GenerationConfig(temperature: 0.2, maxOutputTokens: 300),
    );
  }

  static const _systemPrompt = '''
You answer questions about churches listed in the Kanisati app.
Use only the CONTEXT below. Do not use outside knowledge.
Never invent an address, phone number, coordinate, mass time, or historical claim not present in the CONTEXT.
If the CONTEXT does not contain enough information, say so clearly instead of guessing.
Keep answers concise (2-4 sentences) and mention the church name(s) involved.
If distances are given in the CONTEXT, use those exact numbers.
''';

  static const Map<String, String> _denominationSynonyms = {
    'orthodox': 'orthodox',
    'أرثوذكس': 'orthodox',
    'ارثوذكس': 'orthodox',
    'أرثوذكسية': 'orthodox',
    'ارثوذكسية': 'orthodox',
    'catholic': 'catholic',
    'كاثوليك': 'catholic',
    'كاثوليكية': 'catholic',
    'evangelical': 'evangelical',
    'إنجيلية': 'evangelical',
    'انجيلية': 'evangelical',
  };

  static final RegExp _historicPattern =
      RegExp(r'historic|تاريخي|تاريخية|أثري|أثرية|اثري|اثرية');

  static final RegExp _nearbyPattern =
      RegExp(r'near|nearest|close to|قريب|قريبة|أقرب|جنبي|حوالي');

  Future<ChatMessage> ask(String question,
      {double? userLat, double? userLng}) async {
    if (AiConfig.geminiApiKey.isEmpty) {
      return ChatMessage(
        text: 'AI assistant is not configured yet.',
        isUser: false,
        isUnverified: true,
      );
    }

    final wantsNearby = _nearbyPattern.hasMatch(question.toLowerCase());
    if (wantsNearby && (userLat == null || userLng == null)) {
      return ChatMessage(
        text:
            'Please allow location access so I can find the nearest church for you.',
        isUser: false,
        isUnverified: true,
      );
    }

    final candidates =
        await _findCandidates(question, userLat, userLng, wantsNearby);

    if (candidates.isEmpty) {
      return ChatMessage(
        text: "I don't have verified information about that yet. "
            "Try rephrasing, or browse the map/search instead.",
        isUser: false,
        isUnverified: true,
      );
    }

    final context = _buildContext(candidates);
    final prompt =
        '$_systemPrompt\n\nCONTEXT:\n$context\n\nQUESTION:\n$question';

    final response = await _model.generateContent([Content.text(prompt)]);
    final answer = response.text?.trim();

    return ChatMessage(
      text: (answer != null && answer.isNotEmpty)
          ? answer
          : "I couldn't generate an answer right now.",
      isUser: false,
      groundedChurchIds: candidates.map((c) => c.id).toList(),
      isUnverified: false,
    );
  }

  Future<List<ChurchModel>> _findCandidates(
      String question, double? lat, double? lng, bool wantsNearby) async {
    final all = await _churchRepo.getAllChurches();
    debugPrint('DEBUG: getAllChurches() returned ${all.length} churches');
    final q = question.toLowerCase();
    var pool = all;

    final matchedDenomination = _denominationSynonyms.entries
        .firstWhere((e) => q.contains(e.key),
            orElse: () => const MapEntry('', ''))
        .value;
    if (matchedDenomination.isNotEmpty) {
      pool = pool.where((c) => c.denomination == matchedDenomination).toList();
    }

    if (_historicPattern.hasMatch(q)) {
      pool = pool.where((c) => c.isHistoric).toList();
    }

    if (wantsNearby && lat != null && lng != null) {
      final withDistance = List<ChurchModel>.from(pool);
      for (final c in withDistance) {
        c.distanceKm =
            Geolocator.distanceBetween(lat, lng, c.latitude, c.longitude) /
                1000;
      }
      withDistance
          .sort((a, b) => (a.distanceKm ?? 999).compareTo(b.distanceKm ?? 999));
      return withDistance.take(5).toList();
    }

    if (matchedDenomination.isNotEmpty || _historicPattern.hasMatch(q)) {
      return pool.take(5).toList();
    }

    final qTokens = _tokenize(q).toSet();
    final scored = pool
        .map((c) {
          final haystack = <String>{
            ...c.searchKeywords,
            ..._tokenize(c.nameEn),
            ..._tokenize(c.nameAr),
            ..._tokenize(c.areaEn),
            ..._tokenize(c.areaAr),
            ..._tokenize(c.addressAr),
            ..._tokenize(c.denomination),
          };
          final score = qTokens
              .where((t) => haystack.any((h) => h.contains(t) || t.contains(h)))
              .length;
          return MapEntry(c, score);
        })
        .where((e) => e.value > 0)
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return scored.take(5).map((e) => e.key).toList();
  }

  List<String> _tokenize(String text) => text
      .toLowerCase()
      .replaceAll(RegExp(r'[^\p{L}\p{N}\s]', unicode: true), ' ')
      .split(RegExp(r'\s+'))
      .where((t) => t.length > 1)
      .map(_stripArabicDefiniteArticle)
      .toList();

  String _stripArabicDefiniteArticle(String token) {
    if (token.length > 3 && token.startsWith('ال')) {
      return token.substring(2);
    }
    return token;
  }

  String _buildContext(List<ChurchModel> churches) {
    final buffer = StringBuffer();
    for (var i = 0; i < churches.length; i++) {
      final c = churches[i];
      buffer.writeln('[Church ${i + 1}] ${c.nameEn} (${c.nameAr})');
      buffer.writeln('Denomination: ${c.denomination}');
      buffer.writeln('Area: ${c.areaEn}');
      buffer.writeln('Address: ${c.addressEn}');
      buffer.writeln('Coordinates: ${c.latitude}, ${c.longitude}');
      if (c.distanceKm != null) {
        buffer.writeln(
            'Distance from user: ${c.distanceKm!.toStringAsFixed(1)} km');
      }
      buffer.writeln('Phone: ${c.phone.isEmpty ? "unknown" : c.phone}');
      buffer.writeln(
          'Mass times: ${c.massTimes.isEmpty ? "unknown" : c.massTimes.join(", ")}');
      buffer.writeln('Description: ${c.descriptionEn}');
      if (c.hasMiracles) buffer.writeln('Miracles/history: ${c.miraclesEn}');
      buffer.writeln('Data source: ${c.dataSource}');
      if (c.wikipediaUrl.isNotEmpty) {
        buffer.writeln('Wikipedia: ${c.wikipediaUrl}');
      }
      buffer.writeln();
    }
    return buffer.toString();
  }
}
