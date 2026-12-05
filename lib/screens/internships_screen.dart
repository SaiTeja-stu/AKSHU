import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/akshu_theme.dart';
import '../widgets/mnc_ui.dart';
import '../services/speech_service.dart';
import '../services/system_service.dart';
import '../services/public_apis_service.dart';
import '../services/internship_auto_apply_service.dart';

class InternshipsScreen extends StatefulWidget {
  const InternshipsScreen({super.key});

  @override
  State<InternshipsScreen> createState() => _InternshipsScreenState();
}

class _InternshipsScreenState extends State<InternshipsScreen> {
  final PublicApisService _publicApis = PublicApisService();
  final InternshipAutoApplyService _autoApply = InternshipAutoApplyService();

  final List<LiveInternshipItem> _campus2028 = const [
    LiveInternshipItem(
      id: 'campus_google_2028',
      role: 'Software Engineering Intern 2028',
      company: 'Google',
      type: 'Summer Internship / AI & Systems',
      stipend: '₹1,20,000 / month',
      eligibility: 'B.Tech 2028 Graduates (CSE/IT/ECE)',
      skills: 'C++, Java, Python, Data Structures & Algorithms',
      deadline: 'Open for 2028 Batch',
      status: 'Verified & Active',
      applyUrl: 'https://www.google.com/about/careers/applications/students/',
      source: 'Campus 2028',
    ),
    LiveInternshipItem(
      id: 'campus_microsoft_2028',
      role: 'Microsoft Engage 2028 Mentorship',
      company: 'Microsoft',
      type: 'Mentorship & Direct Pre-Placement Offer',
      stipend: '₹1,00,000 / month on conversion',
      eligibility: 'B.Tech 3rd Year / 2028 Batch',
      skills: 'Full Stack, Azure, Machine Learning Basics',
      deadline: 'Apply within 14 days',
      status: 'Verified & Active',
      applyUrl: 'https://careers.microsoft.com/v2/global/en/students',
      source: 'Campus 2028',
    ),
    LiveInternshipItem(
      id: 'campus_amazon_2028',
      role: 'SDE Intern 2028 (Amazon WOW)',
      company: 'Amazon',
      type: 'Campus Placement Drive',
      stipend: '₹80,000 / month',
      eligibility: '2028 Graduation Batch',
      skills: 'OOPs, System Design Basics, Java / Python',
      deadline: 'Active',
      status: 'Verified & Active',
      applyUrl: 'https://www.amazon.jobs/en/teams/internships-for-students',
      source: 'Campus 2028',
    ),
    LiveInternshipItem(
      id: 'campus_infosys_2028',
      role: 'Infosys Springboard AI & Cloud Intern',
      company: 'Infosys',
      type: 'Virtual Internship + Campus Fast-Track',
      stipend: 'Certificate + Placement Interview Direct Entry',
      eligibility: 'All Engineering Students (2028)',
      skills: 'Cloud Computing, SpringBoot, AI Fundamentals',
      deadline: 'Rolling Admissions',
      status: 'Verified & Active',
      applyUrl: 'https://infyspringboard.onwingspan.com/',
      source: 'Campus 2028',
    ),
  ];

