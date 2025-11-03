from django.contrib import admin
from .models import Note
from django.utils import timezone

@admin.register(Note)
class NoteAdmin(admin.ModelAdmin):
    # --- Configuration for the list view ---
    list_display = (
        'title', 'user', 'status', 'is_public', 'date_created', 'word_count', 'priority'
    )
    list_editable = ('status', 'priority')
    list_per_page = 25
    list_filter = (
        'status', 'is_public', 'source_language', 'transcription_method', 'date_created'
    )
    search_fields = (
        'title', 'cleaned_transcription', 'user__username', 'public_description'
    )
    save_on_top = True

    # --- Configuration for the detail/edit view ---
    fieldsets = (
        ('Core Metadata', {
            'fields': ('title', 'user', 'status', 'priority', 'date_created', 'last_updated'),
        }),
        ('Source Data & Transcription', {
            'fields': ('audio_file', 'raw_transcription', 'cleaned_transcription', 'source_language', 'transcription_method'),
        }),
        ('AI Generated Content', {
            'fields': ('keywords', 'smart_summary', 'important_dates', 'remainders', 'tags', 'note_format'),
        }),
        ('External Links & Media', {
            'fields': ('related_youtube_videos', 'related_links', 'images_in_note', 'thumbnail'),
        }),
        ('Public/Sharing Settings', {
            'fields': ('is_public', 'public_description', 'public_tags', 'public_date', 'shared_with', 'is_downloadable'),
        }),
        ('Read-Only Metrics', {
            'fields': ('word_count', 'reading_time'),
            'classes': ('collapse',),
        }),
    )
    
    readonly_fields = (
        'user', 'date_created', 'last_updated', 'word_count', 'reading_time', 'public_date'
    )
    
    # --- ✨ FIX: This method is required to automatically assign the current user ---
    def save_model(self, request, obj, form, change):
        # When creating a new note from the admin (not editing),
        # automatically assign the current logged-in user as the author.
        if not obj.pk:
            obj.user = request.user
        super().save_model(request, obj, form, change)

    # --- Custom actions for the admin list view ---
    actions = ['make_public', 'make_draft']
    
    @admin.action(description='Mark selected notes as Public')
    def make_public(self, request, queryset):
        now = timezone.now()
        updated = queryset.update(is_public=True)
        queryset.filter(public_date__isnull=True).update(public_date=now)
        self.message_user(request, f'{updated} notes were successfully marked as public.')

    @admin.action(description='Mark selected notes as Draft')
    def make_draft(self, request, queryset):
        updated = queryset.update(status='draft')
        self.message_user(request, f'{updated} notes were successfully marked as draft.')