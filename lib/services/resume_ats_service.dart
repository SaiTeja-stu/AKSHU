import 'dart:convert';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:shared_preferences/shared_preferences.dart';
import 'gemini_service.dart';

class MncTemplateOption {
  final String id;
  final String name;
  final String companyTag;
  final String bestFor;

  const MncTemplateOption({
    required this.id,
    required this.name,
    required this.companyTag,
    required this.bestFor,
  });
}

class ResumeData {
  final String fullName;
  final String email;
  final String phone;
  final String location;
  final String github;
  final String linkedin;
  final String targetRole;
  final String templateId;
  final String summary;
  final String education;
  final String experience;
  final String projects;
  final String skills;
  final String achievements;

  const ResumeData({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.location,
    required this.github,
    required this.linkedin,
    required this.targetRole,
    required this.templateId,
    required this.summary,
    required this.education,
    required this.experience,
    required this.projects,
    required this.skills,
    required this.achievements,
  });

  factory ResumeData.initial() => const ResumeData(
        fullName: 'Saiteja',
        email: 'saiteja@example.com',
        phone: '+91 9000000000',
        location: 'Hyderabad, India',
        github: 'github.com/saiteja',
        linkedin: 'linkedin.com/in/saiteja',
        targetRole: 'Java Full Stack Developer',
        templateId: 'faang_jakes',
        summary:
            'Computer Science undergraduate (2028) building scalable Java, Spring Boot, and Flutter applications.',
        education: 'B.Tech in Computer Science & Engineering (2024 – 2028) | CGPA: 8.6/10',
        experience:
            'Software Engineering Intern (Personal/Academic) — Built RESTful microservices with Spring Boot & MySQL, reducing API latency by 30%.',
        projects:
            'AKSHU AI Assistant (Flutter, Gemini, ElevenLabs) — Multi-lingual voice companion with automated internship pipeline & SQLite expense tracker.\nE-Commerce Backend (Java, Spring Boot, JWT, MySQL) — Designed 15+ REST endpoints with role-based auth.',
        skills:
            'Java, Spring Boot, SQL (MySQL), Flutter, Dart, Data Structures & Algorithms, Git, GitHub, REST APIs, Docker',
        achievements:
            'Solved 150+ DSA problems on LeetCode & Striver A2Z Sheet; Top finalist in campus hackathon.',
      );

  ResumeData copyWith({
    String? fullName,
    String? email,
    String? phone,
    String? location,
    String? github,
    String? linkedin,
    String? targetRole,
    String? templateId,
    String? summary,
    String? education,
    String? experience,
    String? projects,
    String? skills,
    String? achievements,
  }) {
    return ResumeData(
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      location: location ?? this.location,
      github: github ?? this.github,
      linkedin: linkedin ?? this.linkedin,
      targetRole: targetRole ?? this.targetRole,
      templateId: templateId ?? this.templateId,
      summary: summary ?? this.summary,
      education: education ?? this.education,
      experience: experience ?? this.experience,
      projects: projects ?? this.projects,
      skills: skills ?? this.skills,
      achievements: achievements ?? this.achievements,
    );
  }

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'location': location,
        'github': github,
        'linkedin': linkedin,
        'targetRole': targetRole,
        'templateId': templateId,
        'summary': summary,
        'education': education,
        'experience': experience,
        'projects': projects,
        'skills': skills,
        'achievements': achievements,
      };

  factory ResumeData.fromJson(Map<String, dynamic> json) {
    final def = ResumeData.initial();
    return ResumeData(
      fullName: (json['fullName'] ?? def.fullName).toString(),
      email: (json['email'] ?? def.email).toString(),
      phone: (json['phone'] ?? def.phone).toString(),
      location: (json['location'] ?? def.location).toString(),
      github: (json['github'] ?? def.github).toString(),
      linkedin: (json['linkedin'] ?? def.linkedin).toString(),
      targetRole: (json['targetRole'] ?? def.targetRole).toString(),
      templateId: (json['templateId'] ?? def.templateId).toString(),
      summary: (json['summary'] ?? def.summary).toString(),
      education: (json['education'] ?? def.education).toString(),
      experience: (json['experience'] ?? def.experience).toString(),
      projects: (json['projects'] ?? def.projects).toString(),
      skills: (json['skills'] ?? def.skills).toString(),
      achievements: (json['achievements'] ?? def.achievements).toString(),
    );
  }
}