  List<LiveInternshipItem> _liveItems = [];
  Map<String, AppliedInternshipRecord> _appliedMap = {};
  ApplicantProfile _profile = ApplicantProfile.defaultProfile();
  bool _isLoading = true;
  bool _isBatchApplying = false;
  String? _applyingId;
  String _selectedFilter = 'Latest';
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    setState(() => _isLoading = true);
    final profile = await _autoApply.loadProfile();
    final applied = await _autoApply.loadAppliedMap();
    final live = await _publicApis.fetchLiveInternships(
      query: _searchCtrl.text.trim().isNotEmpty ? _searchCtrl.text.trim() : 'software',
      resumeSkills: profile.skillList,
    );
    if (!mounted) return;
    setState(() {
      _profile = profile;
      _appliedMap = applied;
      _liveItems = live;
      _isLoading = false;
    });
  }

  Future<void> _uploadResume() async {
    final res = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'txt', 'md', 'tex'],
    );
    if (res == null || res.files.single.path == null) return;

    setState(() => _isLoading = true);
    final file = File(res.files.single.path!);
    final fileName = res.files.single.name;
    final bytes = await file.readAsBytes();

    final updated = await _autoApply.extractProfileFromResumeFile(
      bytes,
      fileName,
      _profile,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Extracted ${updated.fullName} (${updated.email}) · Skills: ${updated.skillList.take(4).join(', ')}',
        ),
        backgroundColor: AkshuColors.secondary,
      ),
    );
    await _initData();
  }

  List<LiveInternshipItem> get _filteredItems {
    final scoredCampus = _campus2028
        .map((c) => c.copyWith(matchScore: PublicApisService.computeMatchScore(c, _profile.skillList)))
        .where((c) => _profile.skillList.isEmpty || c.matchScore > 0)
        .toList();
    final all = [..._liveItems, ...scoredCampus];
    all.sort((a, b) {
      final scoreCmp = b.matchScore.compareTo(a.matchScore);
      if (scoreCmp != 0) return scoreCmp;
      final aT = a.postedAt?.millisecondsSinceEpoch ?? 0;
      final bT = b.postedAt?.millisecondsSinceEpoch ?? 0;
      return bT.compareTo(aT);
    });

    switch (_selectedFilter) {
      case 'Latest':
        return _liveItems.isNotEmpty ? _liveItems : all;
      case 'Unstop':
        return _liveItems.where((e) => e.source == 'Unstop').toList();
      case 'Campus 2028':
        return scoredCampus;
      case 'Applied':
        return all.where((e) => _appliedMap.containsKey(e.id)).toList();
      default:
        return all;
    }
  }

  Future<void> _handleAutoApply(LiveInternshipItem item) async {
    setState(() => _applyingId = item.id);
    final record = await _autoApply.autoPrepareAndApply(item, _profile);
    final updated = await _autoApply.loadAppliedMap();
    if (!mounted) return;
    setState(() {
      _appliedMap = updated;
      _applyingId = null;
    });

    SpeechService().speak(
      'Application prepared and copied for ${item.company}.',
      forcedLanguage: 'en-IN',
    );

    _showAppliedSheet(item, record);
  }

  Future<void> _handleBatchAutoApply() async {
    setState(() => _isBatchApplying = true);
    final count = await _autoApply.autoApplyBatch(_filteredItems, _profile, maxCount: 5);
    final updated = await _autoApply.loadAppliedMap();
    if (!mounted) return;
    setState(() {
      _appliedMap = updated;
      _isBatchApplying = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          count > 0
              ? 'Auto-prepared $count tailored internship applications!'
              : 'All visible internships are already prepared.',
        ),
        backgroundColor: AkshuColors.secondary,
      ),
    );
  }

  void _showAppliedSheet(LiveInternshipItem item, AppliedInternshipRecord record) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AkshuColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.check_circle, color: AkshuColors.secondary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Ready to Submit — ${item.company}',
                    style: TextStyle(
                      color: AkshuColors.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Tailored AI pitch + your profile has been copied to clipboard:',
              style: TextStyle(color: AkshuColors.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 10),
            Container(
              constraints: const BoxConstraints(maxHeight: 220),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AkshuColors.bg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AkshuColors.border),
              ),
              child: SingleChildScrollView(
                child: Text(
                  record.coverLetter,
                  style: TextStyle(color: AkshuColors.textPrimary, fontSize: 12, height: 1.4),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SelectableText(
              'Portal: ${item.applyUrl}',
              style: const TextStyle(color: AkshuColors.secondary, fontSize: 12),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: MncButton(
                    outlined: true,
                    icon: Icons.copy,
                    label: 'Copy Pitch',
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: record.coverLetter));
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Pitch copied to clipboard!')),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: MncButton(
                    icon: Icons.open_in_new_rounded,
                    label: 'Open Portal & Apply',
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: record.coverLetter));
                      await SystemService.openUrl(item.applyUrl);
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showProfileDialog() {
    final nameCtrl = TextEditingController(text: _profile.fullName);
    final emailCtrl = TextEditingController(text: _profile.email);
    final phoneCtrl = TextEditingController(text: _profile.phone);
    final batchCtrl = TextEditingController(text: _profile.collegeBatch);
    final skillsCtrl = TextEditingController(text: _profile.skills);
    final resumeCtrl = TextEditingController(text: _profile.resumeUrl);
    final githubCtrl = TextEditingController(text: _profile.githubUrl);
    final linkedinCtrl = TextEditingController(text: _profile.linkedinUrl);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AkshuColors.surface,
        title: Text('Applicant Profile', style: TextStyle(color: AkshuColors.textPrimary)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _profileField('Full Name', nameCtrl),
              _profileField('Email', emailCtrl),
              _profileField('Phone', phoneCtrl),
              _profileField('College & Batch', batchCtrl),
              _profileField('Skills (comma separated)', skillsCtrl),
              _profileField('Resume Link', resumeCtrl),
              _profileField('GitHub URL', githubCtrl),
              _profileField('LinkedIn URL', linkedinCtrl),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: TextStyle(color: AkshuColors.textMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AkshuColors.primary),
            onPressed: () async {
              final updated = ApplicantProfile(
                fullName: nameCtrl.text.trim(),
                email: emailCtrl.text.trim(),
                phone: phoneCtrl.text.trim(),
                collegeBatch: batchCtrl.text.trim(),
                skills: skillsCtrl.text.trim(),
                resumeUrl: resumeCtrl.text.trim(),
                uploadedResumeName: _profile.uploadedResumeName,
                githubUrl: githubCtrl.text.trim(),
                linkedinUrl: linkedinCtrl.text.trim(),
              );
              await _autoApply.saveProfile(updated);
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              if (!mounted) return;
              await _initData();
            },
            child: const Text('Save & Match', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _profileField(String label, TextEditingController ctrl) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: ctrl,
        style: TextStyle(color: AkshuColors.textPrimary, fontSize: 13),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: AkshuColors.textMuted, fontSize: 12),
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: AkshuColors.border),
          ),
        ),
      ),
    );
  }

  Widget _portalChip(String name, Color color, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color.withValues(alpha: 0.35)),
          ),
          child: Row(
            children: [
              Icon(Icons.open_in_new_rounded, size: 13, color: color),
              const SizedBox(width: 5),
              Text(
                name,
                style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openPortalSearch(String platform) async {
    final rawQuery = _searchCtrl.text.trim().isNotEmpty
        ? _searchCtrl.text.trim()
        : (_profile.skillList.isNotEmpty ? _profile.skillList.take(2).join(' ') : 'software');
    final slug = rawQuery.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-');
    final encoded = Uri.encodeQueryComponent(rawQuery);

    late final String url;
    switch (platform) {
      case 'internshala':
        url = 'https://internshala.com/internships/$slug-internship/';
        break;
      case 'naukri':
        url = 'https://www.naukri.com/$slug-internship-jobs-in-india';
        break;
      case 'unstop':
        url = 'https://unstop.com/internships?search=$encoded';
        break;
      default:
        url = 'https://www.linkedin.com/jobs/search/?keywords=$encoded%20intern&location=India';
    }

    final pitch = 'Hi Hiring Team,\nI am ${_profile.fullName} (${_profile.collegeBatch}) with skills in ${_profile.skills}. '
        'Resume: ${_profile.resumeUrl} | GitHub: ${_profile.githubUrl}';
    await Clipboard.setData(ClipboardData(text: pitch));
    await SystemService.openUrl(url);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Opening $platform for "$rawQuery" (pitch copied!)')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredItems;
    final hasResume = _profile.uploadedResumeName.isNotEmpty;

    return Scaffold(
      backgroundColor: AkshuColors.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: AkshuColors.textPrimary),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Latest Internships",
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18, color: AkshuColors.textPrimary),
            ),
            Text(
              "Resume-Matched · ${_appliedMap.length} Applied",
              style: TextStyle(fontSize: 11, color: AkshuColors.textMuted),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Upload Resume',
            icon: const Icon(Icons.upload_file_outlined, color: AkshuColors.primary),
            onPressed: _uploadResume,
          ),
          IconButton(
            tooltip: 'Edit Profile & Skills',
            icon: Icon(Icons.person_outline, color: AkshuColors.textPrimary),
            onPressed: _showProfileDialog,
          ),
          IconButton(
            tooltip: 'Refresh Latest',
            icon: const Icon(Icons.refresh, color: AkshuColors.secondary),
            onPressed: _initData,
          ),
        ],
      ),
      body: Column(
        children: [
          // Resume Match Banner
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: MncCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              onTap: _uploadResume,
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: (hasResume ? AkshuColors.secondary : AkshuColors.primary)
                          .withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      hasResume ? Icons.check_circle_outline : Icons.upload_file_rounded,
                      color: hasResume ? AkshuColors.secondary : AkshuColors.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          hasResume
                              ? '${_profile.fullName} · ${_profile.uploadedResumeName}'
                              : 'Upload Resume (.pdf / .txt)',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AkshuColors.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 13.5,
                          ),
                        ),
                        Text(
                          hasResume
                              ? '${_profile.email} · ${_profile.skills}'
                              : 'India-only & Visa-Sponsored · Skills: ${_profile.skills}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: AkshuColors.textMuted, fontSize: 11.5),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    hasResume ? 'Update' : 'Upload',
                    style: const TextStyle(
                      color: AkshuColors.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Search + Direct Portal Launchers (Internshala, Naukri, Unstop, LinkedIn)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Column(
              children: [
                MncCard(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  enable3d: false,
                  child: Row(
                    children: [
                      Icon(Icons.search, color: AkshuColors.textMuted, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _searchCtrl,
                          style: TextStyle(color: AkshuColors.textPrimary, fontSize: 13),
                          decoration: InputDecoration(
                            hintText: 'Search role or skill (e.g. Java, Flutter)...',
                            hintStyle: TextStyle(color: AkshuColors.textMuted, fontSize: 12.5),
                            border: InputBorder.none,
                          ),
                          onSubmitted: (_) => _initData(),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.arrow_forward_rounded, color: AkshuColors.primary, size: 18),
                        onPressed: _initData,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _portalChip('Internshala', AkshuColors.primary, () => _openPortalSearch('internshala')),
                      _portalChip('Naukri', AkshuColors.secondary, () => _openPortalSearch('naukri')),
                      _portalChip('Unstop', AkshuColors.gold, () => _openPortalSearch('unstop')),
                      _portalChip('LinkedIn', AkshuColors.primary, () => _openPortalSearch('linkedin')),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ['Latest', 'Unstop', 'All', 'Campus 2028', 'Applied'].map((f) {
                        final selected = _selectedFilter == f;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(f),
                            selected: selected,
                            selectedColor: AkshuColors.primary,
                            backgroundColor: AkshuColors.surfaceAlt,
                            labelStyle: TextStyle(
                              color: selected ? Colors.white : AkshuColors.textSecondary,
                              fontSize: 12,
                            ),
                            onSelected: (_) => setState(() => _selectedFilter = f),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AkshuColors.secondary,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: _isBatchApplying ? null : _handleBatchAutoApply,
                  icon: _isBatchApplying
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                        )
                      : const Icon(Icons.bolt, size: 16),
                  label: const Text('Auto-Apply 5', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    children: const [
                      MncSkeletonCard(height: 150),
                      MncSkeletonCard(height: 150),
                      MncSkeletonCard(height: 150),
                    ],
                  )
                : RefreshIndicator(
                    onRefresh: _initData,
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        final appliedRec = _appliedMap[item.id];
                        final isApplied = appliedRec != null;
                        final isWorking = _applyingId == item.id;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12.0),
                          child: MncCard(
                            borderColor: isApplied
                                ? AkshuColors.secondary.withValues(alpha: 0.5)
                                : AkshuColors.border,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Flexible(
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: AkshuColors.surfaceAlt,
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(color: AkshuColors.border),
                                        ),
                                        child: Text(
                                          item.company,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: AkshuColors.textPrimary,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Row(
                                      children: [
                                        if (item.matchScore > 0)
                                          Container(
                                            margin: const EdgeInsets.only(right: 6),
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: AkshuColors.secondary.withValues(alpha: 0.14),
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              '${item.matchScore}% Match',
                                              style: const TextStyle(
                                                color: AkshuColors.secondary,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: AkshuColors.primary.withValues(alpha: 0.12),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            isApplied ? 'Applied' : '${item.source} · ${item.postedLabel}',
                                            style: const TextStyle(
                                              color: AkshuColors.primary,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  item.role,
                                  style: TextStyle(
                                    color: AkshuColors.textPrimary,
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item.type,
                                  style: TextStyle(color: AkshuColors.textSecondary, fontSize: 12.5),
                                ),
                                Divider(color: AkshuColors.border, height: 18),
                                Row(
                                  children: [
                                    const Icon(Icons.payments_outlined, color: AkshuColors.gold, size: 14),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        item.stipend,
                                        style: TextStyle(
                                          color: AkshuColors.textPrimary,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 12.5,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  "Eligibility: ${item.eligibility}",
                                  style: TextStyle(color: AkshuColors.textMuted, fontSize: 12),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "Skills: ${item.skills}",
                                  style: TextStyle(color: AkshuColors.textSecondary, fontSize: 12),
                                ),
                                const SizedBox(height: 12),
                                SizedBox(
                                  width: double.infinity,
                                  child: MncButton(
                                    label: isApplied ? 'View Pitch & Portal' : 'Auto-Apply',
                                    icon: isApplied ? Icons.visibility_outlined : Icons.bolt,
                                    color: isApplied ? AkshuColors.secondary : AkshuColors.primary,
                                    isLoading: isWorking,
                                    onPressed: () {
                                      if (isApplied) {
                                        _showAppliedSheet(item, appliedRec);
                                      } else {
                                        _handleAutoApply(item);
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
