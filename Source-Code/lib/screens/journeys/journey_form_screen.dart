import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/journey.dart';
import '../../providers/journey_provider.dart';
import '../../services/authorization_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/date_time_formatters.dart';
import '../../utils/validators.dart';
import '../../widgets/authorization_guard.dart';

class JourneyFormScreen extends StatefulWidget {
  const JourneyFormScreen({this.journey, super.key});

  final Journey? journey;

  @override
  State<JourneyFormScreen> createState() => _JourneyFormScreenState();
}

class _JourneyFormScreenState extends State<JourneyFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _originController;
  late final TextEditingController _destinationController;
  late final TextEditingController _notesController;
  late DateTime _departureAt;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _originController = TextEditingController(text: widget.journey?.origin);
    _destinationController = TextEditingController(
      text: widget.journey?.destination,
    );
    _notesController = TextEditingController(text: widget.journey?.notes);
    _departureAt = widget.journey?.departureAt ?? DateTime.now();
  }

  @override
  void dispose() {
    _originController.dispose();
    _destinationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.journey != null;
    return AuthorizationGuard(
      permission: AppPermission.manageJourneys,
      child: Scaffold(
        appBar: AppBar(title: Text(isEditing ? 'Edit journey' : 'New journey')),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(AppTheme.pagePadding),
            children: [
              TextFormField(
                controller: _originController,
                decoration: const InputDecoration(
                  labelText: 'From',
                  prefixIcon: Icon(Icons.trip_origin),
                ),
                textCapitalization: TextCapitalization.words,
                validator: (value) => Validators.requiredText(value, 'Origin'),
              ),
              const SizedBox(height: AppTheme.fieldSpacing),
              TextFormField(
                controller: _destinationController,
                decoration: const InputDecoration(
                  labelText: 'To',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
                textCapitalization: TextCapitalization.words,
                validator: (value) =>
                    Validators.requiredText(value, 'Destination'),
              ),
              const SizedBox(height: AppTheme.fieldSpacing),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Departure'),
                subtitle: Text(
                  '${DateTimeFormatters.formatDepartureDate(_departureAt)} at '
                  '${DateTimeFormatters.formatDepartureTime(_departureAt)}',
                ),
                trailing: IconButton(
                  tooltip: 'Choose departure date and time',
                  onPressed: _chooseDeparture,
                  icon: const Icon(Icons.edit_calendar_outlined),
                ),
              ),
              const SizedBox(height: AppTheme.fieldSpacing),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  alignLabelWithHint: true,
                ),
                minLines: 3,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: AppTheme.sectionSpacing),
              FilledButton.icon(
                onPressed: _isSaving ? null : _saveJourney,
                icon: _isSaving
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(isEditing ? 'Save changes' : 'Save journey'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _chooseDeparture() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _departureAt,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (!mounted || selectedDate == null) {
      return;
    }

    final selectedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_departureAt),
    );
    if (!mounted || selectedTime == null) {
      return;
    }

    setState(() {
      _departureAt = DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
        selectedTime.hour,
        selectedTime.minute,
      );
    });
  }

  Future<void> _saveJourney() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSaving = true);
    final journey = Journey(
      id:
          widget.journey?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      origin: _originController.text.trim(),
      destination: _destinationController.text.trim(),
      departureAt: _departureAt,
      notes: _notesController.text.trim(),
    );

    try {
      await context.read<JourneyProvider>().saveJourney(journey);
      if (mounted) {
        Navigator.of(context).pop();
      }
    } on Exception catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not save journey: $error')));
    }
  }
}
