# test_whisper.py
import whisper
import re

def clean_transcription(text):
    """
    Cleans the raw transcription by removing common voice fillers,
    repeated words, extra spaces, and other unwanted artifacts.
    You can extend this function as needed.
    """
    # Remove common fillers
    fillers = ["um", "uh", "like", "you know", "I mean", "so", "actually"]
    pattern = r'\b(?:' + '|'.join(fillers) + r')\b'
    text = re.sub(pattern, '', text, flags=re.IGNORECASE)

    # Remove multiple spaces and newlines
    text = re.sub(r'\s+', ' ', text).strip()

    return text

def main():
    audio_file = "/Users/waseansari/Desktop/Neura-Notes/backend/main_app/test.mp3"

    try:
        # Load the small model
        print("Loading Whisper small model...")
        model = whisper.load_model("small")
        print("Model loaded successfully!\n")

        print(f"Transcribing audio: {audio_file} ...\n")
        # Transcribe and translate to English
        result = model.transcribe(audio_file, task="translate", verbose=True)

        raw_text = result["text"]
        cleaned_text = clean_transcription(raw_text)

        print("Transcription completed!\n")
        print("Detected Language:", result["language"])
        print("\n--- RAW TRANSCRIPTION ---\n")
        print(raw_text)
        print("\n--- CLEANED TRANSCRIPTION ---\n")
        print(cleaned_text)

    except Exception as e:
        print("Error during transcription:", e)

    input("\nPress Enter to exit...")

if __name__ == "__main__":
    main()
