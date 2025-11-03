from transformers import AutoTokenizer, AutoModelForSeq2SeqLM

# Load tokenizer and model
tokenizer = AutoTokenizer.from_pretrained("TusharJoshi89/title-generator")
model = AutoModelForSeq2SeqLM.from_pretrained("TusharJoshi89/title-generator")

def generate_title(text: str, max_length=16) -> str:
    inputs = tokenizer(text, return_tensors="pt", truncation=True)
    outputs = model.generate(**inputs, max_length=max_length)
    title = tokenizer.decode(outputs[0], skip_special_tokens=True)
    return title

# Example usage
transcript = """
Come my doll, listen to a story. The story that you have told,
there is no clarity of that story, there is no sense of the queen...
"""

title = generate_title(transcript)
print("📘 Generated Title:", title)
