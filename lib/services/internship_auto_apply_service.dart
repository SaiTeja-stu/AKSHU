import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/constants.dart';
import 'gemini_service.dart';
import 'public_apis_service.dart';

class ApplicantProfile {
  final String fullName;
  final String email;
  final String phone;
  final String collegeBatch;
  final String skills;
  final String resumeUrl;
  final String uploadedResumeName;
  final String githubUrl;
  final String linkedinUrl;

  const ApplicantProfile({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.collegeBatch,
    required this.skills,
    required this.resumeUrl,
    this.uploadedResumeName = '',
    required this.githubUrl,
    required this.linkedinUrl,
  });

  factory ApplicantProfile.defaultProfile() => const ApplicantProfile(
        fullName: 'Saiteja',
        email: 'saiteja@example.com',
        phone: '+91 9000000000',
        collegeBatch: 'B.Tech 2028 (CSE)',
        skills: 'Core Java, Spring Boot, DSA, SQL, Flutter, Git',
        resumeUrl: 'https://drive.google.com/your-resume-link',
        uploadedResumeName: '',
        githubUrl: 'https://github.com/your-username',
        linkedinUrl: 'https://linkedin.com/in/your-profile',
      );

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'collegeBatch': collegeBatch,
        'skills': skills,
        'resumeUrl': resumeUrl,
        'uploadedResumeName': uploadedResumeName,
        'githubUrl': githubUrl,
        'linkedinUrl': linkedinUrl,
      };

  factory ApplicantProfile.fromJson(Map<String, dynamic> json) {
    final def = ApplicantProfile.defaultProfile();
    return ApplicantProfile(
      fullName: (json['fullName'] ?? def.fullName).toString(),
      email: (json['email'] ?? def.email).toString(),
      phone: (json['phone'] ?? def.phone).toString(),
      collegeBatch: (json['collegeBatch'] ?? def.collegeBatch).toString(),
      skills: (json['skills'] ?? def.skills).toString(),
      resumeUrl: (json['resumeUrl'] ?? def.resumeUrl).toString(),
      uploadedResumeName: (json['uploadedResumeName'] ?? '').toString(),
      githubUrl: (json['githubUrl'] ?? def.githubUrl).toString(),
      linkedinUrl: (json['linkedinUrl'] ?? def.linkedinUrl).toString(),
    );
  }

  List<String> get skillList => skills
      .split(',')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
}

class AppliedInternshipRecord {
  final String id;
  final String role;
  final String company;
  final String applyUrl;
  final String coverLetter;
  final String appliedAtIso;

  const AppliedInternshipRecord({
    required this.id,
    required this.role,
    required this.company,
    required this.applyUrl,
    required this.coverLetter,
    required this.appliedAtIso,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'role': role,
        'company': company,
        'applyUrl': applyUrl,
        'coverLetter': coverLetter,
        'appliedAtIso': appliedAtIso,
      };

  factory AppliedInternshipRecord.fromJson(Map<String, dynamic> json) {
    return AppliedInternshipRecord(
      id: (json['id'] ?? '').toString(),
      role: (json['role'] ?? '').toString(),
      company: (json['company'] ?? '').toString(),
      applyUrl: (json['applyUrl'] ?? '').toString(),
      coverLetter: (json['coverLetter'] ?? '').toString(),
      appliedAtIso: (json['appliedAtIso'] ?? '').toString(),
    );
  }
}

class InternshipAutoApplyService {
  static final InternshipAutoApplyService _instance =
      InternshipAutoApplyService._internal();
  factory InternshipAutoApplyService() => _instance;
  InternshipAutoApplyService._internal();

  static const String _profileKey = 'akshu_applicant_profile_v1';
  static const String _appliedKey = 'akshu_applied_internships_v1';

  final GeminiService _gemini = GeminiService();

