import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart' show rootBundle;
import 'package:riverpod/riverpod.dart';

class EducationService {
  final Map<String, List<Map<String, dynamic>>> _tips = {};
  final Map<String, List<Map<String, dynamic>>> _articles = {};
  List<Map<String, dynamic>>? _podcasts;
  final Map<String, List<Map<String, dynamic>>> _glossary = {};
  final Map<String, List<Map<String, dynamic>>> _myths = {};
  final Map<String, List<Map<String, dynamic>>> _stories = {};
  final Map<String, List<Map<String, dynamic>>> _reflections = {};

  Future<void> _ensureLoaded(String lang) async {
    final suffix = lang == 'en' ? '_en' : '';

    if (!_tips.containsKey(lang)) {
      try {
        final tipsStr = await rootBundle.loadString('assets/education/tips$suffix.json');
        final List<dynamic> list = jsonDecode(tipsStr);
        _tips[lang] = list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      } catch (_) {
        _tips[lang] = [];
      }
    }
    if (!_articles.containsKey(lang)) {
      try {
        final articlesStr = await rootBundle.loadString('assets/education/articles$suffix.json');
        final List<dynamic> list = jsonDecode(articlesStr);
        _articles[lang] = list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      } catch (_) {
        _articles[lang] = [];
      }
    }
    if (_podcasts == null) {
      try {
        final podcastsStr = await rootBundle.loadString('assets/education/podcasts.json');
        final List<dynamic> list = jsonDecode(podcastsStr);
        _podcasts = list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      } catch (_) {
        _podcasts = [];
      }
    }
    if (!_glossary.containsKey(lang)) {
      try {
        final glossaryStr = await rootBundle.loadString('assets/education/glossary$suffix.json');
        final List<dynamic> list = jsonDecode(glossaryStr);
        _glossary[lang] = list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      } catch (_) {
        _glossary[lang] = [];
      }
    }
    if (!_myths.containsKey(lang)) {
      try {
        final mythsStr = await rootBundle.loadString('assets/education/myths$suffix.json');
        final List<dynamic> list = jsonDecode(mythsStr);
        _myths[lang] = list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      } catch (_) {
        _myths[lang] = [];
      }
    }
    if (!_stories.containsKey(lang)) {
      try {
        final storiesStr = await rootBundle.loadString('assets/education/stories$suffix.json');
        final List<dynamic> list = jsonDecode(storiesStr);
        _stories[lang] = list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      } catch (_) {
        _stories[lang] = [];
      }
    }
    if (!_reflections.containsKey(lang)) {
      try {
        final reflectionsStr = await rootBundle.loadString('assets/education/reflections$suffix.json');
        final List<dynamic> list = jsonDecode(reflectionsStr);
        _reflections[lang] = list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      } catch (_) {
        _reflections[lang] = [];
      }
    }
  }

  Future<List<Map<String, dynamic>>> getTips({String lang = 'es'}) async {
    await _ensureLoaded(lang);
    return _tips[lang] ?? [];
  }

  Future<Map<String, dynamic>?> getRandomTip({String lang = 'es', String? excludeTipId}) async {
    await _ensureLoaded(lang);
    final list = _tips[lang];
    if (list == null || list.isEmpty) return null;

    final filtered = excludeTipId != null
        ? list.where((t) => t['id'] != excludeTipId).toList()
        : list;

    final targetList = filtered.isEmpty ? list : filtered;
    final random = Random();
    return targetList[random.nextInt(targetList.length)];
  }

  Future<List<Map<String, dynamic>>> getArticles({String lang = 'es'}) async {
    await _ensureLoaded(lang);
    return _articles[lang] ?? [];
  }

  Future<Map<String, dynamic>?> getArticleById(String id, {String lang = 'es'}) async {
    await _ensureLoaded(lang);
    final list = _articles[lang];
    if (list == null) return null;
    for (final art in list) {
      if (art['id'] == id) return art;
    }
    return null;
  }

  Future<List<Map<String, dynamic>>> getPodcasts() async {
    await _ensureLoaded('es');
    return _podcasts ?? [];
  }

  Future<List<Map<String, dynamic>>> getGlossary({String lang = 'es'}) async {
    await _ensureLoaded(lang);
    return _glossary[lang] ?? [];
  }

  Future<List<Map<String, dynamic>>> getMyths({String lang = 'es'}) async {
    await _ensureLoaded(lang);
    return _myths[lang] ?? [];
  }

  Future<List<Map<String, dynamic>>> getStories({String lang = 'es'}) async {
    await _ensureLoaded(lang);
    return _stories[lang] ?? [];
  }

  Future<List<Map<String, dynamic>>> getReflections({String lang = 'es'}) async {
    await _ensureLoaded(lang);
    return _reflections[lang] ?? [];
  }
}
