import os
import re
from datetime import datetime, timedelta
from typing import List, Dict

# Django/Environment Imports
from django.utils import timezone
from django.conf import settings
from django.contrib.auth import get_user_model
from main_app.models import Note # Assuming main_app is the app name

# ML/NLP Imports
import whisper
from keybert import KeyBERT
from transformers import T5ForConditionalGeneration, T5Tokenizer
import spacy
import dateparser

# API/Search Imports
from googleapiclient.discovery import build
from dotenv import load_dotenv
import requests
from bs4 import BeautifulSoup
import urllib.parse


import whisper
from keybert import KeyBERT
from transformers import T5ForConditionalGeneration, T5Tokenizer, AutoTokenizer, AutoModelForSeq2SeqLM

try:
    TITLE_TOKENIZER = AutoTokenizer.from_pretrained("TusharJoshi89/title-generator")
    TITLE_MODEL = AutoModelForSeq2SeqLM.from_pretrained("TusharJoshi89/title-generator")
    print("Title generation model loaded successfully.")
except Exception as e:
    print(f"Title Generation Model Initialization Error: {e}")
    TITLE_TOKENIZER = None
    TITLE_MODEL = None

# --- INITIALIZATION AND CONSTANTS ---

load_dotenv()
User = get_user_model()
YOUTUBE_API_KEY = os.getenv("YOUTUBE_API_KEY")

# 1. KeyBERT Initialization
try:
    KEYBERT_MODEL = KeyBERT(model="all-MiniLM-L6-v2")
except Exception as e:
    print(f"KeyBERT Model Initialization Error: {e}")
    KEYBERT_MODEL = None 

# 2. T5 Initialization
try:
    T5_MODEL_NAME = "t5-small"
    T5_TOKENIZER = T5Tokenizer.from_pretrained(T5_MODEL_NAME)
    T5_MODEL = T5ForConditionalGeneration.from_pretrained(T5_MODEL_NAME)
except Exception as e:
    print(f"T5 Model Initialization Error: {e}")
    T5_TOKENIZER = None
    T5_MODEL = None

# 3. YouTube API Initialization
if YOUTUBE_API_KEY:
    try:
        YOUTUBE_SERVICE = build('youtube', 'v3', developerKey=YOUTUBE_API_KEY)
    except Exception as e:
        print(f"YouTube API Service Initialization Error: {e}")
        YOUTUBE_SERVICE = None
else:
    YOUTUBE_SERVICE = None

# 4. spaCy Initialization
try:
    NLP_MODEL = spacy.load("en_core_web_sm")
except Exception as e:
    print(f"spaCy Model Initialization Error: {e}")
    NLP_MODEL = None 

REMINDER_KEYWORDS = [
    "submit", "assignment", "deadline", "remind", "due", "task", "homework", "project", "exam", "must", "finish"
]

# --- IMPLEMENTED FUNCTIONS ---

def clean_transcription(text):
    fillers = ["um", "uh", "like", "you know", "I mean", "so", "actually"]
    pattern = r'\b(?:' + '|'.join(fillers) + r')\b'
    text = re.sub(pattern, '', text, flags=re.IGNORECASE)
    text = re.sub(r'\s+', ' ', text).strip()
    return text


def generate_raw_transcription(audio_file_path, method="whisper"):
    if method == "whisper":
        try:
            model = whisper.load_model("small")
            result = model.transcribe(audio_file_path, task="translate", verbose=False)
            return result["text"]
        except Exception as e:
            print(f"Error during Whisper transcription: {e}")
            return "Transcription failed."
    elif method == "google_stt":
        return "Google STT not yet implemented."
    else:
        return "Unsupported transcription method."


def generate_cleaned_transcription(raw_transcription):
    if not raw_transcription or raw_transcription == "Transcription failed.":
        return None
    return clean_transcription(raw_transcription)


