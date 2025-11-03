from django.db import models
from django.contrib.auth import get_user_model
from django.utils import timezone

# Assuming your CustomUser model is set in settings.py
User = get_user_model()

STATUS_CHOICES = [
    ("draft", "Draft"),
    ("processed", "Processed"),
    ("archived", "Archived"),
]

class Note(models.Model):
    # Core Fields
    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name="notes")
    title = models.CharField(max_length=255)
    thumbnail = models.ImageField(upload_to="note_thumbnails/", blank=True, null=True)
    date_created = models.DateTimeField(auto_now_add=True)
    last_updated = models.DateTimeField(auto_now=True)
    raw_transcription = models.TextField()
    cleaned_transcription = models.TextField(blank=True, null=True)
    keywords = models.JSONField(default=list, blank=True)
    smart_summary = models.TextField(blank=True, null=True)
    related_youtube_videos = models.JSONField(default=list, blank=True)  
    related_links = models.JSONField(default=list, blank=True)
    important_dates = models.JSONField(default=list, blank=True)
    remainders = models.JSONField(default=list, blank=True)

    # SQLite-friendly replacement for ArrayField (used for AI keywords/categories)
    tags = models.JSONField(default=list, blank=True)  

    audio_file = models.FileField(upload_to="note_audio/", blank=True, null=True)
    images_in_note = models.JSONField(default=list, blank=True)
    source_language = models.CharField(max_length=10, default="en")
    transcription_method = models.CharField(max_length=50, blank=True, null=True)
    priority = models.IntegerField(default=0)
    status = models.CharField(max_length=20, choices=STATUS_CHOICES, default="draft")
    shared_with = models.ManyToManyField(User, blank=True, related_name="shared_notes")
    is_downloadable = models.BooleanField(default=True)

    # --------------------------------------------------
    # NEW FIELDS FOR PUBLIC PUBLISHING / EXPLORE PAGE
    # --------------------------------------------------
    is_public = models.BooleanField(
        default=False, 
        db_index=True, # Index this for fast lookups on the Explore page
        help_text="Designates if the note is published globally on the Explore page."
    )
    public_tags = models.JSONField(
        default=list, 
        blank=True,
        help_text="User-defined tags for public discoverability."
    )
    public_description = models.TextField(
        max_length=500,
        blank=True,
        null=True,
        help_text="A short description shown on the Explore list."
    )
    public_date = models.DateTimeField(
        blank=True, 
        null=True,
        help_text="The date and time the note was first published publicly."
    )
    
    # Optional / Helper Fields
    note_format = models.CharField(
        max_length=20,
        choices=[("text", "Text"), ("markdown", "Markdown"), ("html", "HTML")],
        default="text",
    )
    word_count = models.IntegerField(default=0)
    reading_time = models.DurationField(blank=True, null=True)
    version_history = models.JSONField(default=list, blank=True)

    def __str__(self):
        return f"{self.title} ({self.user.username})"

    def save(self, *args, **kwargs):
        # Handle word count calculation
        if self.cleaned_transcription:
            self.word_count = len(self.cleaned_transcription.split())
            self.reading_time = timezone.timedelta(minutes=self.word_count // 200)
            
        # Set public_date if the note is being published for the first time
        is_newly_public = self.is_public and not self.public_date
        if is_newly_public:
            self.public_date = timezone.now()
            
        super().save(*args, **kwargs)

# NOTE: After updating models.py, you must run migrations:
# 1. python manage.py makemigrations main_app
# 2. python manage.py migrate