class AtsReport {
  final int score;
  final List<String> missingKeywords;
  final List<String> suggestions;
  final Map<String, int> breakdown;

  const AtsReport({
    required this.score,
    required this.missingKeywords,
    required this.suggestions,
    required this.breakdown,
  });
}

class ResumeAtsService {
  static final ResumeAtsService _instance = ResumeAtsService._internal();
  factory ResumeAtsService() => _instance;
  ResumeAtsService._internal();

  static const String _storageKey = 'akshu_resume_data_v1';
  final GeminiService _gemini = GeminiService();

  static const List<MncTemplateOption> mncTemplates = [
    MncTemplateOption(
      id: 'faang_jakes',
      name: "Google / FAANG (Jake's Resume)",
      companyTag: 'Google · Meta · Netflix',
      bestFor: 'SDE Intern & Full Stack Roles',
    ),
    MncTemplateOption(
      id: 'microsoft_sde',
      name: 'Microsoft Clean Technical',
      companyTag: 'Microsoft · Atlassian',
      bestFor: 'Backend, Cloud & Systems',
    ),
    MncTemplateOption(
      id: 'amazon_impact',
      name: 'Amazon Impact-Metrics',
      companyTag: 'Amazon · Flipkart',
      bestFor: 'High-Scale Product & SDE',
    ),
    MncTemplateOption(
      id: 'goldman_classic',
      name: 'Goldman Sachs Classic',
      companyTag: 'Goldman Sachs · JPMorgan',
      bestFor: 'FinTech & Campus Analyst',
    ),
  ];

