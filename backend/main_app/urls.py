# main_app/urls.py

from django.urls import path
from .views import (
    ManualNoteCreateView, 
    NoteListView,
    NoteDetailView,
    NoteShareView,
    NoteUploadView,
    # 🛑 NEW IMPORTS 🛑
    NotePublishView,
    ExploreListView, 
)

urlpatterns = [
    # --- NOTE CREATION & UPLOAD ---
    path("notes/manual/", ManualNoteCreateView.as_view(), name="note-manual-create"),
    path("notes/upload/", NoteUploadView.as_view(), name="note-upload"), 

    # --- NOTE MANAGEMENT ---
    path("notes/", NoteListView.as_view(), name="note-list"),
    path("notes/<int:id>/", NoteDetailView.as_view(), name="note-detail"),
    
    # --- SHARING & PUBLISHING ---
    path("notes/<int:id>/share/", NoteShareView.as_view(), name="note-share"),
    # 🛑 NEW ENDPOINT: Publish/Unpublish (PATCH request)
    path("notes/<int:id>/publish/", NotePublishView.as_view(), name="note-publish"), 
    
    # --- GLOBAL EXPLORE ---
    # 🛑 NEW ENDPOINT: Lists all public notes
    path("explore/", ExploreListView.as_view(), name="explore-list"),
]