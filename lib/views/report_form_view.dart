import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../controllers/report_form_controller.dart';
import '../core/constants/app_constants.dart';
import '../models/building_model.dart';
import '../models/room_model.dart';

/// Create & edit report screen. Talks only to ReportFormController.
class ReportFormView extends StatefulWidget {
  const ReportFormView({super.key});

  @override
  State<ReportFormView> createState() => _ReportFormViewState();
}

class _ReportFormViewState extends State<ReportFormView> {
  late final TextEditingController _descCtrl;
  late final Worker _descWorker;

  ReportFormController get _c => Get.find<ReportFormController>();

  @override
  void initState() {
    super.initState();
    _descCtrl = TextEditingController(text: _c.description.value);
    _descWorker = ever<String>(_c.description, (val) {
      if (_descCtrl.text != val) {
        _descCtrl.text = val;
      }
    });
  }

  @override
  void dispose() {
    _descWorker.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final ok = await _c.submit();
    if (!mounted || !ok) return;

    final warn = _c.warningMessage.value;
    if (warn.isNotEmpty) {
      Get.snackbar(
        'Report saved with warning',
        warn,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
    if (Navigator.of(context).canPop()) {
      Get.back(result: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_c.isEditing ? 'Edit Report' : 'New Report'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Obx(() {
              return _c.isLoading.value
                  ? const LinearProgressIndicator()
                  : const SizedBox.shrink();
            }),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 540),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Obx(() {
                        final err = _c.errorMessage.value;
                        if (err.isEmpty) return const SizedBox.shrink();
                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: scheme.errorContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            err,
                            style: TextStyle(color: scheme.onErrorContainer),
                          ),
                        );
                      }),

                      // Building dropdown
                      Obx(() {
                        final items = _c.buildings.toList();
                        final selected = _c.selectedBuilding.value;
                        final currentValue = selected == null
                            ? null
                            : items.where((b) => b.id == selected.id).firstOrNull;

                        return InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Building',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<BuildingModel>(
                              isExpanded: true,
                              hint: const Text('Select building'),
                              value: currentValue,
                              items: items
                                  .map(
                                    (b) => DropdownMenuItem(
                                      value: b,
                                      child: Text(b.name),
                                    ),
                                  )
                                  .toList(),
                              onChanged: _c.isSubmitting.value
                                  ? null
                                  : _c.selectBuilding,
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 16),

                      // Room dropdown
                      Obx(() {
                        final items = _c.rooms.toList();
                        final selected = _c.selectedRoom.value;
                        final currentValue = selected == null
                            ? null
                            : items.where((r) => r.id == selected.id).firstOrNull;
                        final hasBuilding = _c.selectedBuilding.value != null;

                        return InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Room',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<RoomModel>(
                              isExpanded: true,
                              hint: Text(
                                hasBuilding
                                    ? 'Select room'
                                    : 'Select a building first',
                              ),
                              value: currentValue,
                              items: items
                                  .map(
                                    (r) => DropdownMenuItem(
                                      value: r,
                                      child: Text(r.roomNumber),
                                    ),
                                  )
                                  .toList(),
                              onChanged:
                                  (_c.isSubmitting.value || !hasBuilding)
                                      ? null
                                      : _c.selectRoom,
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 20),

                      // Category selector
                      Text('Category', style: textTheme.labelLarge),
                      const SizedBox(height: 8),
                      Obx(() {
                        final current = _c.category.value;
                        final disabled = _c.isSubmitting.value;
                        return Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: ReportCategory.all.map((cat) {
                            return ChoiceChip(
                              label: Text(cat),
                              selected: current == cat,
                              onSelected: disabled
                                  ? null
                                  : (isSelected) =>
                                      _c.setCategory(isSelected ? cat : null),
                            );
                          }).toList(),
                        );
                      }),
                      const SizedBox(height: 20),

                      // Quick-tag chips (max 3)
                      Obx(() {
                        final options = _c.quickTagOptions;
                        final selected = _c.selectedTags.toList();
                        final disabled = _c.isSubmitting.value;
                        if (options.isEmpty) return const SizedBox.shrink();

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Quick Details (up to 3)',
                              style: textTheme.labelLarge,
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: options.map((tag) {
                                return FilterChip(
                                  label: Text(tag),
                                  selected: selected.contains(tag),
                                  onSelected: disabled
                                      ? null
                                      : (_) => _c.toggleTag(tag),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 20),
                          ],
                        );
                      }),

                      // Description
                      Obx(() {
                        return TextField(
                          controller: _descCtrl,
                          enabled: !_c.isSubmitting.value,
                          maxLines: 3,
                          textInputAction: TextInputAction.newline,
                          decoration: const InputDecoration(
                            labelText: 'Description',
                            hintText: 'Add details about the facility issue',
                            border: OutlineInputBorder(),
                            alignLabelWithHint: true,
                          ),
                          onChanged: _c.setDescription,
                        );
                      }),
                      const SizedBox(height: 20),

                      // Photo attachment section
                      Text('Photo (optional)', style: textTheme.labelLarge),
                      const SizedBox(height: 8),
                      Obx(() {
                        final pickedBytes = _c.newPhoto.value;
                        final markedRemove = _c.removeExistingPhoto.value;
                        final hasSaved = _c.hasExistingPhoto;
                        final disabled = _c.isSubmitting.value;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (pickedBytes != null) ...[
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.memory(
                                  pickedBytes,
                                  height: 180,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  onPressed:
                                      disabled ? null : _c.clearPickedPhoto,
                                  icon: const Icon(Icons.close),
                                  label: const Text('Remove photo'),
                                ),
                              ),
                            ] else if (hasSaved) ...[
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: scheme.outlineVariant,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.photo_outlined),
                                    const SizedBox(width: 8),
                                    const Expanded(
                                      child: Text('Existing photo attached'),
                                    ),
                                    TextButton(
                                      onPressed: disabled
                                          ? null
                                          : _c.clearPickedPhoto,
                                      child: const Text('Remove'),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),
                            ] else if (markedRemove) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: scheme.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    const Expanded(
                                      child: Text(
                                        'Existing photo will be removed on save',
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: disabled
                                          ? null
                                          : _c.undoRemoveExistingPhoto,
                                      child: const Text('Undo'),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),
                            ],
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: disabled
                                        ? null
                                        : () =>
                                            _c.pickPhoto(ImageSource.camera),
                                    icon: const Icon(Icons.camera_alt_outlined),
                                    label: const Text('Camera'),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: disabled
                                        ? null
                                        : () =>
                                            _c.pickPhoto(ImageSource.gallery),
                                    icon: const Icon(
                                      Icons.photo_library_outlined,
                                    ),
                                    label: const Text('Gallery'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      }),
                      const SizedBox(height: 16),

                      // Inline validation error
                      Obx(() {
                        final err = _c.formError.value;
                        if (err.isEmpty) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            err,
                            style: TextStyle(color: scheme.error),
                          ),
                        );
                      }),

                      // Submit button
                      Obx(() {
                        final submitting = _c.isSubmitting.value;
                        return FilledButton(
                          onPressed: submitting ? null : _submit,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            child: submitting
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(
                                    _c.isEditing
                                        ? 'Save Changes'
                                        : 'Submit Report',
                                  ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}