import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:opennutritracker/core/utils/ai_credential_storage.dart';
import 'package:opennutritracker/core/utils/ai_model_catalogue.dart';
import 'package:opennutritracker/core/utils/gemini_endpoint.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/core/utils/navigation_options.dart';
import 'package:opennutritracker/features/settings/settings_screen.dart';
import 'package:opennutritracker/generated/l10n.dart';

class SehahNutritionTotals {
  final double goal, eaten, proteinGoal, protein, carbsGoal, carbs, fatGoal, fat;
  const SehahNutritionTotals({required this.goal, required this.eaten,
    required this.proteinGoal, required this.protein, required this.carbsGoal,
    required this.carbs, required this.fatGoal, required this.fat});
  Map<String, num> toJson() => {
    'goal_kcal': goal.round(), 'eaten_kcal': eaten.round(),
    'remaining_kcal': (goal-eaten).round(),
    'protein_goal_g': proteinGoal.round(), 'protein_eaten_g': protein.round(),
    'carbs_goal_g': carbsGoal.round(), 'carbs_eaten_g': carbs.round(),
    'fat_goal_g': fatGoal.round(), 'fat_eaten_g': fat.round(),
  };
}

class SehahCoachCard extends StatelessWidget {
  final SehahNutritionTotals totals;
  const SehahCoachCard({super.key, required this.totals});
  @override
  Widget build(BuildContext context) {
    if (!locator.isRegistered<AiCredentialStorage>()) return const SizedBox.shrink();
    return FutureBuilder<bool>(
      future: locator<AiCredentialStorage>().isHidden(),
      builder: (context, snapshot) {
        if (snapshot.data != false) return const SizedBox.shrink();
        final s = S.of(context);
        final c = Theme.of(context).colorScheme;
        return Card(child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: Container(padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: c.primary, borderRadius: BorderRadius.circular(16)),
            child: Icon(Icons.auto_awesome_rounded, color: c.onPrimary)),
          title: Text(s.sehahCoachTitle, style: Theme.of(context).textTheme.titleMedium),
          subtitle: Text(s.sehahCoachSubtitle),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => _CoachScreen(totals: totals))),
        ));
      },
    );
  }
}

class _CoachScreen extends StatefulWidget {
  final SehahNutritionTotals totals;
  const _CoachScreen({required this.totals});
  @override
  State<_CoachScreen> createState() => _CoachScreenState();
}

class _CoachScreenState extends State<_CoachScreen> {
  final _question = TextEditingController();
  bool _busy = false, _include = true;
  String? _answer, _error;
  http.Client? _client;
  @override
  void dispose() { _client?.close(); _question.dispose(); super.dispose(); }

  bool _isGemini(AiSelection s) {
    final uri = Uri.tryParse(s.endpoint ?? '');
    return s.provider == AiProvider.ownServer && uri != null &&
      uri.scheme == 'https' && uri.port == 443 && uri.userInfo.isEmpty &&
      isGeminiEndpoint(uri);
  }
  bool _supported(AiSelection s) =>
      (s.provider == AiProvider.openai || _isGemini(s)) &&
      (s.apiKey?.isNotEmpty ?? false);

