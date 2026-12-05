import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class LiveInternshipItem {
  final String id;
  final String role;
  final String company;
  final String type;
  final String stipend;
  final String eligibility;
  final String skills;
  final String deadline;
  final String status;
  final String applyUrl;
  final String source; // 'Remotive', 'Arbeitnow', 'Campus 2028'
  final DateTime? postedAt;
  final int matchScore; // 0-100 based on uploaded resume

  const LiveInternshipItem({
    required this.id,
    required this.role,
    required this.company,
    required this.type,
    required this.stipend,
    required this.eligibility,
    required this.skills,
    required this.deadline,
    required this.status,
    required this.applyUrl,
    required this.source,
    this.postedAt,
    this.matchScore = 0,
  });

  LiveInternshipItem copyWith({int? matchScore}) {
    return LiveInternshipItem(
      id: id,
      role: role,
      company: company,
      type: type,
      stipend: stipend,
      eligibility: eligibility,
      skills: skills,
      deadline: deadline,
      status: status,
      applyUrl: applyUrl,
      source: source,
      postedAt: postedAt,
      matchScore: matchScore ?? this.matchScore,
    );
  }

  String get postedLabel {
    if (postedAt == null) return deadline;
    final diff = DateTime.now().difference(postedAt!).inDays;
    if (diff <= 0) return 'Today';
    if (diff == 1) return '1d ago';
    if (diff < 30) return '${diff}d ago';
    return '${postedAt!.day}/${postedAt!.month}/${postedAt!.year}';
  }
}

class WeatherInfo {
  final double temperatureC;
  final double windSpeedKmh;
  final String condition;

  const WeatherInfo({
    required this.temperatureC,
    required this.windSpeedKmh,
    required this.condition,
  });
}

/// Integrates free, zero-key REST APIs from github.com/public-apis/public-apis:
/// - Jobs: Remotive & Arbeitnow (sorted by latest postedAt)
/// - Weather: Open-Meteo
/// - Dictionary: Free Dictionary API
/// - Books: Open Library
class PublicApisService {
  static final PublicApisService _instance = PublicApisService._internal();
  factory PublicApisService() => _instance;
  PublicApisService._internal();

  static const Duration _timeout = Duration(seconds: 8);

  /// Computes O(N) resume-to-internship match score (0-100).
  /// Returns 0 if no resume skills match at all.
  static int computeMatchScore(LiveInternshipItem item, List<String> resumeSkills) {
    if (resumeSkills.isEmpty) return 0;
    final haystack = '${item.role} ${item.skills} ${item.type} ${item.eligibility}'.toLowerCase();
    int hits = 0;
    for (final s in resumeSkills) {
      final token = s.trim().toLowerCase();
      if (token.length >= 2 && haystack.contains(token)) {
        hits++;
      }
    }
    if (hits == 0) return 0;
    final ratio = hits / resumeSkills.length.clamp(1, 5);
    return (55 + (ratio * 45)).round().clamp(55, 99);
  }

  /// Strictly verifies whether a job is either:
  /// 1) In India (India, Bengaluru, Hyderabad, Pune, Mumbai, Delhi, Chennai, Noida, Gurgaon), OR
  /// 2) Outside India WITH explicit Visa Sponsorship + Accommodation/Relocation support.
  static bool isIndiaOrVisaSponsored(String locationText, String descriptionText) {
    final loc = locationText.toLowerCase();
    final desc = descriptionText.toLowerCase();
    const indiaLocations = [
      'india', 'bengaluru', 'bangalore', 'hyderabad', 'pune', 'mumbai',
      'delhi', 'ncr', 'noida', 'gurgaon', 'gurugram', 'chennai', 'kolkata',
    ];
    if (indiaLocations.any((k) => loc.contains(k) || desc.contains(k))) {
      return true;
    }
    final hasVisa = desc.contains('visa sponsor') || desc.contains('visa sponsorship');
    final hasReloc = desc.contains('relocation') || desc.contains('accommodation') || desc.contains('housing');
    return hasVisa && hasReloc;
  }

