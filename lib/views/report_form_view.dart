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
  static const _bgColor = Color(0xFF0D1612);
  static const _panelColor = Color(0xFF14201A);
  static const _panelBorder = Color(0xFF1F2F27);
  static const _fieldFill = Color(0xFF17241E);
  static const _fieldBorder = Color(0xFF283A31);
  static const _accentGreen = Color(0xFF278B5B);
  static const _mintText = Color(0xFF7EC89E);
  static const _mutedText = Color(0xFF9AA6A0);
  static const _labelText = Color(0xFFD5DDD9);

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
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: _bgColor,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          _c.isEditing ? 'Edit Report' : 'New Report',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Obx(() {
              return _c.isLoading.value
                  ? const LinearProgressIndicator(
                      color: _mintText,
                      backgroundColor: _panelColor,
                    )
                  : const SizedBox.shrink();
            }),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 540),
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: _panelColor,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: _panelBorder),
                      ),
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
                                color: const Color(0xFF3A1D1D),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: const Color(0xFF6B2D2D),
                                ),
                              ),
                              child: Text(
                                err,
                                style: const TextStyle(
                                  color: Color(0xFFFFB4B4),
                                  fontSize: 13,
                                ),
                              ),
                            );
                          }),

                          // Building dropdown
                          const Text(
                            'Building',
                            style: TextStyle(
                              color: _labelText,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Obx(() {
                            final items = _c.buildings.toList();
                            final selected = _c.selectedBuilding.value;
                            final currentValue = selected == null
                                ? null
                                : items
                                      .where((b) => b.id == selected.id)
                                      .firstOrNull;

                            return Container(
                              constraints: const BoxConstraints(minHeight: 52),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              decoration: BoxDecoration(
                                color: _fieldFill,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: _fieldBorder),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<BuildingModel>(
                                  isExpanded: true,
                                  dropdownColor: _panelColor,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                  ),
                                  hint: const Text(
                                    'Select building',
                                    style: TextStyle(color: _mutedText),
                                  ),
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
                          const Text(
                            'Room',
                            style: TextStyle(
                              color: _labelText,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Obx(() {
                            final items = _c.rooms.toList();
                            final selected = _c.selectedRoom.value;
                            final currentValue = selected == null
                                ? null
                                : items
                                      .where((r) => r.id == selected.id)
                                      .firstOrNull;
                            final hasBuilding =
                                _c.selectedBuilding.value != null;

                            return Container(
                              constraints: const BoxConstraints(minHeight: 52),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              decoration: BoxDecoration(
                                color: _fieldFill,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: _fieldBorder),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<RoomModel>(
                                  isExpanded: true,
                                  dropdownColor: _panelColor,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                  ),
                                  hint: Text(
                                    hasBuilding
                                        ? 'Select room'
                                        : 'Select a building first',
                                    style: const TextStyle(color: _mutedText),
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

                          // Category selector (>= 48dp touch height, 8dp spacing)
                          const Text(
                            'Category',
                            style: TextStyle(
                              color: _labelText,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Obx(() {
                            final current = _c.category.value;
                            final disabled = _c.isSubmitting.value;
                            return Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: ReportCategory.all.map((cat) {
                                final selected = current == cat;
                                return ChoiceChip(
                                  label: Text(cat),
                                  selected: selected,
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.padded,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  backgroundColor: _fieldFill,
                                  selectedColor: const Color(0xFF243B30),
                                  side: BorderSide(
                                    color: selected ? _mintText : _fieldBorder,
                                  ),
                                  labelStyle: TextStyle(
                                    color: selected ? _mintText : _labelText,
                                    fontSize: 13,
                                    fontWeight: selected
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                  ),
                                  onSelected: disabled
                                      ? null
                                      : (isSelected) => _c.setCategory(
                                          isSelected ? cat : null,
                                        ),
                                );
                              }).toList(),
                            );
                          }),
                          const SizedBox(height: 20),

                          // Quick-tag chips (max 3, >= 48dp touch height, 8dp spacing)
                          Obx(() {
                            final options = _c.quickTagOptions;
                            final selected = _c.selectedTags.toList();
                            final disabled = _c.isSubmitting.value;
                            if (options.isEmpty) return const SizedBox.shrink();

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Quick Details (up to 3)',
                                  style: TextStyle(
                                    color: _labelText,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: options.map((tag) {
                                    final isSelected = selected.contains(tag);
                                    return FilterChip(
                                      label: Text(tag),
                                      selected: isSelected,
                                      materialTapTargetSize:
                                          MaterialTapTargetSize.padded,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 10,
                                      ),
                                      backgroundColor: _fieldFill,
                                      selectedColor: const Color(0xFF243B30),
                                      checkmarkColor: _mintText,
                                      side: BorderSide(
                                        color: isSelected
                                            ? _mintText
                                            : _fieldBorder,
                                      ),
                                      labelStyle: TextStyle(
                                        color: isSelected
                                            ? _mintText
                                            : _labelText,
                                        fontSize: 13,
                                      ),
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

                          // Optional Description
                          const Text(
                            'Description (optional)',
                            style: TextStyle(
                              color: _labelText,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Obx(() {
                            return TextField(
                              controller: _descCtrl,
                              enabled: !_c.isSubmitting.value,
                              maxLines: 3,
                              textInputAction: TextInputAction.newline,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                              decoration: const InputDecoration(
                                hintText: 'Add extra details if quick tags are not enough',
                                hintStyle: TextStyle(
                                  color: _mutedText,
                                  fontSize: 13.5,
                                ),
                                filled: true,
                                fillColor: _fieldFill,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(10),
                                  ),
                                  borderSide: BorderSide(color: _fieldBorder),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(10),
                                  ),
                                  borderSide: BorderSide(color: _fieldBorder),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(10),
                                  ),
                                  borderSide: BorderSide(
                                    color: _accentGreen,
                                    width: 1.5,
                                  ),
                                ),
                              ),
                              onChanged: _c.setDescription,
                            );
                          }),
                          const SizedBox(height: 20),

                          // Forgiving Photo Attachment Section (>= 48dp buttons)
                          const Text(
                            'Photo (optional)',
                            style: TextStyle(
                              color: _labelText,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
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
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.memory(
                                      pickedBytes,
                                      height: 180,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton.icon(
                                      onPressed: disabled
                                          ? null
                                          : _c.clearPickedPhoto,
                                      style: TextButton.styleFrom(
                                        foregroundColor: const Color(
                                          0xFFFF8A8A,
                                        ),
                                        minimumSize: const Size(48, 48),
                                      ),
                                      icon: const Icon(Icons.close, size: 18),
                                      label: const Text('Remove photo'),
                                    ),
                                  ),
                                ] else if (hasSaved) ...[
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _fieldFill,
                                      border: Border.all(color: _fieldBorder),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.photo_outlined,
                                          color: _mintText,
                                        ),
                                        const SizedBox(width: 10),
                                        const Expanded(
                                          child: Text(
                                            'Existing photo attached',
                                            style: TextStyle(
                                              color: _labelText,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                        TextButton(
                                          onPressed: disabled
                                              ? null
                                              : _c.clearPickedPhoto,
                                          style: TextButton.styleFrom(
                                            foregroundColor: const Color(
                                              0xFFFF8A8A,
                                            ),
                                            minimumSize: const Size(48, 48),
                                          ),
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
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _fieldFill,
                                      border: Border.all(color: _fieldBorder),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Row(
                                      children: [
                                        const Expanded(
                                          child: Text(
                                            'Existing photo will be removed on save',
                                            style: TextStyle(
                                              color: _mutedText,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                        TextButton(
                                          onPressed: disabled
                                              ? null
                                              : _c.undoRemoveExistingPhoto,
                                          style: TextButton.styleFrom(
                                            foregroundColor: _mintText,
                                            minimumSize: const Size(48, 48),
                                          ),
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
                                            : () => _c.pickPhoto(
                                                ImageSource.camera,
                                              ),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: _labelText,
                                          side: const BorderSide(
                                            color: _fieldBorder,
                                          ),
                                          minimumSize: const Size(48, 48),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                          ),
                                        ),
                                        icon: const Icon(
                                          Icons.camera_alt_outlined,
                                          size: 18,
                                        ),
                                        label: const Text('Camera'),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: disabled
                                            ? null
                                            : () => _c.pickPhoto(
                                                ImageSource.gallery,
                                              ),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: _labelText,
                                          side: const BorderSide(
                                            color: _fieldBorder,
                                          ),
                                          minimumSize: const Size(48, 48),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                          ),
                                        ),
                                        icon: const Icon(
                                          Icons.photo_library_outlined,
                                          size: 18,
                                        ),
                                        label: const Text('Gallery'),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            );
                          }),
                          const SizedBox(height: 18),

                          // Inline validation error
                          Obx(() {
                            final err = _c.formError.value;
                            if (err.isEmpty) return const SizedBox.shrink();
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Text(
                                err,
                                style: const TextStyle(
                                  color: Color(0xFFFF6B6B),
                                  fontSize: 13,
                                ),
                              ),
                            );
                          }),

                          // Primary Submit Button
                          Obx(() {
                            final submitting = _c.isSubmitting.value;
                            return FilledButton(
                              onPressed: submitting ? null : _submit,
                              style: FilledButton.styleFrom(
                                backgroundColor: _accentGreen,
                                disabledBackgroundColor: _accentGreen
                                    .withValues(alpha: 0.6),
                                foregroundColor: Colors.white,
                                minimumSize: const Size.fromHeight(50),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: submitting
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(
                                      _c.isEditing
                                          ? 'Save Changes'
                                          : 'Submit Report',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 15,
                                      ),
                                    ),
                            );
                          }),
                        ],
                      ),
                    ),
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
