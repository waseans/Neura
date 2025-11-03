# test_keywords.py
from keybert import KeyBERT

def main():
    # Sample paragraph (replace with any text)
    text = """
    OpenAI develops advanced AI models that can understand and generate human-like text.
    These models are used in chatbots, content creation, and natural language understanding tasks.
    The technology enables more intelligent applications across industries.
    """

    # Initialize KeyBERT with a small, fast embedding model
    kw_model = KeyBERT(model="all-MiniLM-L6-v2")

    # Extract top 5-6 keywords/keyphrases
    keywords = kw_model.extract_keywords(
        text, 
        keyphrase_ngram_range=(1, 2),  # single or double word phrases
        stop_words='english',
        top_n=6
    )

    print("Input Text:\n", text)
    print("\n--- Extracted Keywords ---")
    for kw, score in keywords:
        print(f"{kw} (score: {score:.3f})")

if __name__ == "__main__":
    main()
