import 'package:flutter/material.dart';
import 'package:opennutritracker/core/data/repository/config_repository.dart';
import 'package:opennutritracker/core/domain/usecase/get_kcal_goal_usecase.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/core/utils/reload_diary_and_trends.dart';
import 'package:opennutritracker/features/home/presentation/bloc/home_bloc.dart';
import 'package:opennutritracker/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:opennutritracker/generated/l10n.dart';

class FixedDailyGoalDialog extends StatefulWidget {
  final SettingsBloc settingsBloc;
  final HomeBloc homeBloc;
  const FixedDailyGoalDialog({super.key, required this.settingsBloc, required this.homeBloc});
  @override
  State<FixedDailyGoalDialog> createState() => _FixedDailyGoalDialogState();
}
class _FixedDailyGoalDialogState extends State<FixedDailyGoalDialog> {
  final _controller = TextEditingController();
  bool _manual = false, _loaded = false, _saving = false;
  String? _error;
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final config = await locator<ConfigRepository>().getConfig();
    final goal = config.fixedDailyKcalGoal ?? await locator<GetKcalGoalUsecase>().getKcalGoal();
    if (!mounted) return;
    setState(() { _manual = config.fixedDailyKcalGoal != null; _controller.text = goal.round().toString(); _loaded = true; });
  }
  @override
  void dispose() { _controller.dispose(); super.dispose(); }
  double? get _number {
    const arabic = '٠١٢٣٤٥٦٧٨٩';
    const persian = '۰۱۲۳۴۵۶۷۸۹';
    var text = _controller.text.trim();
    for (var i=0;i<10;i++) { text = text.replaceAll(arabic[i], '$i').replaceAll(persian[i], '$i'); }
    return double.tryParse(text);
  }
  Future<void> _save() async {
    final s = S.of(context);
    final value = _number;
    if (_manual && (value == null || !value.isFinite || value <= 0 || value > 10000)) {
      setState(() => _error = s.sehahFixedGoalHint); return;
    }
    setState(() => _saving = true);
    try {
      await locator<ConfigRepository>().setFixedDailyKcalGoal(_manual ? value : null);
      await widget.settingsBloc.updateTrackedDay(await widget.settingsBloc.getCurrentLogicalDay());
      widget.settingsBloc.add(LoadSettingsEvent());
      widget.homeBloc.add(const LoadItemsEvent());
      reloadDiaryAndTrends();
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) setState(() { _saving = false; _error = s.errorMealSave; });
    }
  }
  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return AlertDialog(
      title: Text(s.sehahDailyGoalTitle),
      content: !_loaded ? const SizedBox(height: 64, child: Center(child: CircularProgressIndicator())) :
        SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(s.sehahFixedGoal), subtitle: Text(s.sehahAutomaticGoal), value: _manual, onChanged: _saving ? null : (v) => setState(() { _manual = v; _error = null; })),
          if (_manual) ...[
            TextField(controller: _controller, enabled: !_saving, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: s.sehahDailyGoalTitle, suffixText: 'kcal', errorText: _error), onChanged: (_) => setState(() => _error = null)),
            const SizedBox(height: 12),
            Text(s.sehahFixedGoalDescription),
            if ((_number ?? 10000) < 1500) ...[const SizedBox(height: 8), Text(s.sehahFixedGoalLowWarning, style: TextStyle(color: Theme.of(context).colorScheme.error))],
          ] else if (_error != null) Text(_error!),
        ])),
      actions: [TextButton(onPressed: _saving ? null : () => Navigator.of(context).pop(), child: Text(s.dialogCancelLabel)), FilledButton(onPressed: !_loaded || _saving ? null : _save, child: Text(s.sehahFixedGoalSave))],
    );
  }
}