  Future<ApplicantProfile> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_profileKey);
    if (raw == null || raw.isEmpty) {
      return ApplicantProfile.defaultProfile();
    }
    try {
      return ApplicantProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return ApplicantProfile.defaultProfile();
    }
  }

  Future<void> saveProfile(ApplicantProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, jsonEncode(profile.toJson()));
  }

  Future<Map<String, AppliedInternshipRecord>> loadAppliedMap() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_appliedKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      final list = jsonDecode(raw) as List;
      final Map<String, AppliedInternshipRecord> map = {};
      for (final item in list) {
        final rec = AppliedInternshipRecord.fromJson(item as Map<String, dynamic>);
        if (rec.id.isNotEmpty) map[rec.id] = rec;
      }
      return map;
    } catch (_) {
      return {};
    }
  }

  Future<void> _saveAppliedMap(Map<String, AppliedInternshipRecord> map) async {
    final prefs = await SharedPreferences.getInstance();
    final list = map.values.map((e) => e.toJson()).toList();
    await prefs.setString(_appliedKey, jsonEncode(list));
  }

  /// Generates a tailored application pitch using Gemini, saves it to the
  /// applied tracker, and copies the full application packet to clipboard.
  Future<AppliedInternshipRecord> autoPrepareAndApply(
    LiveInternshipItem item,
    ApplicantProfile profile,
  ) async {
    final prompt = '''
Write a crisp, high-impact 100-word internship application pitch/cover letter for:
Role: ${item.role}
Company: ${item.company}
Required Skills: ${item.skills}

Applicant Details:
Name: ${profile.fullName}
Batch: ${profile.collegeBatch}
Skills: ${profile.skills}
GitHub: ${profile.githubUrl}
Resume: ${profile.resumeUrl}

Keep it professional, confident, and ready to paste into an application form. No placeholders.
''';

    String pitch;
    try {
      pitch = await _gemini.generateText(
        prompt: prompt,
        systemInstruction:
            'You are an expert career assistant writing concise internship application pitches.',
      );
      if (pitch.trim().isEmpty || pitch.startsWith('Error')) {
        pitch = _fallbackPitch(item, profile);
      }
    } catch (_) {
      pitch = _fallbackPitch(item, profile);
    }

    final packet = '''
$pitch

---
Name: ${profile.fullName}
Email: ${profile.email}
Phone: ${profile.phone}
Batch: ${profile.collegeBatch}
Resume: ${profile.resumeUrl}
GitHub: ${profile.githubUrl}
LinkedIn: ${profile.linkedinUrl}
'''.trim();

    await Clipboard.setData(ClipboardData(text: packet));

    final record = AppliedInternshipRecord(
      id: item.id,
      role: item.role,
      company: item.company,
      applyUrl: item.applyUrl,
      coverLetter: packet,
      appliedAtIso: DateTime.now().toIso8601String(),
    );

    final map = await loadAppliedMap();
    map[item.id] = record;
    await _saveAppliedMap(map);

    return record;
  }

  /// Batch auto-prepares tailored applications for all unapplied items.
  Future<int> autoApplyBatch(
    List<LiveInternshipItem> items,
    ApplicantProfile profile, {
    int maxCount = 5,
  }) async {
    final map = await loadAppliedMap();
    int count = 0;
    for (final item in items) {
      if (map.containsKey(item.id)) continue;
      if (count >= maxCount) break;
      await autoPrepareAndApply(item, profile);
      count++;
    }
    return count;
  }

  /// Extracts full ApplicantProfile from an uploaded PDF or text resume
  /// using Gemini multimodal inlineData (works on compressed PDFs!) + regex fallback.
  Future<ApplicantProfile> extractProfileFromResumeFile(
    Uint8List bytes,
    String fileName,
    ApplicantProfile current,
  ) async {
    final isPdf = fileName.toLowerCase().endsWith('.pdf');
    Map<String, dynamic>? parsed;

    // 1. Try Gemini multimodal extraction (handles compressed PDFs natively)
    try {
      final prompt = '''
Extract the candidate's real details from this resume. Return ONLY valid JSON with these exact keys:
{
  "fullName": "...",
  "email": "...",
  "phone": "...",
  "collegeBatch": "...",
  "skills": "comma separated technical skills",
  "githubUrl": "...",
  "linkedinUrl": "..."
}
If a field is not found in the resume, return an empty string "". Do NOT invent data.
''';
      final List<Map<String, dynamic>> parts = [
        {'text': prompt},
        if (isPdf)
          {
            'inlineData': {
              'mimeType': 'application/pdf',
              'data': base64Encode(bytes),
            }
          }
        else
          {
            'text': utf8.decode(bytes, allowMalformed: true),
          },
      ];

      final url = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/${AppConstants.geminiModel}:generateContent?key=${AppConstants.geminiApiKey}',
      );
      final res = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'contents': [
                {'parts': parts}
              ],
            }),
          )
          .timeout(const Duration(seconds: 20));

      if (res.statusCode == 200) {
        final body = jsonDecode(res.body) as Map<String, dynamic>;
        final rawText = (body['candidates']?[0]?['content']?['parts']?[0]?['text'] ?? '').toString();
        final cleaned = rawText.replaceAll('```json', '').replaceAll('```', '').trim();
        final start = cleaned.indexOf('{');
        final end = cleaned.lastIndexOf('}');
        if (start != -1 && end > start) {
          parsed = jsonDecode(cleaned.substring(start, end + 1)) as Map<String, dynamic>;
        }
      }
    } catch (e) {
      debugPrint('Gemini PDF extraction error: $e');
    }

    // 2. Regex fallback for plain text / uncompressed sections
    final plain = String.fromCharCodes(bytes.where((b) => (b >= 32 && b <= 126) || b == 10));
    final emailMatch = RegExp(r'[\w.+-]+@[\w-]+\.[\w.-]+').firstMatch(plain)?.group(0) ?? '';
    final phoneMatch = RegExp(r'(\+?\d[\d\s\-]{8,14}\d)').firstMatch(plain)?.group(0)?.trim() ?? '';
    final githubMatch = RegExp(r'github\.com/[\w-]+', caseSensitive: false).firstMatch(plain)?.group(0) ?? '';
    final linkedinMatch = RegExp(r'linkedin\.com/in/[\w-]+', caseSensitive: false).firstMatch(plain)?.group(0) ?? '';
    final fallbackSkills = extractSkillsFromResumeText(plain);

    String pick(String? aiVal, String fallback, String prev) {
      final a = (aiVal ?? '').trim();
      if (a.isNotEmpty) return a;
      if (fallback.isNotEmpty) return fallback;
      return prev;
    }

    final updated = ApplicantProfile(
      fullName: pick(parsed?['fullName']?.toString(), '', current.fullName),
      email: pick(parsed?['email']?.toString(), emailMatch, current.email),
      phone: pick(parsed?['phone']?.toString(), phoneMatch, current.phone),
      collegeBatch: pick(parsed?['collegeBatch']?.toString(), '', current.collegeBatch),
      skills: pick(
        parsed?['skills']?.toString(),
        fallbackSkills.isNotEmpty ? fallbackSkills.join(', ') : '',
        current.skills,
      ),
      resumeUrl: current.resumeUrl,
      uploadedResumeName: fileName,
      githubUrl: pick(
        parsed?['githubUrl']?.toString(),
        githubMatch.isNotEmpty ? 'https://$githubMatch' : '',
        current.githubUrl,
      ),
      linkedinUrl: pick(
        parsed?['linkedinUrl']?.toString(),
        linkedinMatch.isNotEmpty ? 'https://$linkedinMatch' : '',
        current.linkedinUrl,
      ),
    );

    await saveProfile(updated);
    return updated;
  }

  /// Extracts known technical skills from uploaded resume text in O(N).
  List<String> extractSkillsFromResumeText(String rawText) {
    const knownSkills = [
      'Java', 'Spring Boot', 'Python', 'Flutter', 'Dart', 'SQL', 'MySQL',
      'PostgreSQL', 'React', 'Node.js', 'JavaScript', 'TypeScript', 'C++',
      'DSA', 'Data Structures', 'Algorithms', 'Git', 'Docker', 'AWS',
      'REST', 'Android', 'Kotlin', 'Firebase', 'MongoDB', 'Machine Learning',
    ];
    final lower = rawText.toLowerCase();
    final found = <String>[];
    for (final skill in knownSkills) {
      if (lower.contains(skill.toLowerCase())) {
        found.add(skill);
      }
    }
    return found;
  }

  String _fallbackPitch(LiveInternshipItem item, ApplicantProfile profile) {
    return 'Dear ${item.company} Hiring Team,\n\n'
        'I am ${profile.fullName} (${profile.collegeBatch}), applying for the ${item.role} position. '
        'With hands-on experience in ${profile.skills}, I am eager to contribute to ${item.company} '
        'and build scalable software solutions. Please find my resume and GitHub linked below.\n\n'
        'Best regards,\n${profile.fullName}';
  }
}
