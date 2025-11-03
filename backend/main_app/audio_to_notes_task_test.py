import os
import sys
import django
from django.core.files import File
from pathlib import Path

# --- 1. CRITICAL PATH FIX ---
# This ensures Python can find the 'main_app' and 'neura_backend' packages.
# BASE_DIR resolves to: /Users/waseansari/Documents/Neura-Notes/backend
BASE_DIR = Path(__file__).resolve().parent.parent

# Add the 'backend' folder to sys.path
if str(BASE_DIR) not in sys.path:
    sys.path.append(str(BASE_DIR))

# --- 2. Setup Django environment ---
# FIX: Use the correct project package name 'neura_backend'
os.environ.setdefault("DJANGO_SETTINGS_MODULE", "neura_backend.settings") 
django.setup()

# --- 3. Imports after setup (These should now work perfectly) ---
from django.contrib.auth import get_user_model
from main_app.models import Note 
from main_app.audio_to_notes_task import (
    generate_raw_transcription,
    generate_cleaned_transcription,
    generate_keywords,
    generate_smart_summary,
    generate_title,
    generate_related_youtube_videos,
    generate_related_links,
    extract_important_dates,
    extract_remainders,
    create_note_from_audio
)

# --- Test Variables ---
AUDIO_FILE_PATH = BASE_DIR / "main_app" / "test-2.mp3"

# Pick a user for testing
User = get_user_model()
try:
    user = User.objects.first()
    if not user:
         user = User.objects.create_user(username='test_user', email='test@example.com', password='testpassword')
         print(f"Created new test user: {user.username}")
except Exception as e:
    # Handle cases where the database hasn't been migrated or settings are incomplete
    print(f"WARNING: Could not access Django User model ({e}). Skipping database interaction.")
    user = None 

# --- Test Flow ---
if __name__ == "__main__":
    if not AUDIO_FILE_PATH.exists():
        print(f"🚨 Error: Audio file not found at {AUDIO_FILE_PATH}")
        sys.exit(1)

    print("--- Running Neura-Notes Pipeline Test (Individual Steps) ---")
    
    # 1. Raw Transcription
    # Note: We convert Path object to string for non-Django libraries like Whisper
    raw_transcription = generate_raw_transcription(str(AUDIO_FILE_PATH))
    print(f"1. Raw Transcription:\n{raw_transcription}\n")

    # 2. Cleaned Transcription
    cleaned_transcription = generate_cleaned_transcription(raw_transcription)
    if not cleaned_transcription:
        print("2. Cleaned Transcription: FAILED (Stopping process)\n")
        sys.exit(1)
    print(f"2. Cleaned Transcription:\n{cleaned_transcription}\n")

    # 3. Keywords
    keywords = generate_keywords(cleaned_transcription)
    print(f"3. Keywords:\n{keywords}\n")

    # 4. Smart Summary
    smart_summary = generate_smart_summary(cleaned_transcription)
    print(f"4. Smart Summary:\n{smart_summary}\n")
    
    # 5. Title Generation
    title = generate_title(cleaned_transcription)
    print(f"5. Generated Title:\n{title}\n")

    # 6. Related YouTube Videos
    youtube_videos = generate_related_youtube_videos(keywords)
    print(f"6. Related YouTube Videos ({len(youtube_videos)}):\n{youtube_videos}\n")

    # 7. Related Web Links
    web_links = generate_related_links(keywords)
    print(f"7. Related Web Links ({len(web_links)}):\n{web_links}\n")

    # 8. Important Dates
    important_dates = extract_important_dates(cleaned_transcription)
    print(f"8. Important Dates ({len(important_dates)}):\n{important_dates}\n")

    # 9. Reminders
    remainders = extract_remainders(cleaned_transcription)
    print(f"9. Reminders ({len(remainders)}):\n{remainders}\n")
    
    # --- BONUS: Full Integration Test (Database Save) ---
    if user:
        print("--- Running Full create_note_from_audio Test (Database Save) ---")
        try:
            with open(AUDIO_FILE_PATH, 'rb') as f:
                # Wrap the file in a Django File object
                audio_file_object = File(f, name=AUDIO_FILE_PATH.name) 
                
                # Calls the two-step save/update process (which must be updated in audio_to_notes_task.py)
                note = create_note_from_audio(user, audio_file_object)
                
                print(f"✅ Note created successfully (ID: {note.id})")
                print(f"Final Note Title (from DB): {note.title}")
                
                # 🛑 FIX APPLIED: Deletion removed to keep the note saved!
                print("Note has been saved permanently to the database. Check the Django Admin.")
                
        except Exception as e:
            print(f"❌ Failed to run full integration test or save to DB: {e}")