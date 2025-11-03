from django.test import TestCase
from django.contrib.auth import get_user_model
from django.core.files.uploadedfile import SimpleUploadedFile
from unittest.mock import patch
from main_app.audio_to_notes_task import create_note_from_audio
from main_app.models import Note

User = get_user_model()

# --- MOCK DATA ---
MOCK_TRANSCRIPTION = "The Python project deadline is on October 10, 2025. Remember to submit the assignment."

# Mock data for extracted dates/reminders to ensure deterministic testing
MOCK_REMINDERS = [
    {
        "date_or_time": "October 10, 2025", 
        "normalized": "2025-10-10T00:00:00", 
        "context": "Remember to submit the assignment."
    }
]
MOCK_DATES = [
    {
        "date_or_time": "October 10, 2025", 
        "normalized": "2025-10-10T00:00:00", 
        "context": "The Python project deadline is on October 10, 2025."
    }
]


# --- MOCKING PATCHES (All processing steps are mocked) ---

@patch('main_app.audio_to_notes_task.generate_raw_transcription', return_value=MOCK_TRANSCRIPTION)
@patch('main_app.audio_to_notes_task.generate_keywords', return_value=['Python', 'deadline', 'assignment'])
@patch('main_app.audio_to_notes_task.generate_smart_summary', return_value='A short summary about the Python deadline.')
@patch('main_app.audio_to_notes_task.generate_related_youtube_videos', return_value=[{'title': 'Mock Video', 'url': '...'}])
@patch('main_app.audio_to_notes_task.generate_related_links', return_value=[{'title': 'Mock Link', 'url': '...'}])
# NEW MOCKS: Mocking date/reminder extraction to ensure they return deterministic data
@patch('main_app.audio_to_notes_task.extract_remainders', return_value=MOCK_REMINDERS)
@patch('main_app.audio_to_notes_task.extract_important_dates', return_value=MOCK_DATES)
class NoteCreationTest(TestCase):
    def setUp(self):
        # 1. Create a dummy user
        self.user = User.objects.create_user(username='testuser', email='a@b.com', password='password')
        
        # 2. Create a dummy audio file
        audio_content = b"this is not real audio content"
        self.dummy_audio = SimpleUploadedFile(
            "test_audio.mp3",
            audio_content,
            content_type="audio/mp3"
        )

    def test_full_note_creation(self, *mocks):
        # ACT
        note = create_note_from_audio(self.user, self.dummy_audio)

        # ASSERTIONS
        self.assertIsInstance(note, Note)
        self.assertEqual(note.user, self.user)
        self.assertEqual(note.status, "processed")
        
        # Check title generation (relies on MOCK_TRANSCRIPTION being cleaned/truncated)
        self.assertIn("Python project deadline is on October 10,", note.title)
        
        # Check derived fields based on MOCK PATCHES
        self.assertEqual(note.smart_summary, 'A short summary about the Python deadline.')
        self.assertIn("Python", note.keywords)
        self.assertEqual(len(note.related_youtube_videos), 1)
        
        # Check REMINDERS (now deterministic due to MOCK_REMINDERS)
        self.assertEqual(len(note.remainders), 1)
        self.assertEqual(note.remainders[0]['normalized'], "2025-10-10T00:00:00")
        self.assertIn("submit the assignment", note.remainders[0]['context'])