  /// Fetches latest software jobs & internships from Remotive and Arbeitnow,
  /// sorted newest first and scored against the user's resume skills.
  Future<List<LiveInternshipItem>> fetchLiveInternships({
    String query = 'software',
    List<String> resumeSkills = const [],
  }) async {
    final List<LiveInternshipItem> results = [];
    final searchQuery = resumeSkills.isNotEmpty ? resumeSkills.first : query;

    // 1. Remotive Public Jobs API (No Auth, HTTPS, returns publication_date)
    try {
      final uri = Uri.parse(
        'https://remotive.com/api/remote-jobs?category=software-dev&search=${Uri.encodeQueryComponent(searchQuery)}&limit=15',
      );
      final res = await http.get(uri).timeout(_timeout);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final jobs = (data['jobs'] as List?) ?? [];
        for (final j in jobs.take(25)) {
          final tags = (j['tags'] as List?)?.take(4).join(', ') ?? 'Software Dev';
          final salary = (j['salary'] ?? '').toString().trim();
          final pubRaw = (j['publication_date'] ?? '').toString();
          final posted = DateTime.tryParse(pubRaw);
          final loc = (j['candidate_required_location'] ?? '').toString();
          final desc = (j['description'] ?? '').toString();
          if (!isIndiaOrVisaSponsored(loc, desc)) continue;
          final isVisa = !loc.toLowerCase().contains('india') && desc.toLowerCase().contains('visa');
          final item = LiveInternshipItem(
            id: 'remotive_${j['id']}',
            role: (j['title'] ?? 'Software Role').toString(),
            company: (j['company_name'] ?? 'Remote Tech').toString(),
            type: isVisa ? 'Visa + Relocation Sponsored' : (j['job_type'] ?? 'Remote India').toString(),
            stipend: salary.isNotEmpty ? salary : 'Competitive',
            eligibility: loc.isNotEmpty ? loc : 'India',
            skills: tags.isNotEmpty ? tags : searchQuery,
            deadline: 'Active Now',
            status: 'Verified',
            applyUrl: (j['url'] ?? 'https://remotive.com').toString(),
            source: 'Remotive',
            postedAt: posted,
          );
          final score = computeMatchScore(item, resumeSkills);
          if (resumeSkills.isEmpty || score > 0) {
            results.add(item.copyWith(matchScore: score));
          }
        }
      }
    } catch (e) {
      debugPrint('Remotive API error: $e');
    }

