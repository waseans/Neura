from rest_framework import serializers
from .models import Note
from django.contrib.auth import get_user_model
from django.contrib.auth.password_validation import validate_password

User = get_user_model() # This retrieves the CustomUser model from settings.py

# ------------------------------------------------------------------
# 1. NoteSerializer (Updated with Public Fields)
# ------------------------------------------------------------------
class NoteSerializer(serializers.ModelSerializer):
    user = serializers.StringRelatedField(read_only=True)  # Show username
    
    # Validation/Serialization for JSONField lists
    related_youtube_videos = serializers.ListField(
        child=serializers.DictField(child=serializers.CharField()),
        required=False
    )
    related_links = serializers.ListField(
        child=serializers.DictField(child=serializers.CharField()),
        required=False
    )
    important_dates = serializers.ListField(
        child=serializers.DictField(child=serializers.CharField()),
        required=False
    )
    remainders = serializers.ListField(
        child=serializers.DictField(child=serializers.CharField()),
        required=False
    )
    images_in_note = serializers.ListField(
        child=serializers.CharField(),
        required=False
    )
    # Public tags are also a JSONField
    public_tags = serializers.ListField(
        child=serializers.CharField(max_length=50),
        required=False
    )
    
    # Allows displaying and setting shared_with users by username slug
    shared_with = serializers.SlugRelatedField(
        many=True,
        slug_field="username",
        queryset=User.objects.all(),
        required=False
    )

    class Meta:
        model = Note
        fields = [
            "id", "user", "title", "thumbnail", "date_created", "last_updated",
            "raw_transcription", "cleaned_transcription", "keywords",
            "smart_summary", "related_youtube_videos", "related_links",
            "important_dates", "remainders", "tags", "audio_file",
            "images_in_note", "source_language", "transcription_method",
            "priority", "status", "shared_with", "is_downloadable",
            "note_format", "word_count", "reading_time", "version_history",
            
            # --- NEW PUBLIC FIELDS ADDED ---
            "is_public", "public_tags", "public_description", "public_date", 
        ]
        read_only_fields = [
            "word_count", "reading_time", "date_created", "last_updated",
            "public_date", # Set by the model's save method
        ]

# ------------------------------------------------------------------
# 2. PublishNoteSerializer (For Toggling Public Status)
# ------------------------------------------------------------------
class PublishNoteSerializer(serializers.ModelSerializer):
    """
    Minimal serializer used to toggle the public status and update public metadata.
    """
    class Meta:
        model = Note
        fields = [
            'is_public',
            'public_tags',
            'public_description',
        ]
        extra_kwargs = {
            'is_public': {'required': True}, # Ensure user explicitly sets true/false
            'public_tags': {'required': False},
            'public_description': {'required': False},
        }

# ------------------------------------------------------------------
# 3. AudioUploadSerializer
# ------------------------------------------------------------------
class AudioUploadSerializer(serializers.ModelSerializer):
    """Serializer used to validate and temporarily hold the uploaded audio file and optional user inputs."""
    class Meta:
        model = Note
        fields = ["audio_file", "source_language", "tags"] 
        extra_kwargs = {
            'audio_file': {'required': True},
            'tags': {'required': False} 
        }

# ------------------------------------------------------------------
# 4. ManualNoteCreateSerializer
# ------------------------------------------------------------------
class ManualNoteCreateSerializer(serializers.ModelSerializer):
    """
    Serializer for creating a note manually via text input (no audio required).
    """
    class Meta:
        model = Note
        fields = [
            "id", 
            "title", 
            "cleaned_transcription", 
            "tags", 
            "note_format",
            "keywords", 
            "smart_summary",
            "source_language",
        ]
        extra_kwargs = {
            'title': {'required': True, 'allow_blank': False},
            'cleaned_transcription': {'required': True, 'allow_blank': False}, 
            'tags': {'required': False},
            'keywords': {'required': False},
            'smart_summary': {'required': False},
        }
        read_only_fields = ["id"]
        
    def create(self, validated_data):
        return Note.objects.create(
            status='processed',
            raw_transcription=validated_data.get('cleaned_transcription'), 
            **validated_data
        )

# ------------------------------------------------------------------
# 5. AUTH SERIALIZERS
# ------------------------------------------------------------------

class UserSerializer(serializers.ModelSerializer):
    class Meta:
        model = User 
        fields = ["id", "username", "email", "phone_number"]

# In serializers.py
class RegisterSerializer(serializers.ModelSerializer):
    password = serializers.CharField(write_only=True, required=True, validators=[validate_password])
    password2 = serializers.CharField(write_only=True, required=True)

    class Meta:
        model = User 
        fields = ["username", "email", "phone_number", "password", "password2"]

    def validate(self, attrs):
        if attrs["password"] != attrs["password2"]:
            raise serializers.ValidationError({"password": "Passwords do not match"})
        return attrs

    def create(self, validated_data):
        validated_data.pop('password2')
        password = validated_data.pop('password')
        user = User.objects.create(**validated_data) 
        user.set_password(password)
        user.save()
        return user