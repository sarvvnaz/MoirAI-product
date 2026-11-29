// Separate entry point for the public, browser-only portfolio build.
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

import 'services/pdf_validation.dart';
import 'theme/app_colors.dart';

void main() => runApp(
  const MaterialApp(
    title: 'MoirAI · Sample demo',
    debugShowCheckedModeBanner: false,
    home: SampleDemo(),
  ),
);

const _steps = [
  (
    'Goal',
    'هدف',
    'What do you want to do with your English?',
    'با زبان انگلیسی می‌خواهی چه کاری انجام دهی؟',
    'Share my research in English.',
    'پژوهشم را به زبان انگلیسی ارائه کنم.',
  ),
  (
    'Time',
    'زمان',
    'When does this moment happen?',
    'این لحظه چه زمانی اتفاق می‌افتد؟',
    'An autumn afternoon next year.',
    'یک بعدازظهر پاییزی در سال آینده.',
  ),
  (
    'Place',
    'مکان',
    'Where are you?',
    'کجا هستی؟',
    'In the courtyard of a university.',
    'در حیاط یک دانشگاه.',
  ),
  (
    'Activity',
    'فعالیت',
    'What are you doing?',
    'چه کاری انجام می‌دهی؟',
    'Talking about my research in English.',
    'به انگلیسی درباره پژوهشم صحبت می‌کنم.',
  ),
  (
    'Surroundings',
    'محیط',
    'What do you see or hear around you?',
    'اطرافت چه می‌بینی یا می‌شنوی؟',
    'Orange leaves and people crossing the courtyard.',
    'برگ‌های نارنجی و آدم‌هایی که از حیاط می‌گذرند.',
  ),
  (
    'People',
    'افراد',
    'Who is there with you?',
    'چه کسانی همراهت هستند؟',
    'Two friends from the lab.',
    'دو نفر از دوستانم در آزمایشگاه.',
  ),
  (
    'Emotion',
    'احساس',
    'How do you feel?',
    'چه احساسی داری؟',
    'Calm and excited to share my work.',
    'آرامم و از مطرح کردن کارم هیجان دارم.',
  ),
];

class SampleDemo extends StatefulWidget {
  const SampleDemo({super.key});

  @override
  State<SampleDemo> createState() => _SampleDemoState();
}

class _SampleDemoState extends State<SampleDemo> {
  bool _persian = false;
  int _step = 0;
  bool _reading = false;
  bool _finished = false;
  bool _picking = false;
  Uint8List? _pdf;
  String? _filename;
  String? _fileError;

  String _t(String en, String fa) => _persian ? fa : en;

  String get _cue => _t(
    'I’m in a university courtyard on an autumn afternoon, talking with friends about my research in English. I feel calm and excited to share my work.',
    'یک بعدازظهر پاییزی در حیاط دانشگاه هستم و با دوستانم به انگلیسی درباره پژوهشم حرف می‌زنم. آرامم و از مطرح کردن کارم هیجان دارم.',
  );