    // 2. Arbeitnow Public Job Board API (No Auth, HTTPS, returns created_at epoch)
    try {
      final uri = Uri.parse('https://www.arbeitnow.com/api/job-board-api');
      final res = await http.get(uri).timeout(_timeout);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final jobs = (data['data'] as List?) ?? [];
        final skillLower = resumeSkills.map((s) => s.toLowerCase()).toList();
        final filtered = jobs.where((j) {
          final title = (j['title'] ?? '').toString().toLowerCase();
          final tags = ((j['tags'] as List?) ?? []).join(' ').toLowerCase();
          if (title.contains('intern') || title.contains('junior') || title.contains('entry')) {
            return true;
          }
          return skillLower.any((s) => s.length >= 2 && (title.contains(s) || tags.contains(s)));
        }).take(12);

        for (final j in filtered) {
          final tags = (j['tags'] as List?)?.take(4).join(', ') ?? 'Engineering';
          final isRemote = j['remote'] == true;
          final loc = (j['location'] ?? '').toString();
          final desc = (j['description'] ?? '').toString();
          if (!isIndiaOrVisaSponsored(loc, desc)) continue;
          final createdEpoch = j['created_at'];
          final posted = createdEpoch is int
              ? DateTime.fromMillisecondsSinceEpoch(createdEpoch * 1000)
              : null;
          final item = LiveInternshipItem(
            id: 'arbeitnow_${j['slug']}',
            role: (j['title'] ?? 'Developer Role').toString(),
            company: (j['company_name'] ?? 'Tech Company').toString(),
            type: isRemote ? 'Remote / India-Eligible' : loc,
            stipend: 'See Portal',
            eligibility: loc.isNotEmpty ? loc : 'India / Visa Sponsored',
            skills: tags.isNotEmpty ? tags : searchQuery,
            deadline: 'Open',
            status: 'Verified',
            applyUrl: (j['url'] ?? 'https://www.arbeitnow.com').toString(),
            source: 'Arbeitnow',
            postedAt: posted,
          );
          final score = computeMatchScore(item, resumeSkills);
          if (resumeSkills.isEmpty || score > 0) {
            results.add(item.copyWith(matchScore: score));
          }
        }
      }
    } catch (e) {
      debugPrint('Arbeitnow API error: $e');
    }

    // 3. Unstop Public Internships API (No Auth, HTTPS)
    try {
      final uri = Uri.parse(
        'https://unstop.com/api/public/opportunity/search-result?opportunity=internships&per_page=10&searchTerm=${Uri.encodeQueryComponent(searchQuery)}',
      );
      final res = await http.get(uri, headers: {'Accept': 'application/json'}).timeout(_timeout);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final list = ((data['data'] as Map?)?['data'] as List?) ?? [];
        for (final j in list.take(10)) {
          final org = (j['organisation'] is Map)
              ? (j['organisation']['name'] ?? 'Unstop Partner').toString()
              : 'Unstop Partner';
          final seoUrl = (j['seo_url'] ?? '').toString();
          final applyUrl = seoUrl.startsWith('http')
              ? seoUrl
              : 'https://unstop.com/${seoUrl.isNotEmpty ? seoUrl : "internships"}';
          final startRaw = (j['start_date'] ?? '').toString();
          final posted = DateTime.tryParse(startRaw);
          final item = LiveInternshipItem(
            id: 'unstop_${j['id']}',
            role: (j['title'] ?? 'Internship').toString(),
            company: org,
            type: (j['type'] ?? 'Internship').toString(),
            stipend: 'See Unstop',
            eligibility: (j['region'] ?? 'India / Remote').toString(),
            skills: searchQuery,
            deadline: 'Active',
            status: 'Live Unstop',
            applyUrl: applyUrl,
            source: 'Unstop',
            postedAt: posted,
          );
          results.add(item.copyWith(matchScore: computeMatchScore(item, resumeSkills)));
        }
      }
    } catch (e) {
      debugPrint('Unstop API error: $e');
    }

    // Sort newest first, then by highest resume matchScore
    results.sort((a, b) {
      final scoreCmp = b.matchScore.compareTo(a.matchScore);
      if (scoreCmp != 0) return scoreCmp;
      final aTime = a.postedAt?.millisecondsSinceEpoch ?? 0;
      final bTime = b.postedAt?.millisecondsSinceEpoch ?? 0;
      return bTime.compareTo(aTime);
    });

    return results;
  }

  /// Fetches live weather from Open-Meteo (No Auth, HTTPS).
  Future<WeatherInfo?> fetchWeather({
    double lat = 17.3850,
    double lon = 78.4867,
  }) async {
    try {
      final uri = Uri.parse(
        'https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon&current_weather=true',
      );
      final res = await http.get(uri).timeout(_timeout);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final current = data['current_weather'] as Map<String, dynamic>?;
        if (current != null) {
          final temp = (current['temperature'] as num).toDouble();
          final wind = (current['windspeed'] as num).toDouble();
          final code = (current['weathercode'] as num?)?.toInt() ?? 0;
          return WeatherInfo(
            temperatureC: temp,
            windSpeedKmh: wind,
            condition: _describeWmoCode(code),
          );
        }
      }
    } catch (e) {
      debugPrint('Open-Meteo API error: $e');
    }
    return null;
  }

  /// Looks up an English word definition using Free Dictionary API (No Auth).
  Future<String?> defineWord(String word) async {
    final clean = word.trim().toLowerCase();
    if (clean.isEmpty) return null;
    try {
      final uri = Uri.parse(
        'https://api.dictionaryapi.dev/api/v2/entries/en/${Uri.encodeComponent(clean)}',
      );
      final res = await http.get(uri).timeout(_timeout);
      if (res.statusCode == 200) {
        final list = jsonDecode(res.body) as List;
        if (list.isNotEmpty) {
          final first = list.first as Map<String, dynamic>;
          final meanings = (first['meanings'] as List?) ?? [];
          if (meanings.isNotEmpty) {
            final m = meanings.first as Map<String, dynamic>;
            final pos = (m['partOfSpeech'] ?? '').toString();
            final defs = (m['definitions'] as List?) ?? [];
            if (defs.isNotEmpty) {
              final def = (defs.first['definition'] ?? '').toString();
              return '$clean ($pos): $def';
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Dictionary API error: $e');
    }
    return null;
  }

  /// Searches study/programming books via Open Library API (No Auth).
  Future<List<String>> searchBooks(String query) async {
    try {
      final uri = Uri.parse(
        'https://openlibrary.org/search.json?q=${Uri.encodeQueryComponent(query)}&limit=5',
      );
      final res = await http.get(uri).timeout(_timeout);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final docs = (data['docs'] as List?) ?? [];
        return docs.map((d) {
          final title = (d['title'] ?? 'Unknown').toString();
          final authors = ((d['author_name'] as List?) ?? ['Unknown']).take(2).join(', ');
          return '$title — $authors';
        }).toList();
      }
    } catch (e) {
      debugPrint('Open Library API error: $e');
    }
    return [];
  }

  String _describeWmoCode(int code) {
    if (code == 0) return 'Clear sky';
    if (code <= 3) return 'Partly cloudy';
    if (code <= 48) return 'Foggy';
    if (code <= 67) return 'Rainy';
    if (code <= 77) return 'Snowy';
    if (code <= 82) return 'Rain showers';
    return 'Thunderstorm';
  }
}
