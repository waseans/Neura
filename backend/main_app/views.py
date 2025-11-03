from django.shortcuts import render, get_object_or_404
from django.contrib.auth import get_user_model
from django.utils import timezone # <-- Needed to manually set public_date if needed
from rest_framework import generics, permissions
from rest_framework.response import Response
from rest_framework.views import APIView
from rest_framework import status
from rest_framework.permissions import IsAuthenticated

# Get the custom user model alias for use throughout the file
User = get_user_model() 

from .models import Note
from .serializers import NoteSerializer, AudioUploadSerializer, ManualNoteCreateSerializer, PublishNoteSerializer # <-- NEW IMPORT
from .audio_to_notes_task import create_note_from_audio 
# ---------------------------------------------------------------------------------------

# ----------------------------
# Permissions: Only owner can edit
# ----------------------------
class IsOwnerOrReadOnly(permissions.BasePermission):
    def has_object_permission(self, request, view, obj):
        # Read permissions are allowed for any request
        if request.method in permissions.SAFE_METHODS:
            return True
        # Write permissions only for owner
        return obj.user == request.user

# ----------------------------
# MANUAL NOTE CREATION VIEW
# ----------------------------
class ManualNoteCreateView(generics.CreateAPIView):
    """Allows authenticated users to manually create a text note without an audio file."""
    serializer_class = ManualNoteCreateSerializer
    permission_classes = [permissions.IsAuthenticated]

    def perform_create(self, serializer):
        serializer.save(user=self.request.user)

# ----------------------------
# List Notes for Current User
# ----------------------------
class NoteListView(generics.ListAPIView):
    serializer_class = NoteSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return Note.objects.filter(user=self.request.user).order_by('-date_created')

# ----------------------------
# Retrieve / Update / Delete Note
# ----------------------------
class NoteDetailView(generics.RetrieveUpdateDestroyAPIView):
    serializer_class = NoteSerializer
    permission_classes = [permissions.IsAuthenticated, IsOwnerOrReadOnly]
    lookup_field = "id"

    def get_queryset(self):
        return Note.objects.filter(user=self.request.user)

# ----------------------------
# Example: Share Note (add users)
# ----------------------------
class NoteShareView(APIView):
    permission_classes = [IsAuthenticated]

    def post(self, request, id):
        note = get_object_or_404(Note, id=id, user=request.user)
        usernames = request.data.get("shared_with", [])
        if usernames:
            note.shared_with.set(usernames)
            note.save()
        serializer = NoteSerializer(note)
        return Response(serializer.data)

# ---------------------------------------------------------------------------------------
# CORE FUNCTIONALITY: Note Upload (Triggers NLP Pipeline)
# ---------------------------------------------------------------------------------------
class NoteUploadView(APIView):
    """Handles the file upload and triggers the synchronous note processing pipeline."""
    permission_classes = [IsAuthenticated]

    def post(self, request, format=None):
        serializer = AudioUploadSerializer(data=request.data)
        
        if serializer.is_valid():
            uploaded_file = serializer.validated_data['audio_file']
            source_language = serializer.validated_data.get('source_language', 'en')
            tags = serializer.validated_data.get('tags', [])

            note = Note.objects.create(
                user=request.user,
                audio_file=uploaded_file,
                source_language=source_language,
                tags=tags,
                title="Processing...",
                status="draft",
                raw_transcription="STARTING" 
            )

            try:
                final_note = create_note_from_audio(
                    user=request.user, 
                    audio_file=note.audio_file, 
                    source_language=note.source_language, 
                    tags=note.tags
                )
                
                return Response({
                    "id": final_note.id,
                    "title": final_note.title,
                    "status": final_note.status,
                    "message": "Note processed successfully.",
                    "note_url": f"/notes/{final_note.id}/"
                }, status=status.HTTP_201_CREATED)
            
            except Exception as e:
                note.delete() 
                return Response({
                    "message": "File uploaded but processing failed due to internal error.",
                    "error": str(e)
                }, status=status.HTTP_500_INTERNAL_SERVER_ERROR)

        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

# ---------------------------------------------------------------------------------------
# NEW: PUBLISHING AND EXPLORE VIEWS
# ---------------------------------------------------------------------------------------

class NotePublishView(generics.UpdateAPIView):
    """Allows the note owner to publish/unpublish a note and set public metadata."""
    serializer_class = PublishNoteSerializer
    permission_classes = [IsAuthenticated, IsOwnerOrReadOnly]
    lookup_field = "id"

    def get_queryset(self):
        # Only the owner can publish their notes
        return Note.objects.filter(user=self.request.user)
        
    def perform_update(self, serializer):
        note = self.get_object()
        
        # Check if the note is being published and public_date needs setting
        if serializer.validated_data.get('is_public') == True and not note.public_date:
            note.public_date = timezone.now()
            
        serializer.save() 


class ExploreListView(generics.ListAPIView):
    """Lists all notes that have been published globally (is_public=True)."""
    # Use the comprehensive NoteSerializer for detailed display
    serializer_class = NoteSerializer
    # Anyone can view the explore page (read-only access)
    permission_classes = [permissions.AllowAny] 
    
    def get_queryset(self):
        # Filter: Only return notes that are set to public, sorted by the latest public date
        return Note.objects.filter(is_public=True).order_by('-public_date')