  Future<void> _pickPdf() async {
    setState(() {
      _picking = true;
      _fileError = null;
    });
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        withData: true,
      );
      if (!mounted || result == null) return;
      final file = result.files.single;
      validatePdf(file.bytes);
      setState(() {
        _pdf = file.bytes;
        _filename = file.name;
        _reading = true;
      });
    } on FormatException catch (error) {
      if (mounted) {
        setState(
          () => _fileError = _t(
            'Choose a valid PDF no larger than 30 MB.',
            error.message,
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _fileError = _t(
            'Could not open the file.',
            'باز کردن فایل ممکن نبود.',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _previewCue() => showDialog<void>(
    context: context,
    builder: (context) => Directionality(
      textDirection: _persian ? TextDirection.rtl : TextDirection.ltr,
      child: AlertDialog(
        title: Text(_t('Sample reminder', 'یادآور نمونه')),
        content: SizedBox(
          width: 440,
          child: SingleChildScrollView(child: _scene()),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(_t('Return to reading', 'بازگشت به مطالعه')),
          ),
        ],
      ),
    ),
  );

  Widget _scene() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.asset(
          'assets/images/sample_future_scene.jpg',
          height: 210,
          width: double.infinity,
          fit: BoxFit.cover,
        ),
      ),
      const SizedBox(height: 14),
      Text(_cue),
    ],
  );

  Widget _walkthrough() {
    if (_finished) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _t('Reading complete', 'مطالعه به پایان رسید'),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () => setState(() {
              _step = 0;
              _finished = false;
            }),
            child: Text(_t('Start over', 'شروع دوباره')),
          ),
        ],
      );
    }
    if (_step == _steps.length) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _t('Review the future scene', 'مرور صحنه‌ی آینده'),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          _scene(),
          const SizedBox(height: 16),
          Text(
            _t(
              'A local PDF stays in this browser tab.',
              'فایل PDF فقط در همین زبانه‌ی مرورگر باز می‌شود.',
            ),
          ),
          const SizedBox(height: 12),
          if (_fileError != null) Text(_fileError!),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              FilledButton(
                onPressed: _picking
                    ? null
                    : () => setState(() {
                        _reading = true;
                        _fileError = null;
                      }),
                child: Text(_t('Open sample PDF', 'باز کردن PDF نمونه')),
              ),
              OutlinedButton(
                onPressed: _picking ? null : _pickPdf,
                child: Text(_t('Choose my PDF', 'انتخاب PDF شخصی')),
              ),
              TextButton(
                onPressed: () => setState(() => _step--),
                child: Text(_t('Back', 'بازگشت')),
              ),
            ],
          ),
        ],
      );
    }
    final (en, fa, question, questionFa, answer, answerFa) = _steps[_step];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LinearProgressIndicator(value: (_step + 1) / _steps.length),
        const SizedBox(height: 16),
        Text(_t('${_step + 1} of 7 · $en', '${_step + 1} از ۷ · $fa')),
        const SizedBox(height: 10),
        Text(
          _t(question, questionFa),
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        Text(_t('Example answer', 'پاسخ نمونه')),
        const SizedBox(height: 4),
        Text(
          _t(answer, answerFa),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 22),
        Wrap(
          spacing: 12,
          children: [
            FilledButton(
              onPressed: () => setState(() => _step++),
              child: Text(_t('Continue', 'ادامه')),
            ),
            if (_step > 0)
              TextButton(
                onPressed: () => setState(() => _step--),
                child: Text(_t('Back', 'بازگشت')),
              ),
          ],
        ),
      ],
    );
  }

  Widget _reader() {
    final bytes = _pdf;
    final error = _t('This PDF could not be opened.', 'این PDF باز نشد.');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _filename ?? _t('Sample reading', 'مطالعه‌ی نمونه'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Wrap(
          spacing: 12,
          children: [
            OutlinedButton(
              onPressed: _previewCue,
              child: Text(_t('Preview reminder', 'پیش‌نمایش یادآور')),
            ),
            FilledButton(
              onPressed: () => setState(() {
                _reading = false;
                _finished = true;
                _pdf = null;
                _filename = null;
              }),
              child: Text(_t('Finish reading', 'پایان مطالعه')),
            ),
          ],
        ),
        Text(
          _t(
            'The live companion schedules cues. Here you can preview one anytime.',
            'نسخه‌ی اصلی یادآورها را زمان‌بندی می‌کند. در اینجا هر زمان می‌توانی یک یادآور را ببینی.',
          ),
        ),
        const SizedBox(height: 8),
        if (_fileError != null) Text(_fileError!),
        Expanded(
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: bytes == null
                ? SfPdfViewer.asset(
                    'assets/docs/moirai-sample.pdf',
                    onDocumentLoadFailed: (_) =>
                        setState(() => _fileError = error),
                  )
                : SfPdfViewer.memory(
                    bytes,
                    onDocumentLoadFailed: (_) =>
                        setState(() => _fileError = error),
                  ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Theme(
    data: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.navy),
      fontFamily: _persian ? 'Vazirmatn' : null,
    ),
    child: Directionality(
      textDirection: _persian ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.lavender,
        appBar: AppBar(
          backgroundColor: AppColors.navy,
          foregroundColor: Colors.white,
          title: Text(_t('MoirAI · Sample demo', 'مویرای · نسخه‌ی نمونه')),
          actions: [
            TextButton(
              style: TextButton.styleFrom(foregroundColor: AppColors.mint),
              onPressed: () => setState(() => _persian = !_persian),
              child: Text(_t('فارسی', 'English')),
            ),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: _reading ? 1000 : 640),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _reading
                  ? _reader()
                  : SingleChildScrollView(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(22),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _t(
                                  'Fictional conversation and cue. No account or live AI.',
                                  'گفت‌وگو و یادآور نمونه‌اند. این نسخه حساب کاربری یا هوش مصنوعی زنده ندارد.',
                                ),
                              ),
                              const SizedBox(height: 18),
                              _walkthrough(),
                            ],
                          ),
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ),
    ),
  );
}