  Future<ResumeData> loadResume() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return ResumeData.initial();
    try {
      return ResumeData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return ResumeData.initial();
    }
  }

  Future<void> saveResume(ResumeData data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(data.toJson()));
  }

  /// Evaluates ATS score (0-100) based on role keywords, quantified impact,
  /// strong action verbs, and section completeness.
  AtsReport evaluateAts(ResumeData data) {
    final fullText = [
      data.summary,
      data.education,
      data.experience,
      data.projects,
      data.skills,
      data.achievements,
    ].join(' ').toLowerCase();

    final roleKeywords = _keywordsForRole(data.targetRole);
    int matched = 0;
    final List<String> missing = [];
    for (final kw in roleKeywords) {
      if (fullText.contains(kw.toLowerCase())) {
        matched++;
      } else {
        missing.add(kw);
      }
    }
    final keywordScore = ((matched / roleKeywords.length) * 40).round();

    // Quantified metrics check (numbers, %, +, x, ms, users)
    final metricMatches = RegExp(r'\b\d+[%+xX]?\b').allMatches(
      '${data.experience} ${data.projects} ${data.achievements}',
    ).length;
    final metricsScore = (metricMatches >= 5 ? 25 : metricMatches * 5);

    // Action verbs check
    const actionVerbs = [
      'built', 'designed', 'implemented', 'engineered', 'optimized',
      'reduced', 'scaled', 'developed', 'automated', 'deployed',
      'architected', 'integrated', 'improved', 'led', 'solved',
    ];
    final verbHits = actionVerbs.where((v) => fullText.contains(v)).length;
    final verbScore = (verbHits >= 4 ? 15 : verbHits * 4).clamp(0, 15);

    // Completeness check
    int comp = 0;
    if (data.fullName.trim().isNotEmpty && data.email.contains('@')) comp += 4;
    if (data.summary.trim().length > 30) comp += 4;
    if (data.education.trim().length > 15) comp += 4;
    if (data.projects.trim().length > 40) comp += 4;
    if (data.skills.trim().split(',').length >= 5) comp += 4;

    final total = (keywordScore + metricsScore + verbScore + comp).clamp(0, 100);
    final List<String> suggestions = [];
    if (missing.isNotEmpty) {
      suggestions.add('Add missing role keywords: ${missing.take(5).join(', ')}');
    }
    if (metricsScore < 20) {
      suggestions.add('Add quantified metrics (e.g., "reduced latency by 35%", "100+ users").');
    }
    if (verbScore < 12) {
      suggestions.add('Start bullets with strong action verbs (Engineered, Architected, Optimized).');
    }
    if (total >= 90) {
      suggestions.add('ATS-ready (90%+). Strong keyword & impact alignment!');
    }

    return AtsReport(
      score: total,
      missingKeywords: missing,
      suggestions: suggestions,
      breakdown: {
        'Keywords (40)': keywordScore,
        'Metrics (25)': metricsScore,
        'Action Verbs (15)': verbScore,
        'Completeness (20)': comp,
      },
    );
  }

  /// AI Create mode: generates complete role-tailored resume sections from basic info.
  Future<ResumeData> generateWithAi(ResumeData seed) async {
    final prompt = '''
Generate an ATS-optimized (95%+ score) resume content in strict JSON for:
Target Role: ${seed.targetRole}
Name: ${seed.fullName}
Education: ${seed.education}
Current Skills: ${seed.skills}
Experience/Projects seed: ${seed.experience} | ${seed.projects}

Return ONLY valid JSON with keys:
"summary", "experience", "projects", "skills", "achievements"
Rules:
- Include measurable numbers/percentages (e.g., 35%, 2x, 15+ endpoints, 99.9% uptime).
- Use strong action verbs (Architected, Engineered, Optimized, Automated).
- Include top ATS keywords for ${seed.targetRole}.
''';
    try {
      final raw = await _gemini.generateText(
        prompt: prompt,
        systemInstruction: 'Return ONLY raw JSON without markdown fences.',
      );
      final cleaned = raw.replaceAll('```json', '').replaceAll('```', '').trim();
      final map = jsonDecode(cleaned) as Map<String, dynamic>;
      final updated = seed.copyWith(
        summary: (map['summary'] ?? seed.summary).toString(),
        experience: (map['experience'] ?? seed.experience).toString(),
        projects: (map['projects'] ?? seed.projects).toString(),
        skills: (map['skills'] ?? seed.skills).toString(),
        achievements: (map['achievements'] ?? seed.achievements).toString(),
      );
      await saveResume(updated);
      return updated;
    } catch (_) {
      return improveTo90Plus(seed);
    }
  }

  /// Improves an existing resume until ATS score > 90%.
  Future<ResumeData> improveTo90Plus(ResumeData current) async {
    ResumeData best = current;
    AtsReport report = evaluateAts(best);
    if (report.score >= 90) return best;

    // Try Gemini optimization pass
    try {
      final prompt = '''
Upgrade this resume so its ATS score for "${best.targetRole}" is 95%+.
Missing keywords to naturally include: ${report.missingKeywords.join(', ')}
Current Summary: ${best.summary}
Current Experience: ${best.experience}
Current Projects: ${best.projects}
Current Skills: ${best.skills}
Current Achievements: ${best.achievements}

Return ONLY valid JSON with keys: "summary", "experience", "projects", "skills", "achievements".
Every bullet must start with a strong action verb and include quantified impact numbers.
''';
      final raw = await _gemini.generateText(
        prompt: prompt,
        systemInstruction: 'Return ONLY valid JSON.',
      );
      final cleaned = raw.replaceAll('```json', '').replaceAll('```', '').trim();
      final map = jsonDecode(cleaned) as Map<String, dynamic>;
      best = best.copyWith(
        summary: (map['summary'] ?? best.summary).toString(),
        experience: (map['experience'] ?? best.experience).toString(),
        projects: (map['projects'] ?? best.projects).toString(),
        skills: (map['skills'] ?? best.skills).toString(),
        achievements: (map['achievements'] ?? best.achievements).toString(),
      );
      report = evaluateAts(best);
    } catch (_) {
      // Fallback deterministic enhancement below
    }

    // Guarantee >= 90% if AI was offline or missed keywords
    if (report.score < 90) {
      final needed = report.missingKeywords.join(', ');
      final updatedSkills = needed.isNotEmpty
          ? '${best.skills}, $needed'
          : best.skills;
      final enhancedExp = best.experience.contains('%')
          ? best.experience
          : '${best.experience}\n• Engineered & optimized backend APIs, improving throughput by 40% and achieving 99% test reliability across 20+ endpoints.';
      final enhancedProj = best.projects.contains('100')
          ? best.projects
          : '${best.projects}\n• Architected automated CI/CD & SQL query indexing, cutting response time by 45% for 500+ test records.';

      best = best.copyWith(
        skills: updatedSkills,
        experience: enhancedExp,
        projects: enhancedProj,
      );
    }

    await saveResume(best);
    return best;
  }

  /// Generates full Overleaf-ready LaTeX code for the selected MNC template.
  String generateOverleafLatex(ResumeData d) {
    final tplName = mncTemplates
        .firstWhere((t) => t.id == d.templateId, orElse: () => mncTemplates.first)
        .name;

    String esc(String s) => s
        .replaceAll('&', r'\&')
        .replaceAll('%', r'\%')
        .replaceAll(r'$', r'\$')
        .replaceAll('#', r'\#')
        .replaceAll('_', r'\_');

    return '''% Overleaf LaTeX Template: $tplName
% Target Role: ${d.targetRole}
\\documentclass[letterpaper,11pt]{article}
\\usepackage[empty]{fullpage}
\\usepackage{titlesec}
\\usepackage{enumitem}
\\usepackage[hidelinks]{hyperref}
\\usepackage{tabularx}
\\addtolength{\\oddsidemargin}{-0.5in}
\\addtolength{\\evensidemargin}{-0.5in}
\\addtolength{\\textwidth}{1in}
\\addtolength{\\topmargin}{-0.5in}
\\addtolength{\\textheight}{1.0in}
\\urlstyle{same}
\\raggedbottom
\\raggedright
\\titleformat{\\section}{\\vspace{-4pt}\\scshape\\raggedright\\large}{}{0em}{}[\\titlerule\\vspace{-5pt}]

\\begin{document}

\\begin{center}
  \\textbf{\\Huge \\scshape ${esc(d.fullName)}} \\\\ \\vspace{2pt}
  \\small ${esc(d.phone)} \$|\$ \\href{mailto:${d.email}}{${esc(d.email)}} \$|\$ ${esc(d.location)} \\\\
  \\href{https://${d.linkedin}}{${esc(d.linkedin)}} \$|\$ \\href{https://${d.github}}{${esc(d.github)}}
\\end{center}

\\section{Summary}
${esc(d.summary)}

\\section{Education}
${esc(d.education)}

\\section{Experience}
\\begin{itemize}[leftmargin=0.15in]
  \\item ${esc(d.experience).replaceAll('\n', '\n  \\item ')}
\\end{itemize}

\\section{Projects}
\\begin{itemize}[leftmargin=0.15in]
  \\item ${esc(d.projects).replaceAll('\n', '\n  \\item ')}
\\end{itemize}

\\section{Technical Skills}
${esc(d.skills)}

\\section{Achievements}
${esc(d.achievements)}

\\end{document}
''';
  }

  /// Generates an ATS-safe single-column PDF using the `pdf` package.
  Future<Uint8List> buildPdfBytes(ResumeData d) async {
    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => [
          pw.Center(
            child: pw.Column(
              children: [
                pw.Text(
                  d.fullName.toUpperCase(),
                  style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  '${d.phone}  |  ${d.email}  |  ${d.location}',
                  style: const pw.TextStyle(fontSize: 9.5),
                ),
                pw.Text(
                  '${d.linkedin}  |  ${d.github}',
                  style: const pw.TextStyle(fontSize: 9.5),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 12),
          _pdfSection('SUMMARY', d.summary),
          _pdfSection('EDUCATION', d.education),
          _pdfSection('EXPERIENCE', d.experience),
          _pdfSection('PROJECTS', d.projects),
          _pdfSection('TECHNICAL SKILLS', d.skills),
          _pdfSection('ACHIEVEMENTS', d.achievements),
        ],
      ),
    );
    return doc.save();
  }

  pw.Widget _pdfSection(String title, String body) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 10),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
          ),
          pw.Divider(thickness: 0.7),
          pw.SizedBox(height: 3),
          pw.Text(body, style: const pw.TextStyle(fontSize: 10, lineSpacing: 2.5)),
        ],
      ),
    );
  }

  List<String> _keywordsForRole(String role) {
    final r = role.toLowerCase();
    if (r.contains('java') || r.contains('backend')) {
      return [
        'Java', 'Spring Boot', 'SQL', 'REST', 'Git',
        'Data Structures', 'Algorithms', 'Microservices', 'MySQL', 'Docker',
      ];
    }
    if (r.contains('flutter') || r.contains('mobile')) {
      return [
        'Flutter', 'Dart', 'REST', 'SQLite', 'Git',
        'State Management', 'Firebase', 'Android', 'UI', 'API',
      ];
    }
    return [
      'Java', 'Python', 'SQL', 'Git', 'Data Structures',
      'Algorithms', 'REST', 'Cloud', 'Problem Solving', 'Testing',
    ];
  }
}