def generate_keywords(cleaned_transcription, top_n=5):
    if not cleaned_transcription or KEYBERT_MODEL is None:
        return []
    try:
        keywords_with_scores = KEYBERT_MODEL.extract_keywords(
            cleaned_transcription, keyphrase_ngram_range=(1, 2), stop_words='english', top_n=top_n
        )
        return [kw for kw, score in keywords_with_scores]
    except Exception as e:
        print(f"Error during KeyBERT keyword extraction: {e}")
        return []


def generate_smart_summary(cleaned_transcription, max_length=150, min_length=40):
    if not cleaned_transcription or T5_MODEL is None or len(cleaned_transcription.split()) < 30:
        return cleaned_transcription if cleaned_transcription else ""
    try:
        input_text = "summarize: " + cleaned_transcription
        inputs = T5_TOKENIZER.encode(input_text, return_tensors="pt", max_length=512, truncation=True)
        summary_ids = T5_MODEL.generate(
            inputs, max_length=max_length, min_length=min_length, length_penalty=2.0, num_beams=4, early_stopping=True
        )
        return T5_TOKENIZER.decode(summary_ids[0], skip_special_tokens=True)
    except Exception as e:
        print(f"Error during T5 summarization: {e}")
        return cleaned_transcription[:200] + "..." 

def generate_title(text: str, max_length=16) -> str:
    """
    Generates a concise title for the transcription using a fine-tuned sequence-to-sequence model.
    """
    if not text or TITLE_MODEL is None:
        return text.split(".")[0][:70].strip() + "..." if text else "New Note"

    try:
        inputs = TITLE_TOKENIZER(text, return_tensors="pt", truncation=True, max_length=512)
        outputs = TITLE_MODEL.generate(**inputs, max_length=max_length, num_beams=4, early_stopping=True)
        title = TITLE_TOKENIZER.decode(outputs[0], skip_special_tokens=True).strip()
        
        # Fallback in case the model generates something empty or too short
        if not title:
            return text.split(".")[0][:70].strip() + "..."

        return title
    
    except Exception as e:
        print(f"Error during title generation: {e}")
        # Robust fallback: use the first sentence
        return text.split(".")[0][:70].strip() + "..." 



def search_youtube_videos(query: str, max_results=3):
    if not YOUTUBE_SERVICE:
        return []
    try:
        request = YOUTUBE_SERVICE.search().list(part="snippet", q=query, type="video", maxResults=max_results, order="relevance")
        response = request.execute()
        videos = []
        for item in response.get("items", []):
            video_id = item["id"]["videoId"]
            title = item["snippet"]["title"]
            thumbnail = item["snippet"]["thumbnails"]["high"]["url"]
            url = f"https://www.youtube.com/watch?v={video_id}"
            videos.append({"title": title, "url": url, "thumbnail": thumbnail})
        return videos
    except Exception as e:
        print(f"Error during YouTube search for query '{query}': {e}")
        return []


def search_duckduckgo_links(query: str, max_results=3):
    url = f"https://html.duckduckgo.com/html/?q={query}"
    headers = {"User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64)"}
    links = []
    try:
        resp = requests.get(url, headers=headers, timeout=10)
        resp.raise_for_status()
        soup = BeautifulSoup(resp.text, "html.parser")
        results = soup.find_all("a", {"class": "result__a"}, limit=max_results)
        for r in results:
            title = r.get_text().strip()
            href = r["href"]
            parsed = urllib.parse.urlparse(href)
            qs = urllib.parse.parse_qs(parsed.query)
            actual_url = qs.get("uddg", [href])[0]
            if actual_url.startswith('/l/'):
                 actual_url = actual_url[2:]
            links.append({"title": title, "url": actual_url})
        return links
    except Exception as e:
        print(f"Error during web scraping (DuckDuckGo): {e}")
        return []


def generate_related_youtube_videos(keywords, num_videos=3):
    if not keywords or not YOUTUBE_SERVICE: return []
    query = " ".join(keywords)
    return search_youtube_videos(query, max_results=num_videos)


