import spacy
import dateparser
from datetime import datetime, timedelta
from typing import List, Dict


# Load spaCy English model
nlp = spacy.load("en_core_web_sm")

REMINDER_KEYWORDS = [
    "submit", "assignment", "deadline", "remind", "due", "task", "homework", "project", "exam"
]

def extract_dates_times(text: str) -> List[Dict]:
    """
    Extract important dates and times from text.
    Handles absolute dates, times, and relative times.
    Returns a list of dictionaries with normalized date/time and context.
    """
    doc = nlp(text)
    results = []

    now = datetime.now()  # Reference for relative dates/times

    for ent in doc.ents:
        if ent.label_ in ("DATE", "TIME"):
            context = ent.sent.text.strip()

            # Parse date/time with relative handling
            parsed = dateparser.parse(ent.text, settings={'RELATIVE_BASE': now})
            
            # If only time is given and no numeric date, assume today (or tomorrow if past)
            if parsed and ent.label_ == "TIME" and not any(char.isdigit() for char in ent.text):
                if parsed < now:
                    parsed += timedelta(days=1)

            normalized = parsed.isoformat() if parsed else ent.text

            results.append({
                "date_or_time": ent.text,
                "normalized": normalized,
                "context": context
            })

    return results

def classify_events_and_reminders(extracted: List[Dict]) -> Dict[str, List[Dict]]:
    """
    Classify extracted dates/times into events and reminders.
    """
    events = []
    reminders = []

    for item in extracted:
        context_lower = item["context"].lower()
        if any(keyword in context_lower for keyword in REMINDER_KEYWORDS):
            reminders.append(item)
        else:
            events.append(item)

    return {"events": events, "reminders": reminders}

if __name__ == "__main__":
    transcript = """
    You have to submit the practical tomorrow at 5 PM.
    The conference is scheduled on September 15, 2025 at 10:00 AM.
    Registration opens on September 10, 2025. 
    The keynote speech will start at 2 PM.
    Project deadline is on October 2, 2025 at 11:59 PM.
    """
    
    # Step 1: Extract all dates/times
    extracted = extract_dates_times(transcript)

    # Step 2: Classify into events and reminders
    classified = classify_events_and_reminders(extracted)

    # Step 3: Print results
    print("🗓 Important Dates & Events:\n")
    for item in classified["events"]:
        print(f"- date_or_time: {item['date_or_time']}")
        print(f"  normalized: {item['normalized']}")
        print(f"  context: {item['context']}\n")

    print("⏰ Reminders:\n")
    for item in classified["reminders"]:
        print(f"- date_or_time: {item['date_or_time']}")
        print(f"  normalized: {item['normalized']}")
        print(f"  context: {item['context']}\n")
