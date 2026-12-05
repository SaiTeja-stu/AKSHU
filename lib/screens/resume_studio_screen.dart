import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart';
import '../services/resume_ats_service.dart';
import '../theme/akshu_theme.dart';
import '../widgets/neu_clay_widgets.dart';

class ResumeStudioScreen extends StatefulWidget {
  const ResumeStudioScreen({super.key});

  @override
  State<ResumeStudioScreen> createState() => _ResumeStudioScreenState();
}

class _ResumeStudioScreenState extends State<ResumeStudioScreen> {
  final ResumeAtsService _service = ResumeAtsService();
  ResumeData _data = ResumeData.initial();
  late AtsReport _report;
  bool _isLoading = true;
  bool _isAiWorking = false;
  bool _isAiMode = false;

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _githubCtrl = TextEditingController();
  final _linkedinCtrl = TextEditingController();
  final _roleCtrl = TextEditingController();
  final _summaryCtrl = TextEditingController();
  final _eduCtrl = TextEditingController();
  final _expCtrl = TextEditingController();
  final _projCtrl = TextEditingController();
  final _skillsCtrl = TextEditingController();
  final _achCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _report = _service.evaluateAts(_data);
    _load();
  }

  Future<void> _load() async {
    final loaded = await _service.loadResume();
    if (!mounted) return;
    _applyData(loaded);
    setState(() => _isLoading = false);
  }

  void _applyData(ResumeData d) {
    _data = d;
    _nameCtrl.text = d.fullName;
    _emailCtrl.text = d.email;
    _phoneCtrl.text = d.phone;
    _locationCtrl.text = d.location;
    _githubCtrl.text = d.github;
    _linkedinCtrl.text = d.linkedin;
    _roleCtrl.text = d.targetRole;
    _summaryCtrl.text = d.summary;
    _eduCtrl.text = d.education;
    _expCtrl.text = d.experience;
    _projCtrl.text = d.projects;
    _skillsCtrl.text = d.skills;
    _achCtrl.text = d.achievements;
    _report = _service.evaluateAts(d);
  }

  ResumeData _collectFromControllers() {
    return _data.copyWith(
      fullName: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      location: _locationCtrl.text.trim(),
      github: _githubCtrl.text.trim(),
      linkedin: _linkedinCtrl.text.trim(),
      targetRole: _roleCtrl.text.trim(),
      summary: _summaryCtrl.text.trim(),
      education: _eduCtrl.text.trim(),
      experience: _expCtrl.text.trim(),
      projects: _projCtrl.text.trim(),
      skills: _skillsCtrl.text.trim(),
      achievements: _achCtrl.text.trim(),
    );
  }

  Future<void> _recheckAts() async {
    final current = _collectFromControllers();
    await _service.saveResume(current);
    if (!mounted) return;
    setState(() {
      _data = current;
      _report = _service.evaluateAts(current);
    });
  }

  Future<void> _runAiCreate() async {
    setState(() => _isAiWorking = true);
    final seed = _collectFromControllers();
    final generated = await _service.generateWithAi(seed);
    if (!mounted) return;
    setState(() {
      _applyData(generated);
      _isAiWorking = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('AI generated resume — ATS Score: ${_report.score}%')),
    );
  }

  Future<void> _boostTo90Plus() async {
    setState(() => _isAiWorking = true);
    final current = _collectFromControllers();
    final improved = await _service.improveTo90Plus(current);
    if (!mounted) return;
    setState(() {
      _applyData(improved);
      _isAiWorking = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('⚡ Resume optimized! New ATS Score: ${_report.score}%'),
        backgroundColor: AkshuColors.secondary,
      ),
    );
  }

  Future<void> _importFile() async {
    final res = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['txt', 'tex', 'md', 'pdf'],
    );
    if (res == null || res.files.single.path == null) return;
    final file = File(res.files.single.path!);
    if (file.path.toLowerCase().endsWith('.pdf')) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('PDF selected! Paste key bullets or tap AI Create to optimize to 90%+.'),
        ),
      );
      return;
    }
    final content = await file.readAsString();
    if (!mounted) return;
    setState(() {
      _expCtrl.text = content.length > 800 ? content.substring(0, 800) : content;
    });
    await _recheckAts();
  }

  void _showOverleafModal() {
    final current = _collectFromControllers();
    final latex = _service.generateOverleafLatex(current);
    showModalBottomSheet(
      context: context,
      backgroundColor: AkshuColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Overleaf LaTeX Code (MNC ATS Template)',
              style: TextStyle(
                color: AkshuColors.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              height: 280,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AkshuColors.bg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: SingleChildScrollView(
                child: SelectableText(
                  latex,
                  style: TextStyle(
                    color: AkshuColors.secondary,
                    fontFamily: 'monospace',
                    fontSize: 11,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ClayButton(
                label: 'Copy Overleaf LaTeX Code',
                icon: Icons.copy,
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: latex));
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Overleaf LaTeX copied! Paste into overleaf.com')),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _exportPdf() async {
    final current = _collectFromControllers();
    final bytes = await _service.buildPdfBytes(current);
    await Printing.layoutPdf(onLayout: (_) async => bytes);
  }

  @override
  void dispose() {
    for (final c in [
      _nameCtrl, _emailCtrl, _phoneCtrl, _locationCtrl, _githubCtrl,
      _linkedinCtrl, _roleCtrl, _summaryCtrl, _eduCtrl, _expCtrl,
      _projCtrl, _skillsCtrl, _achCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scoreColor = _report.score >= 90
        ? AkshuColors.secondary
        : (_report.score >= 70 ? AkshuColors.gold : AkshuColors.warm);

    return Scaffold(
      backgroundColor: AkshuColors.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: AkshuColors.textPrimary),
        title: Text(
          'AI Resume Studio',
          style: TextStyle(
            color: AkshuColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Import Resume',
            icon: Icon(Icons.upload_file, color: AkshuColors.textPrimary),
            onPressed: _importFile,
          ),
          IconButton(
            tooltip: 'Overleaf LaTeX',
            icon: const Icon(Icons.code, color: AkshuColors.secondary),
            onPressed: _showOverleafModal,
          ),
          IconButton(
            tooltip: 'Export PDF',
            icon: const Icon(Icons.picture_as_pdf, color: AkshuColors.primary),
            onPressed: _exportPdf,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. ATS Score Card
                  ClayCard(
                    accentColor: scoreColor,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'ATS Compatibility Score',
                                  style: TextStyle(
                                    color: AkshuColors.textMuted,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${_report.score}%',
                                  style: TextStyle(
                                    color: scoreColor,
                                    fontSize: 34,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                            ClayButton(
                              label: _report.score >= 90 ? '90%+ Ready ✓' : '⚡ Boost to 90%+',
                              color: _report.score >= 90
                                  ? AkshuColors.secondary
                                  : AkshuColors.primary,
                              isLoading: _isAiWorking,
                              onPressed: _boostTo90Plus,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: _report.breakdown.entries.map((e) {
                            return NeuContainer(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              borderRadius: 12,
                              child: Text(
                                '${e.key}: ${e.value}',
                                style: TextStyle(
                                  color: AkshuColors.textPrimary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        if (_report.suggestions.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Text(
                            _report.suggestions.first,
                            style: TextStyle(color: AkshuColors.textMuted, fontSize: 12),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 2. 2-Mode Switcher: Manual vs AI Create
                  NeuContainer(
                    padding: const EdgeInsets.all(6),
                    borderRadius: 18,
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _isAiMode = false),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: !_isAiMode ? AkshuColors.primary : Colors.transparent,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Center(
                                child: Text(
                                  'Manual Create / Edit',
                                  style: TextStyle(
                                    color: !_isAiMode ? Colors.white : AkshuColors.textMuted,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _isAiMode = true),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: _isAiMode ? AkshuColors.primary : Colors.transparent,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Center(
                                child: Text(
                                  '✨ AI Create Resume',
                                  style: TextStyle(
                                    color: _isAiMode ? Colors.white : AkshuColors.textMuted,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 3. MNC-Selected Templates
                  Text(
                    'MNC-Selected Overleaf Templates',
                    style: TextStyle(
                      color: AkshuColors.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 92,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: ResumeAtsService.mncTemplates.length,
                      itemBuilder: (ctx, i) {
                        final tpl = ResumeAtsService.mncTemplates[i];
                        final selected = _data.templateId == tpl.id;
                        return Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: SizedBox(
                            width: 210,
                            child: ClayCard(
                              accentColor: selected ? AkshuColors.secondary : AkshuColors.primary,
                              padding: const EdgeInsets.all(12),
                              onTap: () => setState(() => _data = _data.copyWith(templateId: tpl.id)),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    tpl.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: AkshuColors.textPrimary,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    tpl.companyTag,
                                    style: const TextStyle(
                                      color: AkshuColors.secondary,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    tpl.bestFor,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(color: AkshuColors.textMuted, fontSize: 10),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  if (_isAiMode)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: SizedBox(
                        width: double.infinity,
                        child: ClayButton(
                          label: '✨ Generate Role-Tailored Resume with AI',
                          icon: Icons.auto_awesome,
                          isLoading: _isAiWorking,
                          onPressed: _runAiCreate,
                        ),
                      ),
                    ),

                  // 4. Resume Fields
                  _field('Target Role (for ATS & MNC Template)', _roleCtrl),
                  _field('Full Name', _nameCtrl),
                  _field('Email', _emailCtrl),
                  _field('Phone', _phoneCtrl),
                  _field('Location', _locationCtrl),
                  _field('GitHub URL', _githubCtrl),
                  _field('LinkedIn URL', _linkedinCtrl),
                  _field('Professional Summary', _summaryCtrl, maxLines: 3),
                  _field('Education', _eduCtrl, maxLines: 2),
                  _field('Experience / Internships', _expCtrl, maxLines: 4),
                  _field('Projects', _projCtrl, maxLines: 4),
                  _field('Technical Skills (comma separated)', _skillsCtrl, maxLines: 2),
                  _field('Achievements', _achCtrl, maxLines: 2),

                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ClayButton(
                          label: 'Save & Check ATS',
                          icon: Icons.analytics_outlined,
                          onPressed: _recheckAts,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ClayButton(
                          label: 'Overleaf LaTeX',
                          icon: Icons.code,
                          color: AkshuColors.secondary,
                          textColor: Colors.black,
                          onPressed: _showOverleafModal,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: NeuContainer(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        borderRadius: 16,
        child: TextField(
          controller: ctrl,
          maxLines: maxLines,
          style: TextStyle(color: AkshuColors.textPrimary, fontSize: 13),
          decoration: InputDecoration(
            labelText: label,
            labelStyle: TextStyle(color: AkshuColors.textMuted, fontSize: 12),
            border: InputBorder.none,
          ),
        ),
      ),
    );
  }
}