def generate_related_links(keywords, num_links=3):
    if not keywords: return []
    query = " ".join(keywords)
    return search_duckduckgo_links(query, max_results=num_links)


def extract_dates_times_from_text(text: str) -> List[Dict]:
    if not NLP_MODEL: return []
    doc = NLP_MODEL(text)
    results = []
    now = datetime.now() 

    for ent in doc.ents:
        if ent.label_ in ("DATE", "TIME"):
            context = ent.sent.text.strip()
            parsed = dateparser.parse(ent.text, settings={'RELATIVE_BASE': now})
            
            # Simple handling for standalone times
            if parsed and ent.label_ == "TIME" and len(ent.text.split()) < 3 and parsed.date() == now.date() and parsed < now:
                parsed += timedelta(days=1)

            normalized = parsed.isoformat() if parsed else None

            if normalized:
                 results.append({"date_or_time": ent.text, "normalized": normalized, "context": context})
    return results

def classify_dates(extracted: List[Dict]) -> Dict[str, List[Dict]]:
    events = []
    reminders = []
    for item in extracted:
        context_lower = item["context"].lower()
        if any(keyword in context_lower for keyword in REMINDER_KEYWORDS):
            reminders.append(item)
        else:
            events.append(item)
    return {"events": events, "reminders": reminders}


def extract_important_dates(cleaned_transcription):
    if not cleaned_transcription: return []
    extracted = extract_dates_times_from_text(cleaned_transcription)
    classified = classify_dates(extracted)
    return classified["events"]


def extract_remainders(cleaned_transcription):
    if not cleaned_transcription: return []
    extracted = extract_dates_times_from_text(cleaned_transcription)
    classified = classify_dates(extracted)
    return classified["reminders"]


# --- MAIN TASK FUNCTION ---
# --- MAIN TASK FUNCTION ---

def create_note_from_audio(user, audio_file, source_language="en", transcription_method="whisper", tags=None):
    if tags is None:
        tags = []

    # 1. INITIAL SAVE: Create a Note object just to save the audio file.
    # We save a temporary note status ('draft') to ensure the audio_file is written to disk.
    note = Note.objects.create(
        user=user,
        title="Processing...",
        audio_file=audio_file, 
        raw_transcription="STARTING",
        status="draft",
        tags=tags,
        source_language=source_language,
        transcription_method=transcription_method,
    )
    
    # 2. Get the physical path (NOW GUARANTEED TO EXIST)
    audio_file_path = note.audio_file.path 

    # 3. Processing Pipeline
    raw_transcription = generate_raw_transcription(audio_file_path, method=transcription_method) 
    cleaned_transcription = generate_cleaned_transcription(raw_transcription)
    
    if not cleaned_transcription or raw_transcription == "Transcription failed.":
        # Handle failure state
        note.title = "Transcription Failed"
        note.raw_transcription = raw_transcription
        note.status = "draft"
    else:
        # NLP Processing
        keywords = generate_keywords(cleaned_transcription)
        smart_summary = generate_smart_summary(cleaned_transcription)
        important_dates = extract_important_dates(cleaned_transcription)
        remainders = extract_remainders(cleaned_transcription)

        # External Search & Title
        youtube_videos = generate_related_youtube_videos(keywords)
        important_links = generate_related_links(keywords)
        title = generate_title(cleaned_transcription) 
        
        # 4. Update the note object with all results
        note.title = title
        note.raw_transcription = raw_transcription
        note.cleaned_transcription = cleaned_transcription
        note.smart_summary = smart_summary
        note.keywords = keywords
        note.related_youtube_videos = youtube_videos
        note.related_links = important_links
        note.important_dates = important_dates
        note.remainders = remainders
        note.status = "processed"

    # 5. Final Save (updates all the fields)
    note.save()

    return note