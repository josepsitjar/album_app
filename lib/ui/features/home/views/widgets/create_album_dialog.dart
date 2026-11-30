import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:keepyourphoto_app/data/services/temp_file_cleaner.dart';
import 'package:keepyourphoto_app/domain/models/app_exception.dart';
import 'package:keepyourphoto_app/l10n/app_localizations.dart';
import 'package:keepyourphoto_app/ui/features/home/views/widgets/album_grid_tile.dart';

typedef CreateAlbumCallback = Future<AppException?> Function({
  required String title,
  required String description,
  String? imagePath,
});

/// Responsive modal dialog for creating a new album.
class CreateAlbumDialog extends StatefulWidget {
  const CreateAlbumDialog({
    super.key,
    required this.onSubmit,
  });

  final CreateAlbumCallback onSubmit;

  @override
  State<CreateAlbumDialog> createState() => _CreateAlbumDialogState();
}

class _CreateAlbumDialogState extends State<CreateAlbumDialog> {
  static const double _maxDialogWidth = 480.0;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();

  String? _selectedImagePath;
  bool _isSubmitting = false;
  AppException? _error;

  @override
  void dispose() {
    final leftoverPath = _selectedImagePath;
    if (leftoverPath != null) {
      unawaited(deleteTempPickedFileIfCached(leftoverPath));
    }
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (!mounted || picked == null) return;
    final previousPath = _selectedImagePath;
    setState(() {
      _selectedImagePath = picked.path;
    });
    if (previousPath != null && previousPath != picked.path) {
      unawaited(deleteTempPickedFileIfCached(previousPath));
    }
  }

  void _clearImage() {
    final previousPath = _selectedImagePath;
    setState(() {
      _selectedImagePath = null;
    });
    if (previousPath != null) {
      unawaited(deleteTempPickedFileIfCached(previousPath));
    }
  }

  Future<void> _submit() async {
    final formState = _formKey.currentState;
    if (formState == null || !formState.validate()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    final selectedPath = _selectedImagePath;
    final error = await widget.onSubmit(
      title: _titleController.text,
      description: _descriptionController.text,
      imagePath: selectedPath,
    );

    if (error == null && selectedPath != null) {
      await deleteTempPickedFileIfCached(selectedPath);
    }

    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop(true);
      return;
    }

    setState(() {
      _isSubmitting = false;
      _error = error;
    });
  }

  String _resolveError(AppLocalizations l10n, AppException error) {
    return switch (error) {
      ValidationException(:final message, :final fieldErrors) =>
        message ??
            fieldErrors.values.expand((e) => e).firstOrNull ??
            l10n.createAlbumError,
      NetworkException() => l10n.networkError,
      ServerException() => l10n.serverError,
      StorageQuotaException() => l10n.uploadQuotaExceededError,
      AuthException(:final message) => message ?? l10n.createAlbumError,
      UnknownAppException(:final message) => kDebugMode && message != null
          ? '${l10n.createAlbumError}\n$message'
          : l10n.createAlbumError,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxDialogWidth),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.createAlbumDialogTitle,
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('create_album_title_field'),
                  controller: _titleController,
                  enabled: !_isSubmitting,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: l10n.albumTitleLabel,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.albumTitleRequiredError;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('create_album_description_field'),
                  controller: _descriptionController,
                  enabled: !_isSubmitting,
                  maxLines: 2,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    labelText: l10n.albumDescriptionLabel,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.albumCoverLabel,
                  style: theme.textTheme.labelLarge,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox(
                        width: 72,
                        height: 72,
                        child: _selectedImagePath != null
                            ? Image.file(
                                File(_selectedImagePath!),
                                fit: BoxFit.cover,
                              )
                            : const DefaultAlbumCover(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          OutlinedButton.icon(
                            onPressed: _isSubmitting ? null : _pickImage,
                            icon: const Icon(Icons.add_photo_alternate_outlined),
                            label: Text(
                              _selectedImagePath == null
                                  ? l10n.pickImageButton
                                  : l10n.changeImageButton,
                            ),
                          ),
                          if (_selectedImagePath != null)
                            TextButton(
                              onPressed: _isSubmitting ? null : _clearImage,
                              child: Text(l10n.removeImageButton),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (_error != null) ...[
                  const SizedBox(height: 16),
                  Material(
                    color: theme.colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        _resolveError(l10n, _error!),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onErrorContainer,
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: _isSubmitting
                          ? null
                          : () => Navigator.of(context).pop(false),
                      child: Text(l10n.cancelButton),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      key: const Key('create_album_submit_button'),
                      onPressed: _isSubmitting ? null : _submit,
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(l10n.createButton),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