  Future<void> _ask() async {
    final question = _question.text.trim();
    if (_busy || question.isEmpty) return;
    FocusScope.of(context).unfocus();
    final s = S.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final storage = locator<AiCredentialStorage>();
    setState(() { _busy = true; _error = null; _answer = null; });
    try {
      final selection = await storage.readSelection();
      if (!mounted) return;
      if (selection == null || !_supported(selection)) {
        setState(() => _error = s.sehahCoachConfigure); return;
      }
      final gemini = _isGemini(selection);
      final provider = gemini ? 'Google Gemini' : 'OpenAI';
      final include = _include;
      final agreed = await showDialog<bool>(context: context, builder: (ctx) =>
        AlertDialog(title: Text(s.sehahCoachConsentTitle),
          content: SingleChildScrollView(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min,
            children: [Text(provider, style: Theme.of(ctx).textTheme.titleMedium),
              const SizedBox(height: 8), Text(s.sehahCoachConsentBody),
              if (include) ...[const SizedBox(height: 12), _TotalsView(totals: widget.totals)],
            ])),
          actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(s.dialogCancelLabel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(s.sehahCoachSendConfirm))]));
      if (!mounted || agreed != true) return;
      final current = await storage.readSelection();
      if (!mounted) return;
      if (current == null || current.provider != selection.provider ||
          current.endpoint != selection.endpoint || current.apiKey != selection.apiKey ||
          current.modelId != selection.modelId) {
        setState(() => _error = s.sehahCoachProviderChanged); return;
      }
      final model = AiModelCatalogue.resolve(selection.provider, selection.modelId)?.id ?? selection.modelId;
      if (model == null) { setState(() => _error = s.sehahCoachConfigure); return; }
      const instructions = 'You are Sehah, a general adult nutrition meal-ideas assistant. '
        'Use the provided totals only if present; never invent diary entries. '
        'Provide practical balanced meal ideas with approximate portions and clearly estimated nutrition. '
        'Do not diagnose, prescribe, encourage extreme restriction, compensatory fasting, purging, or shame. '
        'If the calorie goal is low or already exceeded, avoid encouraging skipping meals or further restriction. '
        'Encourage adequate nutrition and qualified professional advice when appropriate. '
        'Do not imply that you have logged anything or changed a target. Keep replies concise.';
      final user = jsonEncode({'question': question, 'reply_language': lang,
        if (include) 'daily_totals': widget.totals.toJson()});
      // Fixed official HTTPS endpoints only. Never forward a credential to a
      // custom server or follow redirects. No request occurs before consent.
      final endpoint = Uri.parse(gemini
          ? 'https://generativelanguage.googleapis.com/v1beta/openai/chat/completions'
          : 'https://api.openai.com/v1/responses');
      final payload = gemini
          ? {'model': model, 'messages': [
              {'role':'system','content':instructions}, {'role':'user','content':user}]}
          : {'model':model,'store':false,'instructions':instructions,'input':user};
      final client = _client = http.Client();
      try {
        final request = http.Request('POST', endpoint)..followRedirects = false
          ..headers.addAll({'Authorization':'Bearer ${selection.apiKey}', 'Content-Type':'application/json'})
          ..body = jsonEncode(payload);
        final response = await client.send(request).then(http.Response.fromStream)
            .timeout(const Duration(seconds: 90));
        if (!mounted) return;
        if (response.statusCode < 200 || response.statusCode >= 300) {
          setState(() => _error = s.sehahCoachError); return;
        }
        final data = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String,dynamic>;
        final answer = _readAnswer(data, gemini).trim();
        setState(() { if (answer.isEmpty) { _error = s.sehahCoachNoAnswer; } else { _answer = answer; } });
      } finally {
        client.close();
        _client = null;
      }
    } catch (_) {
      if (mounted) setState(() => _error = s.sehahCoachError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _readAnswer(Map<String,dynamic> data, bool gemini) {
    if (gemini) {
      final choices = data['choices'];
      if (choices is List && choices.isNotEmpty) {
        final message = choices.first['message'];
        if (message is Map && message['content'] is String) return message['content'] as String;
      }
      return '';
    }
    final output = data['output'];
    if (output is! List) return '';
    final parts = <String>[];
    for (final item in output) {
      if (item is! Map || item['type'] != 'message' || item['content'] is! List) continue;
      for (final block in item['content'] as List) {
        if (block is Map && block['type'] == 'output_text' && block['text'] is String) {
          parts.add(block['text'] as String);
        }
      }
    }
    return parts.join('\n');
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    return Scaffold(appBar: AppBar(title: Text(s.sehahCoachTitle),
      actions: [IconButton(tooltip: s.sehahCoachSettings, icon: const Icon(Icons.settings_outlined),
        onPressed: _busy ? null : () => Navigator.of(context).pushNamed(NavigationOptions.settingsRoute,
          arguments: const SettingsScreenArguments(openAiAssist: true)))]),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Card(child: Padding(padding: const EdgeInsets.all(16), child: _TotalsView(totals: widget.totals))),
        const SizedBox(height: 16),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final prompt in [s.sehahCoachPromptOne, s.sehahCoachPromptTwo, s.sehahCoachPromptThree])
            ActionChip(label: Text(prompt), onPressed: _busy ? null : () => _question.text = prompt),
        ]),
        const SizedBox(height: 16),
        TextField(controller: _question, enabled: !_busy, maxLength: 1500, minLines: 2, maxLines: 5,
          decoration: InputDecoration(labelText: s.sehahCoachQuestion, hintText: s.sehahCoachExample)),
        SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(s.sehahCoachShareTotals), value: _include,
          onChanged: _busy ? null : (v) => setState(() => _include = v)),
        FilledButton.icon(onPressed: _busy ? null : _ask, icon: const Icon(Icons.auto_awesome),
          label: Text(s.sehahCoachSend)),
        if (_busy) const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
        if (_error != null) Padding(padding: const EdgeInsets.all(12), child: Text(_error!, style: TextStyle(color: theme.colorScheme.error))),
        if (_answer != null) ...[const SizedBox(height: 16), Card(child: Padding(padding: const EdgeInsets.all(16),
          child: SelectableText(_answer!, style: theme.textTheme.bodyLarge)))],
        const SizedBox(height: 16), Text(s.sehahCoachDisclaimer, style: theme.textTheme.bodySmall),
        if (widget.totals.goal < 1500) Padding(padding: const EdgeInsets.only(top: 8), child: Text(s.sehahCoachLowGoal, style: theme.textTheme.bodySmall)),
      ]));
  }
}

class _TotalsView extends StatelessWidget {
  final SehahNutritionTotals totals;
  const _TotalsView({required this.totals});
  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final t = Theme.of(context).textTheme;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      Text(s.sehahDailyGoalTitle, style: t.titleMedium),
      Text('${totals.eaten.round()} / ${totals.goal.round()} kcal', style: t.headlineSmall),
      const SizedBox(height: 8),
      Text('${s.proteinLabel}: ${totals.protein.round()} / ${totals.proteinGoal.round()} g'),
      Text('${s.carbsLabel}: ${totals.carbs.round()} / ${totals.carbsGoal.round()} g'),
      Text('${s.fatLabel}: ${totals.fat.round()} / ${totals.fatGoal.round()} g'),
    ]);
  }
}
