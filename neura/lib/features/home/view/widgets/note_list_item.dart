import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

import '../../../../core/widgets/publish_button.dart';
import '../../../../core/widgets/share_button.dart';
import '../../../../data/models/note_model.dart';
import '../../../note_detail/view/note_detail_page.dart';

class NoteListItem extends StatelessWidget {
  const NoteListItem({super.key, required this.note});
  final NoteModel note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 8.0),
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            // Pass the full note object to avoid re-fetching on the detail page
            builder: (context) => NoteDetailPage(note: note),
          ),
        ),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Note Title
              Text(note.title, style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),

              // Note Summary (if it exists)
              if (note.smartSummary?.isNotEmpty ?? false) ...[
                Text(
                  note.smartSummary!,
                  style: theme.textTheme.bodyMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
              ],
              
              // Note Tags (if they exist)
              if (note.tags?.isNotEmpty ?? false) ...[
                Wrap(
                  spacing: 6.0,
                  runSpacing: 6.0,
                  children: note.tags!
                      .map((tag) => Chip(
                            label: Text(tag),
                            labelStyle: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.primary,
                            ),
                            backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            side: BorderSide.none,
                          ))
                      .toList(),
                ),
                const SizedBox(height: 12),
              ],

              // Footer row with status and action buttons
              Row(
                children: [
                  Icon(
                    note.isPublic ? Iconsax.global5 : Iconsax.lock_1,
                    size: 16,
                    color: theme.textTheme.bodySmall?.color,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    note.isPublic ? 'Public' : 'Private',
                    style: theme.textTheme.bodySmall,
                  ),
                  const Spacer(),
                  // Action Buttons
                  ShareButton(noteId: note.id), // ✨ FIX: Uses note.id
                  PublishButton(noteId: note.id), // ✨ FIX: Uses note.id
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}