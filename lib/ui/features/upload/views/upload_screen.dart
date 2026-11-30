import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:keepyourphoto_app/domain/models/app_exception.dart';
import 'package:keepyourphoto_app/l10n/app_localizations.dart';
import 'package:keepyourphoto_app/ui/core/theme/app_theme.dart';
import 'package:keepyourphoto_app/ui/features/upload/view_models/upload_view_model.dart';

typedef PickMultiImagesCallback = Future<List<XFile>> Function();

/// Responsive form screen to upload one or multiple device images to an album.
class UploadScreen extends StatefulWidget {
  const UploadScreen({
    super.key,
    required this.viewModel,
    required this.onLogout,
    this.pickImages,
  });

  final UploadViewModel viewModel;
  final VoidCallback onLogout;
  final PickMultiImagesCallback? pickImages;

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  static const double _maxFormWidth = 600.0;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _descriptionController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();

  bool _showImagesValidationError = false;

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final picker =
        widget.pickImages ?? () => _imagePicker.pickMultiImage();
    final files = await picker();
    if (!mounted || files.isEmpty) return;

    setState(() {
      _showImagesValidationError = false;
    });
    widget.viewModel.addImages(files);
  }

  Future<void> _submit() async {
    final formValid = _formKey.currentState?.validate() ?? false;
    final hasImages = widget.viewModel.selectedImages.isNotEmpty;

    setState(() {
      _showImagesValidationError = !hasImages;
    });

    if (!formValid || !hasImages) {
      return;
    }

    final success = await widget.viewModel.uploadImages(
      description: _descriptionController.text,
    );
    if (!mounted) return;
    if (success) {
      _descriptionController.clear();
    }
  }

  String _resolveUploadError(AppLocalizations l10n, AppException error) {
    return switch (error) {
      StorageQuotaException() => l10n.uploadQuotaExceededError,
      NetworkException() => l10n.networkError,
      ServerException() => l10n.serverError,
      ValidationException(:final message, :final fieldErrors) =>
        message ??
            fieldErrors.values.expand((e) => e).firstOrNull ??
            l10n.uploadGenericError,
      AuthException(:final message) => message ?? l10n.uploadGenericError,
      UnknownAppException(:final message) => kDebugMode && message != null
          ? '${l10n.uploadGenericError}\n$message'
          : l10n.uploadGenericError,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final semanticColors = theme.extension<AppSemanticColors>();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          IconButton(
            key: const Key('upload_logout_button'),
            onPressed: widget.onLogout,
            tooltip: l10n.logoutTooltip,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.viewModel,
          builder: (context, _) {
            final vm = widget.viewModel;
            final isUploading = vm.isUploading;

            return Align(
              alignment: Alignment.topCenter,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _maxFormWidth),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l10n.uploadPageTitle,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 24),
                        if (vm.isLoadingAlbums && vm.albums.isEmpty) ...[
                          const LinearProgressIndicator(),
                          const SizedBox(height: 16),
                        ],
                        if (vm.albumsError != null && vm.albums.isEmpty) ...[
                          Material(
                            color: theme.colorScheme.errorContainer,
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      l10n.loadAlbumsError,
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                        color:
                                            theme.colorScheme.onErrorContainer,
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        vm.loadAlbums(refresh: true),
                                    child: Text(l10n.retryButton),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                        DropdownButtonFormField<int>(
                          key: ValueKey<int?>(vm.selectedAlbumId),
                          initialValue: vm.selectedAlbumId,
                          decoration: InputDecoration(
                            labelText: l10n.uploadAlbumLabel,
                            hintText: l10n.uploadAlbumHint,
                            prefixIcon: const Icon(Icons.photo_album_outlined),
                          ),
                          isExpanded: true,
                          items: vm.albums
                              .map(
                                (album) => DropdownMenuItem<int>(
                                  value: album.id,
                                  child: Text(
                                    album.title,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(growable: false),
                          onChanged:
                              isUploading || vm.albums.isEmpty
                                  ? null
                                  : vm.selectAlbum,
                          validator: (value) {
                            if (value == null) {
                              return l10n.uploadAlbumRequiredError;
                            }
                            return null;
                          },
                        ),
                        if (!vm.isLoadingAlbums &&
                            vm.albumsError == null &&
                            vm.albums.isEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            l10n.uploadNoAlbumsMessage,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        TextFormField(
                          key: const Key('upload_description_field'),
                          controller: _descriptionController,
                          enabled: !isUploading,
                          maxLines: 3,
                          textInputAction: TextInputAction.newline,
                          decoration: InputDecoration(
                            labelText: l10n.uploadDescriptionLabel,
                            alignLabelWithHint: true,
                            prefixIcon: const Icon(Icons.notes_outlined),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          l10n.uploadImagesLabel,
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          key: const Key('upload_pick_images_button'),
                          onPressed: isUploading ? null : _pickImages,
                          icon: const Icon(Icons.add_photo_alternate_outlined),
                          label: Text(
                            vm.selectedImages.isEmpty
                                ? l10n.uploadPickImagesButton
                                : l10n.uploadAddMoreImagesButton,
                          ),
                        ),
                        if (_showImagesValidationError &&
                            vm.selectedImages.isEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            l10n.uploadImagesRequiredError,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.error,
                            ),
                          ),
                        ],
                        if (vm.selectedImages.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: List<Widget>.generate(
                              vm.selectedImages.length,
                              (index) {
                                final file = vm.selectedImages[index];
                                return _SelectedImageThumbnail(
                                  key: Key('upload_preview_$index'),
                                  file: file,
                                  onRemove: isUploading
                                      ? null
                                      : () => vm.removeImageAt(index),
                                );
                              },
                            ),
                          ),
                        ],
                        if (isUploading) ...[
                          const SizedBox(height: 20),
                          LinearProgressIndicator(
                            value: vm.totalToUpload > 0
                                ? vm.uploadedCount / vm.totalToUpload
                                : null,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.uploadProgressLabel(
                              vm.uploadedCount < vm.totalToUpload
                                  ? vm.uploadedCount + 1
                                  : vm.totalToUpload,
                              vm.totalToUpload,
                            ),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                        if (vm.uploadError != null) ...[
                          const SizedBox(height: 16),
                          Material(
                            color: theme.colorScheme.errorContainer,
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Text(
                                _resolveUploadError(l10n, vm.uploadError!),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onErrorContainer,
                                ),
                              ),
                            ),
                          ),
                        ],
                        if (vm.lastUploadedCount != null &&
                            vm.lastUploadedCount! > 0) ...[
                          const SizedBox(height: 16),
                          Material(
                            color: (semanticColors?.positive ?? Colors.green)
                                .withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.check_circle_outline,
                                    color:
                                        semanticColors?.positive ?? Colors.green,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      l10n.uploadSuccessMessage(
                                        vm.lastUploadedCount!,
                                      ),
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 24),
                        FilledButton.icon(
                          key: const Key('upload_submit_button'),
                          onPressed: isUploading ? null : _submit,
                          icon: const Icon(Icons.cloud_upload_outlined),
                          label: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Text(l10n.uploadSubmitButton),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SelectedImageThumbnail extends StatelessWidget {
  const _SelectedImageThumbnail({
    super.key,
    required this.file,
    required this.onRemove,
  });

  final XFile file;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: 88,
      height: 88,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(
              File(file.path),
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => ColoredBox(
                color: colorScheme.surfaceContainerHighest,
                child: Icon(
                  Icons.image_outlined,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
          if (onRemove != null)
            Positioned(
              top: 4,
              right: 4,
              child: Material(
                color: Colors.black54,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onRemove,
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(
                      Icons.close,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
